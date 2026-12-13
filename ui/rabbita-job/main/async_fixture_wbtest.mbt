///|
#external
priv type BookAsyncFixtureTicket

///|
fn book_async_fixture_ticket() -> BookAsyncFixtureTicket {
  @browser_fixtures.book_async_fixture_ticket().cast()
}

///|
fn BookAsyncFixtureTicket::ready(
  self : BookAsyncFixtureTicket,
) -> @js.Promise[@js.Value] {
  @browser_fixtures.ticket_ready(@host.v(self)).cast()
}

///|
fn BookAsyncFixtureTicket::release(self : BookAsyncFixtureTicket) -> Unit {
  @browser_fixtures.ticket_release(@host.v(self)) |> ignore
}

///|
// These fixtures own process-global browser doubles. Defer them until the
// synchronous driver finishes, then run each unchanged async body in FIFO order.
// The framework's original async assertion/error handler remains in charge.
async fn book_test_async(op : async () -> Unit) -> Unit {
  let ticket = book_async_fixture_ticket()
  ignore(ticket.ready().wait())
  defer ticket.release()
  op()
}
