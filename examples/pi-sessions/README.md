# pi sessions

A Rex block that lists your [pi](https://github.com/badlogic/pi-mono) sessions, with the subagents of [pi-subagents](https://www.npmjs.com/package/pi-subagents) nested under the session that started them.

## Install

Needs Blood, Rex and `pi` (see the [root README](../../README.md) for versions). Tried on macOS only.

```sh
cd examples/pi-sessions
blood build -o bin/pisessions
./bin/pisessions install          # writes ~/.config/rex/pisessions and adds a line to init.lua
rex config reload
rex block new dev.rexkit.pisessions.pane
```

The plugin runs the program from where you built it. If you move or delete this folder, build and install again. A new build at the same place is used by open blocks straight away; reopen a block when its methods have changed.

`./bin/pisessions uninstall` removes what `install` added. It leaves the cache.

## What you see

On the left, sessions with the most recently written first; a parent counts as recent when one of its subagents is. ● marks a file written in the last two minutes, which does not prove pi is still running it.

On the right, the selected session's title, model, number of messages, cost as pi recorded it, working folder, start time, id and the end of its conversation (600 lines, long lines cut).

A session is titled by its name, else by its first message.

The list needs room. `rex block zoom BLOCK` gives it the whole tab.

## Keys and methods

Every key is also a method (see [the rule](../../docs/declarative-ui.md)).

| Key | Method | Arguments | Does |
| --- | --- | --- | --- |
| move | `select` | `session` | Shows one session |
| `/` | `search` | `text` | Matches title, first message, folder and model, not the whole conversation. Empty lists all |
| `d` | `filter_dir` | `dir` | One working folder, as shown (`~/...`); `all` lists every folder |
| `s` | `subagents` | `shown` | Shows or hides subagents |
| `enter`, `o`, second click | `resume` | `session` | Opens `pi --session <file>` in the session's folder, below the block |
| `t` | `shell` | `session` | Opens a shell in that folder |
| `r` | `rescan` | | Reads every file again |

Do not resume a session that another pi is still writing to.

`resume` starts pi through an interactive shell, because `pi` and Node are often put on the `PATH` by `.zshrc` or the like.

## Reading

```sh
rex block call -b BLOCK read '{"source":"shown"}'                        # what the list shows, in its order
rex block call -b BLOCK read '{"source":"sessions","workdir":"~/app"}'    # all, or one folder
rex block call -b BLOCK read '{"source":"messages","session":"ID"}'       # one conversation as lines
rex block call -b BLOCK read '{"source":"shown","filter":"review","limit":5}'
```

A session record has `id`, `title`, `workdir`, `model`, `started`, `last_active`, `messages`, `cost_usd`, `parent` (the parent's `id`, empty for a session of its own) and `file`. A message line has `id` and `text`.

These hold what was said and done in your sessions, including anything secret that was printed. Whoever can call the block can read it.

## Files

| | Default | Override |
| --- | --- | --- |
| Sessions, only read | `~/.pi/agent/sessions` | `PI_SESSIONS` |
| Summary cache | `~/.local/share/pi-sessions/cache.json` | `PI_SESSIONS_DATA` |

The cache holds each session's name, first message, folder and totals. A file is read again when its size or time changes.

The overrides are read from the program's environment, which is Rex's, not your shell's.

pi's layout, as this reads it:

```text
<sessions>/<folder>/<time>_<id>.jsonl                             a session
<sessions>/<folder>/<time>_<id>/<run>/run-<n>/session.jsonl       its subagents
```

## On other machines

The block's program runs on the machine of the Rex server it is installed in, and shows that machine's sessions. From another machine, add this one as a host (`rex hosts add`) and open the block on it (`rex -S HOST block new ...`). This has not been tried. To browse another machine's sessions, build and install there.

## Code

| File | Holds |
| --- | --- |
| `../pi-scan/sessions.blood` | Finding and reading pi's files (shared with the dashboard) |
| `block.blood` | What is on screen, the actions, the sources |
| `block_tests.blood` | Tests, on made-up sessions only |
