# Native Blood UI in a Rex block (prototype)

A block that shows Blood's own widgets, not text cells. The program is the Rex plugin itself, with no
Lua: it talks to Rex over the plugin pipes, renders a window that is never shown, and sends the
pixels to the block as a kitty graphics image.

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
rex block call -b BLOCK add     # or flip
```

Click into the block once so that Rex sends it the size of your screen.

## Limits

- The plugin protocol is undocumented and was captured from Rex 1.1.0-preview.4. An update can break it.
- All blocks share one state.
- The UI is rebuilt for every frame, so focus, hover and animation are lost.
- Only left clicks are handled: no hover, scrolling or typing.
- Every frame is sent whole and uncompressed.
- Messages are read by string search, not by a JSON parser.
