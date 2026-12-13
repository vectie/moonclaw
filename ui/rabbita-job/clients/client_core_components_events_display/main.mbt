///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  truthy,
  string,
  number,
  same,
  obj,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn show_user_message(arg_0 : V) -> V {
  let group_808 : V = arg_0
  let event : V = prop(group_808, "event")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_9"), "Message"),
    obj([
      ("from", v("user")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_9"), "MessageContent"),
          obj([
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_10"), "Response"),
                obj([
                  ("parseIncompleteMarkdown", v(false)),
                  ("children", call(prop(event, "content"), "trim", [])),
                ]),
              ]),
            ),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn read_file(arg_0 : V) -> V {
  let group_1058 : V = arg_0
  let read_file : V = prop(group_1058, "readFile")
  let group_1082 : V = v(read_file)
  let name : V = prop(group_1082, "name")
  let result_value : V = prop(group_1082, "result")
  let language : V = fallback(
    call(call(prop(result_value, "path"), "split", [v(".")]), "pop", []),
    () => v("plaintext"),
  )
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_11"), "Tool"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
            obj([("type", name), ("state", v("output-available"))]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_11"), "ToolContent"),
            obj([
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolInput"),
                    obj([("input", obj([("path", prop(result_value, "path"))]))]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      (
                        "output",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsx"),
                          [
                            prop(
                              prop(api_bindings, "dependency_7"),
                              "CodeBlock",
                            ),
                            obj([
                              ("language", language),
                              ("code", prop(result_value, "content")),
                            ]),
                          ],
                        ),
                      ),
                      (
                        "errorText",
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn list_files(arg_0 : V) -> V {
  let group_1656 : V = arg_0
  let list_files : V = prop(group_1656, "listFiles")
  let group_1681 : V = v(list_files)
  let name : V = prop(group_1681, "name")
  let result_value : V = prop(group_1681, "result")
  let group_1719 : V = result_value
  let entries_value : V = prop(group_1719, "entries")
  let file_count : V = prop(group_1719, "file_count")
  let directory_count : V = prop(group_1719, "directory_count")
  let total_count : V = prop(group_1719, "total_count")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_11"), "Tool"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
            obj([("type", name), ("state", v("output-available"))]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_11"), "ToolContent"),
            obj([
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolInput"),
                    obj([("input", obj([("path", prop(result_value, "path"))]))]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      (
                        "output",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            v("div"),
                            obj([
                              ("className", v("flex flex-col gap-3 p-3")),
                              (
                                "children",
                                sequence([
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsxs",
                                    ),
                                    [
                                      v("div"),
                                      obj([
                                        (
                                          "className",
                                          v("flex items-center gap-2"),
                                        ),
                                        (
                                          "children",
                                          sequence([
                                            invoke(
                                              prop(
                                                prop(
                                                  api_bindings, "dependency_0",
                                                ),
                                                "jsxs",
                                              ),
                                              [
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_4",
                                                  ),
                                                  "Badge",
                                                ),
                                                obj([
                                                  ("variant", v("secondary")),
                                                  (
                                                    "className",
                                                    v("font-normal"),
                                                  ),
                                                  (
                                                    "children",
                                                    sequence([
                                                      total_count,
                                                      v(" "),
                                                      if truthy(
                                                          v(
                                                            !same(
                                                              total_count,
                                                              v(1),
                                                            ),
                                                          ),
                                                        ) {
                                                        v("items")
                                                      } else {
                                                        v("item")
                                                      },
                                                    ]),
                                                  ),
                                                ]),
                                              ],
                                            ),
                                            then_value(
                                              v(number(directory_count) > 0.0),
                                              () => {
                                                invoke(
                                                  prop(
                                                    prop(
                                                      api_bindings, "dependency_0",
                                                    ),
                                                    "jsxs",
                                                  ),
                                                  [
                                                    prop(
                                                      prop(
                                                        api_bindings, "dependency_4",
                                                      ),
                                                      "Badge",
                                                    ),
                                                    obj([
                                                      ("variant", v("outline")),
                                                      (
                                                        "className",
                                                        v("font-normal"),
                                                      ),
                                                      (
                                                        "children",
                                                        sequence([
                                                          invoke(
                                                            prop(
                                                              prop(
                                                                api_bindings, "dependency_0",
                                                              ),
                                                              "jsx",
                                                            ),
                                                            [
                                                              prop(
                                                                prop(
                                                                  api_bindings, "dependency_1",
                                                                ),
                                                                "FolderIcon",
                                                              ),
                                                              obj([
                                                                (
                                                                  "className",
                                                                  v("mr-1"),
                                                                ),
                                                              ]),
                                                            ],
                                                          ),
                                                          directory_count,
                                                          v(" "),
                                                          if truthy(
                                                              v(
                                                                !same(
                                                                  directory_count,
                                                                  v(1),
                                                                ),
                                                              ),
                                                            ) {
                                                            v("folders")
                                                          } else {
                                                            v("folder")
                                                          },
                                                        ]),
                                                      ),
                                                    ]),
                                                  ],
                                                )
                                              },
                                            ),
                                            then_value(
                                              v(number(file_count) > 0.0),
                                              () => {
                                                invoke(
                                                  prop(
                                                    prop(
                                                      api_bindings, "dependency_0",
                                                    ),
                                                    "jsxs",
                                                  ),
                                                  [
                                                    prop(
                                                      prop(
                                                        api_bindings, "dependency_4",
                                                      ),
                                                      "Badge",
                                                    ),
                                                    obj([
                                                      ("variant", v("outline")),
                                                      (
                                                        "className",
                                                        v("font-normal"),
                                                      ),
                                                      (
                                                        "children",
                                                        sequence([
                                                          invoke(
                                                            prop(
                                                              prop(
                                                                api_bindings, "dependency_0",
                                                              ),
                                                              "jsx",
                                                            ),
                                                            [
                                                              prop(
                                                                prop(
                                                                  api_bindings, "dependency_1",
                                                                ),
                                                                "FileIcon",
                                                              ),
                                                              obj([
                                                                (
                                                                  "className",
                                                                  v("mr-1"),
                                                                ),
                                                              ]),
                                                            ],
                                                          ),
                                                          file_count,
                                                          v(" "),
                                                          if truthy(
                                                              v(
                                                                !same(
                                                                  file_count,
                                                                  v(1),
                                                                ),
                                                              ),
                                                            ) {
                                                            v("files")
                                                          } else {
                                                            v("file")
                                                          },
                                                        ]),
                                                      ),
                                                    ]),
                                                  ],
                                                )
                                              },
                                            ),
                                          ]),
                                        ),
                                      ]),
                                    ],
                                  ),
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      prop(
                                        prop(api_bindings, "dependency_5"),
                                        "ScrollArea",
                                      ),
                                      obj([
                                        (
                                          "className",
                                          v("max-h-[300px] rounded-md border"),
                                        ),
                                        (
                                          "children",
                                          invoke(
                                            prop(
                                              prop(api_bindings, "dependency_0"),
                                              "jsx",
                                            ),
                                            [
                                              v("div"),
                                              obj([
                                                ("className", v("p-2")),
                                                (
                                                  "children",
                                                  call(entries_value, "map", [
                                                    v(fn(e : V, i : V) -> V {
                                                      return invoke(
                                                        prop(
                                                          prop(
                                                            api_bindings, "dependency_0",
                                                          ),
                                                          "jsxs",
                                                        ),
                                                        [
                                                          v("div"),
                                                          obj([
                                                            (
                                                              "className",
                                                              v(
                                                                "hover:bg-accent group flex items-center gap-2 rounded-md px-3 py-2 transition-colors",
                                                              ),
                                                            ),
                                                            (
                                                              "children",
                                                              sequence([
                                                                if truthy(
                                                                    v(
                                                                      same(
                                                                        prop(
                                                                          e, "kind",
                                                                        ),
                                                                        v(
                                                                          "directory",
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ) {
                                                                  invoke(
                                                                    prop(
                                                                      prop(
                                                                        api_bindings,
                                                                        "dependency_0",
                                                                      ),
                                                                      "jsx",
                                                                    ),
                                                                    [
                                                                      prop(
                                                                        prop(
                                                                          api_bindings,
                                                                          "dependency_1",
                                                                        ),
                                                                        "FolderIcon",
                                                                      ),
                                                                      obj([
                                                                        (
                                                                          "className",
                                                                          v(
                                                                            "h-4 w-4 shrink-0 text-blue-500",
                                                                          ),
                                                                        ),
                                                                      ]),
                                                                    ],
                                                                  )
                                                                } else {
                                                                  invoke(
                                                                    prop(
                                                                      prop(
                                                                        api_bindings,
                                                                        "dependency_0",
                                                                      ),
                                                                      "jsx",
                                                                    ),
                                                                    [
                                                                      prop(
                                                                        prop(
                                                                          api_bindings,
                                                                          "dependency_1",
                                                                        ),
                                                                        "FileIcon",
                                                                      ),
                                                                      obj([
                                                                        (
                                                                          "className",
                                                                          v(
                                                                            "text-muted-foreground h-4 w-4 shrink-0",
                                                                          ),
                                                                        ),
                                                                      ]),
                                                                    ],
                                                                  )
                                                                },
                                                                invoke(
                                                                  prop(
                                                                    prop(
                                                                      api_bindings,
                                                                      "dependency_0",
                                                                    ),
                                                                    "jsx",
                                                                  ),
                                                                  [
                                                                    v("span"),
                                                                    obj([
                                                                      (
                                                                        "className",
                                                                        v(
                                                                          "truncate font-mono text-sm",
                                                                        ),
                                                                      ),
                                                                      (
                                                                        "children",
                                                                        prop(
                                                                          e, "name",
                                                                        ),
                                                                      ),
                                                                    ]),
                                                                  ],
                                                                ),
                                                              ]),
                                                            ),
                                                          ]),
                                                          i,
                                                        ],
                                                      )
                                                    }),
                                                  ]),
                                                ),
                                              ]),
                                            ],
                                          ),
                                        ),
                                      ]),
                                    ],
                                  ),
                                ]),
                              ),
                            ]),
                          ],
                        ),
                      ),
                      (
                        "errorText",
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn meta_write_to_file(arg_0 : V) -> V {
  let group_4055 : V = arg_0
  let event : V = prop(group_4055, "event")
  let group_4076 : V = event
  let name : V = prop(group_4076, "name")
  let result_value : V = prop(group_4076, "result")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_11"), "Tool"),
    obj([
      ("className", v("")),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
            obj([("type", name), ("state", v("output-available"))]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_11"), "ToolContent"),
            obj([
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolInput"),
                    obj([("input", obj([("path", prop(result_value, "path"))]))]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      (
                        "errorText",
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                      (
                        "output",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            v("div"),
                            obj([
                              ("className", v("p-3")),
                              (
                                "children",
                                sequence([
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsx",
                                    ),
                                    [
                                      v("p"),
                                      obj([
                                        (
                                          "className",
                                          v("text-foreground mb-3 text-base"),
                                        ),
                                        (
                                          "children",
                                          prop(result_value, "message"),
                                        ),
                                      ]),
                                    ],
                                  ),
                                  then_value(prop(result_value, "diff"), () => {
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "jsx",
                                      ),
                                      [
                                        prop(
                                          prop(api_bindings, "dependency_7"),
                                          "CodeBlock",
                                        ),
                                        obj([
                                          ("language", v("diff")),
                                          (
                                            "code",
                                            call(
                                              prop(result_value, "diff"),
                                              "trim",
                                              [],
                                            ),
                                          ),
                                        ]),
                                      ],
                                    )
                                  }),
                                ]),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn command_output_section(arg_0 : V) -> V {
  let group_4924 : V = arg_0
  let title : V = prop(group_4924, "title")
  let icon : V = prop(group_4924, "icon")
  let content : V = prop(group_4924, "content")
  let variant : V = default_value(prop(group_4924, "variant"), () => {
    v("default")
  })
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_0"), "Fragment"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_6"), "Separator"),
            obj([]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            v("div"),
            obj([
              ("className", v("space-y-2")),
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
                    v("div"),
                    obj([
                      (
                        "className",
                        v(
                          "flex items-center gap-2 text-xs " +
                          string(
                            if truthy(v(same(variant, v("error")))) {
                              v("text-destructive")
                            } else {
                              v("text-muted-foreground")
                            },
                          ),
                        ),
                      ),
                      (
                        "children",
                        sequence([
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [icon, obj([("className", v("size-3"))])],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "jsx"),
                            [v("span"), obj([("children", title)])],
                          ),
                        ]),
                      ),
                    ]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_7"), "CodeBlock"),
                    obj([
                      ("className", v("max-h-[300px] overflow-scroll")),
                      ("language", v("plaintext")),
                      ("code", call(content, "trim", [])),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn execute_command(arg_0 : V) -> V {
  let group_5743 : V = arg_0
  let event : V = prop(group_5743, "event")
  let group_5764 : V = event
  let name : V = prop(group_5764, "name")
  let result_value : V = prop(group_5764, "result")
  let group_5798 : V = result_value
  let details : V = opt(group_5798, "1")
  let is_success : V = v(same(prop(details, "status"), v(0)))
  let has_stdout : V = v(
    scalar(call(prop(details, "stdout"), "trim", []), "length") > 0.0,
  )
  let has_stderr : V = v(
    number(opt(optional_method(prop(details, "stderr"), "trim", []), "length")) >
    0.0,
  )
  let has_output : V = fallback(has_stdout, () => has_stderr)
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_11"), "Tool"),
    obj([
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
            obj([("type", name), ("state", v("output-available"))]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            prop(prop(api_bindings, "dependency_11"), "ToolContent"),
            obj([
              (
                "children",
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolInput"),
                    obj([
                      ("input", obj([("command", prop(details, "command"))])),
                    ]),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      (
                        "errorText",
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                      (
                        "output",
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "jsxs"),
                          [
                            v("div"),
                            obj([
                              ("className", v("space-y-3 p-3")),
                              (
                                "children",
                                sequence([
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "jsxs",
                                    ),
                                    [
                                      v("div"),
                                      obj([
                                        (
                                          "className",
                                          v("flex items-center gap-2"),
                                        ),
                                        (
                                          "children",
                                          sequence([
                                            if truthy(is_success) {
                                              invoke(
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_0",
                                                  ),
                                                  "jsx",
                                                ),
                                                [
                                                  prop(
                                                    prop(
                                                      api_bindings, "dependency_1",
                                                    ),
                                                    "CheckCircle2",
                                                  ),
                                                  obj([
                                                    (
                                                      "className",
                                                      v(
                                                        "h-4 w-4 shrink-0 text-green-500",
                                                      ),
                                                    ),
                                                  ]),
                                                ],
                                              )
                                            } else {
                                              invoke(
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_0",
                                                  ),
                                                  "jsx",
                                                ),
                                                [
                                                  prop(
                                                    prop(
                                                      api_bindings, "dependency_1",
                                                    ),
                                                    "XCircle",
                                                  ),
                                                  obj([
                                                    (
                                                      "className",
                                                      v(
                                                        "text-destructive h-4 w-4 shrink-0",
                                                      ),
                                                    ),
                                                  ]),
                                                ],
                                              )
                                            },
                                            invoke(
                                              prop(
                                                prop(
                                                  api_bindings, "dependency_0",
                                                ),
                                                "jsxs",
                                              ),
                                              [
                                                prop(
                                                  prop(
                                                    api_bindings, "dependency_4",
                                                  ),
                                                  "Badge",
                                                ),
                                                obj([
                                                  (
                                                    "variant",
                                                    if truthy(is_success) {
                                                      v("outline")
                                                    } else {
                                                      v("destructive")
                                                    },
                                                  ),
                                                  ("className", v("font-mono")),
                                                  (
                                                    "children",
                                                    sequence([
                                                      v("Exit Code: "),
                                                      prop(details, "status"),
                                                    ]),
                                                  ),
                                                ]),
                                              ],
                                            ),
                                          ]),
                                        ),
                                      ]),
                                    ],
                                  ),
                                  then_value(has_stdout, () => {
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "jsx",
                                      ),
                                      [
                                        v(command_output_section),
                                        obj([
                                          ("title", v("Output")),
                                          (
                                            "icon",
                                            prop(
                                              prop(api_bindings, "dependency_1"),
                                              "Terminal",
                                            ),
                                          ),
                                          ("content", prop(details, "stdout")),
                                        ]),
                                      ],
                                    )
                                  }),
                                  then_value(has_stderr, () => {
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "jsx",
                                      ),
                                      [
                                        v(command_output_section),
                                        obj([
                                          ("title", v("Error Output")),
                                          (
                                            "icon",
                                            prop(
                                              prop(api_bindings, "dependency_1"),
                                              "XCircle",
                                            ),
                                          ),
                                          ("content", prop(details, "stderr")),
                                          ("variant", v("error")),
                                        ]),
                                      ],
                                    )
                                  }),
                                  then_value(
                                    then_value(v(!truthy(has_output)), () =>
                                      is_success),
                                    () => {
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_0"),
                                          "jsx",
                                        ),
                                        [
                                          v("p"),
                                          obj([
                                            (
                                              "className",
                                              v(
                                                "text-muted-foreground text-sm italic",
                                              ),
                                            ),
                                            (
                                              "children",
                                              v(
                                                "Command executed successfully with no output.",
                                              ),
                                            ),
                                          ]),
                                        ],
                                      )
                                    },
                                  ),
                                ]),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn show_post_tool_call(arg_0 : V) -> V {
  let group_7856 : V = arg_0
  let event : V = prop(group_7856, "event")
  let output : V = invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_10"), "Response"),
    obj([
      ("parseIncompleteMarkdown", v(false)),
      (
        "children",
        call(
          sequence([v("````markdown"), prop(event, "text"), v("````")]),
          "join",
          [v("\n")],
        ),
      ),
    ]),
  ])
  if truthy(prop(event, "result")) {
    let variant_code = prop(event, "name")
    if same(variant_code, v("read_file")) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        v(read_file),
        obj([("readFile", event)]),
      ])
    } else if same(variant_code, v("list_files")) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        v(list_files),
        obj([("listFiles", event)]),
      ])
    } else if same(variant_code, v("meta_write_to_file")) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        v(meta_write_to_file),
        obj([("event", event)]),
      ])
    } else if same(variant_code, v("execute_command")) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        v(execute_command),
        obj([("event", event)]),
      ])
    } else if same(variant_code, v("todo")) {
      return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
        prop(prop(api_bindings, "dependency_0"), "Fragment"),
        obj([]),
      ])
    }
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_11"), "Tool"),
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
              obj([
                ("type", prop(event, "name")),
                ("state", v("output-available")),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolContent"),
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      ("output", output),
                      (
                        "errorText",
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  } else if truthy(prop(event, "error")) {
    let error_text : V = coalesce(prop(event, "text"), () => {
      v("Tool call error: <" + string(prop(event, "name")) + ">")
    })
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_11"), "Tool"),
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
              obj([("type", prop(event, "name")), ("state", v("output-error"))]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolContent"),
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      (
                        "output",
                        {
                          v(0) |> ignore
                          undef()
                        },
                      ),
                      ("errorText", error_text),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  } else {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_11"), "Tool"),
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
              obj([
                ("type", prop(event, "name")),
                ("state", v("output-available")),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolContent"),
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolOutput"),
                    obj([
                      ("output", output),
                      (
                        "errorText",
                        v(
                          "Tool call error: <" +
                          string(prop(event, "name")) +
                          ">",
                        ),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  }
}

///|
fn show_assistant_message(arg_0 : V) -> V {
  let group_9584 : V = arg_0
  let event : V = prop(group_9584, "event")
  let content : V = call(prop(event, "content"), "trim", [])
  if truthy(v(same(content, v("")))) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_0"), "Fragment"),
      obj([]),
    ])
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
    prop(prop(api_bindings, "dependency_9"), "Message"),
    obj([
      ("from", v("assistant")),
      (
        "children",
        invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
          prop(prop(api_bindings, "dependency_9"), "MessageContent"),
          obj([
            (
              "children",
              invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                prop(prop(api_bindings, "dependency_10"), "Response"),
                obj([
                  ("parseIncompleteMarkdown", v(false)),
                  ("children", content),
                ]),
              ]),
            ),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn show_pre_tool_call(arg_0 : V) -> V {
  let group_9947 : V = arg_0
  let event : V = prop(group_9947, "event")
  if truthy(
      v(
        same(
          prop(prop(prop(event, "tool_call"), "function"), "name"),
          v("todo"),
        ),
      ),
    ) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      prop(prop(api_bindings, "dependency_0"), "Fragment"),
      obj([]),
    ])
  }
  let group_10068 : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "jsonParseSafe"),
    [prop(prop(prop(event, "tool_call"), "function"), "arguments")],
  )
  let input : V = opt(group_10068, "0")
  let error_value : V = opt(group_10068, "1")
  if truthy(error_value) {
    return absent
  } else {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
      prop(prop(api_bindings, "dependency_11"), "Tool"),
      obj([
        (
          "children",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolHeader"),
              obj([
                (
                  "type",
                  prop(prop(prop(event, "tool_call"), "function"), "name"),
                ),
                ("state", v("input-available")),
              ]),
            ]),
            invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
              prop(prop(api_bindings, "dependency_11"), "ToolContent"),
              obj([
                (
                  "children",
                  invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
                    prop(prop(api_bindings, "dependency_11"), "ToolInput"),
                    obj([("input", input)]),
                  ]),
                ),
              ]),
            ]),
          ]),
        ),
      ]),
    ])
  }
}

///|
fn event_error_fallback(arg_0 : V) -> V {
  let group_10529 : V = arg_0
  let error_value : V = prop(group_10529, "error")
  let event : V = prop(group_10529, "event")
  let message : V = if truthy(
      call(prop(global_value("Error"), "prototype"), "isPrototypeOf", [
        error_value,
      ]),
    ) {
    prop(error_value, "message")
  } else {
    invoke(global_value("String"), [error_value])
  }
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    v("div"),
    obj([
      (
        "className",
        v(
          "border-destructive/50 bg-destructive/10 mb-4 w-full rounded-md border p-3 text-sm",
        ),
      ),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
            v("p"),
            obj([
              ("className", v("text-destructive font-semibold")),
              (
                "children",
                sequence([
                  v("Error rendering event "),
                  prop(prop(event, "desc"), "msg"),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            v("p"),
            obj([
              ("className", v("text-muted-foreground mt-1 text-xs")),
              ("children", message),
            ]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn show_event(arg_0 : V) -> V {
  let group_11056 : V = arg_0
  let event : V = prop(group_11056, "event")
  let variant_code = prop(prop(event, "desc"), "msg")
  if same(variant_code, v("PreToolCall")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v(show_pre_tool_call),
      obj([("event", prop(event, "desc"))]),
    ])
  } else if same(variant_code, v("UserMessage")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v(show_user_message),
      obj([("event", prop(event, "desc"))]),
    ])
  } else if same(variant_code, v("PostToolCall")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v(show_post_tool_call),
      obj([("event", prop(event, "desc"))]),
    ])
  } else if same(variant_code, v("AssistantMessage")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
      v(show_assistant_message),
      obj([("event", prop(event, "desc"))]),
    ])
  } else {
    return absent
  }
  undef()
}

///|
fn events_display(props : V) -> V {
  let group_11587 : V = props
  let events : V = prop(group_11587, "events")
  return invoke(prop(prop(api_bindings, "dependency_0"), "jsxs"), [
    prop(prop(api_bindings, "dependency_8"), "Conversation"),
    obj([
      ("className", v("min-h-0")),
      (
        "children",
        sequence([
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_8"), "ConversationContent"),
            obj([
              ("className", v("mx-auto max-w-4xl overflow-x-hidden")),
              (
                "children",
                call(events, "map", [
                  v(fn(event : V, i : V) -> V {
                    return invoke(
                      prop(prop(api_bindings, "dependency_0"), "jsx"),
                      [
                        prop(
                          prop(api_bindings, "dependency_2"),
                          "ErrorBoundary",
                        ),
                        obj([
                          (
                            "fallbackRender",
                            v(fn(arg_0 : V) -> V {
                              let group_11915 : V = arg_0
                              let error_value : V = prop(group_11915, "error")
                              return invoke(
                                prop(prop(api_bindings, "dependency_0"), "jsx"),
                                [
                                  v(event_error_fallback),
                                  obj([("error", error_value), ("event", event)]),
                                ],
                              )
                            }),
                          ),
                          (
                            "onError",
                            v(fn(error_value : V, error_info : V) -> V {
                              call(global_value("console"), "error", [
                                v("Error rendering " + string(event)),
                                error_value,
                                error_info,
                              ])
                              |> ignore
                              undef()
                            }),
                          ),
                          (
                            "children",
                            invoke(
                              prop(prop(api_bindings, "dependency_0"), "jsx"),
                              [v(show_event), obj([("event", event)])],
                            ),
                          ),
                        ]),
                        i,
                      ],
                    )
                  }),
                ]),
              ),
            ]),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "jsx"), [
            prop(prop(api_bindings, "dependency_8"), "ConversationScrollButton"),
            obj([]),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("EventsDisplay", v(events_display))])
}
