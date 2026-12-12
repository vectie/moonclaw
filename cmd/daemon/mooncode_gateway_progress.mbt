///|
// There is no session, prompt or tool data in the observation. An older
// gateway simply returns no progress; never fail or retry inference for this.
async fn read_gateway_phase(origin : String, key : String) -> String? {
  @async.with_timeout(750, () => {
    let client = @http.Client(origin, headers={
      "X-MoonGate-Round": key,
      "Connection": "close",
    })
    defer client.close()
    let response = client.get("/openclaw/v1/progress")
    guard response.code == 200 else { return None }
    match @json.parse(client.read_all().text()) {
      { "phase": String(phase), .. } => Some(phase)
      _ => None
    }
  }) catch {
    _ => None
  }
}

///|
async fn[T] Daemon::with_gateway_progress(
  self : Daemon,
  command : Json,
  base : String,
  run : async (() -> String?) -> T,
) -> T {
  guard @openai.moongate_responses_loopback_base_url(base) else {
    return run(() => None)
  }
  let origin = base[:base.length() - "/openclaw/v1".length()].to_owned()
  let session_id = mooncode_json_string(command, "session_id", default="")
  let mut key = ""
  let mut shown = ""
  let publish = async fn(phase : String) {
    if key == "" || shown == key + phase {
      return
    }
    let binding = self.mooncode_binding_for_session(session_id)
    guard binding.bind_book_root(mooncode_book_root(command)) else { return }
    let event : Json = {
      "id": "moonclaw-progress-\{self.uuid.v4()}",
      "session_id": session_id,
      "command_id": mooncode_command_id(command),
      "protocol": mooncode_protocol_version(),
      "kind": "runtime.gateway_progress",
      "lane": "runtime",
      "created_at": self.clock.now(),
      "gateway": { "phase": phase, "origin": origin, "round": key },
    }
    shown = key + phase
    binding.events.put(event)
    self.mooncode_persist_event(binding, event) catch {
      _ => ()
    }
  }
  errdefer (if !@async.is_being_cancelled() {
    @async.protect_from_cancel(() => publish("failed")) catch {
      _ => ()
    }
  })
  let result = @async.with_task_group(group => {
    group.spawn_bg(
      () => {
        @async.sleep(1500)
        while true {
          let current = key
          if current != "" && shown != current + "forwarding" {
            guard read_gateway_phase(origin, current) is Some(phase) else {
              break
            }
            if key == current &&
              ["received", "waiting", "forwarding", "unobserved"].contains(
                phase,
              ) {
              publish(phase)
            }
          }
          @async.sleep(2500)
        }
      },
      no_wait=true,
      allow_failure=true,
    )
    run(() => {
      key = self.uuid.v4().to_string()
      Some(key)
    })
  })
  if shown != "" {
    publish("finished") catch {
      _ => ()
    }
  }
  result
}
