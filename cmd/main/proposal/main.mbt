///|
pub async fn start(args : ArrayView[String]) -> Unit {
  let arr = args.to_owned()
  match arr[:] {
    ["oneoff", packet_path, ..] => oneoff_packet(arr, packet_path)
    ["import", packet_path, ..] => import_packet(arr, packet_path)
    ["run", run_id, ..] => run_packet_job(arr, run_id)
    ["batch" | "deliver" | "report", path, ..] =>
      inspect_receipt_file(arr, path)
    ["resume", path, ..] => resume_receipt_file(arr, path)
    ["status", run_id, ..] => status_packet_job(arr, run_id)
    ["cancel", run_id, ..] => cancel_packet_job(arr, run_id)
    ["help"] | ["--help"] | ["-h"] | [] => print_help()
    ["version"] | ["--version"] | ["-v"] => println(@buildinfo.version)
    _ => print_help()
  }
}

///|
fn print_help() -> Unit {
  println("MoonClaw proposal commands")
  println("")
  println("Usage: moonclaw proposal import <packet.json> [options]")
  println("")
  println("Commands:")
  println("  import <packet.json>   Import an external proposal packet")
  println(
    "  oneoff <packet.json>   Start or reconcile an exact one-off packet once",
  )
  println("  status <run_id>        Load and print a run without executing it")
  println(
    "  batch <file> [--grouped]  Inspect receipts by input order or attention needed",
  )
  println(
    "  deliver <file> [--step ID]  Follow the request and verify one report",
  )
  println("  report <file> --step ID  Verify a pinned report")
  println(
    "  resume <file> [--answer-file FILE]  Resume a failed launch or answer a waiting step",
  )
  println("  cancel <run_id>        Cancel a persisted interrupted run")
  println("  version                Show version")
  println("")
  println("Options:")
  println("  --confirm        Confirm and execute after import")
  println("  --inline         Run confirmed import inline instead of detaching")
  println(
    "  --receipt-only   Print a scoped status receipt without the step payloads",
  )
  println("  --json           Print JSON instead of text")
  println("  --home <dir>     MoonSuite root (default: user home)")
  println(
    "  --store-home <dir>  Separate job store for oneoff, inspection, resume and cancel",
  )
  println("  --cwd <dir>      Working directory (default: current)")
}

///|
fn parse_string_arg(args : Array[String], flag : String) -> String? {
  for i in 0..<args.length() {
    if args[i] == flag && i + 1 < args.length() {
      return Some(args[i + 1])
    }
  }
  None
}

///|
fn resolve_home(args : Array[String]) -> String {
  match parse_string_arg(args, "--home") {
    Some(home) => home
    None => @os.home() catch { _ => "." }
  }
}

///|
fn resolve_cwd(args : Array[String]) -> String {
  match parse_string_arg(args, "--cwd") {
    Some(cwd) => cwd
    None => @os.cwd() catch { _ => "." }
  }
}

///|
fn resolve_initial_input_file(args : Array[String]) -> String? {
  parse_string_arg(args, "--initial-input-file")
}

///|
async fn import_result_json(
  store : @job.SystemStore,
  result : @job.ExternalProposalImportResult,
) -> Json {
  match result.confirm_result {
    Some(confirmed) => confirmed_json(store, result.proposal.id, confirmed)
    None =>
      (
        {
          "proposal_id": result.proposal.id,
          "status": result.proposal.status.to_json(),
        } : Json)
  }
}

///|
async fn import_packet(args : Array[String], packet_path : String) -> Unit {
  let home = resolve_home(args)
  let cwd = resolve_cwd(args)
  let json_mode = args.contains("--json")
  let confirm = args.contains("--confirm")
  let inline = args.contains("--inline")
  let workspace = @workspace.WorkspaceRuntime::new(home~, cwd~)
  let app = @job.GatewayJobApp::new(
    root=@job.moonclaw_jobs_root(home),
    cwd~,
    home~,
    workspace~,
    next_id=fn() { "\{workspace.root()}-\{packet_path}" },
    now=fn() { @clock.epoch.now().ms().to_int() },
  )
  app.load()
  if confirm && !inline {
    let imported = match app.import_external_proposal_packet_file(packet_path) {
      Ok(imported) => imported
      Err(error) => fail("Proposal import failed: \{error}")
    }
    let confirm_result = match
      app.confirm_proposal_and_launch(imported.proposal, imported.proposal.id) {
      Ok(confirm_result) => confirm_result
      Err(error) => fail("Proposal import failed: \{error}")
    }
    let proposal = app
      .runtime()
      .store()
      .get_job_proposal(imported.proposal.id)
      .unwrap_or(imported.proposal)
    if json_mode {
      println(
        confirmed_json(app.runtime().store(), proposal.id, confirm_result).stringify(
          indent=2,
        ),
      )
    } else {
      let profile_label = proposal.suggested_family.unwrap_or("generic")
      println("Imported proposal: \{proposal.id}")
      println("Profile: \{profile_label}")
      println("Job: \{confirm_result.compilation.definition.id}")
      println("Run: \{confirm_result.run.id}")
      println("Run status: \{confirm_result.run.status.to_json().stringify()}")
      if app.runtime().store().run_receipt(confirm_result.run, [])
        is { "action": "resume_launch", .. } {
        println(
          "Launch pending. Save a status receipt and use proposal resume.",
        )
      }
    }
  } else {
    let result = app.import_external_proposal_packet_file(packet_path, confirm~)
    match result {
      Ok(result) =>
        if json_mode {
          println(
            import_result_json(app.runtime().store(), result).stringify(
              indent=2,
            ),
          )
        } else {
          let profile_label = result.proposal.suggested_family.unwrap_or(
            "generic",
          )
          println("Imported proposal: \{result.proposal.id}")
          println("Profile: \{profile_label}")
          match result.confirm_result {
            Some(confirm_result) => {
              println("Job: \{confirm_result.compilation.definition.id}")
              println("Run: \{confirm_result.run.id}")
              println(
                "Run status: \{confirm_result.run.status.to_json().stringify()}",
              )
            }
            None => println("Status: draft")
          }
        }
      Err(error) => fail("Proposal import failed: \{error}")
    }
  }
}

///|
async fn run_packet_job(args : Array[String], run_id : String) -> Unit {
  let home = resolve_home(args)
  let cwd = resolve_cwd(args)
  let workspace = @workspace.WorkspaceRuntime::new(home~, cwd~)
  let app = @job.GatewayJobApp::new(
    root=@job.moonclaw_jobs_root(home),
    cwd~,
    home~,
    workspace~,
    next_id=fn() { "\{workspace.root()}-run-\{run_id}" },
    now=fn() { @clock.epoch.now().ms().to_int() },
  )
  app.load()
  let initial_input = match resolve_initial_input_file(args) {
    Some(path) => {
      let text = @fsx.read_file(path) catch {
        error => fail("Failed to read initial input file \{path}: \{error}")
      }
      let json = @json.parse(text) catch {
        error => fail("Failed to parse initial input file \{path}: \{error}")
      }
      Some(json)
    }
    None => None
  }
  let result = app.execute_existing_run(run_id, initial_input~)
  match result {
    Ok(_) => ()
    Err(error) => fail("Detached proposal run failed: \{error}")
  }
}

///|
async fn status_packet_job(args : Array[String], run_id : String) -> Unit {
  let home = resolve_home(args)
  let json_mode = args.contains("--json")
  let store = @job.SystemStore::new(
    root=@job.moonclaw_jobs_root(
      parse_string_arg(args, "--store-home").unwrap_or(home),
    ),
  )
  let (run, steps) = store.inspect_run(run_id)
  if args.contains("--receipt-only") {
    println(store.run_receipt(run, steps).stringify(indent=2))
  } else if json_mode {
    println(
      (
        {
          "run": run.to_json(),
          "receipt": store.run_receipt(run, steps),
          "steps": steps.map(fn(step) { step.to_json() }),
        } : Json).stringify(indent=2),
    )
  } else {
    let receipt = store.run_receipt(run, steps)
    if receipt
      is {
        "latest": { "run_id": String(id), "status": String(status), .. },
        ..
      } {
      println("Latest attempt: \{id} (\{status})")
    }
    if receipt is { "request_action": String(action), .. } {
      println("Request action: \{action}")
    }
    println("Run: \{run.id}")
    println("Job: \{run.job_id}")
    println("Status: \{run.status.to_json().stringify()}")
    match run.summary {
      Some(summary) => println("Summary: \{summary}")
      None => ()
    }
    match run.error {
      Some(error) => println("Error: \{error}")
      None => ()
    }
    for step in steps {
      println("Step: \{step.step_id} \{step.status.to_json().stringify()}")
      match step.summary {
        Some(summary) => println("Step summary: \{summary}")
        None => ()
      }
      match step.error {
        Some(error) => println("Step error: \{error}")
        None => ()
      }
    }
  }
}

///|
async fn cancel_packet_job(args : Array[String], run_id : String) -> Unit {
  let home = parse_string_arg(args, "--store-home").unwrap_or(
    resolve_home(args),
  )
  let cwd = resolve_cwd(args)
  let json_mode = args.contains("--json")
  let workspace = @workspace.WorkspaceRuntime::new(home~, cwd~)
  let app = @job.GatewayJobApp::new(
    root=@job.moonclaw_jobs_root(home),
    cwd~,
    home~,
    workspace~,
    next_id=fn() { "\{workspace.root()}-cancel-\{run_id}" },
    now=fn() { @clock.epoch.now().ms().to_int() },
  )
  app.load()
  let store = app.runtime().store()
  let run = match store.get_run(run_id) {
    Some(run) => run
    None => fail("Unknown job run: \{run_id}")
  }
  if !is_recoverable_run_status(run.status) {
    fail(
      "Job run \{run_id} is already terminal: \{run.status.to_json().stringify()}",
    )
  }
  let cancelled = match
    app
    .runtime()
    .cancel_run(
      run_id,
      @clock.epoch.now().ms().to_int(),
      summary=Some("Cancelled by proposal recovery command"),
    ) {
    Some(cancelled) => cancelled
    None => fail("Failed to cancel job run: \{run_id}")
  }
  if json_mode {
    guard cancelled.to_json() is Object(fields) else {
      fail("Invalid cancellation response")
    }
    fields["receipt"] = store.run_receipt(
      cancelled,
      store.list_step_runs(run_id),
    )
    println(Json::object(fields).stringify(indent=2))
  } else {
    if is_recoverable_run_status(cancelled.status) {
      println("Cancellation requested. Waiting for the owner to stop.")
    }
    println("Run: \{cancelled.id}")
    println("Status: \{cancelled.status.to_json().stringify()}")
    let summary = cancelled.summary.unwrap_or("")
    println("Summary: \{summary}")
  }
}

///|
fn is_recoverable_run_status(status : @job.RunStatus) -> Bool {
  status is (Pending | Running | WaitingForInput)
}
