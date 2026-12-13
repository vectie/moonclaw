///|
using @host {type V, v, undef, obj}

///|
let completion_item_kind : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  completion_item_kind.val = obj([
    ("Method", v(0)),
    ("Function", v(1)),
    ("Constructor", v(2)),
    ("Field", v(3)),
    ("Variable", v(4)),
    ("Class", v(5)),
    ("Struct", v(6)),
    ("Interface", v(7)),
    ("Module", v(8)),
    ("Property", v(9)),
    ("Event", v(10)),
    ("Operator", v(11)),
    ("Unit", v(12)),
    ("Value", v(13)),
    ("Constant", v(14)),
    ("Enum", v(15)),
    ("EnumMember", v(16)),
    ("Keyword", v(17)),
    ("Text", v(18)),
    ("Color", v(19)),
    ("File", v(20)),
    ("Reference", v(21)),
    ("Customcolor", v(22)),
    ("Folder", v(23)),
    ("TypeParameter", v(24)),
    ("User", v(25)),
    ("Issue", v(26)),
    ("Tool", v(27)),
    ("Snippet", v(28)),
  ])
  obj([("CompletionItemKind", completion_item_kind.val)])
}
