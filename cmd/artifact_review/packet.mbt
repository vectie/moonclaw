///|
const MAX_JSON = 4194304

///|
const MAX_PACKET_FILE = 16777216

///|
type Fields = Map[String, Json]

///|
fn fields(value : Json) -> Fields raise {
  guard value is Object(obj) else { fail("Expected an object") }
  obj
}

///|
fn shape(value : Json, keys : Array[String]) -> Fields raise {
  let data = fields(value)
  guard data.length() == keys.length() && keys.iter().all(k => data.contains(k)) else {
    fail("Expected exactly these fields: " + keys.join(", "))
  }
  data
}

///|
fn item(obj : Fields, key : String) -> Json raise {
  guard obj.get(key) is Some(value) else { fail("Missing " + key) }
  value
}

///|
fn list(obj : Fields, key : String) -> Array[Json] raise {
  guard item(obj, key) is Array(values) else { fail("Expected array: " + key) }
  values
}

///|
fn text(
  obj : Fields,
  key : String,
  limit~ : Int32 = 4096,
  blank~ : Bool = false,
) -> String raise {
  guard item(obj, key) is String(s) &&
    !s.contains("\u{0}") &&
    s.iter().count() <= limit &&
    (blank || !s.trim().is_empty()) else {
    fail("Invalid " + key)
  }
  s
}

///|
fn integer(obj : Fields, key : String) -> Int64 raise {
  let value = item(obj, key)
  guard value is Number(_, ..) else { fail("Invalid " + key) }
  @string.parse_int64(value.stringify())
}

///|
fn sha(bytes : Bytes) -> String {
  "sha256:" + @crypto.bytes_to_hex_string(@crypto.sha256(bytes))
}

///|
fn decode(raw : Bytes) -> Json raise {
  @json.parse(
    @utf8.decode(raw),
    reject_duplicate_keys=true,
    preserve_number_repr=true,
  )
}

///|
/// Resolve only the selected parent directory. The resource reader walks
/// the rest of the path with pinned, no-follow descriptors.
fn bounded(path : String, limit : Int32) -> Bytes raise {
  guard @book_runtime.read_resource_bytes(path) is Some(raw) &&
    raw.length() <= limit else {
    fail("Missing or oversized input: " + path)
  }
  raw
}

///|
async fn read(path : String, limit~ : Int32 = MAX_JSON) -> Bytes {
  guard !path.contains("\u{0}") else { fail("Invalid path") }
  let parent = @pathx.dirname(path)
  let base = @fs.realpath(
    if parent.is_empty() {
      "."
    } else {
      parent.to_owned()
    },
  )
  bounded(@pathx.join(base, @pathx.basename(path)), limit)
}

///|
fn positive_index(s : StringView) -> Bool {
  !s.is_empty() &&
  !s.has_prefix("0") &&
  s.to_owned().all(c => c is ('0'..<='9'))
}

///|
fn valid_member(path : String, record : Bool) -> Bool {
  if record {
    return path.has_prefix("records/") &&
      path.has_suffix(".json") &&
      path.length() > 13 &&
      positive_index(path[8:path.length() - 5])
  }
  guard path.has_prefix("files/") &&
    path.find("-") is Some(i) &&
    i > 6 &&
    i + 1 < path.length() &&
    positive_index(path[6:i]) else {
    return false
  }
  path[i + 1:]
  .to_owned()
  .all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '.' | '_' | '-'))
}

///|
fn verify_record(record : Fields, original : Fields) -> Unit raise {
  for
    key in [
      "id", "run_id", "job_id", "artifact_type", "logical_key", "version", "status",
      "path", "content_type", "metadata", "created_at", "archived_at", "scope",
    ] {
    if key == "logical_key" || key == "archived_at" {
      guard original.get(key).unwrap_or(Json::null()) ==
        record.get(key).unwrap_or(Json::null()) else {
        fail("Mismatched " + key)
      }
    } else if item(original, key) != item(record, key) {
      fail("Original record disagrees with manifest: " + key)
    }
  }
  for key in ["run_id", "job_id", "artifact_type"] {
    ignore(text(record, key))
  }
  for key in ["path", "content_type"] {
    ignore(text(record, key, blank=true))
  }
  if record.get("logical_key").unwrap_or(Json::null()) != Json::null() {
    ignore(text(record, "logical_key", blank=true))
  }
  ignore(integer(record, "created_at"))
  if record.get("archived_at").unwrap_or(Json::null()) != Json::null() {
    ignore(integer(record, "archived_at"))
  }
  guard text(record, "status") is ("Active" | "Archived") &&
    integer(record, "version") >= 1L &&
    list(record, "scope").iter().all(s => s is String(_)) else {
    fail("Invalid artifact record")
  }
}

///|
async fn packet(path : String) -> Fields {
  guard !path.contains("\u{0}") &&
    @fs.kind(path.trim_end(chars="/"), follow_symlink=false) == Directory else {
    fail("Packet must be a regular directory")
  }
  let root = @fs.realpath(path)
  let file = @pathx.join(root, "manifest.json")
  let raw = bounded(file, MAX_JSON)
  let manifest = fields(decode(raw))
  guard text(manifest, "schema") == "moonclaw.artifact-export.v1" else {
    fail("Unsupported export schema")
  }
  let entries = list(manifest, "artifacts")
  guard 1 <= entries.length() && entries.length() <= 32 else {
    fail("Expected 1..32 artifacts")
  }
  let ids : Set[String] = Set([])
  let paths : Set[String] = Set([])
  let rows = []
  let mut total = 0L
  for entry in entries {
    let values = fields(entry)
    let record = fields(item(values, "record"))
    let id = text(record, "id")
    guard !ids.contains(id) else { fail("Duplicate artifact ID") }
    ids.insert(id)
    let size = integer(values, "content_bytes")
    guard size >= 0L && size <= 16777216L else { fail("Invalid artifact size") }
    total += size
    guard total <= 67108864L else { fail("Packet exceeds 64 MiB") }
    for kind in ["record", "content"] {
      let name = text(values, kind + "_path")
      guard valid_member(name, kind == "record") && !paths.contains(name) else {
        fail("Unsafe or repeated member")
      }
      paths.insert(name)
      let data = bounded(
        @pathx.join(root, name),
        if kind == "record" {
          262144
        } else {
          MAX_PACKET_FILE
        },
      )
      guard sha(data) == text(values, kind + "_sha256") else {
        fail("Exported member fingerprint changed: " + name)
      }
      if kind == "record" {
        verify_record(record, fields(decode(data)))
      } else if data.length().to_int64() != size {
        fail("Content size differs from manifest")
      }
    }
    let row : Fields = Map([])
    for
      k in [
        "id", "job_id", "run_id", "logical_key", "artifact_type", "version", "status",
      ] {
      row[k] = record.get(k).unwrap_or(Json::null())
    }
    for
      k in [
        "record_path", "content_path", "record_sha256", "content_sha256", "content_bytes",
      ] {
      row[k] = item(values, k)
    }
    rows.push(Json::object(row))
  }
  guard total == integer(manifest, "total_content_bytes") &&
    bounded(file, MAX_JSON) == raw else {
    fail("Packet changed or total differs")
  }
  { "manifest_sha256": Json::string(sha(raw)), "artifacts": Json::array(rows) }
}
