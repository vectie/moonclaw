///|
const SHEET = "moonclaw.artifact-review-notes.v1"

///|
let states : Array[String] = ["unreviewed", "inspected", "needs-changes"]

///|
fn create(source : Fields, reviewer : String) -> Fields raise {
  let annotations : Array[Json] = []
  for row in list(source, "artifacts") {
    annotations.push({
      "artifact_id": item(fields(row), "id"),
      "state": "unreviewed",
      "note": "",
    })
  }
  validate(
    {
      "schema": SHEET,
      "reviewer": reviewer,
      "source": Json::object(source),
      "annotations": Json::array(annotations),
    },
    source,
  )
}

///|
fn annotation(value : Json) -> Fields raise {
  let note = shape(value, ["artifact_id", "state", "note"])
  ignore(text(note, "artifact_id"))
  guard states.contains(text(note, "state")) else {
    fail("Invalid reviewer state")
  }
  ignore(text(note, "note", limit=16384, blank=true))
  note
}

///|
fn validate(value : Json, source : Fields) -> Fields raise {
  let sheet = shape(value, ["schema", "reviewer", "source", "annotations"])
  guard text(sheet, "schema") == SHEET &&
    item(sheet, "source") == Json::object(source) else {
    fail("Worksheet does not match this packet")
  }
  ignore(text(sheet, "reviewer", limit=256))
  let notes = list(sheet, "annotations")
  let rows = list(source, "artifacts")
  guard notes.length() == rows.length() else { fail("Incomplete annotations") }
  for i, note in notes {
    guard item(annotation(note), "artifact_id") == item(fields(rows[i]), "id") else {
      fail("Annotation identity/order mismatch")
    }
  }
  sheet
}

///|
fn annotate(sheet : Fields, changes : Json) -> Fields raise {
  let edits = list(shape(changes, ["annotations"]), "annotations")
  guard edits.length() > 0 && edits.length() <= 32 else {
    fail("Expected 1..32 annotations")
  }
  let index : Map[String, Json] = Map([])
  for edit in edits {
    let id = text(annotation(edit), "artifact_id")
    guard !index.contains(id) else { fail("Repeated annotation id") }
    index[id] = edit
  }
  let result = sheet.copy()
  let notes = []
  for old in list(sheet, "annotations") {
    let id = text(fields(old), "artifact_id")
    notes.push(index.get(id).unwrap_or(old))
    index.remove(id)
  }
  guard index.is_empty() else { fail("Unknown annotation id") }
  result["annotations"] = Json::array(notes)
  validate(Json::object(result), fields(item(sheet, "source")))
}

///|
fn escape(value : String) -> String {
  let out = StringBuilder()
  let punctuation = "\\\u{60}*_{}[]()#+.!|~>-"
  for ch in value {
    match ch {
      '&' => out.write_string("&amp;")
      '<' => out.write_string("&lt;")
      '>' => out.write_string("&gt;")
      '\r' => ()
      '\n' => out.write_string("\n    ")
      _ => {
        if punctuation.contains(ch.to_string()) {
          out.write_char('\\')
        }
        out.write_char(ch)
      }
    }
  }
  out.to_string()
}

///|
fn identity_lines(row : Fields) -> Array[String] raise {
  let key = match row.get("logical_key") {
    Some(String(s)) => s
    _ => "(no logical key)"
  }
  [
    "## " + escape(text(row, "id")),
    "",
    "Run: " +
    escape(text(row, "run_id")) +
    "; job: " +
    escape(text(row, "job_id")),
    "",
    "Output: " +
    escape(key) +
    "; revision " +
    item(row, "version").stringify() +
    "; recorded state " +
    text(row, "status"),
    "",
  ]
}

///|
fn links(row : Fields) -> Array[String] raise {
  [
    "[Open exported content](" +
    text(row, "content_path") +
    ") · [Original record](" +
    text(row, "record_path") +
    ")",
    "",
    "Content: " + text(row, "content_sha256"),
    "",
  ]
}

///|
fn note_text(note : Fields) -> String raise {
  text(note, "note", limit=16384, blank=true)
}

///|
fn markdown(sheet : Fields) -> String raise {
  let source = fields(item(sheet, "source"))
  let notes = list(sheet, "annotations")
  let counts = []
  for state in states {
    let mut n = 0
    for note in notes {
      if text(fields(note), "state") == state {
        n += 1
      }
    }
    counts.push(state + ": " + n.to_string())
  }
  let lines = [
    "# Artifact review notes",
    "",
    "Local reviewer annotations only. No artifact acceptance, execution permission, or promotion.",
    "",
    "Reviewer: " + escape(text(sheet, "reviewer")),
    "",
    "Verified export manifest: " + text(source, "manifest_sha256"),
    "",
    counts.join("; "),
    "",
  ]
  for i, value in list(source, "artifacts") {
    let row = fields(value)
    let note = fields(notes[i])
    lines.append(identity_lines(row))
    lines.append([
      "Reviewer state: " + text(note, "state"),
      "",
      "Note: " + escape(note_text(note)),
      "",
    ])
    lines.append(links(row))
  }
  lines.join("\n") + "\n"
}
