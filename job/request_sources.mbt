///|
// Pin the local text files declared by a one-off packet. The rest of the
// workspace keeps its existing mounts. Mutable sources require an explicit opt-in.
async fn capture_packet_sources(
  packet : ExternalProposalPacket,
  cwd : String,
) -> Map[String, String]? {
  if packet.metadata is { "source_mode": "latest", .. } {
    return None
  }
  if packet.metadata is { "source_mode": mode, .. } && mode != Json("fixed") {
    fail("Expected fixed or latest source_mode")
  }
  let root = @fs.realpath(cwd)
  let files : Map[String, String] = Map([])
  let mut remaining = 16777216
  for relative in [..packet.context_pages, ..packet.skill_paths] {
    if files.contains(relative) {
      continue
    }
    validate_source_path(relative)
    let path = @fs.realpath(@pathx.join(root, relative))
    guard path.has_prefix(root + "/") else { fail("Source outside workspace") }
    let bytes = comparison_bytes(path, remaining)
    remaining -= bytes.length()
    files[relative] = @encoding/utf8.decode(bytes)
  }
  Some(files)
}

///|
fn validate_source_path(relative : String) -> Unit raise {
  guard @pathx.is_relative(relative) && !relative.contains("\\") else {
    fail("Expected a relative source")
  }
  for part in relative.split("/") {
    guard !part.is_empty() &&
      part != "." &&
      part != ".." &&
      part != ".git" &&
      part != ".moonsuite" else {
      fail("Invalid source path")
    }
  }
}

///|
async fn materialize_request_sources(
  workspace : String,
  files : Map[String, String],
) -> Unit {
  let root = @fs.realpath(workspace)
  for relative, content in files {
    validate_source_path(relative)
    let path = @pathx.join(root, relative)
    let mut dir = root
    let parts = relative.split("/").to_array()
    for i in 0..<(parts.length() - 1) {
      dir = @pathx.join(dir, parts[i])
      @fsx.make_directory(dir, exists_ok=true)
      guard @fs.realpath(dir) == dir else { fail("Source directory changed") }
    }
    if @fsx.exists(path) {
      guard @fs.kind(path, follow_symlink=false) is Regular &&
        @fsx.read_file(path) == content else {
        fail("Prepared source revision changed")
      }
    } else {
      @fs.write_file(path, content, create_mode=CreateNew)
    }
  }
}
