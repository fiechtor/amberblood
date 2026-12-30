# rexkit-blood

Write [Rex](https://www.superlogical.com/rex) blocks in [Blood](https://github.com/anomalyco/blood). A Blood port of the core of [RexKit](https://github.com/ZBGC/rexkit)'s `rexkit-block` crate (see `LICENSE`).

Needs Rex 1.1.0-preview.2 or later and Blood 0.0.28.

## A block

```blood
namespace counter

struct Counter { n: u64 = 0 }

fn draw(c: Counter, mut f: rexkit.Frame) {
    f.print(2, 2, "Count: ${c.n}", rexkit.Style { bold: true })
}

fn on(mut c: Counter, move e: rexkit.Event, mut cmds: rexkit.Cmds) {
    match move e {
        .Init { state, .. } => c.n = std.num.parse_u64(state) ?? 0
        .KeyPress(k) => if k.key == "space" { c.n += 1 }
        _ => {}
    }
}

fn save(c: Counter) -> str { "${c.n}" }

pub fn main() -> u8 needs { std.sys.Stdio, std.sys.Env, std.sys.Fs, std.sys.Process } {
    let spec = rexkit.Spec { flavor: "dev.example.counter.pane", plugin: "counter", title: "Counter", description: "Counts" }
    rexkit.serve(spec, Counter {}, draw, on, save)
}
```

```sh
blood build -o bin/counter
./bin/counter install       # writes the plugin and loads it from Rex's init.lua
rex config reload
rex block new dev.example.counter.pane
```

## How it works

Rex stops any program that outlives the Lua callback that started it, so the program runs once per event: `Event.Init` with the saved state, the event, `draw`, then `save`. Keep anything that must survive in the saved string, or in a file.

| Piece | Where |
| --- | --- |
| `Spec`, `Event`, `Cmds` | `src/lib.blood` |
| `Frame`, `Style`, `fit`, `pad`, `wrap`, `scroll_to` | `src/frame.blood` |
| `serve`, and `handle` for testing without I/O | `src/serve.blood` |
| Lua generator and installer | `src/lua.blood` |

`cmds.call(method, params_json)` asks Rex to call a server method after the event (`rex api list`). In the params, `rexkit.HERE` as `session_id` means the block's session, and as `anchor_id` the block itself.

## Not ported

Agent status, messages between blocks, background tasks, widgets, canvases, and the server API crates.

## Test

```sh
blood test
```

## License

MIT. See `LICENSE`.
