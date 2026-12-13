///|
/// One narrow callback shared by the daemon's login and recovery documents.
/// No code, token or personal data is sent to the opener.
#export_name("initialize")
pub fn initialize(_bindings : @host.V) -> @host.V {
  let browser = @host.global_value("window")
  let page = @host.global_value("document")
  let status = @host.call(page, "getElementById", [@host.v("oauth-provider")])
  let parent = @host.prop(browser, "opener")
  if @host.truthy(status) && @host.truthy(parent) {
    let provider = @host.call(status, "getAttribute", [@host.v("data-provider")])
    @host.call(parent, "postMessage", [
      @host.obj([("type", @host.v("oauth-success")), ("provider", provider)]),
      @host.v("*"),
    ])
    |> ignore
  }
  let button = @host.call(page, "getElementById", [@host.v("oauth-close")])
  if @host.truthy(button) {
    @host.call(button, "addEventListener", [
      @host.v("click"),
      @host.v(() => @host.call(browser, "close", []) |> ignore),
    ])
    |> ignore
  }
  @host.undef()
}
