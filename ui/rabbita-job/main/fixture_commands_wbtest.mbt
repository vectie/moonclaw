///|
// Execute commands through the supported App.mount runtime. Fixtures keep
// their fetch/media mocks; no private framework command representation is used.
extern "js" fn fixture_command_dom_begin(
  loader : @js.Value,
  mount : (String) -> Unit,
  on_frame : () -> Unit,
) -> () -> Unit =
  #| (load, mount, onFrame) => {
  #|   const {JSDOM} = load('jsdom');
  #|   const dom = new JSDOM('<!doctype html><div id="command-fixture"></div>', {url:'http://localhost.test/', pretendToBeVisual:true});
  #|   const win = dom.window;
  #|   const oldWindow = globalThis.window, oldDocument = globalThis.document;
  #|   if (oldWindow?.EventSource) win.EventSource = oldWindow.EventSource;
  #|   const get = win.document.getElementById.bind(win.document);
  #|   win.document.getElementById = id => get(id) || oldDocument?.getElementById?.(id) || null;
  #|   const names = [...new Set(['window','document','navigator','location','history','Node','Element','HTMLElement','SVGElement','Event','MouseEvent','KeyboardEvent','CustomEvent','Text','DocumentFragment','MutationObserver','requestAnimationFrame','cancelAnimationFrame',...Object.getOwnPropertyNames(win).filter(n=>/^(HTML|SVG).+Element$/.test(n))])];
  #|   const previous = new Map(names.map(n=>[n,Object.getOwnPropertyDescriptor(globalThis,n)]));
  #|   const oldFlush = globalThis.__commandFixtureFlush;
  #|   const queue=[], frames=[]; let draining=false;
  #|   win.queueMicrotask = f => queue.push(f);
  #|   win.requestAnimationFrame = f => {frames.push(f); return frames.length;};
  #|   win.cancelAnimationFrame = () => {};
  #|   for(const n of names) Object.defineProperty(globalThis,n,{configurable:true,writable:true,value:n==='window'?win:n==='requestAnimationFrame'||n==='cancelAnimationFrame'?win[n].bind(win):win[n]});
  #|   const close = () => {dom.window.close();for(const[n,d]of previous){if(d)Object.defineProperty(globalThis,n,d);else delete globalThis[n];}if(oldFlush)globalThis.__commandFixtureFlush=oldFlush;else delete globalThis.__commandFixtureFlush;};
  #|   globalThis.__commandFixtureFlush = () => {
  #|     if(draining)return;draining=true;let steps=0;
  #|     try {while(queue.length||frames.length){if(++steps>1000)throw new Error('Unbounded fixture command loop');while(queue.length)queue.shift()();if(frames.length){onFrame();frames.shift()(0);}}}finally{draining=false;}
  #|   };
  #|   try {mount('command-fixture');globalThis.__commandFixtureFlush();return close;}catch(e){close();throw e;}
  #| }

///|
extern "js" fn fixture_command_flush() -> Unit = "() => globalThis.__commandFixtureFlush()"

///|
fn fixture_command_host(
  on_frame~ : () -> Unit = () => (),
) -> (&@cmd.Scheduler, () -> Unit) {
  let saved : Ref[&@cmd.Scheduler?] = Ref(None)
  let close = fixture_command_dom_begin(
    test_dom_loader(test_dom_package_path()),
    id => {
      @rabbita.new(() => {
        let (state, _) = @rabbita.create_state_with_init(
          init=_ => {
            (false, @cmd.custom_cmd(scheduler => saved.val = Some(scheduler)))
          },
          update=(state, _message : Unit, _emit) => (state, @cmd.none),
        )
        state.map(_ => @html.text(""))
      }).mount(id)
    },
    on_frame,
  )
  (saved.val.unwrap(), close)
}

///|
fn fixture_run_command(scheduler : &@cmd.Scheduler, command : @cmd.Cmd) -> Unit {
  scheduler.add(command)
  fixture_command_flush()
}
