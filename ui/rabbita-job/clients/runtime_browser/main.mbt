///|
/// Share one runtime between the browser entry points.
#export_name("components")
pub fn components() -> @host.V {
  @host.obj([
    (
      "client_core_app_createappslice",
      @host.obj([
        ("initialize", @host.v(@client_core_app_createappslice.initialize)),
      ]),
    ),
    (
      "client_core_app_hooks",
      @host.obj([("initialize", @host.v(@client_core_app_hooks.initialize))]),
    ),
    (
      "client_core_app_store",
      @host.obj([("initialize", @host.v(@client_core_app_store.initialize))]),
    ),
    (
      "client_core_components_agent_todos",
      @host.obj([
        ("initialize", @host.v(@client_core_components_agent_todos.initialize)),
      ]),
    ),
    (
      "client_core_components_app_sidebar",
      @host.obj([
        ("initialize", @host.v(@client_core_components_app_sidebar.initialize)),
      ]),
    ),
    (
      "client_core_components_chat_lang",
      @host.obj([
        ("initialize", @host.v(@client_core_components_chat_lang.initialize)),
      ]),
    ),
    (
      "client_core_components_commands",
      @host.obj([
        ("initialize", @host.v(@client_core_components_commands.initialize)),
      ]),
    ),
    (
      "client_core_components_events_display",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_components_events_display.initialize),
        ),
      ]),
    ),
    (
      "client_core_components_monaco_editor",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_components_monaco_editor.initialize),
        ),
      ]),
    ),
    (
      "client_core_components_nav_tasks",
      @host.obj([
        ("initialize", @host.v(@client_core_components_nav_tasks.initialize)),
      ]),
    ),
    (
      "client_core_components_task_prompt_input",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_components_task_prompt_input.initialize),
        ),
      ]),
    ),
    (
      "client_core_components_web_search_toggle_tool",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_components_web_search_toggle_tool.initialize),
        ),
      ]),
    ),
    (
      "client_core_features_api_apislice",
      @host.obj([
        ("initialize", @host.v(@client_core_features_api_apislice.initialize)),
      ]),
    ),
    (
      "client_core_features_session_dynamic_variables",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_features_session_dynamic_variables.initialize),
        ),
      ]),
    ),
    (
      "client_core_features_session_homeslice",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_features_session_homeslice.initialize),
        ),
      ]),
    ),
    (
      "client_core_features_session_tasksslice",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_features_session_tasksslice.initialize),
        ),
      ]),
    ),
    (
      "client_core_features_session_urlslice",
      @host.obj([
        (
          "initialize",
          @host.v(@client_core_features_session_urlslice.initialize),
        ),
      ]),
    ),
    (
      "client_core_hooks_use_mobile",
      @host.obj([
        ("initialize", @host.v(@client_core_hooks_use_mobile.initialize)),
      ]),
    ),
    (
      "client_core_lib_ral",
      @host.obj([("initialize", @host.v(@client_core_lib_ral.initialize))]),
    ),
    (
      "client_core_lib_task_utils",
      @host.obj([
        ("initialize", @host.v(@client_core_lib_task_utils.initialize)),
      ]),
    ),
    (
      "client_core_lib_types",
      @host.obj([("initialize", @host.v(@client_core_lib_types.initialize))]),
    ),
    (
      "client_core_lib_utils",
      @host.obj([("initialize", @host.v(@client_core_lib_utils.initialize))]),
    ),
    (
      "client_core_main",
      @host.obj([("initialize", @host.v(@client_core_main.initialize))]),
    ),
    (
      "client_core_routes_home",
      @host.obj([("initialize", @host.v(@client_core_routes_home.initialize))]),
    ),
    (
      "client_core_routes_task",
      @host.obj([("initialize", @host.v(@client_core_routes_task.initialize))]),
    ),
    (
      "client_core_ui_ai_actions",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_actions.initialize))]),
    ),
    (
      "client_core_ui_ai_branch",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_branch.initialize))]),
    ),
    (
      "client_core_ui_ai_code_block",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_code_block.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_conversation",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_conversation.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_image",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_image.initialize))]),
    ),
    (
      "client_core_ui_ai_inline_citation",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_inline_citation.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_loader",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_loader.initialize))]),
    ),
    (
      "client_core_ui_ai_message",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_message.initialize))]),
    ),
    (
      "client_core_ui_ai_prompt_input",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_prompt_input.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_reasoning",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_reasoning.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_response",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_response.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_source",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_source.initialize))]),
    ),
    (
      "client_core_ui_ai_suggestion",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_suggestion.initialize)),
      ]),
    ),
    (
      "client_core_ui_ai_task",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_task.initialize))]),
    ),
    (
      "client_core_ui_ai_tool",
      @host.obj([("initialize", @host.v(@client_core_ui_ai_tool.initialize))]),
    ),
    (
      "client_core_ui_ai_web_preview",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_ai_web_preview.initialize)),
      ]),
    ),
    (
      "client_core_ui_avatar",
      @host.obj([("initialize", @host.v(@client_core_ui_avatar.initialize))]),
    ),
    (
      "client_core_ui_badge",
      @host.obj([("initialize", @host.v(@client_core_ui_badge.initialize))]),
    ),
    (
      "client_core_ui_breadcrumb",
      @host.obj([("initialize", @host.v(@client_core_ui_breadcrumb.initialize))]),
    ),
    (
      "client_core_ui_button",
      @host.obj([("initialize", @host.v(@client_core_ui_button.initialize))]),
    ),
    (
      "client_core_ui_card",
      @host.obj([("initialize", @host.v(@client_core_ui_card.initialize))]),
    ),
    (
      "client_core_ui_carousel",
      @host.obj([("initialize", @host.v(@client_core_ui_carousel.initialize))]),
    ),
    (
      "client_core_ui_code_block_index",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_code_block_index.initialize)),
      ]),
    ),
    (
      "client_core_ui_code_block_server",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_code_block_server.initialize)),
      ]),
    ),
    (
      "client_core_ui_collapsible",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_collapsible.initialize)),
      ]),
    ),
    (
      "client_core_ui_dropdown_menu",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_dropdown_menu.initialize)),
      ]),
    ),
    (
      "client_core_ui_hover_card",
      @host.obj([("initialize", @host.v(@client_core_ui_hover_card.initialize))]),
    ),
    (
      "client_core_ui_input",
      @host.obj([("initialize", @host.v(@client_core_ui_input.initialize))]),
    ),
    (
      "client_core_ui_scroll_area",
      @host.obj([
        ("initialize", @host.v(@client_core_ui_scroll_area.initialize)),
      ]),
    ),
    (
      "client_core_ui_select",
      @host.obj([("initialize", @host.v(@client_core_ui_select.initialize))]),
    ),
    (
      "client_core_ui_separator",
      @host.obj([("initialize", @host.v(@client_core_ui_separator.initialize))]),
    ),
    (
      "client_core_ui_sheet",
      @host.obj([("initialize", @host.v(@client_core_ui_sheet.initialize))]),
    ),
    (
      "client_core_ui_sidebar",
      @host.obj([("initialize", @host.v(@client_core_ui_sidebar.initialize))]),
    ),
    (
      "client_core_ui_skeleton",
      @host.obj([("initialize", @host.v(@client_core_ui_skeleton.initialize))]),
    ),
    (
      "client_core_ui_textarea",
      @host.obj([("initialize", @host.v(@client_core_ui_textarea.initialize))]),
    ),
    (
      "client_core_ui_toggle",
      @host.obj([("initialize", @host.v(@client_core_ui_toggle.initialize))]),
    ),
    (
      "client_core_ui_tooltip",
      @host.obj([("initialize", @host.v(@client_core_ui_tooltip.initialize))]),
    ),
    (
      "client_native_renderer_app",
      @host.obj([
        ("initialize", @host.v(@client_native_renderer_app.initialize)),
      ]),
    ),
    (
      "client_native_renderer_layout",
      @host.obj([
        ("initialize", @host.v(@client_native_renderer_layout.initialize)),
      ]),
    ),
    (
      "client_native_renderer_renderer",
      @host.obj([
        ("initialize", @host.v(@client_native_renderer_renderer.initialize)),
      ]),
    ),
    (
      "client_native_renderer_ril",
      @host.obj([
        ("initialize", @host.v(@client_native_renderer_ril.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_alltasks",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_webview_alltasks.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_layout",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_webview_layout.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_main",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_webview_main.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_ril",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_webview_ril.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_utils",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_webview_utils.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_vscode",
      @host.obj([
        (
          "base__VscodeApiWrapper__Object__0",
          @host.v(@client_vsc_ext_webview_vscode.vscode_api_wrapper_init),
        ),
        (
          "method__VscodeApiWrapper__postMessage__1",
          @host.v(
            @client_vsc_ext_webview_vscode.vscode_api_wrapper_post_message,
          ),
        ),
        ("initialize", @host.v(@client_vsc_ext_webview_vscode.initialize)),
      ]),
    ),
    (
      "client_web_layout",
      @host.obj([("initialize", @host.v(@client_web_layout.initialize))]),
    ),
    (
      "client_web_main",
      @host.obj([("initialize", @host.v(@client_web_main.initialize))]),
    ),
    (
      "client_web_ril",
      @host.obj([("initialize", @host.v(@client_web_ril.initialize))]),
    ),
  ])
}
