# amberblood

[![CI](https://github.com/fiechtor/amberblood/actions/workflows/ci.yml/badge.svg)](https://github.com/fiechtor/amberblood/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Write [Rex](https://www.superlogical.com/rex) blocks in [Blood](https://github.com/anomalyco/blood). Inspired by [RexKit](https://github.com/ZBGC/rexkit), with parts adapted from its `rexkit-block` crate (see `LICENSE`).

A block is a pane in Rex that is not a terminal. This is a community project, made neither by Superlogical nor by the Blood authors. It is early: Blood is pre-alpha, and names here can still change.

Needs Blood 0.0.28 and Rex 1.1.0-preview.2 or later (the version RexKit asks for; tried here with 1.1.0-preview.4). The generated plugin and `install` have been used on macOS only.

## The rule: no UI without an API

Nothing in a block can be operated only by hand. You declare **actions** (a name, typed arguments, a description, maybe a key), and each one is at once a key binding, a command for scripts and agents, and a Rex event when it runs. There is no other way to bind a key or a click.

Every block also has two methods of its own:

| | |
| --- | --- |
| `ui` | What is on screen, every action with its arguments and why it cannot run now, and what `read` accepts |
| `read` | The data behind the screen: records with stable ids, filtered and paged |

```sh
rex block call -b BLOCK read '{"source":"uncommitted"}'
rex block call -b BLOCK pin '{"project":"demo","pinned":true}'
rex events --json        # every action that succeeds, with its arguments
```

This is pre-1.0 and will change when Rex gets a UI system of its own.

## A block

Your program says what is on screen and performs actions; the generated plugin draws it with Rex's components. [`examples/counter/main.blood`](examples/counter/main.blood) is a whole block. [Building a declarative block](docs/declarative-ui.md) says how to design one.

| Example | What it is |
| --- | --- |
| [`examples/counter`](examples/counter/) | The smallest block |
| [`examples/bloodpool`](examples/bloodpool/) | A browser for your projects folder: lists, tabs, a file tree, Git diffs |
| [`examples/pi-sessions`](examples/pi-sessions/) | Your pi sessions and subagents: a nested list, a conversation view, opening panes |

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
blood pkg add github:fiechtor/amberblood@<commit-sha> --path rexkit --caps Env,Fs,Process,Stdio
```

`<commit-sha>` is the full 40-character hash. There are no release tags yet.

## How it works

Rex stops any program that outlives the Lua callback that started it, so the program runs once per event. You give `rexkit.serve` a state and these functions:

| Function | Does |
| --- | --- |
| `load(state, saved, options)` | Restores what `save` returned |
| `view(state) -> View` | Says what is on screen |
| `act(state, name, args, cmds)` | Performs an action; `cmds.reply`, `cmds.fail`, `cmds.call` |
| `read(state, source, args, cmds) -> Vec<str>` | Lists a source's records, each a JSON object with an `id` |
| `save(state) -> str` | Keeps what must survive until the next event |

A `View` is filled with any of: a title, a search field, a list, a heading with facts, tabs, a second list (trees are lists with depth), labelled fields, a plain, Markdown or diff document, and a display-only canvas. The plugin picks the layout and shows one pane at a time when narrow. Colors are by meaning: `good`, `warn`, `bad`, `muted`, `accent`.

On a key press or click, `view.context` fills arguments such as the selected item; anything still missing is asked for with a text prompt or a choice list. A method call gets none of that: it passes every required argument or gets an error. So give actions explicit targets, and keep moving the view to an action of its own.

`cmds.call(method, params_json)` asks Rex to call a server method (`rex api list`). In the params, `rexkit.HERE` as `session_id` means the block's session, and as `anchor_id` the block itself.

## For block authors

- Do not declare an action that takes a command to run. `read` hands agents text from files and diffs that others wrote, and that text can contain instructions aimed at them.
- `read` arguments come from anyone who can reach the block. Check paths, and never pass a value to a program where it could be read as an option.
- `read` shows what is in the files, secrets included, to whoever can call it.

## Not covered

Agent status, messages between blocks, background tasks and the server API crates. There are no timers, and no buttons, tables, progress bars or forms.

## Contributing

`scripts/check.sh` runs everything CI does. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See `LICENSE`.
