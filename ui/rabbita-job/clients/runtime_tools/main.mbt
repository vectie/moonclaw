///|
/// Share one runtime between the tools entry points.
#export_name("components")
pub fn components() -> @host.V {
  @host.obj([
    (
      "client_core_eslint_config",
      @host.obj([("initialize", @host.v(@client_core_eslint_config.initialize))]),
    ),
    (
      "client_core_vite_config",
      @host.obj([("initialize", @host.v(@client_core_vite_config.initialize))]),
    ),
    (
      "client_dev_server",
      @host.obj([("initialize", @host.v(@client_dev_server.initialize))]),
    ),
    (
      "client_native_main_build",
      @host.obj([("initialize", @host.v(@client_native_main_build.initialize))]),
    ),
    (
      "client_native_preload_build",
      @host.obj([
        ("initialize", @host.v(@client_native_preload_build.initialize)),
      ]),
    ),
    (
      "client_native_script_package",
      @host.obj([
        ("initialize", @host.v(@client_native_script_package.initialize)),
      ]),
    ),
    (
      "client_native_vite_renderer_config",
      @host.obj([
        ("initialize", @host.v(@client_native_vite_renderer_config.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_esbuild",
      @host.obj([("initialize", @host.v(@client_vsc_ext_esbuild.initialize))]),
    ),
    (
      "client_vsc_ext_eslint_config",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_eslint_config.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_vscode_test",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_vscode_test.initialize)),
      ]),
    ),
    (
      "client_vsc_ext_webview_vite_config",
      @host.obj([
        ("initialize", @host.v(@client_vsc_ext_webview_vite_config.initialize)),
      ]),
    ),
    (
      "client_web_eslint_config",
      @host.obj([("initialize", @host.v(@client_web_eslint_config.initialize))]),
    ),
    (
      "client_web_vite_config",
      @host.obj([("initialize", @host.v(@client_web_vite_config.initialize))]),
    ),
  ])
}
