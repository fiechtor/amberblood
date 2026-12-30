# Building a declarative block

How to write a block that follows rexkit's one rule: **there is no UI without an API.** The [bloodpool sample](../examples/bloodpool/) does everything described here; [pi sessions](../examples/pi-sessions/) is a second one, with a nested list; the [counter](../examples/counter/) is the smallest block that does.

## The idea

You do not draw, and you do not handle keys or clicks. You say two things:

- **what is on screen**, as a `View` your program builds from its state;
- **what can be done**, as a list of `Action`s.

The generated plugin draws the view with Rex's components and turns keys and clicks into actions. A script or an agent calls the same actions by name. A person and an agent therefore go through one code path, and nothing can exist for one of them only.

## What needs an action

| Needs an action | Does not |
| --- | --- |
| Changing data | Scrolling |
| Changing what is shown: selecting, opening, switching tabs, filtering | Moving focus between panes |
| Anything outside the block: opening an editor, asking Rex for a split | The cursor in a list that has no `select` action |

The test: would a script ever need to do it, or to get the same screen? Then it is an action.

## Declaring an action

```blood
rexkit.Action {
    name: "pin",                     // the method, and the event
    title: "Pin",                    // key hint and command palette
    description: "Pin or unpin a project (its id in read projects). Without `pinned` it flips.",
    key: "p",                        // optional
    params: [
        rexkit.Param { name: "project", prompt: "Project folder:" },
        rexkit.Param { name: "pinned", kind: "boolean", optional: true },
    ],
}
```

`kind` is `"string"`, `"integer"` or `"boolean"`. Names are lowercase letters, digits and `_`. Rex and the library take some names (`ui`, `read`, `reset`, `clear`, `title`, `size`, `input`, ...): `serve` refuses a spec that uses one, and says which.

The description is all a caller has. Say where each argument comes from ("its id in read projects"), what leaving one out does, and whether the action replaces or adds.

### Explicit targets

Give an action that changes something the thing it changes, as an argument. Then an agent can pin a project while you read another one:

```sh
rex block call -b BLOCK pin '{"project":"demo","pinned":true}'
```

Keep moving the view to an action of its own, such as bloodpool's `show`. Other actions should leave the screen where it is.

Prefer arguments that say the result (`pinned: true`) over ones that depend on what is there (flip), so that a repeated call does no harm.

### Filling arguments from the screen

A key press or click has no arguments, so the view provides them:

| `View` field | Does |
| --- | --- |
| `context` | Fills an argument, such as the selected project. Method calls get none of this. |
| `choices` | The values to choose from, when they are only known at run time |
| `prefill` | The text a prompt starts with, such as the current note |

Anything required that is still missing is asked for: a choice list if the argument has `choices`, else a text prompt. An optional argument is asked for only with `ask: true`.

A method call is never asked. It passes every required argument or gets an error.

### Actions that do not apply

Every action is always listed, since Rex declares methods once. Name those that cannot run now, with the reason, in `view.unavailable`:

```blood
rexkit.Unavailable { action: "show_diff", reason: "the Git tab is not shown" }
```

Their key hints disappear, `ui` reports the reason, and a call gets it as its error. Only do this for what depends on the screen. An action with an explicit target should check the target in `act` and `cmds.fail` with a reason.

## Binding clicks

The view names the actions that its parts run. There is nothing else to bind:

| Part | Runs |
| --- | --- |
| `List.select` | when the highlight moves |
| `List.activate` | on enter, or a second click |
| `Search.action` | on every change to the field; its key moves to the field |
| `Tabs` | `Tabs.action` with the tab's id, or without it the action named by the id |

A free drawing (`View.canvas`) is for display only.

Say what colors mean, not what they are: `good`, `warn`, `bad`, `muted`, `accent`.

## Reading

`view` shows a screenful. `read` hands out the data behind it, so callers never have to scrape the screen. Declare each kind of record as a `Source`, with its arguments:

```blood
rexkit.Source { name: "diff", description: "one diff's lines: `change` is an id from changes or commits",
    params: [rexkit.Param { name: "project" }, rexkit.Param { name: "change", optional: true }] }
```

Your `read` function returns every matching record as a JSON object; the library filters and pages them.

- Give each record an `id` that stays the same between calls, and that actions accept. A line number is fine for lines, not for items that can be reordered.
- Use `rexkit.quote_json` for every string you put into JSON.
- `cmds.fail` with a reason that says what to do instead. An empty success reads as "there is nothing".
- Mark `optional` honestly: `ui` shows it to callers.

Offer what is on screen as a source of its own, such as `shown` in pi sessions. Otherwise a caller who searched or filtered still gets everything from `read`, and has to repeat your filtering.

## Loading a lot

The program starts afresh for every event, so it cannot keep anything in memory. If reading your data is slow, keep a summary in a file and read again only what changed, as pi sessions does with 300 MB of session files. A method call waits at most 10 seconds.

## Opening a terminal

`cmds.call("session.new_split", ...)` with the flavor `com.superlogical.terminal.shell` opens a pane. In its `options`:

- `cwd` is the folder.
- `command` is a list, such as `["pi","--session",path]`, not one string. Nothing needs shell quoting.
- `"interactive": true` reads `.zshrc` and the like. Without it, a program that they put on the `PATH` is not found.

Build the list yourself, from things you found. Never from a command someone passed in.

## Events

Each action that succeeds is emitted as a Rex event under its name, with the arguments it got. `rex events --json --session SESSION` shows them. You declare nothing extra. Changes made outside the block emit none.

## Safety

`read` hands callers text that other people wrote: files, diffs, commit messages. That text can contain instructions aimed at an agent reading it.

- **No action takes a command to run.** Opening an editor or a shell in a folder is fine; running supplied text is not.
- Check every argument in `act` and `read` against what exists: a known project, a path that stays inside it, an id you listed yourself.
- Never pass a caller's value to a program where it could be read as an option (`--output=...`).
- Think about what `read` exposes. Anyone who can call the block gets it, secrets in files included.

## Testing

Without Rex: `rexkit.handle` takes request lines and returns replies, with no I/O of its own. Send `init`, one `action` (with `"via":"method"`) or `read`, then `view` and `shutdown`. See [`block_tests.blood`](../examples/bloodpool/block_tests.blood), including its tests that arguments cannot escape a project.

In Rex: use a second server, never the one you work in (the commands are in [AGENTS.md](../AGENTS.md#testing-against-rex)).

The test that matters: give a fresh agent only `rex block inspect` and `rex block call`, a copy of real data, and a task a user would do. Ask it to report every point where it had to guess. Each one is a description, a source or an error message to fix.

## Checklist

- [ ] Everything a key or click does is a declared action.
- [ ] Actions that change something name their target.
- [ ] One action moves the view; the others leave it.
- [ ] Each description says where its arguments come from.
- [ ] Everything on screen can be had from `read`, with stable ids.
- [ ] Refusals give a reason.
- [ ] No action runs supplied text, and arguments are checked.
- [ ] An agent managed a real task from `inspect` and `call` alone.
