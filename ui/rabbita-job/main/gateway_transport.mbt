///|
fn transport() -> @js.Value {
  @host.global_value("__moonclawTransport")
}

///|
// Rabbita 0.12.4 uses global fetch but has no request-header API. Install one
// narrowly scoped transport for its requests and the binary download path.
#cfg(target="js")
fn configure_gateway_transport(base : String) -> Unit {
  @browser_services.configure_gateway_transport(@host.v(base)) |> ignore
}

///|
#cfg(target="js")
fn set_gateway_token(base : String, token : String) -> Bool {
  @host.call(transport(), "setToken", [@host.v(base), @host.v(token)]).cast()
}

///|
#cfg(target="js")
fn clear_gateway_token() -> Unit {
  @host.call(transport(), "clear", []) |> ignore
}

///|
#cfg(target="js")
fn gateway_transport_epoch() -> Int32 {
  @host.fallback(@host.optional_method(transport(), "epoch", []), () => {
    @host.v(0)
  }).cast()
}

///|
fn gateway_owned_dispatch(dispatch : Emit[Msg]) -> Emit[Msg] {
  let epoch = gateway_transport_epoch()
  @cmd.Emit(msg => {
    if gateway_transport_epoch() == epoch {
      dispatch(msg)
    } else {
      @rabbita.none
    }
  })
}

///|
#cfg(target="js")
fn cancel_artifact_download() -> Unit {
  @host.optional_method(transport(), "cancel", []) |> ignore
}

///|
#cfg(target="js")
fn artifact_download_ticket() -> Int32 {
  @host.call(transport(), "downloadEpoch", []).cast()
}

///|
#cfg(target="js")
fn browser_download_artifact(
  base : String,
  run : String,
  id : String,
  ticket : Int32,
) -> @js.Promise[@js.Value] {
  @host.call(transport(), "download", [
    @host.v(base),
    @host.v(run),
    @host.v(id),
    @host.v(ticket),
  ]).cast()
}

///|
fn download_artifact(
  dispatch : Emit[Msg],
  model : Model,
  id : String,
) -> (Cmd, Model) {
  if model.artifact_download_pending is Some(_) {
    return (@rabbita.none, model)
  }
  let snapshot = if model.route is Cowork {
    model.cowork_linked_snapshot
  } else {
    model.snapshot
  }
  guard snapshot is Some(snapshot) && snapshot.artifacts.any(a => a.id == id) else {
    return (
      @rabbita.none,
      {
        ..model,
        artifact_download_notice: Some(
          "Refresh the selected run before downloading this artifact.",
        ),
      },
    )
  }
  let owns_snapshot = match model.route {
    Cowork =>
      model.cowork_detail is Some(detail) &&
      model.selected_cowork_session_key == Some(detail.session.session_key) &&
      detail.linked_run is Some(run) &&
      run.id == snapshot.run.id
    Run(run_id) | RunCanvas(run_id) =>
      snapshot.run.id == run_id && model.selected_run_id == Some(run_id)
    _ => model.selected_run_id == Some(snapshot.run.id)
  }
  guard owns_snapshot else {
    return (
      @rabbita.none,
      {
        ..model,
        artifact_download_notice: Some(
          "Wait for this run’s retained artifacts to load, then retry.",
        ),
      },
    )
  }
  let generation = model.artifact_download_generation + 1
  let ticket = artifact_download_ticket()
  let command = @rabbita.perform(
    result => dispatch(ArtifactDownloadFinished(generation, result)),
    async fn() noraise {
      parse_browser_copy_result(
        wait_browser_value_json(
          browser_download_artifact(
            model.gateway_base,
            snapshot.run.id,
            id,
            ticket,
          ),
        ),
      )
    },
  )
  (
    command,
    {
      ..model,
      artifact_download_generation: generation,
      artifact_download_pending: Some(id),
      artifact_download_notice: Some("Downloading retained artifact…"),
    },
  )
}

///|
fn invalidate_artifact_download(model : Model) -> Model {
  cancel_artifact_download()
  {
    ..model,
    artifact_download_generation: model.artifact_download_generation + 1,
    artifact_download_pending: None,
    artifact_download_notice: None,
  }
}

///|
fn render_gateway_access(dispatch : Emit[Msg], model : Model) -> Html {
  div([
    p(
      class="muted",
      "Enter this gateway’s token to use protected API requests. It stays in this tab’s memory and is cleared on reload or gateway change.",
    ),
    input(
      input_type=Password,
      auto_complete="off",
      value=model.gateway_token_draft,
      placeholder="Gateway token",
      attrs=@html.Attrs::build().aria_label("Gateway token"),
      on_input=value => dispatch(SetGatewayTokenDraft(value)),
    ),
    button(on_click=dispatch(ApplyGatewayToken), "Use token"),
    button(on_click=dispatch(ClearGatewayToken), "Clear token"),
    match model.gateway_token_notice {
      Some(message) => p(message)
      None => nothing
    },
  ])
}
