///|
const TRANSFER = "moonclaw.artifact-review-transfer.v1"

///|
fn by_id(rows : Array[Json], key : String) -> Map[String, Fields] raise {
  let result : Map[String, Fields] = Map([])
  for value in rows {
    let row = fields(value)
    result[text(row, key)] = row
  }
  result
}

///|
fn revision(label : String, row : Fields) -> String raise {
  label +
  " run/job: " +
  escape(text(row, "run_id")) +
  " / " +
  escape(text(row, "job_id")) +
  "; revision " +
  row["version"].stringify()
}

///|
fn transfer(
  before : Fields,
  after : Fields,
  value : Json,
  cmd : Command,
) -> String raise {
  let data = shape(value, [
    "schema", "target_source", "previous_worksheet_sha256", "previous_worksheet_json",
    "mappings",
  ])
  guard text(data, "schema") == TRANSFER &&
    before != after &&
    data["target_source"] == Json::object(after) else {
    fail("Expected a transfer between different verified packets")
  }
  guard data["previous_worksheet_json"] is String(s) else {
    fail("Expected previous worksheet JSON")
  }
  let raw = @utf8.encode(s)
  guard raw.length() <= MAX_JSON &&
    sha(raw) == text(data, "previous_worksheet_sha256") else {
    fail("Previous worksheet fingerprint changed")
  }
  let old = validate(decode(raw), before)
  let label = text(old, "reviewer")
  let fresh = create(after, label)
  let left = by_id(list(before, "artifacts"), "id")
  let right = by_id(list(after, "artifacts"), "id")
  let prior = by_id(list(old, "annotations"), "artifact_id")
  let targets = by_id(list(fresh, "annotations"), "artifact_id")
  let choices = list(data, "mappings")
  guard choices.length() > 0 && choices.length() <= 32 else {
    fail("Expected 1..32 explicit mappings")
  }
  let mappings : Array[Json] = []
  let body = []
  let md = cmd.options.contains("--markdown")
  for pair in choices {
    let mapping = shape(pair, ["from_artifact", "to_artifact"])
    let src = text(mapping, "from_artifact")
    let dst = text(mapping, "to_artifact")
    guard left.get(src) is Some(a) && right.get(dst) is Some(b) else {
      fail("Unknown or repeated source or target")
    }
    left.remove(src)
    right.remove(dst)
    let note = prior[src]
    let prefix = "Carried prior-revision note; this target still requires inspection.\nSource manifest: " +
      text(before, "manifest_sha256") +
      "\nSource artifact: " +
      note["artifact_id"].stringify() +
      "\nPrior checklist state: " +
      text(note, "state") +
      "\nPrior note:\n"
    targets[dst]["note"] = Json::string(prefix + note_text(note))
    let relation = if a["content_sha256"] == b["content_sha256"] {
      "same-bytes"
    } else {
      "different-bytes"
    }
    mappings.push({
      "previous": Json::object(a),
      "target": Json::object(b),
      "previous_annotation": Json::object(note),
      "target_state": "unreviewed",
      "content_relation": relation,
    })
    if md {
      body.append([
        "## " + escape(src) + " → " + escape(dst),
        "",
        revision("Previous", a),
        "",
        revision("Target", b),
        "",
        "Previous content: " + text(a, "content_sha256"),
        "",
        "Target content: " + text(b, "content_sha256"),
        "",
        "Content comparison: " + relation + "; target: unreviewed",
        "",
        "Prior state: " + text(note, "state"),
        "",
        "Prior note: " + escape(note_text(note)),
        "",
      ])
    }
  }
  ignore(validate(Json::object(fresh), after))
  if cmd.verb == "carry-notes" {
    return render(data)
  }
  if cmd.verb == "carried-worksheet" {
    return render(fresh)
  }
  if md {
    let lines = [
      "# Carry prior notes into reinspection",
      "",
      "Explicit correspondence chosen by the operator, not proven revision ancestry. All target states are unreviewed.",
      "",
      "Reviewer label: " + escape(label),
      "",
      "Previous manifest: " + text(before, "manifest_sha256"),
      "",
      "Target manifest: " + text(after, "manifest_sha256"),
      "",
      "Previous worksheet: " + sha(raw),
      "",
      "No files are sent, no runtime state changes, and no inspection or acceptance is inferred.",
      "",
      ..body,
      "Previous artifacts not carried: " + left.length().to_string(),
      "",
      "Target artifacts starting blank: " + right.length().to_string(),
      "",
      "Keep both packets and the saved carry-forward to retain complete provenance. No path here implies a shared directory.",
      "",
    ]
    for id in left.keys() {
      lines.push("Not carried: " + escape(id))
    }
    for id in right.keys() {
      lines.push("Blank target: " + escape(id))
    }
    return lines.join("\n") + "\n"
  }
  render(
    fields({
      "schema": "moonclaw.artifact-review-transfer-report.v1",
      "reviewer": label,
      "previous_worksheet_sha256": sha(raw),
      "previous_manifest_sha256": before["manifest_sha256"],
      "target_manifest_sha256": after["manifest_sha256"],
      "mappings": Json::array(mappings),
      "uncarried_previous_artifacts": Json::array(
        left.values().map(Json::object).to_array(),
      ),
      "blank_target_artifacts": Json::array(
        right.values().map(Json::object).to_array(),
      ),
    }),
  )
}
