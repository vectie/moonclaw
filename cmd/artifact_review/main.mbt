///|
priv struct Command {
  verb : String
  args : Array[String]
  options : Map[String, String]
  artifacts : Array[String]
}

///|
fn parse(args : Array[String]) -> Command raise {
  guard args is [_, verb, .. rest] else { fail("Missing review command") }
  let options : Map[String, String] = Map([])
  let paths = []
  let artifacts = []
  let allowed = match verb {
    "create" => ["--reviewer"]
    "annotate" => ["--changes"]
    "report" => ["--markdown"]
    "export-csv" => ["--artifact"]
    "carry-notes" | "carried-worksheet" => []
    "carried-report" => ["--markdown"]
    "collection-compare" => ["--markdown"]
    "review-plan" => ["--title"]
    "review-coverage" => ["--markdown"]
    "collect" => ["--title"]
    "collection-report" => ["--focus", "--artifact", "--markdown"]
    "import-csv" => ["--preview"]
    _ => fail("Unknown command: " + verb)
  }
  let mut positional = false
  for i = 0; i < rest.length(); {
    let arg = rest[i]
    if positional || arg == "-" || !arg.has_prefix("-") {
      paths.push(arg)
      continue i + 1
    }
    if arg == "--" {
      positional = true
      continue i + 1
    }
    let (flag, attached) = match arg.find("=") {
      Some(n) => (arg[:n].to_owned(), Some(arg[n + 1:].to_owned()))
      None => (arg, None)
    }
    guard allowed.contains(flag) else { fail("Unknown option: " + flag) }
    if flag == "--markdown" || flag == "--preview" {
      guard attached is None else { fail("Unexpected option value") }
      options[flag] = "true"
      continue i + 1
    }
    let (value, consumed) = match attached {
      Some(s) => (s, 1)
      None => {
        guard i + 1 < rest.length() && !rest[i + 1].has_prefix("--") else {
          fail("Missing option value")
        }
        (rest[i + 1], 2)
      }
    }
    if flag == "--artifact" {
      artifacts.push(value)
    } else {
      options[flag] = value
    }
    continue i + consumed
  }
  let valid = match verb {
    "create" => paths.length() == 1 && options.contains("--reviewer")
    "annotate" => paths.length() == 2 && options.contains("--changes")
    "collect" => paths.length() >= 2
    "review-coverage" => paths.length() == 2 || paths.length() == 3
    "collection-compare"
    | "import-csv"
    | "carried-worksheet"
    | "carried-report" => paths.length() == 3
    "carry-notes" => paths.length() == 4
    "collection-report" =>
      paths.length() == 2 &&
      options.get("--focus").unwrap_or("all")
      is ("all" | "pending" | "mixed-states" | "needs-changes")
    _ => paths.length() == 2
  }
  guard valid else { fail("Invalid arguments for " + verb + ". See --help.") }
  { verb, args: paths, options, artifacts, }
}

///|
fn Command::required(self : Command, key : String) -> String raise {
  guard self.options.get(key) is Some(value) else {
    fail("Missing option " + key)
  }
  value
}

///|
fn render(data : Fields) -> String {
  Json::object(data).stringify(indent=2) + "\n"
}

///|
async fn execute(cmd : Command) -> String {
  guard cmd.args.get(0) is Some(path) else { fail("Missing packet directory") }
  let source = packet(path)
  match (cmd.verb, cmd.args) {
    ("create", [_]) => render(create(source, cmd.required("--reviewer")))
    ("annotate", [_, path]) => {
      let sheet = validate(decode(read(path)), source)
      render(annotate(sheet, decode(read(cmd.required("--changes")))))
    }
    ("report", [_, path]) => {
      let sheet = validate(decode(read(path)), source)
      if cmd.options.contains("--markdown") {
        markdown(sheet)
      } else {
        render(sheet)
      }
    }
    ("export-csv", [_, path]) => {
      let raw = read(path)
      export_csv(validate(decode(raw), source), sha(raw), cmd.artifacts)
    }
    ("import-csv", [_, path, csv]) => {
      let raw = read(path)
      render(
        import_csv(
          validate(decode(raw), source),
          sha(raw),
          read(csv),
          cmd.options.contains("--preview"),
        ),
      )
    }
    ("collect", [_, .. paths]) =>
      collect(
        source,
        paths,
        cmd.options.get("--title").unwrap_or("Artifact feedback collection"),
      )
    ("collection-report", [_, file]) =>
      collection_report(source, decode(read(file, limit=MAX_PACKET_FILE)), cmd)
    ("review-plan", [_, path]) => {
      let input = shape(decode(read(path, limit=MAX_PACKET_FILE)), [
        "assignments",
      ])
      render(
        validate_plan(source, {
          "schema": PLAN,
          "title": cmd.options.get("--title").unwrap_or("Artifact review plan"),
          "source": Json::object(source),
          "assignments": input["assignments"],
        }),
      )
    }
    ("review-coverage", [_, path, .. rest]) if rest.length() <= 1 => {
      let bytes = if rest.length() == 1 {
        Some(read(rest[0], limit=MAX_PACKET_FILE))
      } else {
        None
      }
      coverage(
        source,
        read(path, limit=MAX_PACKET_FILE),
        bytes,
        cmd.options.contains("--markdown"),
      )
    }
    ("collection-compare", [_, a, b]) =>
      comparison(
        source,
        read(a, limit=MAX_PACKET_FILE),
        read(b, limit=MAX_PACKET_FILE),
        cmd.options.contains("--markdown"),
      )
    ("carry-notes", [_, previous, worksheet, mapping]) => {
      let raw = read(worksheet)
      let input = shape(decode(read(mapping)), ["mappings"])
      transfer(
        packet(previous),
        source,
        {
          "schema": TRANSFER,
          "target_source": Json::object(source),
          "previous_worksheet_sha256": sha(raw),
          "previous_worksheet_json": @utf8.decode(raw),
          "mappings": input["mappings"],
        },
        cmd,
      )
    }
    ("carried-worksheet" | "carried-report", [_, previous, path]) =>
      transfer(
        packet(previous),
        source,
        decode(read(path, limit=MAX_PACKET_FILE)),
        cmd,
      )
    _ => fail("Incorrect argument count")
  }
}

///|
async fn main {
  let args = @env.args()
  if args
    .iter()
    .take_while(arg => arg != "--")
    .any(arg => arg == "--help" || arg == "-h") {
    println(
      (
        #|Offline artifact review
        #|create PACKET --reviewer NAME
        #|annotate PACKET SHEET --changes JSON
        #|report PACKET SHEET [--markdown]
        #|export-csv PACKET SHEET [--artifact ID ...]
        #|import-csv PACKET SHEET CSV [--preview]
        #|collect PACKET SHEET... [--title TITLE]
        #|collection-report PACKET COLLECTION [--focus all|needs-changes|mixed-states|pending] [--artifact ID] [--markdown]
        #|collection-compare PACKET BEFORE AFTER [--markdown]
        #|review-plan PACKET ASSIGNMENTS [--title TITLE]
        #|review-coverage PACKET PLAN [COLLECTION] [--markdown]
        #|carry-notes PACKET PREVIOUS_PACKET SHEET MAPPING
        #|carried-worksheet PACKET PREVIOUS_PACKET TRANSFER
        #|carried-report PACKET PREVIOUS_PACKET TRANSFER [--markdown]
      ),
    )
    return
  }
  let cmd = parse(args) catch {
    e => {
      @stdio.stderr.write("Invalid arguments: \{e}\n")
      @os.exit(2)
    }
  }
  let result = try {
    let output = execute(cmd)
    let limit = if cmd.verb
      is ("create"
      | "annotate"
      | "report"
      | "export-csv"
      | "import-csv"
      | "carried-worksheet") {
      MAX_JSON
    } else {
      MAX_PACKET_FILE
    }
    guard @utf8.encode(output).length() <= limit else {
      fail("Review result too large")
    }
    output
  } catch {
    e => {
      @stdio.stderr.write("Artifact review refused: \{e}\n")
      @os.exit(1)
    }
  }
  @stdio.stdout.write(result)
}
