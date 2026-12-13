///|
#module("node:module")
extern "js" fn test_dom_loader(path : String) -> @js.Value = "createRequire"

///|
fn test_dom_package_path() -> String {
  @browser_fixtures.test_dom_package_path().cast()
}

///|
fn test_dom_snapshot(loader : @js.Value, mount : (String) -> Unit) -> String {
  @browser_fixtures.test_dom_snapshot(@host.v(loader), @host.v(mount)).cast()
}

///|
fn render_test_dom(root : () -> @rabbita.Val[@rabbita.Html]) -> String {
  test_dom_snapshot(test_dom_loader(test_dom_package_path()), fn(id) {
    @rabbita.new(root).mount(id)
  })
}
