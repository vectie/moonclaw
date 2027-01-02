///|
/// Search result structure matching Python version
#derive(ToJson, FromJson)
priv struct SearchResult {
  context : String
  line_number : Int32
  match_line : String
  path : String
}

///|
/// Error types for search operations
#derive(ToJson, Debug)
priv suberror SearchError {
  FileReadError(path~ : String, error~ : String)
}

///|
/// Search kind enumeration
#derive(ToJson, FromJson)
priv enum SearchKind {
  Regex
  MoonbitDefinition
  MoonbitReferences
}

///|
/// Parse search kind from string
fn SearchKind::from_string(kind : String) -> SearchKind? {
  match kind {
    "regex" => Some(Regex)
    "moonbit_definition" => Some(MoonbitDefinition)
    "moonbit_references" => Some(MoonbitReferences)
    _ => None
  }
}

///|
/// Recursive directory traversal to collect files matching pattern
async fn collect_files_recursive(
  directory : String,
  file_pattern : String,
  base_dir : String,
  want_respect_gitignore~ : Bool,
  does_respect_gitignore~ : Ref[Bool],
) -> Array[String] {
  let results = []
  let entries = @fsx.list_directory(directory)
  let candidates = []
  for entry in entries {
    if want_respect_gitignore &&
      entry.name
      is (".git"
      | "_build"
      | ".mooncakes"
      | "node_modules"
      | "target"
      | ".repos") {
      continue
    }
    match entry.kind {
      Directory => candidates.push(entry)
      Regular if matches_pattern(entry.name, file_pattern) =>
        candidates.push(entry)
      _ => ()
    }
  }
  let ignored_set : Map[String, Bool] = Map([])
  if want_respect_gitignore &&
    does_respect_gitignore.val &&
    !candidates.is_empty() {
    let mut offset = 0
    while offset < candidates.length() {
      let end = Int32::min(candidates.length(), offset + 256)
      let batch : Array[StringView] = []
      for i in offset..<end {
        batch.push(candidates[i].path)
      }
      let ignored_result = Ok(@git.check_ignore(batch, cwd=base_dir)) catch {
        error => Err(error)
      }
      match ignored_result {
        Ok(ignored_paths) =>
          for path in ignored_paths {
            ignored_set[path] = true
          }
        Err(_) => {
          does_respect_gitignore.val = false
          break
        }
      }
      offset = end
    }
  }
  for entry in candidates {
    if ignored_set.contains(entry.path) {
      continue
    }
    let full_path = @pathx.join(directory, entry.name)
    match entry.kind {
      Directory => {
        // Recursively collect from subdirectories
        let sub_results = collect_files_recursive(
          full_path,
          file_pattern,
          base_dir,
          want_respect_gitignore~,
          does_respect_gitignore~,
        )
        results.append(sub_results)
      }
      Regular => results.push(full_path)
      _ => () // Skip other file types
    }
  }
  results
}

///|
/// Simple glob pattern matching (supports * wildcard)
fn matches_pattern(filename : String, pattern : String) -> Bool {
  if pattern == "*" {
    return true
  }

  // Handle simple *.ext patterns
  if pattern.has_prefix("*.") {
    let extension = pattern[2:].to_owned()
    return filename.has_suffix(".\{extension}")
  }

  // Exact match for other patterns
  filename == pattern
}

///|
/// Preserve a matching location without copying an entire minified record into
/// the model context. The original file and line number remain the authority.
fn search_line_excerpt(
  line : StringView,
  match_offset : Int32,
  limit : Int32,
) -> (String, Bool) {
  if line.length() <= limit {
    return (line.to_owned(), false)
  }
  let start = Int32::max(
    0,
    Int32::min(match_offset - limit / 4, line.length() - limit),
  )
  let end = Int32::min(line.length(), start + limit)
  (
    "[line excerpt columns \{start + 1}–\{end} of \{line.length()}] " +
    line[start:end].to_owned(),
    true,
  )
}

///|
/// Perform regex search in file content
async fn search_in_file(
  file_path : String,
  regex : @regexp.Regexp,
  context_lines : Int32,
  base_dir : String,
  maximum_results~ : Int32,
  remaining_chars~ : Ref[Int32],
  total_matches~ : Ref[Int32],
  truncated~ : Ref[Bool],
) -> Array[SearchResult] raise SearchError {
  let content = @fsx.read_file(file_path) catch {
    @encoding/utf8.Malformed(_) => return []
    error => raise FileReadError(path=file_path, error="\{Repr(error)}")
  }
  if content.length() > 2_097_152 {
    truncated.val = true
    return []
  }
  let lines = content.split("\n").collect() // Convert to Array
  let results = []
  let relative_path = @pathx.relative(base_dir, file_path) catch {
    _ => file_path // fallback to absolute path if relative fails
  }
  let mut i = 0
  while i < lines.length() {
    let line = lines[i]
    let match_result = regex.execute(line)
    if match_result.matched() { // Use execute and check matched()
      total_matches.val += 1
      if results.length() >= maximum_results || remaining_chars.val <= 0 {
        truncated.val = true
        break
      }
      let (match_line, match_excerpted) = search_line_excerpt(
        line,
        match_result.before().length(),
        2048,
      )
      if match_excerpted {
        truncated.val = true
      }
      // Generate context
      let context_start = Int32::max(0, i - context_lines)
      let context_end = Int32::min(lines.length(), i + context_lines + 1)
      let context_lines_arr = []
      let mut j = context_start
      while j < context_end {
        let (excerpt, excerpted) = if j == i {
          (match_line, match_excerpted)
        } else {
          search_line_excerpt(lines[j], 0, 512)
        }
        if excerpted {
          truncated.val = true
        }
        context_lines_arr.push("\{j + 1}: \{excerpt}")
        j += 1
      }
      let context = context_lines_arr.join("\n")
      let cost = context.length() +
        match_line.length() +
        relative_path.length() +
        128
      if cost > remaining_chars.val {
        truncated.val = true
        i += 1
        continue
      }
      remaining_chars.val -= cost
      let result = SearchResult::{
        context,
        line_number: i + 1,
        match_line,
        path: relative_path,
      }
      results.push(result)
    }
    i += 1
  }
  results
}

///|
/// Check if path exists and get its type
async fn check_path(path : String) -> (Bool, Bool) { // (exists, is_file)
  try {
    match @fsx.kind(path) {
      Regular => (true, true)
      Directory => (true, false)
      _ => (false, false)
    }
  } catch {
    _ => (false, false)
  }
}

///|
/// Structured search result for JSON output
#derive(ToJson, FromJson)
priv struct SearchResultData {
  kind : SearchKind
  query : String
  path : String
  file_pattern : String
  context_lines : Int32
  total_matches : Int32
  results : Array[SearchResult]
  truncated : Bool
  message : String
}

///|
/// Structured MoonBit tool result for JSON output
#derive(ToJson, FromJson)
priv struct MoonbitToolResult {
  kind : SearchKind
  query : String
  path : String
  working_directory : String
  output : String
  message : String
}

///|
#derive(ToJson, FromJson)
enum SearchFilesResult {
  SearchResultData(SearchResultData)
  MoonbitToolResult(MoonbitToolResult)
}

///|
pub impl Show for SearchFilesResult with fn output(
  self : SearchFilesResult,
  logger : &Logger,
) -> Unit {
  match self {
    SearchResultData(data) => {
      if data.total_matches == 0 {
        return logger.write_string(data.message)
      }
      let formatted = []
      formatted.push(data.message)
      formatted.push("")
      for result in data.results {
        let header = "\{result.path}:\{result.line_number}"
        formatted.push("\{header}")
        formatted.push(result.context)
        formatted.push("")
      }
      logger.write_string(formatted.join("\n"))
    }
    MoonbitToolResult(data) => {
      let formatted = []
      formatted.push(data.message)
      let query_value = data.query
      formatted.push("Query: \"\{query_value}\"")
      let working_dir = data.working_directory
      formatted.push("Working directory: \{working_dir}")
      formatted.push("")
      formatted.push(data.output)
      logger.write_string(formatted.join("\n"))
    }
  }
}

///|
/// Main tool implementation function
async fn search_files_impl(
  args : Json,
  cwd : String,
) -> @tool.ToolResult[SearchFilesResult] noraise {
  // Extract parameters with validation
  guard args
    is {
      "path": String(search_path),
      "regex": String(search_pattern),
      "kind": String(kind_str),
      ..
    } else {
    return @tool.error(
      "Error: 'path', 'regex' and 'kind' parameters are required",
    )
  }
  let context_lines = match args {
    { "context_lines": Number(cl, ..), .. } =>
      Int32::min(5, Int32::max(0, cl.to_int()))
    _ => 2
  }
  let file_pattern = match args {
    { "file_pattern": String(fp), .. } => fp
    _ => "*"
  }
  // both [bash tilde expansion](https://www.gnu.org/software/bash/manual/html_node/Tilde-Expansion.html) 
  // and [fish Home directory expansion](https://fishshell.com/docs/2.3/index.html)'s behaviors is very complex.
  // 
  // in order to to keep behavior simple, here just replace the first `~` in the string with HOME directory.
  //
  let search_path = if search_path.length() > 0 && search_path.has_prefix("~") {
    let os_home = @os.home() catch {
      _ => return @tool.error("failed to get HOME directory")
    }
    search_path.replace(old="~", new=os_home)
  } else {
    search_path
  }
  let want_respect_gitignore = match args {
    { "respect_gitignore": False, .. } => false
    _ => true
  }

  // Parse search kind
  guard SearchKind::from_string(kind_str) is Some(search_kind) else {
    @tool.error(
      "Error: Invalid search kind '\{kind_str}'. Must be 'regex', 'moonbit_definition', or 'moonbit_references'",
    )
  }
  // Resolve search path
  let absolute_search_path = if @pathx.is_absolute(search_path) {
    search_path
  } else {
    @pathx.join(cwd, search_path)
  }
  try {
    // Handle MoonBit symbol searches
    match search_kind {
      MoonbitDefinition =>
        @tool.error(
          "MoonBit definition analysis refused: no configured ExecutionSandbox route is available.",
        )
      MoonbitReferences =>
        @tool.error(
          "MoonBit reference analysis refused: no configured ExecutionSandbox route is available.",
        )
      Regex => {
        // Validate path exists
        let path_result = check_path(absolute_search_path)
        let exists = path_result.0
        let is_file = path_result.1
        if !exists {
          @tool.error("Error: Search path not found: \{search_path}")
        } else {
          // Compile regex
          let regex_result = @regexp.compile(search_pattern) catch {
            error => return @tool.error("Invalid regex pattern: \{error}")
          }
          let does_respect_gitignore = Ref::Ref(true)

          // Collect files to search (bounded by 30s timeout to prevent hangs)
          let files_to_search = @async.with_timeout(30_000, () => {
            if is_file {
              [absolute_search_path]
            } else {
              collect_files_recursive(
                absolute_search_path,
                file_pattern,
                cwd,
                want_respect_gitignore~,
                does_respect_gitignore~,
              )
            }
          }) catch {
            _ =>
              return @tool.error(
                "Error: search_files timed out collecting files in \{search_path}. Try a narrower path or file_pattern.",
              )
          }

          // Search through files (bounded by 30s timeout and early-stop once truncated)
          let all_results = []
          let remaining_chars = Ref::Ref(32000)
          let total_matches = Ref::Ref(0)
          let result_truncated = Ref::Ref(false)
          let search_timed_out = Ref::Ref(false)
          @async.with_timeout(30_000, () => {
            for file_path in files_to_search {
              if all_results.length() >= 200 || remaining_chars.val <= 0 {
                result_truncated.val = true
                break
              }
              let file_results = search_in_file(
                file_path,
                regex_result,
                context_lines,
                cwd,
                maximum_results=200 - all_results.length(),
                remaining_chars~,
                total_matches~,
                truncated=result_truncated,
              )
              all_results.append(file_results)
            }
          }) catch {
            SearchError::FileReadError(path~, error~) =>
              raise SearchError::FileReadError(path~, error~)
            _ => {
              search_timed_out.val = true
              result_truncated.val = true
            }
          }
          if search_timed_out.val && all_results.is_empty() {
            return @tool.error(
              "Error: search_files timed out searching files in \{search_path}. Try a narrower path, file_pattern, or simpler regex.",
            )
          }

          let truncated = result_truncated.val
          let mut message = if total_matches.val == 0 {
            "No matches found."
          } else if search_timed_out.val {
            "Search timed out after 30s; returning \{all_results.length()} partial matches found before the deadline. Narrow the path, file_pattern, or regex."
          } else if truncated {
            "Search completed. Found \{total_matches.val} matching lines; returning \{all_results.length()} bounded matches. Long lines are excerpts centered on the match; path, line and excerpt columns identify the original. Output is limited to 200 results and 32000 characters across match/context fields. Narrow the query or use a structured data tool to retrieve additional records."
          } else {
            "Search completed. Found \{total_matches.val} matches."
          }
          if want_respect_gitignore {
            if does_respect_gitignore.val {
              message = message +
                " Note: Some files were not searched because they are ignored by git."
            } else {
              message = message +
                " Note: gitignore rules were not fully respected during the search as \"git check-ignore\" fails to execute properly."
            }
          }
          let result = SearchResultData::{
            kind: search_kind,
            query: search_pattern,
            path: search_path,
            file_pattern,
            context_lines,
            total_matches: total_matches.val,
            results: all_results,
            truncated,
            message,
          }
          @tool.ok(SearchResultData(result))
        }
      }
    }
  } catch {
    SearchError::FileReadError(path~, error~) =>
      @tool.error("Could not read file '\{path}': \{error}")
    error => @tool.error("Error searching files: \{error}", error~)
  }
}

///|
/// Main search files tool implementation
pub fn new(cwd : String) -> @tool.Tool[SearchFilesResult] {
  @tool.new(
    description="Search for patterns in files with three distinct modes: regex-based file content search, fuzzy symbolic search for MoonBit definitions, and MoonBit references search. This tool performs searches through files in the specified directory or file, displaying matches with context lines (configurable, default 2 lines before and after each match). Use 'regex' kind for traditional pattern matching in code/text, 'moonbit_definition' kind for finding MoonBit symbol definitions with fuzzy matching (symbol names can be imprecise), or 'moonbit_references' kind for finding all references to a MoonBit symbol.",
    name="search_files",
    schema~,
    ToolFn(async fn(args) -> @tool.ToolResult[SearchFilesResult] noraise {
      search_files_impl(args, cwd)
    }),
  )
}

///|
pub let prompt : String =
  #|# search_files
  #|
  #|## Purpose
  #|
  #|- Search for patterns in files with two distinct modes: regex-based file content
  #|  search and fuzzy symbolic search for MoonBit definitions
  #|- Performs searches through files in the specified directory, displaying matches
  #|  with context lines
  #|- **Specifically for MoonBit definition searches**: Use the `moonbit_definition`
  #|  kind for finding MoonBit symbol definitions with fuzzy matching
  #|
  #|## When to Use
  #|
  #|Use this tool in two main scenarios:
  #|
  #|### For General Pattern Searches (kind: "regex")
  #|
  #|- **Text pattern matching**: When you need to find specific code patterns,
  #|  comments, or documentation
  #|- **Multi-file searches**: Finding all occurrences of a pattern across multiple
  #|  files
  #|- **File content exploration**: Understanding how certain concepts are used
  #|  throughout the codebase
  #|- **Reference finding**: Locating all usages of a particular identifier or
  #|  pattern
  #|
  #|### For MoonBit Definition Searches (kind: "moonbit_definition")
  #|
  #|**This is the preferred approach for finding MoonBit symbols!**
  #|
  #|- **Finding function/method definitions**: When you need to see how a specific
  #|  MoonBit function is implemented
  #|- **Locating type definitions**: To understand the structure and implementation
  #|  of MoonBit structs, enums, or traits
  #|- **Variable/constant definitions**: Finding where specific MoonBit variables or
  #|  constants are declared
  #|- **API exploration**: Understanding how specific MoonBit APIs or library
  #|  functions are defined
  #|- **Code navigation**: Quickly jumping to the definition of a MoonBit symbol
  #|- **Understanding implementations**: Seeing the actual MoonBit code behind a
  #|  symbol name
  #|- **Common format**:
  #|  - 'fn @pkg.function': search for function or method defined in 'pkg' with name 'function'
  #|  - 'struct @pkg.Struct': search for struct 'Struct' defined in 'pkg'
  #|  - 'enum @pkg.Enum': search for enum 'Enum' defined in 'pkg'
  #|  - 'type @pkg.Type': search for type 'Type' defined in 'pkg'
  #|  - 'let @pkg.value': search for toplevel let defined 'value' in 'pkg'
  #|  - 'const @pkg.value': search for toplevel const defined 'value' in 'pkg'
  #|  - 'trait @pkg.Trait': search for trait 'Trait' defined in 'pkg'
  #|  - 'impl Trait for Type with method': search for 'method' of 'Trait' implemented by 'Type'
  #|
  #|## Important: MoonBit Definition Search
  #|
  #|**When you need to search for MoonBit definitions, always use `search_files` with `kind: "moonbit_definition"`**
  #|instead of other search methods. This provides fuzzy symbolic search
  #|specifically designed for MoonBit language constructs.
  #|
  #|## Parameters and Usage
  #|
  #|- **path**: The directory to search in
  #|- **regex**:
  #|  - For `kind: "regex"`: Traditional regex pattern
  #|  - For `kind: "moonbit_definition"`: **NOT a regex pattern!** This is a fuzzy
  #|    search query string (symbol name or partial name). The tool will perform
  #|    fuzzy matching to find symbols, so regex syntax like `|`, `*`, `+`, etc.
  #|    should NOT be used.
  #|- **kind**: Either `"regex"` or `"moonbit_definition"`
  #|- **file_pattern**: Optional glob pattern to filter files (e.g., '*.mbt')
  #|- **context_lines**: Number of context lines around matches (default: 2)
  #|
  #|## ⚠️ Critical: MoonBit Definition Search Query Format
  #|
  #|The search query is of the following format:
  #|
  #|```
  #|<pkg-queries> <name-query>
  #|```
  #|
  #|Where:
  #|  <pkg-queries>   Space-separated package name patterns (e.g. '@username/module')
  #|  <name-query>    Symbol or method search pattern
  #|
  #|Examples:
  #|  - "@moonbitlang/async run"          Find any symbol named 'run' in package 'moonbitlang/async'
  #|  - "@list @array fold_left"          Find any symbol named 'fold_left' in package 'list' or 'array'
  #|
  #|Name query patterns:
  #|  symbol                Find any symbol named 'symbol'
  #|  Type::method          Find methods of a specific type
  #|  Trait for Type with method  Find trait method implementations
  #|
  #|**When using `kind: "moonbit_definition"`, the `regex` parameter is NOT treated as a regular expression!**
  #|
  #|- ✅ **Correct**: `"regex": "Array::length"` - Simple symbol name
  #|- ✅ **Correct**: `"regex": "fib"` - Partial name for fuzzy matching
  #|- ✅ **Correct**: `"regex": "fibonacci"` - Full function name
  #|- ❌ **Incorrect**: `"regex": "fib|fibonacci"` - This will search for a symbol
  #|  literally named "fib|fibonacci", not symbols matching either "fib" OR
  #|  "fibonacci"
  #|- ❌ **Incorrect**: `"regex": "Array.*length"` - This will search for a symbol
  #|  literally containing "Array.*length", not symbols matching the pattern
  #|- ❌ **Incorrect**: `"regex": "MAX_VALUE"` - This is not a valid MoonBit
  #|  definition search query, as will cause the tool to fail.
  #|
  #|The fuzzy search will automatically find partial matches, so there's no need for
  #|regex syntax when using `moonbit_definition` kind.
  #|
  #|## Example Usage Scenarios
  #|
  #|### MoonBit Definition Search Examples
  #|
  #|User: I need to see how the Array::length method is defined.
  #|
  #|Assistant:
  #|
  #|I'll search for the Array::length definition using MoonBit definition search.
  #|(Issuing <search_files/> tool call with `kind` as `"moonbit_definition"` and
  #|`regex` as `"Array::length"`.)
  #|
  #|Tool:
  #|
  #|```plaintext
  #|Found 1 symbols match query 'Array::length':
  #|`Array::length` in builtin/arraycore_nonjs.mbt:77-80:
  #|77:#intrinsic("%array.length")
  #|78:pub fn[T] Array::length(self : Array[T]) -> Int {
  #|79:  self.len
  #|80:}
  #|```
  #|
  #|Assistant:
  #|
  #|I found the definition of the Array::length method:
  #|
  #|```moonbit
  #|#intrinsic("%array.length")
  #|pub fn[T] Array::length(self : Array[T]) -> Int {
  #|  self.len
  #|}
  #|```
  #|
  #|### Regex Search Examples
  #|
  #|User: Find all error handling patterns in the code.
  #|
  #|A: I'll search for error handling patterns using regex.
  #|
  #|Uses search_files with:
  #|
  #|- kind: "regex"
  #|- regex: "(try|catch|error|Error)"
  #|
  #|Search results omit for brevity.
  #|

///|
pub extend SearchFilesResult with ToJson::{to_json}

///|
pub extend SearchFilesResult with @moonbitlang/core/json.FromJson::{from_json}

///|
pub extend SearchFilesResult with Show::{to_string, output}
