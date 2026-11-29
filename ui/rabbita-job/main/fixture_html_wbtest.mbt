///|
fn component_of_html(html : @rabbita.Html) -> () -> @rabbita.Val[@rabbita.Html] {
  () => @rabbita.Val::constant(html)
}
