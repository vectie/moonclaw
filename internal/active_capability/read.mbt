///|
fn unavailable(scope : String, person : String, reason : String) -> Json {
  {
    "contract_version": "moonclaw.capability_resolution.v1",
    "scope_id": scope,
    "participant_id": person,
    "assignment": "unavailable",
    "status": "unavailable",
    "reason": reason,
  }
}

///|
/// Use the same Book-local projection for daemon work and headless tasks.
/// A missing scope must never cause a fallback to another Book.
pub async fn resolve(book : String, scope : String, person : String) -> Json {
  if scope.is_blank() ||
    scope.contains("/") ||
    scope.contains("\\") ||
    scope.contains("..") ||
    person.is_blank() {
    return unavailable(scope, person, "unsafe capability scope identifier")
  }
  let relative = ".moonsuite/products/moonflow/capabilities/" + scope + ".json"
  let path = @pathx.join(book, relative)
  if !(@fsx.exists(path) catch { _ => false }) {
    return unavailable(
      scope, person, "MoonFlow activation projection is missing",
    )
  }
  let raw = @json.parse(@fsx.read_file(path), reject_duplicate_keys=true) catch {
    _ =>
      return unavailable(
        scope, person, "MoonFlow activation projection is invalid JSON",
      )
  }
  guard raw
    is {
      "contract_version": "moonflow.capability_loop.v1",
      "scope_id": String(key),
      "activation_id": String(activation),
      "experiment": Object(_) as experiment,
      "status": String(status),
      "rollout_mode": String(mode),
      "challenger_participant_ids": Array(members),
      "old_capability": {
        "record_id": String(a),
        "record_version": String(av),
        "record_digest": String(ad),
        ..
      } as old,
      "new_capability": {
        "record_id": String(b),
        "record_version": String(bv),
        "record_digest": String(bd),
        ..
      } as next,
      ..
    } &&
    key == scope &&
    status is ("active" | "promoted" | "rolled_back") &&
    mode is ("canary" | "shadow" | "full") &&
    ![activation, a, b, av, ad, bv, bd].any(x => x.is_blank()) &&
    old != next else {
    return unavailable(
      scope, person, "MoonFlow activation projection failed contract validation",
    )
  }
  let challenger = status == "promoted" ||
    (
      status == "active" &&
      mode == "canary" &&
      members.contains(Json::string(person))
    )
  {
    "contract_version": "moonclaw.capability_resolution.v1",
    "scope_id": scope,
    "participant_id": person,
    "assignment": if challenger {
      "challenger"
    } else {
      "baseline"
    },
    "selected_capability": if challenger {
      next
    } else {
      old
    },
    "shadow_capability": if status == "active" && mode == "shadow" {
      next
    } else {
      Json::null()
    },
    "activation_id": activation,
    "experiment": experiment,
    "status": status,
    "rollout_mode": mode,
    "projection_path": relative,
  }
}
