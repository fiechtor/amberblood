# rexkit-blood

A Blood library (package name `rexkit`, one flat `namespace rexkit`) for writing Rex terminal blocks. It ports the core of the `rexkit-block` crate from [RexKit](https://github.com/ZBGC/rexkit). Keep the MIT notice in `LICENSE`.

## Commands

```sh
export PATH="$HOME/.blood/bin:$PATH"   # if `blood` is not found
blood check --all-errors
blood test
blood lint .
scripts/check.sh      # what CI runs: check, test, lint (the library and the counter only), build the examples, try the counter
```

Blood is pre-alpha and changes often, so check its own docs rather than memory: `blood guide`, `blood guide list`, `blood map --sig 'std.*'`, `blood show --docs <name>`. Written against Blood 0.0.28 and Rex 1.1.0-preview.4.

## Layout

| File | Holds |
| --- | --- |
| `rexkit/lib.blood` | `Spec`, `Action`, `Param`, `Source`, `Args`, `Cmds` |
| `rexkit/view.blood` | `View` and its parts: what an app says is on screen |
| `rexkit/check.blood` | What makes a spec invalid, including the method names Rex takes |
| `rexkit/serve.blood` | The JSON-lines protocol (`handle`) and the command line (`serve`) |
| `rexkit/lua.blood` | The generated `init.lua` and `block.lua` (the renderer), `install` and `uninstall` |
| `rexkit/frame.blood` | `Frame` and `DrawOp` for the display-only canvas, and text helpers |
| `rexkit/*_tests.blood` | Tests |
| `rexkit-native/` | Package `rexkit_native`: a Rex plugin that draws native Blood UI as images. See `docs/native-ui.md`. |
| `examples/native/` | The example for `rexkit-native` |
| `examples/counter/` | The smallest block, as its own package (listed in `workspace.blood`) |
| `examples/bloodpool/` | A larger block: a projects browser over files and Git |
| `examples/pi-sessions/` | pi sessions and their subagents. Test with made-up sessions: real ones never go in the repo |
| `docs/declarative-ui.md` | How block authors follow the rule below. Keep it true when the API changes. |

The library is the package in `rexkit/`, not the repository root, so that others can depend on it over Git with `--path rexkit`: Blood refuses to export or load a package with a symlink in it, and `CLAUDE.md` at the root is a symlink to this file. Keep symlinks out of `rexkit/` and `examples/`.

`workspace.blood` pins the Blood version, and `.github/workflows/ci.yml` installs the same one. Change both together.

## The model

Rex stops any program that outlives the Lua callback that started it. So a block's program runs once per event: Lua sends `init` (saved state), at most one `action`, `ui` or `read`, then `view` (not after `read`) and `shutdown`, and reads one reply line for each.

- Nothing survives in memory. State is the string `save` returns, or a file the block writes.
- `handle` does no I/O, so test behavior by giving it request lines.
- `serve` accepts closures that use effects (files, processes) without naming them in its signature.
- State crosses Lua wrapped as `{"json": "..."}`, because Lua cannot tell `[]` from `{}`. Empty lists in replies are restored by name (`LISTS` in the Lua).
- Cursor, focus, scrolling, the search field and the choice list live in Lua's `block.cache`: pure viewing needs no action.

## Rules

- No UI without an API: a key or click that changes data, what is shown or the outside world must run a declared action. Do not add another way to bind input.
- No action takes a command to run.
- Give methods no `keys`: Rex's method keys take the key even while the user is typing. The `key` handler matches them.
- Prompts and the choice list appear only for keys and clicks. A method that prompted would hang the caller.
- `block.lua` and `init.lua` are string templates with `@NAME@` placeholders. Replace `@ACTIONS@`, `@EVENTS@` and `@METHODS@` last, and add new placeholders to the leftover test.
- Every string put into Lua goes through `quote_lua`, and into JSON through `quote_json`.
- Replies pass through `scrub`, so file contents cannot send escape sequences.
- `install` edits the user's Rex `init.lua`. It may only append, and must leave a file it cannot read as it is.
- A change to the protocol needs both sides: `rexkit/serve.blood` and the Lua in `rexkit/lua.blood`.
- `uninstall` removes only the exact line `install` appends and files that start with the generated header. If anything else still loads the plugin, it changes nothing.
- Rex limits: a method call waits at most 10 seconds, plugins get only the system `PATH`, blocks have `input` but no `pick` prompt, and `text_view` takes no styles (so the Lua draws documents).

## Testing against Rex

Do not test in the Rex you work in. Run a second server with its own config, and keep the socket path under 100 bytes.

```sh
T=$(mktemp -d /tmp/rk.XXXXXX); : > $T/init.lua
(cd examples/counter && blood build -o bin/counter)
./examples/counter/bin/counter install $T
rex server run --listen unix://$T/s --state-dir $T/state --restore=false --config $T/init.lua   # in another terminal
export REX_SERVER=unix://$T/s; unset REX_BLOCK REX_SESSION
S=$(rex new test); B=$(rex block new -s $S dev.rexkit.counter.pane)
rex block call -b $B resize '{"columns":120,"rows":28}'
rex send-key -b $B space
rex capture -b $B --trim
```

A server started from your shell inherits its `PATH`, unlike the one you use every day. When a block starts programs, test with a bare environment: `env -i HOME="$HOME" SHELL="$SHELL" PATH=/usr/bin:/bin "$(command -v rex)" server run ...`.

A blank capture right after `block new` usually means nothing has drawn yet: resize and press a key. The server's output says why a plugin did not load. Injected `block.event` mouse coordinates are 0-based, while blocks get 1-based cells.

## Gaps

- Not ported: agent status, messages between blocks, background tasks, the server API crates.
- No timers or focus events. Paste goes to the search field only.
- A change made outside the block (a new commit, the app's window) emits no event.
