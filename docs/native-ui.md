# Native Blood UI in a Rex block

`rexkit-native/` runs a Blood UI app as a Rex plugin. An app implements `NativeApp` (state, `draw`,
`on`, `act`, `read`, `load`, `save`), declares a `Creator`, and calls `serve`. `examples/native/` is
the smallest one.

**This is an experiment that goes against how Rex is meant to work.** Rex avoids sending pixels:
a program sends state, and the block is drawn from it. Here every visible change sends a picture of
the whole pane. It is fun that it works, and it lets you use Blood's own widgets and libraries, but
for a real block use [`rexkit/`](../rexkit). The API half is unaffected: `read` and the actions pass
data, not pixels.

**The plugin protocol is undocumented.** It was observed against Rex 1.1.0-preview.4 (api revision
69). Any Rex update can break it.

## What goes over the wire

- **Plugin pipes** (`REX_PLUGIN_PIPES`): one JSON object per line. Handled: `hello`,
  `block.create`, `block.restore`, `block.snapshot`, `block.close`, `block.call`, `block.event`
  (acknowledged; `size_changed` gives the pane's size in cells and pixels), `terminal.open`,
  `terminal.resize`, `ping`, `shutdown`.
- **Data socket**, one per block. The plugin connects, sends `0x01` and the 16 token bytes, then
  plain VT bytes.
- **Input** from Rex on that socket is framed: `[u8 kind][u32 big-endian length][payload]`. Kind 1
  is terminal input (SGR mouse in pixels, keys, text). Other kinds are ignored.
- Each frame is one kitty graphics image, zlib compressed. A frame equal to the last is not sent.

## API

Every block has `list_controls`, `activate`, `focus`, `type`, `key` and `read`, plus the actions the
app declares. `list_controls` comes from the accessibility tree, so what can be clicked can also be
called.

## Limits

- Each render opens a new headless window and sends the whole image. There is no animation.
- At most 15 blocks have their input read.
- Bracketed paste is off, so pasted text arrives as key presses, and a newline presses Enter.
- State is saved when Rex asks for a snapshot. A server that is killed loses later changes.
- Set `REXKIT_NATIVE_DEBUG=1` in the Rex server's environment to log messages and frames.
