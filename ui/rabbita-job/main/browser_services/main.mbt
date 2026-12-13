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
  make,
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  scalar,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
pub fn configure_gateway_transport(base : V) -> V {
  if truthy(v(!truthy(prop(global_value("globalThis"), "__moonclawTransport")))) {
    let original : V = call(prop(global_value("globalThis"), "fetch"), "bind", [
      global_value("globalThis"),
    ])
    let mut gateway : V = v("")
    let mut token : V = v("")
    let mut active : V = absent
    let mut epoch : V = v(0)
    let mut download_epoch : V = v(0)
    let requests : V = make(global_value("Set"), [])
    let cancel : V = v(fn() -> V {
      ({
        let prior = download_epoch
        ({
          download_epoch = combine(download_epoch, v(1))
          download_epoch
        })
        |> ignore
        prior
      })
      |> ignore
      if truthy(active) {
        call(active, "abort", []) |> ignore
      }
      ({
        active = absent
        active
      })
      |> ignore
      undef()
    })
    let invalidate : V = v(fn() -> V {
      ({
        let prior = epoch
        ({
          epoch = combine(epoch, v(1))
          epoch
        })
        |> ignore
        prior
      })
      |> ignore
      invoke(cancel, []) |> ignore
      for request in entries(requests) {
        call(request, "abort", []) |> ignore
      }
      call(requests, "clear", []) |> ignore
      undef()
    })
    let configure : V = v(fn(base : V) -> V {
      let url : V = make(global_value("URL"), [
        base,
        fallback(opt(prop(global_value("globalThis"), "location"), "origin"), () => {
          v("http://localhost")
        }),
      ])
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [v("^https?:$"), v("")]),
                        "test",
                        [prop(url, "protocol")],
                      ),
                    ),
                  ),
                  () => prop(url, "username"),
                ),
                () => prop(url, "password"),
              ),
              () => prop(url, "search"),
            ),
            () => prop(url, "hash"),
          ),
        ) {
        return @host.throw_value(
          make(global_value("Error"), [v("Invalid gateway")]),
        )
      }
      let next : V = call(prop(url, "href"), "replace", [
        make(global_value("RegExp"), [v("\\/$"), v("")]),
        v(""),
      ])
      if truthy(v(!same(next, gateway))) {
        invoke(invalidate, []) |> ignore
        ({
          token = v("")
          token
        })
        |> ignore
        ({
          gateway = next
          gateway
        })
        |> ignore
      }
      undef()
    })
    put(
      global_value("globalThis"),
      "fetch",
      v(fn(input : V, arg_1 : V) -> V {
        let options : V = default_value(arg_1, () => obj([]))
        let url : V = make(global_value("URL"), [
          if truthy(
              fallback(v(same(v(type_name(input)), v("string"))), () => {
                call(prop(global_value("URL"), "prototype"), "isPrototypeOf", [
                  input,
                ])
              }),
            ) {
            input
          } else {
            prop(input, "url")
          },
          fallback(
            opt(prop(global_value("globalThis"), "location"), "origin"),
            () => v("http://localhost"),
          ),
        ])
        if truthy(
            then_value(
              then_value(v(!truthy(prop(url, "username"))), () => {
                v(!truthy(prop(url, "password")))
              }),
              () => {
                call(prop(url, "href"), "startsWith", [
                  combine(gateway, v("/v1/")),
                ])
              },
            ),
          ) {
          let mut headers : V = undef()
          let attempted = wrap_exception(() => {
            ({
              headers = make(global_value("Headers"), [
                fallback(prop(options, "headers"), () => {
                  if truthy(v(same(v(type_name(input)), v("object")))) {
                    prop(input, "headers")
                  } else {
                    undef()
                  }
                }),
              ])
              headers
            })
            |> ignore
            if truthy(token) {
              call(headers, "set", [
                v("Authorization"),
                combine(v("Bearer "), token),
              ])
              |> ignore
            }
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let __value = thrown
              return call(global_value("Promise"), "reject", [
                make(global_value("Error"), [
                  v(
                    "Gateway request could not be prepared. Check gateway access and retry.",
                  ),
                ]),
              ])
            }
          }
          let request : V = make(global_value("AbortController"), [])
          let started : V = epoch
          call(requests, "add", [request]) |> ignore
          let signals : V = call(
            sequence([
              prop(request, "signal"),
              fallback(prop(options, "signal"), () => {
                if truthy(v(same(v(type_name(input)), v("object")))) {
                  prop(input, "signal")
                } else {
                  absent
                }
              }),
            ]),
            "filter",
            [global_value("Boolean")],
          )
          return call(
            call(
              invoke(original, [
                input,
                merge([
                  obj([]),
                  options,
                  obj([
                    ("headers", headers),
                    ("redirect", v("error")),
                    (
                      "signal",
                      call(global_value("AbortSignal"), "any", [signals]),
                    ),
                  ]),
                ]),
              ]),
              "then",
              [
                v(fn(response : V) -> V {
                  call(requests, "delete", [request]) |> ignore
                  if truthy(v(!same(started, epoch))) {
                    return @host.throw_value(
                      make(global_value("Error"), [
                        v("Gateway context changed. Refresh to retry."),
                      ]),
                    )
                  }
                  for
                    method_value in entries(
                      sequence([
                        v("text"),
                        v("json"),
                        v("blob"),
                        v("arrayBuffer"),
                      ]),
                    ) {
                    let read : V = call(
                      lookup(response, method_value),
                      "bind",
                      [response],
                    )
                    put(
                      response,
                      string(method_value),
                      v(fn() -> V {
                        promise(() => {
                          let value : V = wait(() => invoke(read, []))
                          if truthy(v(!same(started, epoch))) {
                            return @host.reject(
                              make(global_value("Error"), [
                                v("Gateway context changed. Refresh to retry."),
                              ]),
                            )
                          }
                          return value
                        })
                      }),
                    )
                    |> ignore
                  }
                  return response
                }),
              ],
            ),
            "catch",
            [
              v(fn(error_value : V) -> V {
                call(requests, "delete", [request]) |> ignore
                return @host.throw_value(error_value)
              }),
            ],
          )
        }
        return invoke(original, [input, options])
      }),
    )
    |> ignore
    let safe_name : V = v(fn(name : V) -> V {
      let leaf : V = call(
        call(
          call(
            call(
              call(
                call(name, "replace", [
                  make(global_value("RegExp"), [v("\\\\"), v("g")]),
                  v("/"),
                ]),
                "split",
                [v("/")],
              ),
              "pop",
              [],
            ),
            "replace",
            [
              make(global_value("RegExp"), [
                v("[\\x00-\\x1f\\x7f<>:\"|?*]"),
                v("g"),
              ]),
              v("_"),
            ],
          ),
          "trim",
          [],
        ),
        "replace",
        [make(global_value("RegExp"), [v("[. ]+$"), v("")]), v("")],
      )
      return if truthy(
          fallback(v(!truthy(leaf)), () => {
            call(
              make(global_value("RegExp"), [
                v("^(con|prn|aux|nul|com[1-9]|lpt[1-9])(?:\\.|$)"),
                v("i"),
              ]),
              "test",
              [leaf],
            )
          }),
        ) {
        v("artifact.bin")
      } else {
        leaf
      }
    })
    put(
      global_value("globalThis"),
      "__moonclawTransport",
      obj([
        ("configure", configure),
        ("cancel", cancel),
        ("epoch", v(fn() -> V { return epoch })),
        ("base", v(fn() -> V { return gateway })),
        ("downloadEpoch", v(fn() -> V { return download_epoch })),
        (
          "setToken",
          v(fn(base : V, value : V) -> V {
            invoke(configure, [base]) |> ignore
            invoke(invalidate, []) |> ignore
            ({
              token = v("")
              token
            })
            |> ignore
            if truthy(
                call(
                  make(global_value("RegExp"), [v("[^\\x20-\\x7e]"), v("")]),
                  "test",
                  [value],
                ),
              ) {
              return v(false)
            }
            let candidate : V = call(value, "trim", [])
            if truthy(
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [
                        v("^[\\x21-\\x7e]+$"),
                        v(""),
                      ]),
                      "test",
                      [candidate],
                    ),
                  ),
                ),
              ) {
              return v(false)
            }
            ({
              token = candidate
              token
            })
            |> ignore
            return v(true)
          }),
        ),
        (
          "clear",
          v(fn() -> V {
            invoke(invalidate, []) |> ignore
            ({
              token = v("")
              token
            })
            |> ignore
            undef()
          }),
        ),
        (
          "download",
          v(fn(base : V, run : V, id : V, arg_3 : V, arg_4 : V) -> V {
            promise(() => {
              let expected : V = default_value(arg_3, () => download_epoch)
              let kind : V = default_value(arg_4, () => v("artifacts"))
              if truthy(
                  then_value(v(!same(kind, v("artifacts"))), () => {
                    v(!same(kind, v("command-outputs")))
                  }),
                ) {
                return @host.checked(() => {
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("ok", v(false)),
                      ("value", v("")),
                      ("error", v("Unknown retained output kind")),
                    ]),
                  ])
                })
              }
              if truthy(v(!same(expected, download_epoch))) {
                return @host.checked(() => {
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("ok", v(false)),
                      ("value", v("")),
                      ("error", v("Download cancelled before it started.")),
                    ]),
                  ])
                })
              }
              @host.checked(() => invoke(configure, [base])) |> ignore
              @host.checked(() => invoke(cancel, [])) |> ignore
              let controller : V = @host.checked(() => {
                make(global_value("AbortController"), [])
              })
              @host.checked(() => {
                active = controller
                active
              })
              |> ignore
              let timeout : V = @host.checked(() => {
                invoke(global_value("setTimeout"), [
                  v(fn() -> V { return call(controller, "abort", []) }),
                  v(60000),
                ])
              })
              let mut object_u_r_l : V = absent
              let finalized = wrap_async(() => {
                let attempted = wrap_async(() => {
                  let url : V = @host.checked(() => {
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              combine(
                                combine(gateway, v("/v1/jobs/runs/")),
                                invoke(global_value("encodeURIComponent"), [run]),
                              ),
                              v("/"),
                            ),
                            kind,
                          ),
                          v("/"),
                        ),
                        invoke(global_value("encodeURIComponent"), [id]),
                      ),
                      v("/download"),
                    )
                  })
                  let response : V = wait(() => {
                    call(global_value("globalThis"), "fetch", [
                      url,
                      obj([
                        ("signal", prop(controller, "signal")),
                        ("redirect", v("error")),
                        ("cache", v("no-store")),
                      ]),
                    ])
                  })
                  if truthy(v(!truthy(prop(response, "ok")))) {
                    let mut message : V = if truthy(
                        v(same(prop(response, "status"), v(401))),
                      ) {
                      v(
                        "Gateway token required or rejected. Enter the token for this gateway and retry.",
                      )
                    } else {
                      v("Download failed. Refresh this run and retry.")
                    }
                    let attempted = wrap_async(() => {
                      let body : V = wait(() => call(response, "json", []))
                      if truthy(
                          then_value(
                            v(!same(prop(response, "status"), v(401))),
                            () => {
                              v(
                                same(
                                  v(
                                    type_name(
                                      opt(prop(body, "error"), "message"),
                                    ),
                                  ),
                                  v("string"),
                                ),
                              )
                            },
                          ),
                        ) {
                        @host.checked(() => {
                          message = prop(prop(body, "error"), "message")
                          message
                        })
                        |> ignore
                      }
                      fallthrough
                    })
                    match attempted {
                      Ok(value) => if !same(value, fallthrough) { return value }
                      Err(thrown) => {
                        let __value = thrown
                      }
                    }
                    return @host.reject(make(global_value("Error"), [message]))
                  }
                  let blob : V = wait(() => call(response, "blob", []))
                  if truthy(
                      fallback(prop(prop(controller, "signal"), "aborted"), () => {
                        v(!same(active, controller))
                      }),
                    ) {
                    return @host.reject(
                      make(global_value("Error"), [
                        v(
                          "Download cancelled. You can retry the same artifact.",
                        ),
                      ]),
                    )
                  }
                  if truthy(v(number(prop(blob, "size")) > 67108864.0)) {
                    return @host.reject(
                      make(global_value("Error"), [
                        v("Artifact exceeds the 64 MiB download limit."),
                      ]),
                    )
                  }
                  let disposition : V = @host.checked(() => {
                    fallback(
                      call(prop(response, "headers"), "get", [
                        v("Content-Disposition"),
                      ]),
                      () => v(""),
                    )
                  })
                  let match_value : V = @host.checked(() => {
                    call(
                      make(global_value("RegExp"), [
                        v("filename\\*=UTF-8''([^;]+)"),
                        v("i"),
                      ]),
                      "exec",
                      [disposition],
                    )
                  })
                  let name : V = @host.checked(() => {
                    invoke(safe_name, [
                      if truthy(match_value) {
                        invoke(global_value("decodeURIComponent"), [
                          lookup(match_value, v(1)),
                        ])
                      } else {
                        v("artifact.bin")
                      },
                    ])
                  })
                  @host.checked(() => {
                    object_u_r_l = call(
                      global_value("URL"),
                      "createObjectURL",
                      [blob],
                    )
                    object_u_r_l
                  })
                  |> ignore
                  let link : V = @host.checked(() => {
                    call(global_value("document"), "createElement", [v("a")])
                  })
                  @host.checked(() => put(link, "href", object_u_r_l)) |> ignore
                  @host.checked(() => put(link, "download", name)) |> ignore
                  @host.checked(() => {
                    call(
                      prop(global_value("document"), "body"),
                      "appendChild",
                      [link],
                    )
                  })
                  |> ignore
                  let attempted = wrap_async(() => {
                    @host.checked(() => call(link, "click", [])) |> ignore
                    fallthrough
                  })
                  @host.checked(() => call(link, "remove", [])) |> ignore
                  match attempted {
                    Ok(value) => if !same(value, fallthrough) { return value }
                    Err(thrown) => return @host.reject(thrown)
                  }
                  let release : V = object_u_r_l
                  @host.checked(() => {
                    object_u_r_l = absent
                    object_u_r_l
                  })
                  |> ignore
                  @host.checked(() => {
                    invoke(global_value("setTimeout"), [
                      v(fn() -> V {
                        return call(global_value("URL"), "revokeObjectURL", [
                          release,
                        ])
                      }),
                      v(30000),
                    ])
                  })
                  |> ignore
                  return @host.checked(() => {
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("ok", v(true)),
                        (
                          "value",
                          combine(v("Download handed to your browser: "), name),
                        ),
                      ]),
                    ])
                  })
                })
                match attempted {
                  Ok(value) => value
                  Err(thrown) => {
                    let error_value = thrown
                    return @host.checked(() => {
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("ok", v(false)),
                          ("value", v("")),
                          (
                            "error",
                            if truthy(
                                prop(prop(controller, "signal"), "aborted"),
                              ) {
                              v(
                                "Download cancelled or timed out. Retry the same artifact; work was not rerun.",
                              )
                            } else {
                              invoke(global_value("String"), [
                                fallback(prop(error_value, "message"), () => {
                                  v("Download failed. Retry the same artifact.")
                                }),
                              ])
                            },
                          ),
                        ]),
                      ])
                    })
                  }
                }
              })
              @host.checked(() => {
                invoke(global_value("clearTimeout"), [timeout])
              })
              |> ignore
              if truthy(object_u_r_l) {
                @host.checked(() => {
                  call(global_value("URL"), "revokeObjectURL", [object_u_r_l])
                })
                |> ignore
              }
              if truthy(v(same(active, controller))) {
                @host.checked(() => {
                  active = absent
                  active
                })
                |> ignore
              }
              match finalized {
                Ok(value) => return value
                Err(thrown) => return @host.reject(thrown)
              }
            })
          }),
        ),
      ]),
    )
    |> ignore
  }
  call(prop(global_value("globalThis"), "__moonclawTransport"), "configure", [
    base,
  ])
  |> ignore
  undef()
}

///|
pub fn browser_copy_text(text : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      wait(() => {
        call(prop(global_value("navigator"), "clipboard"), "writeText", [text])
      })
      |> ignore
      return @host.checked(() => {
        call(global_value("JSON"), "stringify", [
          obj([("ok", v(true)), ("value", v("copied"))]),
        ])
      })
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        return @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            obj([
              ("ok", v(false)),
              ("value", v("")),
              ("error", invoke(global_value("String"), [error_value])),
            ]),
          ])
        })
      }
    }
  })
}

///|
pub fn browser_pick_local_files() -> V {
  promise(() => {
    let read_file : V = v(fn(file : V, source : V) -> V {
      promise(() => {
        let text_like : V = @host.checked(() => {
          fallback(call(prop(file, "type"), "startsWith", [v("text/")]), () => {
            call(
              make(global_value("RegExp"), [
                v(
                  "\\.(md|txt|json|mbt|js|ts|tsx|jsx|css|html|xml|yaml|yml|toml|csv)$",
                ),
                v("i"),
              ]),
              "test",
              [prop(file, "name")],
            )
          })
        })
        let content : V = if truthy(text_like) {
          wait(() => call(file, "text", []))
        } else {
          wait(() => {
            make(global_value("Promise"), [
              v(fn(resolve : V, reject : V) -> V {
                let reader : V = make(global_value("FileReader"), [])
                put(
                  reader,
                  "onerror",
                  v(fn() -> V {
                    return invoke(reject, [
                      coalesce(prop(reader, "error"), () => {
                        make(global_value("Error"), [v("Failed to read file")])
                      }),
                    ])
                  }),
                )
                |> ignore
                put(
                  reader,
                  "onload",
                  v(fn() -> V {
                    return invoke(resolve, [
                      invoke(global_value("String"), [
                        coalesce(prop(reader, "result"), () => v("")),
                      ]),
                    ])
                  }),
                )
                |> ignore
                call(reader, "readAsDataURL", [file]) |> ignore
                undef()
              }),
            ])
          })
        }
        return obj([
          (
            "id",
            v(
              string(source) +
              ":" +
              string(prop(file, "name")) +
              ":" +
              string(prop(file, "size")) +
              ":" +
              string(prop(file, "lastModified")),
            ),
          ),
          ("name", prop(file, "name")),
          (
            "media_type",
            fallback(prop(file, "type"), () => v("application/octet-stream")),
          ),
          ("content", content),
          ("source", source),
        ])
      })
    })
    let attempted = wrap_async(() => {
      let input : V = @host.checked(() => {
        call(global_value("document"), "createElement", [v("input")])
      })
      @host.checked(() => put(input, "type", v("file"))) |> ignore
      @host.checked(() => put(input, "multiple", v(true))) |> ignore
      let files : V = wait(() => {
        make(global_value("Promise"), [
          v(fn(resolve : V) -> V {
            put(
              input,
              "onchange",
              v(fn() -> V {
                return invoke(resolve, [
                  call(global_value("Array"), "from", [
                    fallback(prop(input, "files"), () => sequence([])),
                  ]),
                ])
              }),
            )
            |> ignore
            call(input, "click", []) |> ignore
            undef()
          }),
        ])
      })
      let loaded : V = wait(() => {
        call(global_value("Promise"), "all", [
          call(files, "map", [
            v(fn(file : V) -> V {
              return invoke(read_file, [file, v("picker")])
            }),
          ]),
        ])
      })
      return @host.checked(() => {
        call(global_value("JSON"), "stringify", [
          obj([("ok", v(true)), ("files", loaded)]),
        ])
      })
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        return @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            obj([
              ("ok", v(false)),
              ("files", sequence([])),
              ("error", invoke(global_value("String"), [error_value])),
            ]),
          ])
        })
      }
    }
  })
}

///|
pub fn browser_take_dropped_files() -> V {
  let state : V = put(
    global_value("window"),
    "__moonclawCoworkDropState",
    fallback(prop(global_value("window"), "__moonclawCoworkDropState"), () => {
      obj([("installed", v(false)), ("queue", sequence([]))])
    }),
  )
  let read_file : V = v(fn(file : V, source : V) -> V {
    promise(() => {
      let text_like : V = @host.checked(() => {
        fallback(call(prop(file, "type"), "startsWith", [v("text/")]), () => {
          call(
            make(global_value("RegExp"), [
              v(
                "\\.(md|txt|json|mbt|js|ts|tsx|jsx|css|html|xml|yaml|yml|toml|csv)$",
              ),
              v("i"),
            ]),
            "test",
            [prop(file, "name")],
          )
        })
      })
      let content : V = if truthy(text_like) {
        wait(() => call(file, "text", []))
      } else {
        wait(() => {
          make(global_value("Promise"), [
            v(fn(resolve : V, reject : V) -> V {
              let reader : V = make(global_value("FileReader"), [])
              put(
                reader,
                "onerror",
                v(fn() -> V {
                  return invoke(reject, [
                    coalesce(prop(reader, "error"), () => {
                      make(global_value("Error"), [
                        v("Failed to read dropped file"),
                      ])
                    }),
                  ])
                }),
              )
              |> ignore
              put(
                reader,
                "onload",
                v(fn() -> V {
                  return invoke(resolve, [
                    invoke(global_value("String"), [
                      coalesce(prop(reader, "result"), () => v("")),
                    ]),
                  ])
                }),
              )
              |> ignore
              call(reader, "readAsDataURL", [file]) |> ignore
              undef()
            }),
          ])
        })
      }
      return obj([
        (
          "id",
          v(
            string(source) +
            ":" +
            string(prop(file, "name")) +
            ":" +
            string(prop(file, "size")) +
            ":" +
            string(prop(file, "lastModified")),
          ),
        ),
        ("name", prop(file, "name")),
        (
          "media_type",
          fallback(prop(file, "type"), () => v("application/octet-stream")),
        ),
        ("content", content),
        ("source", source),
      ])
    })
  })
  if truthy(v(!truthy(prop(state, "installed")))) {
    let stop : V = v(fn(event : V) -> V {
      call(event, "preventDefault", []) |> ignore
      call(event, "stopPropagation", []) |> ignore
      undef()
    })
    call(global_value("window"), "addEventListener", [v("dragover"), stop])
    |> ignore
    call(global_value("window"), "addEventListener", [
      v("drop"),
      v(fn(event : V) -> V {
        invoke(stop, [event]) |> ignore
        let files : V = call(global_value("Array"), "from", [
          fallback(opt(prop(event, "dataTransfer"), "files"), () => sequence([])),
        ])
        call(
          call(
            call(global_value("Promise"), "all", [
              call(files, "map", [
                v(fn(file : V) -> V {
                  return invoke(read_file, [file, v("drop")])
                }),
              ]),
            ]),
            "then",
            [
              v(fn(loaded : V) -> V {
                call(
                  prop(state, "queue"),
                  "push",
                  spread([v(call(global_value("Array"), "from", [loaded]))]).cast(),
                )
                |> ignore
                undef()
              }),
            ],
          ),
          "catch",
          [
            v(fn(error_value : V) -> V {
              call(prop(state, "queue"), "push", [
                obj([
                  (
                    "id",
                    v(
                      "drop-error:" +
                      string(call(global_value("Date"), "now", [])),
                    ),
                  ),
                  ("name", v("drop-error.txt")),
                  ("media_type", v("text/plain")),
                  ("content", invoke(global_value("String"), [error_value])),
                  ("source", v("drop")),
                ]),
              ])
              |> ignore
              undef()
            }),
          ],
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
    put(state, "installed", v(true)) |> ignore
  }
  let files : V = call(prop(state, "queue"), "splice", [
    v(0),
    prop(prop(state, "queue"), "length"),
  ])
  return call(global_value("JSON"), "stringify", [
    obj([("ok", v(true)), ("files", files)]),
  ])
}

///|
pub fn browser_download_text(filename : V, content : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let blob : V = @host.checked(() => {
        make(global_value("Blob"), [
          sequence([content]),
          obj([("type", v("text/plain;charset=utf-8"))]),
        ])
      })
      let url : V = @host.checked(() => {
        call(global_value("URL"), "createObjectURL", [blob])
      })
      let link : V = @host.checked(() => {
        call(global_value("document"), "createElement", [v("a")])
      })
      @host.checked(() => put(link, "href", url)) |> ignore
      @host.checked(() => put(link, "download", filename)) |> ignore
      @host.checked(() => {
        call(prop(global_value("document"), "body"), "appendChild", [link])
      })
      |> ignore
      @host.checked(() => call(link, "click", [])) |> ignore
      @host.checked(() => call(link, "remove", [])) |> ignore
      @host.checked(() => call(global_value("URL"), "revokeObjectURL", [url]))
      |> ignore
      return @host.checked(() => {
        call(global_value("JSON"), "stringify", [
          obj([("ok", v(true)), ("value", v("downloaded"))]),
        ])
      })
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        return @host.checked(() => {
          call(global_value("JSON"), "stringify", [
            obj([
              ("ok", v(false)),
              ("value", v("")),
              ("error", invoke(global_value("String"), [error_value])),
            ]),
          ])
        })
      }
    }
  })
}

///|
pub fn browser_read_command_live(
  base : V,
  run : V,
  output : V,
  cursor : V,
) -> V {
  promise(() => {
    let controller : V = @host.checked(() => {
      make(global_value("AbortController"), [])
    })
    let timeout : V = @host.checked(() => {
      invoke(global_value("setTimeout"), [
        v(fn() -> V { return call(controller, "abort", []) }),
        v(10000),
      ])
    })
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        call(base, "replace", [
                          make(global_value("RegExp"), [v("\\/$"), v("")]),
                          v(""),
                        ]),
                        v("/v1/jobs/runs/"),
                      ),
                      invoke(global_value("encodeURIComponent"), [run]),
                    ),
                    v("/command-outputs/"),
                  ),
                  invoke(global_value("encodeURIComponent"), [output]),
                ),
                v("/live/"),
              ),
              invoke(global_value("encodeURIComponent"), [cursor]),
            ),
            obj([
              ("signal", prop(controller, "signal")),
              ("cache", v("no-store")),
              ("redirect", v("error")),
            ]),
          ])
        })
        let reader : V = @host.checked(() => {
          call(prop(response, "body"), "getReader", [])
        })
        let pieces : V = sequence([])
        let mut size : V = v(0)
        let attempted = wrap_async(() => {
          while true {
            let group_11153 : V = wait(() => call(reader, "read", []))
            let done : V = prop(group_11153, "done")
            let value : V = prop(group_11153, "value")
            if truthy(done) {
              break
            }
            @host.checked(() => {
              size = combine(size, prop(value, "length"))
              size
            })
            |> ignore
            if truthy(v(number(size) > 98304.0)) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Live response exceeds its bound"),
                ]),
              )
            }
            @host.checked(() => call(pieces, "push", [value])) |> ignore
          }
          fallthrough
        })
        wait(() => call(reader, "cancel", [])) |> ignore
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        let bytes : V = @host.checked(() => {
          make(global_value("Uint8Array"), [size])
        })
        let mut at : V = v(0)
        for part in entries(pieces) {
          @host.checked(() => call(bytes, "set", [part, at])) |> ignore
          @host.checked(() => {
            at = combine(at, prop(part, "length"))
            at
          })
          |> ignore
        }
        let raw_value : V = @host.checked(() => {
          call(
            make(global_value("TextDecoder"), [
              v("utf-8"),
              obj([("fatal", v(true))]),
            ]),
            "decode",
            [bytes],
          )
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          let mut code : V = v("")
          let attempted = wrap_async(() => {
            @host.checked(() => {
              code = fallback(
                opt(
                  prop(
                    call(global_value("JSON"), "parse", [raw_value]),
                    "error",
                  ),
                  "code",
                ),
                () => v(""),
              )
              code
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let __value = thrown
            }
          }
          let message : V = if truthy(v(same(prop(response, "status"), v(401)))) {
            v(
              "Gateway token required or rejected. Reconnect and resume this cursor.",
            )
          } else if truthy(v(same(code, v("live_output_reader_unconfigured")))) {
            v(
              "The trusted operator has not configured the Fort live-output reader.",
            )
          } else {
            v(
              "Live output is unavailable, expired, or failed verification. Resume after checking the retained stream; work was not rerun.",
            )
          }
          return @host.checked(() => {
            call(global_value("JSON"), "stringify", [obj([("error", message)])])
          })
        }
        return raw_value
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let __value = thrown
          return @host.checked(() => {
            call(global_value("JSON"), "stringify", [
              obj([
                (
                  "error",
                  v(
                    "Live output disconnected or timed out. Resume the saved cursor; this does not change job status.",
                  ),
                ),
              ]),
            ])
          })
        }
      }
    })
    @host.checked(() => invoke(global_value("clearTimeout"), [timeout]))
    |> ignore
    match finalized {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn decode_live_display(content : V, carry : V, terminal : V) -> V {
  let attempted = wrap_exception(() => {
    let raw_value : V = invoke(global_value("atob"), [content])
    let prior : V = invoke(global_value("atob"), [carry])
    if truthy(
        fallback(
          fallback(v(scalar(raw_value, "length") > 65536.0), () => {
            v(scalar(prior, "length") > 3.0)
          }),
          () => v(!same(invoke(global_value("btoa"), [raw_value]), content)),
        ),
      ) {
      return @host.throw_value(
        make(global_value("Error"), [v("Invalid live bytes")]),
      )
    }
    let bytes : V = call(global_value("Uint8Array"), "from", [
      combine(prior, raw_value),
      v(fn(c : V) -> V { return call(c, "charCodeAt", [v(0)]) }),
    ])
    let mut end : V = prop(bytes, "length")
    if truthy(v(!truthy(terminal))) {
      for i = call(global_value("Math"), "max", [
              v(0),
              v(scalar(bytes, "length") - 3.0),
            ])
          truthy(v(number(i) < scalar(bytes, "length")))
          i = v(number(i) + 1.0) {
        let b : V = lookup(bytes, i)
        let need : V = if truthy(
            then_value(v(number(b) >= 194.0), () => v(number(b) <= 223.0)),
          ) {
          v(2)
        } else if truthy(
            then_value(v(number(b) >= 224.0), () => v(number(b) <= 239.0)),
          ) {
          v(3)
        } else if truthy(
            then_value(v(number(b) >= 240.0), () => v(number(b) <= 244.0)),
          ) {
          v(4)
        } else {
          v(0)
        }
        if truthy(
            then_value(
              then_value(need, () => {
                v(scalar(bytes, "length") - number(i) < number(need))
              }),
              () => {
                call(call(bytes, "slice", [combine(i, v(1))]), "every", [
                  v(fn(x : V) -> V {
                    return then_value(v(number(x) >= 128.0), () => {
                      v(number(x) <= 191.0)
                    })
                  }),
                ])
              },
            ),
          ) {
          ({
            end = i
            end
          })
          |> ignore
          break
        }
      }
    }
    let mut text : V = call(
      make(global_value("TextDecoder"), [v("utf-8")]),
      "decode",
      [call(bytes, "slice", [v(0), end])],
    )
    let binary : V = call(
      make(global_value("RegExp"), [
        v("[\\u0000-\\u0008\\u000b-\\u001f\\u007f\\ufffd]"),
        v(""),
      ]),
      "test",
      [text],
    )
    ({
      text = call(text, "replace", [
        make(global_value("RegExp"), [
          v("[\\u0000-\\u0008\\u000b-\\u001f\\u007f]"),
          v("g"),
        ]),
        v(fn(c : V) -> V {
          return combine(
            combine(
              v("[0x"),
              call(
                call(call(c, "charCodeAt", [v(0)]), "toString", [v(16)]),
                "padStart",
                [v(2), v("0")],
              ),
            ),
            v("]"),
          )
        }),
      ])
      text
    })
    |> ignore
    return call(global_value("JSON"), "stringify", [
      obj([
        ("text", text),
        (
          "carry",
          invoke(global_value("btoa"), [
            call(
              global_value("String"),
              "fromCharCode",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(bytes, "slice", [end]),
                  ]),
                ),
              ]).cast(),
            ),
          ]),
        ),
        ("binary", binary),
        ("count", prop(raw_value, "length")),
      ]),
    ])
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      let __value = thrown
      return call(global_value("JSON"), "stringify", [
        obj([("error", v("Invalid live bytes"))]),
      ])
    }
  }
}

///|
pub fn command_live_saved_cursor(base : V, run : V, output : V, value : V) -> V {
  let key : V = combine(
    v("moonclaw.live-cursor.v1:"),
    call(global_value("JSON"), "stringify", [sequence([base, run, output])]),
  )
  let attempted = wrap_exception(() => {
    if truthy(v(!same(value, v("")))) {
      call(global_value("sessionStorage"), "setItem", [key, value]) |> ignore
      return value
    }
    return fallback(call(global_value("sessionStorage"), "getItem", [key]), () => {
      v("")
    })
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      let __value = thrown
      return v("")
    }
  }
}

///|
pub fn browser_inspect_recovery(base : V, token : V, body : V) -> V {
  promise(() => {
    let abort : V = @host.checked(() => {
      make(global_value("AbortController"), [])
    })
    let timer : V = @host.checked(() => {
      invoke(global_value("setTimeout"), [
        v(fn() -> V { return call(abort, "abort", []) }),
        v(15000),
      ])
    })
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            combine(
              call(base, "replace", [
                make(global_value("RegExp"), [v("\\/$"), v("")]),
                v(""),
              ]),
              v("/v1/execution-sandbox/promotion-recovery"),
            ),
            obj([
              ("method", v("POST")),
              (
                "headers",
                obj([
                  ("Content-Type", v("application/json")),
                  ("x-moonclaw-execution-token", token),
                ]),
              ),
              ("body", body),
              ("cache", v("no-store")),
              ("redirect", v("error")),
              ("signal", prop(abort, "signal")),
            ]),
          ])
        })
        let reader : V = @host.checked(() => {
          call(prop(response, "body"), "getReader", [])
        })
        let pieces : V = sequence([])
        let mut size : V = v(0)
        let attempted = wrap_async(() => {
          while true {
            let part : V = wait(() => call(reader, "read", []))
            if truthy(prop(part, "done")) {
              break
            }
            @host.checked(() => {
              size = combine(size, prop(prop(part, "value"), "length"))
              size
            })
            |> ignore
            if truthy(v(number(size) > 16384.0)) {
              return @host.reject(make(global_value("Error"), [v("bound")]))
            }
            @host.checked(() => call(pieces, "push", [prop(part, "value")]))
            |> ignore
          }
          fallthrough
        })
        wait(() => call(reader, "cancel", [])) |> ignore
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => return @host.reject(thrown)
        }
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.checked(() => {
            call(global_value("JSON"), "stringify", [
              obj([
                (
                  "error",
                  v(
                    "Inspection could not be verified. Check access and the exact pending attempt; it remains unresolved.",
                  ),
                ),
              ]),
            ])
          })
        }
        let bytes : V = @host.checked(() => {
          make(global_value("Uint8Array"), [size])
        })
        let mut at : V = v(0)
        for part in entries(pieces) {
          @host.checked(() => call(bytes, "set", [part, at])) |> ignore
          @host.checked(() => {
            at = combine(at, prop(part, "length"))
            at
          })
          |> ignore
        }
        return @host.checked(() => {
          call(
            make(global_value("TextDecoder"), [
              v("utf-8"),
              obj([("fatal", v(true))]),
            ]),
            "decode",
            [bytes],
          )
        })
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let __value = thrown
          return @host.checked(() => {
            call(global_value("JSON"), "stringify", [
              obj([
                (
                  "error",
                  v(
                    "Inspection refresh failed. No current observation is available; the return stays unresolved.",
                  ),
                ),
              ]),
            ])
          })
        }
      }
    })
    @host.checked(() => invoke(global_value("clearTimeout"), [timer])) |> ignore
    match finalized {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn human_revision_save_id() -> V {
  return call(
    call(global_value("Array"), "from", [
      call(prop(global_value("globalThis"), "crypto"), "getRandomValues", [
        make(global_value("Uint8Array"), [v(24)]),
      ]),
      v(fn(byte : V) -> V {
        return call(call(byte, "toString", [v(16)]), "padStart", [v(2), v("0")])
      }),
    ]),
    "join",
    [v("")],
  )
}

///|
pub fn browser_save_human_revision(
  base : V,
  run : V,
  parent : V,
  payload : V,
  ticket : V,
) -> V {
  promise(() => {
    let controller : V = @host.checked(() => {
      make(global_value("AbortController"), [])
    })
    let timer : V = @host.checked(() => {
      invoke(global_value("setTimeout"), [
        v(fn() -> V { return call(controller, "abort", []) }),
        v(60000),
      ])
    })
    let finalized = wrap_async(() => {
      let attempted = wrap_async(() => {
        if truthy(
            @host.checked(() => {
              fallback(
                v(
                  !same(
                    optional_method(
                      prop(global_value("globalThis"), "__moonclawTransport"),
                      "epoch",
                      [],
                    ),
                    ticket,
                  ),
                ),
                () => {
                  v(
                    !same(
                      optional_method(
                        prop(global_value("globalThis"), "__moonclawTransport"),
                        "base",
                        [],
                      ),
                      call(
                        prop(
                          make(global_value("URL"), [
                            base,
                            fallback(
                              opt(
                                prop(global_value("globalThis"), "location"),
                                "origin",
                              ),
                              () => v("http://localhost"),
                            ),
                          ]),
                          "href",
                        ),
                        "replace",
                        [
                          make(global_value("RegExp"), [v("\\/$"), v("")]),
                          v(""),
                        ],
                      ),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v(
                "Gateway context changed. Retry this saved request on its original gateway.",
              ),
            ]),
          )
        }
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            combine(
              combine(
                combine(
                  combine(
                    combine(base, v("/v1/jobs/runs/")),
                    invoke(global_value("encodeURIComponent"), [run]),
                  ),
                  v("/artifacts/"),
                ),
                invoke(global_value("encodeURIComponent"), [parent]),
              ),
              v("/human-revisions"),
            ),
            obj([
              ("method", v("POST")),
              ("headers", obj([("Content-Type", v("application/json"))])),
              ("body", payload),
              ("signal", prop(controller, "signal")),
              ("redirect", v("error")),
              ("cache", v("no-store")),
            ]),
          ])
        })
        let value : V = wait(() => call(response, "json", []))
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.checked(() => {
            call(global_value("JSON"), "stringify", [
              obj([
                (
                  "error",
                  if truthy(v(same(prop(response, "status"), v(401)))) {
                    v(
                      "Gateway token required or rejected. Configure access, then retry the same save.",
                    )
                  } else {
                    fallback(opt(prop(value, "error"), "message"), () => {
                      v("Save failed. Keep your draft and retry the same save.")
                    })
                  },
                ),
              ]),
            ])
          })
        }
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(
                    v(
                      !same(
                        prop(value, "save_id"),
                        prop(
                          call(global_value("JSON"), "parse", [payload]),
                          "save_id",
                        ),
                      ),
                    ),
                    () => {
                      v(
                        !same(
                          opt(prop(value, "artifact"), "artifact_type"),
                          v("human_revision"),
                        ),
                      )
                    },
                  ),
                  () => v(!same(opt(prop(value, "artifact"), "run_id"), run)),
                ),
                () => {
                  v(
                    !same(
                      opt(
                        opt(prop(value, "artifact"), "metadata"),
                        "parent_artifact_id",
                      ),
                      parent,
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v("Save acknowledgement did not match this request."),
            ]),
          )
        }
        return @host.checked(() => {
          call(global_value("JSON"), "stringify", [value])
        })
      })
      match attempted {
        Ok(value) => value
        Err(thrown) => {
          let __value = thrown
          return @host.checked(() => {
            call(global_value("JSON"), "stringify", [
              obj([
                (
                  "error",
                  v(
                    "Save confirmation is unavailable. Keep your draft and retry the same save ID to recover any committed copy.",
                  ),
                ),
              ]),
            ])
          })
        }
      }
    })
    @host.checked(() => invoke(global_value("clearTimeout"), [timer])) |> ignore
    match finalized {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
pub fn browser_download_command_output(
  base : V,
  run : V,
  id : V,
  ticket : V,
) -> V {
  return call(
    prop(global_value("globalThis"), "__moonclawTransport"),
    "download",
    [base, run, id, ticket, v("command-outputs")],
  )
}

///|
pub fn browser_host_gateway_base() -> V {
  let runtime : V = prop(
    global_value("globalThis"),
    "__MOONCLAW_RUNTIME_CONFIG__",
  )
  let meta : V = if truthy(
      v(same(v(type_name(global_value("document"))), v("undefined"))),
    ) {
    absent
  } else {
    call(global_value("document"), "querySelector", [
      v("meta[name=\"moonclaw-gateway-base\"]"),
    ])
  }
  let candidates : V = sequence([
    prop(global_value("globalThis"), "__MOONCLAW_GATEWAY_BASE__"),
    prop(global_value("globalThis"), "__MOONCLAW_RUNTIME_BASE__"),
    opt(runtime, "gatewayBase"),
    opt(runtime, "gateway_base"),
    opt(meta, "content"),
  ])
  let selected : V = call(candidates, "find", [
    v(fn(candidate : V) -> V {
      return then_value(v(same(v(type_name(candidate)), v("string"))), () => {
        v(!same(call(candidate, "trim", []), v("")))
      })
    }),
  ])
  return coalesce(selected, () => v(""))
}

///|
pub fn browser_explicit_gateway_base() -> V {
  let search : V = coalesce(
    opt(prop(global_value("globalThis"), "location"), "search"),
    () => v(""),
  )
  let params : V = make(global_value("URLSearchParams"), [search])
  return coalesce(
    coalesce(call(params, "get", [v("moonclaw_gateway_base")]), () => {
      call(params, "get", [v("gateway_base")])
    }),
    () => v(""),
  )
}

///|
pub fn browser_current_origin() -> V {
  return coalesce(opt(prop(global_value("globalThis"), "location"), "origin"), () => {
    v("")
  })
}
