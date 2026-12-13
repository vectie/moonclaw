///|
const COLLECTION = "moonclaw.artifact-review-collection.v1"

///|
priv struct Review {
  label : String
  fingerprint : String
  notes : Array[Json]
}

///|
fn Review::identity(self : Review) -> Json {
  { "reviewer": self.label, "worksheet_sha256": self.fingerprint }
}

///|
fn Review::feedback(self : Review, index : Int32) -> Json raise {
  let note = fields(self.notes[index])
  {
    "reviewer": self.label,
    "worksheet_sha256": self.fingerprint,
    "state": note["state"],
    "note": note["note"],
  }
}

///|
fn reviewer_key(s : String) -> String {
  @casefold.casefold(s.trim().to_owned())
}

///|
fn unpack(data : Json, source : Fields) -> Map[String, Review] raise {
  let obj = shape(data, ["schema", "title", "source", "reviews"])
  guard text(obj, "schema") == COLLECTION &&
    obj["source"] == Json::object(source) else {
    fail("Collection does not match the exact exported packet")
  }
  ignore(text(obj, "title"))
  let entries = list(obj, "reviews")
  guard entries.length() >= 1 && entries.length() <= 16 else {
    fail("Expected 1..16 worksheets")
  }
  let reviews : Map[String, Review] = Map([])
  let mut total = 0
  for value in entries {
    let entry = shape(value, ["worksheet_sha256", "worksheet_json"])
    guard entry["worksheet_json"] is String(s) else {
      fail("Expected embedded worksheet text")
    }
    let raw = @utf8.encode(s)
    total += raw.length()
    guard raw.length() <= MAX_JSON && total <= 2 * MAX_JSON else {
      fail("Worksheet size limit exceeded")
    }
    let fingerprint = sha(raw)
    guard fingerprint == text(entry, "worksheet_sha256") else {
      fail("Embedded worksheet fingerprint changed")
    }
    let sheet = validate(decode(raw), source)
    let label = text(sheet, "reviewer")
    let key = reviewer_key(label)
    guard !reviews.contains(key) else { fail("Repeated reviewer label") }
    reviews[key] = { label, fingerprint, notes: list(sheet, "annotations"), }
  }
  reviews
}

///|
async fn collect(
  source : Fields,
  paths : ArrayView[String],
  title : String,
) -> String {
  guard paths.length() >= 1 && paths.length() <= 16 else {
    fail("Expected 1..16 worksheets")
  }
  let reviews : Array[Json] = []
  let mut total = 0
  for path in paths {
    let raw = read(path)
    total += raw.length()
    guard total <= 2 * MAX_JSON else {
      fail("Worksheets exceed 8 MiB combined")
    }
    reviews.push({
      "worksheet_sha256": sha(raw),
      "worksheet_json": @utf8.decode(raw),
    })
  }
  let data : Json = {
    "schema": COLLECTION,
    "title": title,
    "source": Json::object(source),
    "reviews": Json::array(reviews),
  }
  ignore(unpack(data, source))
  render(fields(data))
}

///|
fn tally(keys : Array[String]) -> Map[String, Int32] {
  let result : Map[String, Int32] = Map([])
  for key in keys {
    result[key] = 0
  }
  result
}

///|
fn counts_text(counts : Map[String, Int32]) -> String {
  counts.keys().map(k => k + ": " + counts[k].to_string()).to_array().join("; ")
}

///|
fn collection_report(
  source : Fields,
  data : Json,
  cmd : Command,
) -> String raise {
  let reviews = unpack(data, source)
  let title = text(fields(data), "title")
  let focus = cmd.options.get("--focus").unwrap_or("all")
  guard focus is ("all" | "needs-changes" | "mixed-states" | "pending") else {
    fail("Unknown focus")
  }
  let selected = cmd.artifacts.last()
  let summary = tally([
    "needs-changes", "mixed-states", "pending", "all-inspected",
  ])
  let artifacts = list(source, "artifacts")
  let mut found = selected is None
  let rows = []
  let body = []
  let md = cmd.options.contains("--markdown")
  for i, value in artifacts {
    let row = fields(value).copy()
    let id = text(row, "id")
    if selected == Some(id) {
      found = true
    }
    let counts = tally(states)
    let feedback = []
    for review in reviews.values() {
      let note = review.feedback(i)
      let state = text(fields(note), "state")
      counts[state] += 1
      feedback.push(note)
    }
    let flags = []
    if counts["needs-changes"] > 0 {
      flags.push("needs-changes")
    }
    if counts.values().filter(n => n > 0).count() > 1 {
      flags.push("mixed-states")
    }
    if counts["unreviewed"] > 0 {
      flags.push("pending")
    }
    if counts["inspected"] == reviews.length() {
      flags.push("all-inspected")
    }
    for flag in flags {
      summary[flag] += 1
    }
    if (focus != "all" && !flags.contains(focus)) ||
      (selected is Some(s) && s != id) {
      continue
    }
    row["counts"] = ToJson::to_json(counts)
    row["flags"] = ToJson::to_json(flags)
    row["reviews"] = Json::array(feedback)
    rows.push(Json::object(row))
    if md {
      body.append(identity_lines(row))
      body.append([
        "Review counts: " + counts_text(counts),
        "",
        "View flags: " + flags.join(", "),
        "",
      ])
      body.append(links(row))
      for note in feedback {
        let entry = fields(note)
        body.append([
          "### " + escape(text(entry, "reviewer")) + ": " + text(entry, "state"),
          "",
          "Note: " + escape(note_text(entry)),
          "",
          "Worksheet: " + text(entry, "worksheet_sha256"),
          "",
        ])
      }
    }
  }
  guard found else { fail("Artifact ID absent from packet") }
  if md {
    let lines = [
      "# " + escape(title),
      "",
      "Collected reviewer statements only. No owner acceptance, execution permission, or majority decision.",
      "",
      "Verified export manifest: " + text(source, "manifest_sha256"),
      "",
      "Showing \{rows.length()} of \{artifacts.length()} artifacts; focus: \{focus}",
      "",
      "Whole-collection counts (overlapping): " + counts_text(summary),
      "",
      "Mixed states include unreviewed entries; they are not necessarily a disagreement. All-inspected is not acceptance.",
      "",
      "## Included reviewers",
      "",
    ]
    if selected is Some(id) {
      lines.append(["Artifact filter: " + escape(id), ""])
    }
    for review in reviews.values() {
      lines.push("- " + escape(review.label) + ": " + review.fingerprint)
    }
    lines.push("")
    if rows.is_empty() {
      lines.append([
        "No artifacts match this selection. The complete collection was still verified.",
        "",
      ])
    }
    lines.append(body)
    return lines.join("\n") + "\n"
  }
  render(
    fields({
      "schema": "moonclaw.artifact-review-collection-report.v1",
      "title": title,
      "manifest_sha256": source["manifest_sha256"],
      "reviewers": Json::array(
        reviews.values().map(r => r.identity()).to_array(),
      ),
      "filter": {
        "focus": focus,
        "artifact_id": selected.map(Json::string).unwrap_or(Json::null()),
      },
      "total_artifacts": artifacts.length(),
      "matched_artifacts": rows.length(),
      "summary": ToJson::to_json(summary),
      "artifacts": Json::array(rows),
    }),
  )
}
