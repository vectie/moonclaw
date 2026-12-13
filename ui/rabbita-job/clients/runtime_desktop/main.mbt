///|
/// Share one runtime between the desktop entry points.
#export_name("components")
pub fn components() -> @host.V {
  @host.obj([
    (
      "client_core_lib_node_moonclaw_setup",
      @host.obj([
        ("initialize", @host.v(@client_core_lib_node_moonclaw_setup.initialize)),
      ]),
    ),
    (
      "client_core_lib_node_moonclaw_util",
      @host.obj([
        ("initialize", @host.v(@client_core_lib_node_moonclaw_util.initialize)),
      ]),
    ),
    (
      "client_native_main_main",
      @host.obj([("initialize", @host.v(@client_native_main_main.initialize))]),
    ),
    (
      "client_native_main_shellenv",
      @host.obj([
        ("initialize", @host.v(@client_native_main_shellenv.initialize)),
      ]),
    ),
    (
      "client_native_preload_preload",
      @host.obj([
        ("initialize", @host.v(@client_native_preload_preload.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_commands",
      @host.obj([("initialize", @host.v(@client_vsc_ext_commands.initialize))]),
    ),
    (
      "client_vsc_ext_daemon_service",
      @host.obj([
        (
          "static__DaemonService__instance__0",
          @host.v(@client_vsc_ext_daemon_service.daemon_service_instance),
        ),
        (
          "base__DaemonService__Object__1",
          @host.v(@client_vsc_ext_daemon_service.daemon_service_init),
        ),
        (
          "method__DaemonService___getTasks__0",
          @host.v(@client_vsc_ext_daemon_service.daemon_service__get_tasks),
        ),
        (
          "method__DaemonService__getTaskIdOfDir__1",
          @host.v(
            @client_vsc_ext_daemon_service.daemon_service_get_task_id_of_dir,
          ),
        ),
        (
          "get__DaemonService__api__0",
          @host.v(@client_vsc_ext_daemon_service.daemon_service_get_api),
        ),
        ("initialize", @host.v(@client_vsc_ext_daemon_service.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_extension",
      @host.obj([("initialize", @host.v(@client_vsc_ext_extension.initialize))]),
    ),
    (
      "client_vsc_ext_global_state",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_global_state.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_view",
      @host.obj([
        (
          "static__MoonBitAgentViewProvider__instance__1",
          @host.v(@client_vsc_ext_view.moon_bit_agent_view_provider_instance),
        ),
        (
          "base__MoonBitAgentViewProvider__Object__4",
          @host.v(@client_vsc_ext_view.moon_bit_agent_view_provider_init),
        ),
        (
          "method__MoonBitAgentViewProvider___getHtmlForWebview__1",
          @host.v(
            @client_vsc_ext_view.moon_bit_agent_view_provider__get_html_for_webview,
          ),
        ),
        (
          "method__MoonBitAgentViewProvider__resolveWebviewView__3",
          @host.v(
            @client_vsc_ext_view.moon_bit_agent_view_provider_resolve_webview_view,
          ),
        ),
        ("initialize", @host.v(@client_vsc_ext_view.initialize)),
      ]),
    ),
  ])
}
