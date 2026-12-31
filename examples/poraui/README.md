# pi dashboard: an external component library in a Rex block

> **An experiment, not the recommended way.** This block sends pictures of the pane, which Rex is
> designed to avoid. Use [`rexkit/`](../../rexkit) for real blocks. [Why](../../docs/native-ui.md).

Your pi sessions and what they cost, drawn with [PoraUI](https://github.com/Porabuild/PoraUI) (pinned
to `v0.4.0`) inside a Rex block: range tabs, totals, a cost chart, a searchable and sortable table,
and resume.

It is an ordinary Blood UI app. `rexkit_native` puts it in a block, and `package.blood` adds PoraUI
like any Git dependency.

```sh
blood build dashboard.main -o bin/dashboard
```

Add this to Rex's `init.lua`, with the full path to the binary:

```lua
rex.plugin{ name = "dashboard", command = { "/path/to/examples/poraui/bin/dashboard" } }
```

```sh
rex config reload
rex block new dev.rexkit.dashboard.pane
```

Click into the block once so that Rex sends it the size of your screen.

## No UI without an API

A control sends a message, a message that does something becomes a `Command`, and each `Command`
is also a declared action, so a script can do what a person can.

| On screen | Call |
| --- | --- |
| Range tabs | `days {"days":7}` (7, 30, or 0 for all) |
| Search field | `search {"query":"parser"}` |
| Column header | `sort {"column":3}` |
| A table row | `select {"session":"ID"}` |
| Resume | `resume {"session":"ID"}` |
| Refresh | `refresh` |

```sh
rex block call -b BLOCK read '{"source":"sessions"}'
rex block call -b BLOCK days '{"days":7}'
```

`read` returns the rows in the table's order, so nothing has to be read off the picture.
`parity_tests.blood` checks that each command has an action. Scrolling, focus and the chart's hover
change only what is in sight and have no command of their own.

## Limits

- Animations are off: each frame is a still picture.
- Sessions are read when a block is created and on Refresh.
- `PI_SESSIONS` picks another sessions folder. It is read from the Rex server's environment.
- Ranges count days that had a session, not calendar days.
