///|
let schema : @tool.JsonSchema = {
  "type": "object",
  "properties": {
    "path": {
      "type": "string",
      "description": "Workspace-relative path to an image file (PNG, JPEG, WebP, or GIF, up to 8 MiB).",
    },
  },
  "required": ["path"],
}

///|
#derive(FromJson)
priv struct Params {
  path : String
}

///|
#derive(FromJson, ToJson)
pub struct ViewImageResult {
  path : String
  mime_type : String
  size_bytes : Int32
  data_url : String
}

///|
pub impl Show for ViewImageResult with fn output(
  self : ViewImageResult,
  logger : &Logger,
) -> Unit {
  logger.write_string(
    "[[MOONCLAW_VIEW_IMAGE_DATA_URL:\{self.data_url}]]\nImage loaded: \{self.path} (\{self.mime_type}, \{self.size_bytes} bytes). Inspect the attached image in the next user message.",
  )
}

///|
fn has_parent_escape(path : String) -> Bool {
  let normalized = path.replace(old="\\", new="/")
  for segment in normalized.split("/") {
    if segment == ".." {
      return true
    }
  }
  false
}

///|
fn resolve_workspace_path(cwd : String, path : String) -> String? {
  if @pathx.is_absolute(path) {
    if path == cwd || path.has_prefix(cwd + "/") {
      Some(path)
    } else {
      None
    }
  } else if has_parent_escape(path) {
    None
  } else {
    Some(@pathx.join(cwd, path))
  }
}

///|
fn image_mime_type(path : String) -> String? {
  let lower = @pathx.basename(path).to_lower().to_owned()
  if lower.has_suffix(".png") {
    Some("image/png")
  } else if lower.has_suffix(".jpg") || lower.has_suffix(".jpeg") {
    Some("image/jpeg")
  } else if lower.has_suffix(".webp") {
    Some("image/webp")
  } else if lower.has_suffix(".gif") {
    Some("image/gif")
  } else {
    None
  }
}

///|
pub fn new(cwd : String) -> @tool.Tool[ViewImageResult] {
  @tool.new(
    description="Inspect a workspace image file (PNG, JPEG, WebP, or GIF, up to 8 MiB) using the model's vision capability.",
    name="view_image",
    schema~,
    async fn(args) noraise {
      let { path, } : Params = @json.from_json(args) catch {
        error => return @tool.error("Invalid arguments: \{error}")
      }
      let resolved = match resolve_workspace_path(cwd, path) {
        Some(resolved) => resolved
        None =>
          return @tool.error(
            "Path must stay inside the current workspace: \{path}",
          )
      }
      let mime_type = match image_mime_type(resolved) {
        Some(mime) => mime
        None =>
          return @tool.error(
            "Unsupported image type for '\{path}'; use PNG, JPEG, WebP, or GIF.",
          )
      }
      let bytes = @fs.read_file(resolved).binary() catch {
        error => return @tool.error("Failed to read image '\{path}': \{error}")
      }
      let max_bytes = 8 * 1024 * 1024
      if bytes.length() == 0 || bytes.length() > max_bytes {
        return @tool.error(
          if bytes.length() == 0 {
            "Image '\{path}' is empty."
          } else {
            "Image '\{path}' exceeds the 8 MiB limit."
          },
        )
      }
      let encoded = @base64.encode(bytes)
      let data_url = "data:\{mime_type};base64,\{encoded}"
      @tool.ok(ViewImageResult::{
        path,
        mime_type,
        size_bytes: bytes.length(),
        data_url,
      })
    },
  )
}
