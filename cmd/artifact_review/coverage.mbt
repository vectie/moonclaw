///|
const PLAN = "moonclaw.artifact-review-plan.v1"

///|
fn validate_plan(source : Fields, v : Json) -> Fields raise {
  let plan = shape(v, ["schema", "title", "source", "assignments"])
  guard text(plan, "schema") == PLAN && plan["source"] == Json::object(source) else {
    fail("Plan does not match the exact packet")
  }
  ignore(text(plan, "title"))
  let assignments = list(plan, "assignments")
  guard assignments.length() >= 1 && assignments.length() <= 16 else {
    fail("Expected 1..16 reviewers")
  }
  let known : Set[String] = Set([])
  for row in list(source, "artifacts") {
    known.insert(text(fields(row), "id"))
  }
  let reviewers : Set[String] = Set([])
  for assignment in assignments {
    let obj = shape(assignment, ["reviewer", "artifact_ids"])
    let key = reviewer_key(text(obj, "reviewer", limit=256))
    guard !reviewers.contains(key) else { fail("Repeated reviewer label") }
    reviewers.insert(key)
    let ids = list(obj, "artifact_ids")
    guard ids.length() >= 1 && ids.length() <= 32 else {
      fail("Expected 1..32 assigned IDs")
    }
    let selected : Set[String] = Set([])
    for value in ids {
      guard value is String(id) && known.contains(id) && !selected.contains(id) else {
        fail("Unknown or repeated assignment")
      }
      selected.insert(id)
    }
  }
  plan
}

///|
fn short_heading(row : Fields) -> Array[String] raise {
  [
    "## " + escape(text(row, "id")),
    "",
    "Run: " +
    escape(text(row, "run_id")) +
    "; job: " +
    escape(text(row, "job_id")) +
    "; revision: " +
    row["version"].stringify(),
    "",
  ]
}

///|
fn coverage(
  source : Fields,
  raw : Bytes,
  collection : Bytes?,
  md : Bool,
) -> String raise {
  let plan = validate_plan(source, decode(raw))
  let reviews : Map[String, Review] = match collection {
    Some(bytes) => unpack(decode(bytes), source)
    None => Map([])
  }
  let summary = tally([
    "assigned_pairs", "missing_feedback", "unreviewed", "inspected", "needs-changes",
    "unassigned_feedback", "unassigned_artifacts",
  ])
  let rows = []
  let body = []
  let assignments = list(plan, "assignments")
  for i, value in list(source, "artifacts") {
    let row = fields(value).copy()
    let expected : Array[Json] = []
    let assigned : Set[String] = Set([])
    let extra = []
    if md {
      body.append(short_heading(row))
      body.append([links(row)[0], ""])
    }
    for assignment in assignments {
      let spec = fields(assignment)
      if !list(spec, "artifact_ids").contains(row["id"]) {
        continue
      }
      let label = text(spec, "reviewer")
      let key = reviewer_key(label)
      assigned.insert(key)
      let feedback = match reviews.get(key) {
        Some(review) => review.feedback(i)
        None => Json::null()
      }
      let state = if feedback is Object(entry) {
        text(entry, "state")
      } else {
        "missing_feedback"
      }
      summary["assigned_pairs"] += 1
      summary[state] += 1
      expected.push({
        "expected_reviewer": label,
        "coverage": state,
        "feedback": feedback,
      })
      if md {
        body.append([
          "### Expected: " + escape(label),
          "",
          "Coverage: " + state,
          "",
        ])
        if feedback is Object(entry) {
          body.append([
            "Returned label: " + escape(text(entry, "reviewer")),
            "",
            "Note: " + escape(note_text(entry)),
            "",
            "Worksheet: " + text(entry, "worksheet_sha256"),
            "",
          ])
        } else {
          body.append([
            "No worksheet with this reviewer label was supplied in the collection.",
            "",
          ])
        }
      }
    }
    if expected.is_empty() {
      summary["unassigned_artifacts"] += 1
      if md {
        body.append(["No reviewer assigned to this artifact.", ""])
      }
    }
    for key, review in reviews {
      if assigned.contains(key) {
        continue
      }
      let note = review.feedback(i)
      if md {
        if extra.is_empty() {
          body.append([
            "### Unassigned feedback (retained, outside required coverage)", "",
          ])
        }
        let entry = fields(note)
        body.append([
          "Reviewer: " +
          escape(review.label) +
          "; state: " +
          text(entry, "state"),
          "",
          "Note: " + escape(note_text(entry)),
          "",
          "Worksheet: " + review.fingerprint,
          "",
        ])
      }
      extra.push(note)
    }
    summary["unassigned_feedback"] += extra.length()
    row["expected"] = Json::array(expected)
    row["unassigned_feedback"] = Json::array(extra)
    rows.push(Json::object(row))
  }
  let digest = collection.map(sha)
  if md {
    return [
        "# " + escape(text(plan, "title")),
        "",
        "Explicit assignment coverage only. Missing feedback is not completion; inspected is not acceptance.",
        "",
        "Manifest: " + text(source, "manifest_sha256"),
        "",
        "Plan: " + sha(raw),
        "",
        "Collection: " + digest.unwrap_or("(none supplied)"),
        "",
        counts_text(summary),
        "",
        ..body,
      ].join("\n") +
      "\n"
  }
  render(
    fields({
      "schema": "moonclaw.artifact-review-coverage.v1",
      "title": plan["title"],
      "manifest_sha256": source["manifest_sha256"],
      "plan_sha256": sha(raw),
      "collection_sha256": digest.map(Json::string).unwrap_or(Json::null()),
      "summary": ToJson::to_json(summary),
      "artifacts": Json::array(rows),
    }),
  )
}
