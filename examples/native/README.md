# Native Blood UI in a Rex block

> **An experiment, not the recommended way.** This block sends pictures of the pane, which Rex is
> designed to avoid. Use [`rexkit/`](../../rexkit) for real blocks. [Why](../../docs/native-ui.md).

A block that shows Blood's own widgets, not text cells: a counter, a switch, a text field and a
scrolling list. `main.blood` declares only state, view, messages and actions.
[`rexkit-native/`](../../rexkit-native) is the Rex plugin, with no Lua.

```sh
blood build native.main -o bin/native
```

Add this to Rex's `init.lua`, with the full path to the binary:

```lua
rex.plugin{ name = "blood", command = { "/path/to/examples/native/bin/native" } }
```

Then:

```sh
rex config reload
rex block new dev.rexkit.native.pane
rex block call -b BLOCK add '{"by":5}'
rex block call -b BLOCK list_controls
rex block call -b BLOCK read '{"source":"state"}'
```

Click into the block once so that Rex sends it the size of your screen. How it works, and its
limits: [`docs/native-ui.md`](../../docs/native-ui.md).
