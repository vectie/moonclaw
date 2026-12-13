///|
fn identity(review : Review?) -> Json {
  match review {
    Some(r) => r.identity()
    None => Json::null()
  }
}

///|
fn snapshot_note(review : Review?, index : Int32) -> Json raise {
  guard review is Some(r) else { return Json::null() }
  let note = fields(r.notes[index])
  { "state": note["state"], "note": note["note"] }
}

///|
fn comparison(
  source : Fields,
  old : Bytes,
  new : Bytes,
  md : Bool,
) -> String raise {
  let before = decode(old)
  let after = decode(new)
  let left = unpack(before, source)
  let right = unpack(after, source)
  let order = left.keys().to_array()
  for k in right.keys() {
    if !left.contains(k) {
      order.push(k)
    }
  }
  let counts = tally(["added", "removed", "changed", "unchanged"])
  let reviewers : Array[Json] = []
  for k in order {
    reviewers.push({
      "before": identity(left.get(k)),
      "after": identity(right.get(k)),
    })
  }
  let rows = []
  let body = []
  for i, value in list(source, "artifacts") {
    let row = fields(value).copy()
    if md {
      body.append(short_heading(row))
      body.append(links(row))
    }
    let feedback : Array[Json] = []
    for j, k in order {
      let a = snapshot_note(left.get(k), i)
      let b = snapshot_note(right.get(k), i)
      let kind = if a is Null {
        "added"
      } else if b is Null {
        "removed"
      } else if a == b {
        "unchanged"
      } else {
        "changed"
      }
      counts[kind] += 1
      let reviewer = fields(reviewers[j])
      feedback.push({
        "before": reviewer["before"],
        "after": reviewer["after"],
        "change": kind,
        "before_annotation": a,
        "after_annotation": b,
      })
      if md {
        let label = if right.contains(k) {
          right[k].label
        } else {
          left[k].label
        }
        body.append(["### " + escape(label) + ": " + kind, ""])
        for
          (side, found, note) in [
            ("Before", left.get(k), a),
            ("After", right.get(k), b),
          ] {
          if found is Some(review) {
            let data = fields(note)
            body.append([
              side + ": " + escape(review.label) + "; " + text(data, "state"),
              "",
              "Note: " + escape(note_text(data)),
              "",
              "Worksheet: " + review.fingerprint,
              "",
            ])
          } else {
            body.append([side + ": not included", ""])
          }
        }
      }
    }
    row["feedback"] = Json::array(feedback)
    rows.push(Json::object(row))
  }
  let start = text(fields(before), "title")
  let finish = text(fields(after), "title")
  if md {
    return [
        "# Artifact feedback changes",
        "",
        "Explicit before/after snapshots of reviewer statements. No inferred resolution, acceptance, or chronology.",
        "",
        "Manifest: " + text(source, "manifest_sha256"),
        "",
        "Before: " + escape(start) + " (" + sha(old) + ")",
        "",
        "After: " + escape(finish) + " (" + sha(new) + ")",
        "",
        "Annotation counts: " + counts_text(counts),
        "",
        "Absent reviewers have no statement in that snapshot; removal is not withdrawal or completion.",
        "",
        ..body,
      ].join("\n") +
      "\n"
  }
  render(
    fields({
      "schema": "moonclaw.artifact-review-progress.v1",
      "manifest_sha256": source["manifest_sha256"],
      "before_title": start,
      "after_title": finish,
      "reviewers": Json::array(reviewers),
      "annotation_counts": ToJson::to_json(counts),
      "artifacts": Json::array(rows),
      "before_collection_sha256": sha(old),
      "after_collection_sha256": sha(new),
    }),
  )
}
