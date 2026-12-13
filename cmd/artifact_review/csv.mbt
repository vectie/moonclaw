///|
let columns : Array[String] = [
  "schema", "manifest_sha256", "worksheet_sha256", "reviewer", "artifact_id", "run_id",
  "job_id", "revision", "content_path", "content_sha256", "state", "note", "text_prefixed_columns",
]

///|
fn text_column(name : String) -> Bool {
  columns.contains(name) &&
  !(name is ("revision" | "state" | "text_prefixed_columns"))
}

///|
fn csv_fields(
  sheet : Fields,
  digest : String,
  row : Fields,
  note : Fields,
) -> Map[String, String] raise {
  {
    "schema": "moonclaw.artifact-review-csv.v1",
    "manifest_sha256": text(fields(item(sheet, "source")), "manifest_sha256"),
    "worksheet_sha256": digest,
    "reviewer": text(sheet, "reviewer"),
    "artifact_id": text(row, "id"),
    "run_id": text(row, "run_id"),
    "job_id": text(row, "job_id"),
    "revision": item(row, "version").stringify(),
    "content_path": text(row, "content_path"),
    "content_sha256": text(row, "content_sha256"),
    "state": text(note, "state"),
    "note": note_text(note),
    "text_prefixed_columns": "",
  }
}

///|
fn protect(row : Map[String, String]) -> Unit {
  let marked = []
  for key in columns {
    if !text_column(key) {
      continue
    }
    let value = row[key]
    let trimmed = value.trim_start(chars=" ")
    if !trimmed.is_empty() &&
      trimmed.iter().next()
      is Some('=' | '+' | '-' | '@' | '\'' | '\t' | '\r' | '\n' | '\u{feff}') {
      row[key] = "'" + value
      marked.push(key)
    }
  }
  row["text_prefixed_columns"] = marked.join(";")
}

///|
fn unprotect(row : Map[String, String]) -> Unit raise {
  let marked = row["text_prefixed_columns"]
  if marked == "" {
    return
  }
  let seen : Set[String] = Set([])
  for part in marked.split(";") {
    let name = part.to_owned()
    guard text_column(name) && !seen.contains(name) && row[name].has_prefix("'") else {
      fail("Invalid text_prefixed_columns or missing apostrophe for " + name)
    }
    seen.insert(name)
    row[name] = row[name][1:].to_owned()
  }
}

///|
fn csv_line(values : Array[String]) -> String {
  values.map(v => "\"" + v.replace_all(old="\"", new="\"\"") + "\"").join(",") +
  "\r\n"
}

///|
fn export_csv(
  sheet : Fields,
  digest : String,
  selected : Array[String],
) -> String raise {
  let chosen : Set[String] = Set([])
  for id in selected {
    guard !chosen.contains(id) else { fail("Repeated selected ID") }
    chosen.insert(id)
  }
  let annotations = list(sheet, "annotations")
  let lines = [csv_line(columns)]
  for i, value in list(fields(item(sheet, "source")), "artifacts") {
    let row = fields(value)
    let id = text(row, "id")
    if selected.is_empty() || chosen.contains(id) {
      let values = csv_fields(sheet, digest, row, fields(annotations[i]))
      protect(values)
      lines.push(csv_line(columns.map(k => values[k])))
      chosen.remove(id)
    }
  }
  guard chosen.is_empty() else { fail("Unknown selected ID") }
  lines.join("")
}

///|
priv enum CellState {
  Start
  Plain
  Quoted
  EndQuote
}

///|
/// Keep embedded CR and LF characters intact. Only a delimiter, record
/// terminator, another quote or EOF may follow a quoted field.
fn parse_csv(s : String) -> Array[Array[String]] raise {
  let rows = []
  let mut cells = []
  let mut field = StringBuilder()
  let mut state = Start
  let mut cr = false
  let mut first = true
  for c in s {
    if first {
      first = false
      if c == '\u{feff}' {
        continue
      }
    }
    if cr {
      cr = false
      if c == '\n' {
        continue
      }
    }
    if state is Quoted {
      if c == '"' {
        state = EndQuote
      } else {
        field.write_char(c)
      }
      continue
    }
    if c == '"' && state is (Start | EndQuote) {
      if state is EndQuote {
        field.write_char('"')
      }
      state = Quoted
      continue
    }
    if c is (',' | '\r' | '\n') {
      if c != ',' && cells.is_empty() && state is Start && !rows.is_empty() {
        continue
      }
      cells.push(field.to_string())
      guard cells.length() <= columns.length() else { fail("Extra CSV column") }
      field = StringBuilder()
      state = Start
      if c != ',' {
        rows.push(cells)
        guard rows.length() <= 33 else { fail("Too many CSV rows") }
        cells = []
        cr = c == '\r'
      }
    } else {
      guard !(state is EndQuote) else { fail("Bad quote in review CSV") }
      state = Plain
      field.write_char(c)
    }
  }
  guard !(state is Quoted) else { fail("Unterminated CSV field") }
  if !cells.is_empty() || !(state is Start) {
    cells.push(field.to_string())
    rows.push(cells)
  }
  rows
}

///|
fn import_csv(
  sheet : Fields,
  digest : String,
  raw : Bytes,
  preview : Bool,
) -> Fields raise {
  guard parse_csv(@utf8.decode(raw)) is [header, .. rows] &&
    header.length() == columns.length() &&
    columns.iter().all(k => header.contains(k)) &&
    rows.length() >= 1 &&
    rows.length() <= 32 else {
    fail("Expected the complete CSV header and 1..32 rows")
  }
  let source = fields(item(sheet, "source"))
  let artifacts = list(source, "artifacts")
  let notes = list(sheet, "annotations")
  let edits : Array[Json] = []
  let selected : Set[String] = Set([])
  for cells in rows {
    guard cells.length() == header.length() else { fail("Incomplete CSV row") }
    let row : Map[String, String] = Map([])
    for i, k in header {
      row[k] = cells[i]
    }
    unprotect(row)
    let id = row["artifact_id"]
    guard !selected.contains(id) else { fail("Repeated artifact ID") }
    selected.insert(id)
    let mut matched = false
    for i, value in artifacts {
      let artifact = fields(value)
      if text(artifact, "id") != id {
        continue
      }
      matched = true
      let expected = csv_fields(sheet, digest, artifact, fields(notes[i]))
      for key in columns {
        if !(key is ("state" | "note" | "text_prefixed_columns")) &&
          row[key] != expected[key] {
          fail("CSV reference changed: " + key)
        }
      }
      edits.push({
        "artifact_id": id,
        "state": row["state"],
        "note": row["note"],
      })
      break
    }
    guard matched else { fail("Unknown CSV artifact ID") }
  }
  let updated = annotate(sheet, { "annotations": Json::array(edits) })
  if !preview {
    return updated
  }
  let after = list(updated, "annotations")
  let ids : Array[String] = []
  let changes : Array[Json] = []
  for i, note in notes {
    let id = text(fields(note), "artifact_id")
    if selected.contains(id) {
      ids.push(id)
    }
    if after[i] != note {
      changes.push({
        "artifact": artifacts[i],
        "before": note,
        "after": after[i],
      })
    }
  }
  fields({
    "schema": "moonclaw.artifact-review-csv-preview.v1",
    "meaning": "Local reviewer note edits only; inspected is not acceptance.",
    "manifest_sha256": source["manifest_sha256"],
    "worksheet_sha256": digest,
    "csv_sha256": sha(raw),
    "reviewer": sheet["reviewer"],
    "summary": {
      "selected_artifacts": ids.length(),
      "changed_artifacts": changes.length(),
      "unchanged_selected_artifacts": ids.length() - changes.length(),
      "omitted_artifacts": notes.length() - ids.length(),
    },
    "selected_artifact_ids": ToJson::to_json(ids),
    "changes": Json::array(changes),
  })
}
