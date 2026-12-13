///|
/// Share one runtime between the bridge entry points.
#export_name("components")
pub fn components() -> @host.V {
  @host.obj([
    (
      "client_vsc_common_endpoint",
      @host.obj([
        ("initialize", @host.v(@client_vsc_common_endpoint.initialize)),
      ]),
    ),
  ])
}
