///|
fn human_test_loaded(
  id : String,
  content : String,
  digest : String,
) -> LoadedArtifact {
  {
    ..artifact_test_result(id, content),
    revision_source: Some({
      run_id: "run-human",
      parent_digest: digest,
      parent_version: 1,
    }),
  }
}

///|
fn human_test_open(
  model : Model,
  id : String,
  content : String,
  digest : String,
) -> Model {
  let pending = artifact_test_update(model, OpenArtifact(id))
  artifact_test_update(
    pending,
    ArtifactLoaded(
      id,
      pending.artifact_request_generation,
      Ok(human_test_loaded(id, content, digest)),
    ),
  )
}

///|
test "human draft survives close navigation failed save and stale A B A responses" {
  let a = human_test_open(init_model(), "a", "source A", "sha256:a")
  let edited = artifact_test_update(a, SetArtifactEditorDraft("human A"))
  let closed = artifact_test_update(edited, CloseArtifactModal)
  let b = human_test_open(closed, "b", "source B", "sha256:b")
  let reopened = human_test_open(b, "a", "changed source A", "sha256:new")
  assert_eq(reopened.artifact_editor_draft, "human A")
  let late = artifact_test_update(
    reopened,
    ArtifactLoaded(
      "a",
      a.artifact_request_generation,
      Ok(human_test_loaded("a", "stale A", "sha256:a")),
    ),
  )
  assert_eq(late.artifact_editor_draft, "human A")
  let key = human_revision_key(late, late.artifact_modal.unwrap())
  let draft = late.artifact_drafts[key]
  assert_eq(draft.source_content, "source A")
  assert_eq(draft.parent_digest, "sha256:a")
  let pending = artifact_test_update(late, SaveHumanRevision)
  let request = pending.artifact_drafts[key]
  let failed = artifact_test_update(
    pending,
    HumanRevisionSaved(
      key,
      request.generation,
      request.save_id.unwrap(),
      Err("Save confirmation is unavailable"),
    ),
  )
  assert_eq(failed.artifact_editor_draft, "human A")
  let attempted_edit = artifact_test_update(
    failed,
    SetArtifactEditorDraft("different uncertain payload"),
  )
  assert_eq(attempted_edit.artifact_editor_draft, "human A")
  let retry = artifact_test_update(attempted_edit, SaveHumanRevision)
  assert_eq(retry.artifact_drafts[key].save_id, request.save_id)
  let stale = artifact_test_update(
    retry,
    HumanRevisionSaved(
      key,
      request.generation,
      request.save_id.unwrap(),
      Ok(artifact_test_result("old", "ignored").artifact),
    ),
  )
  assert_true(stale.artifact_drafts[key].pending)
  let html = render_test_dom(
    component_of_html(
      render_artifact_modal(@cmd.Emit(_ => @rabbita.none), reopened),
    ),
  )
  assert_true(html.contains("Save human-revised copy"))
  assert_true(html.contains("Compare original source"))
  assert_true(html.contains("human A"))
  assert_true(html.contains("changed source A"))
  let rebased = artifact_test_update(reopened, RebaseHumanRevision)
  assert_eq(rebased.artifact_drafts[key].parent_digest, "sha256:new")
  assert_eq(rebased.artifact_editor_draft, "human A")
  let no_source_pending = artifact_test_update(closed, OpenArtifact("a"))
  let unavailable = artifact_test_update(
    no_source_pending,
    ArtifactLoaded(
      "a",
      no_source_pending.artifact_request_generation,
      Ok({ ..artifact_test_result("a", "unavailable"), content: None, }),
    ),
  )
  assert_eq(unavailable.artifact_editor_draft, "human A")
}

///|
#cfg(target="js")
fn human_test_gateway(
  install : (String) -> Unit,
  edit : (String, String) -> String,
  save : (String, String, String, String, Int32) -> @js.Promise[@js.Value],
) -> @js.Promise[@js.Value] {
  @browser_fixtures.human_test_gateway(
    @host.v(install),
    @host.v(edit),
    @host.v(save),
  ).cast()
}

///|
#skip("Run through the real native authenticated human revision gateway fixture")
async test "compiled editor saves human revision through real native HTTP" {
  book_test_async(() => {
    let result : String = human_test_gateway(
        configure_gateway_transport,
        (base, raw) => {
          let json = @json.parse(raw) catch { _ => return "invalid" }
          guard parse_loaded_artifact_payload(json) is Ok(loaded) &&
            loaded.revision_source is Some(source) else {
            return "invalid"
          }
          let pending = artifact_test_update(
            { ..init_model(), gateway_base: base, },
            OpenArtifact(loaded.artifact.id),
          )
          let displayed = artifact_test_update(
            pending,
            ArtifactLoaded(
              loaded.artifact.id,
              pending.artifact_request_generation,
              Ok(loaded),
            ),
          )
          let edited = artifact_test_update(
            displayed,
            SetArtifactEditorDraft("Human revised 世界\u0000\n"),
          )
          let reopened = human_test_open(
            artifact_test_update(edited, CloseArtifactModal),
            loaded.artifact.id,
            loaded.content.unwrap(),
            source.parent_digest,
          )
          let saving = artifact_test_update(reopened, SaveHumanRevision)
          let draft = saving.artifact_drafts[human_revision_key(saving, loaded)]
          let payload : Json = {
            "save_id": draft.save_id.unwrap(),
            "expected_parent_digest": draft.parent_digest,
            "content": draft.content,
          }
          payload.stringify()
        },
        browser_save_human_revision,
      )
      .wait()
      .cast()
    assert_eq(result, "ACTUAL_HUMAN_GATEWAY_UI_PASSED")
    println(result)
  })
}
