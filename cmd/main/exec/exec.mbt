///|
priv struct ExecOptions {
  prompt_file : String
  log_file : String
  model : String
  resume_id : String?
}

///|
fn ExecOptions::parse(args : ArrayView[String]) -> ExecOptions raise {
  let mut prompt_file : String? = None
  let mut log_file : String = "logs.jsonl"
  let mut model : String? = None
  let mut resume_id : String? = None
  for args = args {
    match args {
      ["--prompt-file", pf, .. rest] => {
        if pf is ['-', ..] {
          raise @argument.InvalidArgument(
            "--prompt-file requires a file path, got '\{pf}'",
          )
        }
        prompt_file = Some(pf)
        continue rest
      }
      ["--log-file", lf, .. rest] => {
        log_file = lf
        continue rest
      }
      ["--model" | "-m", m, .. rest] => {
        model = Some(m)
        continue rest
      }
      ["--resume", id, .. rest] => {
        if id is ['-', ..] {
          raise @argument.InvalidArgument(
            "--resume requires a conversation UUID, got '\{id}'",
          )
        }
        resume_id = Some(id)
        continue rest
      }
      [unknown, ..] => raise @argument.InvalidArgument(unknown)
      [] => break
    }
  }
  guard prompt_file is Some(prompt_file) else {
    raise @argument.InvalidArgument("--prompt-file is required")
  }
  guard model is Some(model) else {
    raise @argument.InvalidArgument("--model is required")
  }
  { prompt_file, log_file, model, resume_id, }
}

///|
fn print_exec_help() -> Unit {
  println(
    (
      #|Usage: moonclaw exec --prompt-file <PATH> --model <MODEL> [--log-file <PATH>] [--resume <UUID>]
      #|
      #|Options:
      #|  --prompt-file <PATH>  Path to the prompt file (required)
      #|  --model, -m <MODEL>   Exact model selector (required; run `moonclaw models` to list)
      #|  --log-file <PATH>     JSONL event log path (default: logs.jsonl; must not exist)
      #|  --resume <UUID>       Resume an existing conversation by its UUID
      #|  --help, -h            Show this help message
      #|
      #|Environment:
      #|  MOONCLAW_MOONFORT_CONFIG  Path to MoonFort sandbox config JSON
    ),
  )
}

///|
#warnings("-92")
async fn ExecOptions::run(self : ExecOptions, cwd~ : String) -> Unit {
  println("Executing prompt from \{self.prompt_file} with model \{self.model}")
  let model = @model.load(name=self.model)
  guard model is Some(model) else {
    println("No model available; please configure a model first.")
    return
  }
  let configured_env = @os.getenv("MOONCLAW_MOONFORT_CONFIG") catch {
    _ => None
  }
  if configured_env is Some(cfg_path) && !cfg_path.trim().is_blank() {
    let resolved = @moonfort_config.load_sandbox_executor_config(workspace=cwd) catch {
      _ => None
    }
    if resolved is None {
      println(
        "Notice: MOONCLAW_MOONFORT_CONFIG ('\{cfg_path}') is set, but workspace '\{cwd}' is not under any registered root in its executor.json; shell execution (execute_command) is disabled. Register '\{cwd}' (or a parent workspace root) in executor.json to enable MoonFort.",
      )
    }
  }
  let prompt = @fsx.read_file(self.prompt_file)
  if @fsx.exists(self.log_file) {
    fail("Log file \{self.log_file} already exists")
  }
  let logger = @pino.logger(
    "moonclaw_exec",
    try! @pino.Transport::parse("file:\{self.log_file}"),
  )
  let moonclaw = match self.resume_id {
    Some(raw_id) => {
      let id = @uuid.parse(raw_id)
      @moonclaw.Moonclaw::resume_(logger~, model~, id, user_message=prompt)
    }
    None => @moonclaw.Moonclaw::new(logger~, model~, cwd~, user_message=prompt)
  }
  println("Session: \{moonclaw.agent.id()}")
  let final_response : Ref[String] = Ref::Ref("")
  moonclaw.agent.add_listener(event => {
    match event.desc {
      @event.AssistantMessage(content, ..) =>
        if !content.trim().is_blank() {
          final_response.val = content
        }
      _ => ()
    }
  })
  moonclaw.start() catch {
    error => {
      logger.error("ExecFailed", data={ "error": "\{Repr(error)}" })
      raise error
    }
  }
  if !final_response.val.is_empty() {
    println(final_response.val)
  }
}

///|
pub async fn exec(args : ArrayView[String]) -> Unit {
  if args.contains("--help") || args.contains("-h") {
    print_exec_help()
    return
  }
  let options = ExecOptions::parse(args)
  let cwd = @os.cwd()
  options.run(cwd~)
}
