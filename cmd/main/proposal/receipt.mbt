///|
async fn confirmed_json(
  store : @job.SystemStore,
  proposal_id : String,
  confirmed : @job.ConfirmProposalResult,
) -> Json {
  let run = confirmed.run
  {
    "proposal_id": proposal_id,
    "job_id": run.job_id,
    "workflow_id": confirmed.compilation.workflow.id,
    "run_id": run.id,
    "status": run.status.to_json(),
    "receipt": store.run_receipt(run, store.list_step_runs(run.id)),
  }
}

///|
fn receipt_field(value : Json) -> Json {
  match value {
    { "receipt": receipt, .. } => receipt
    _ => value
  }
}

///|
async fn inspect_receipt_file(
  args : Array[String],
  path : String,
  report : Bool,
) -> Unit {
  let home = parse_string_arg(args, "--store-home").unwrap_or(
    resolve_home(args),
  )
  let store = @job.SystemStore::new(root=@job.moonclaw_jobs_root(home))
  let input = @json.parse(@fsx.read_file(path))
  if report {
    guard parse_string_arg(args, "--step") is Some(step) else {
      fail("Expected --step ID")
    }
    println(store.read_report(receipt_field(input), step).stringify(indent=2))
  } else {
    guard input is Array(receipts) else {
      fail("Expected an array of proposal receipts")
    }
    let rows = store.inspect_batch(receipts.map(receipt_field))
    let result = if args.contains("--grouped") {
      group_receipts(rows)
    } else {
      Json::array(rows)
    }
    println(result.stringify(indent=2))
  }
}

///|
fn group_receipts(rows : Array[Json]) -> Json {
  let groups : Map[String, Array[Json]] = Map([])
  for row in rows {
    let key = match row {
      { "attention": String(group), .. } => group
      _ => "inspect"
    }
    groups.get_or_init(key, () => []).push(row)
  }
  Json(groups)
}
