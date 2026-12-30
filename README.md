# rexkit-blood

[![CI](https://github.com/fiechtor/rexkit-blood/actions/workflows/ci.yml/badge.svg)](https://github.com/fiechtor/rexkit-blood/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Write [Rex](https://www.superlogical.com/rex) blocks in [Blood](https://github.com/anomalyco/blood). A Blood port of the core of [RexKit](https://github.com/ZBGC/rexkit)'s `rexkit-block` crate (see `LICENSE`).

A block is a pane in Rex that is not a terminal. This is a community project, made neither by Superlogical nor by the Blood authors. It is early: Blood is pre-alpha, and names here can still change.

Needs Blood 0.0.28 and Rex 1.1.0-preview.2 or later (the version RexKit asks for; tried here with 1.1.0-preview.4). The generated plugin and `install` have been used on macOS only.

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

## Use it in your own block

In your package, add the library at a commit. It runs programs, reads and writes files and the environment, and uses standard input and output, so Blood asks you to grant those:

```sh
blood pkg add github:fiechtor/rexkit-blood@<commit-sha> --path rexkit --caps Env,Fs,Process,Stdio
```

`<commit-sha>` is the full 40-character hash. There are no release tags yet.

## How it works

Rex stops any program that outlives the Lua callback that started it, so the program runs once per event: `Event.Init` with the saved state, the event, `draw`, then `save`. Keep anything that must survive in the saved string, or in a file.

| Piece | Where |
| --- | --- |
| `Spec`, `Event`, `Cmds` | `rexkit/lib.blood` |
| `Frame`, `Style`, `fit`, `pad`, `wrap`, `scroll_to` | `rexkit/frame.blood` |
| `serve`, and `handle` for testing without I/O | `rexkit/serve.blood` |
| Lua generator and installer | `rexkit/lua.blood` |
| `ListView`, `TextInput`, and `Frame` helpers: `list`, `text_view`, `input`, `hints`, `bar`, `boxed` | `rexkit/widgets.blood` |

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

## Contributing

`scripts/check.sh` runs everything CI does. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See `LICENSE`.
