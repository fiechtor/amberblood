# rexkit-blood

Write [Rex](https://www.superlogical.com/rex) blocks in [Blood](https://github.com/anomalyco/blood). A Blood port of the core of [RexKit](https://github.com/ZBGC/rexkit)'s `rexkit-block` crate (see `LICENSE`).

Needs Rex 1.1.0-preview.2 or later and Blood 0.0.28.

## A block

[`examples/counter/main.blood`](examples/counter/main.blood) is a whole block in under 60 lines: saved state, keys, the mouse and a method.

```sh
cd examples/counter
blood build -o bin/counter
./bin/counter install       # writes the plugin and loads it from Rex's init.lua
rex config reload
rex block new dev.rexkit.counter.pane
./bin/counter uninstall     # removes what install added; then reload again
```

For your own block, depend on the library with `Dep { name: "rexkit", source: .Path { path: "..." } }` in a Blood workspace that lists both.

## How it works

Rex stops any program that outlives the Lua callback that started it, so the program runs once per event: `Event.Init` with the saved state, the event, `draw`, then `save`. Keep anything that must survive in the saved string, or in a file.

| Piece | Where |
| --- | --- |
| `Spec`, `Event`, `Cmds` | `src/lib.blood` |
| `Frame`, `Style`, `fit`, `pad`, `wrap`, `scroll_to` | `src/frame.blood` |
| `serve`, and `handle` for testing without I/O | `src/serve.blood` |
| Lua generator and installer | `src/lua.blood` |
| `ListView`, `TextInput`, and `Frame` helpers: `list`, `text_view`, `input`, `hints`, `bar`, `boxed` | `src/widgets.blood` |

`cmds.call(method, params_json)` asks Rex to call a server method after the event (`rex api list`). In the params, `rexkit.HERE` as `session_id` means the block's session, and as `anchor_id` the block itself.

## Widgets

`ListView` and `TextInput` derive `std.Json`, so keep them in your saved state. Give them events in `on` and draw them in `draw`:

```blood
.KeyPress(k) => { let _ = list.key(k, rows.len(), height) }
.Click(m) => { let _ = list.mouse(m, top, rows.len(), height) }
```

```blood
f.list(1, top, width, height, rows, list, rexkit.Style {}, rexkit.Style { bg: "#3a2a31" })
```

## Not ported

Agent status, messages between blocks, background tasks, canvases, and the server API crates.

## Test

```sh
blood test
```

## License

MIT. See `LICENSE`.
