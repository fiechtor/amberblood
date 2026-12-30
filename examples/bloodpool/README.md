# bloodpool

A sample block: an overview of the projects in one folder, with their READMEs, files and Git changes, and pins, statuses and notes of your own. It shows a list and detail, tabs, a file tree, diffs, search, filters, prompts and choice lists, and `read` sources over files and Git. The ideas behind it are in [Building a declarative block](../../docs/declarative-ui.md).

It runs `git`, opens editors and shells, and was written on macOS.

```sh
blood build -o bin/bloodpool
./bin/bloodpool install
rex config reload
rex block new dev.bloodpool.projects.pane
./bin/bloodpool uninstall      # removes what install added; then reload again
```

| Variable | Default | |
|---|---|---|
| `BLOODPOOL_ROOT` | `~/dev` | the folder of projects |
| `BLOODPOOL_DATA` | `~/.local/share/bloodpool` | pins, statuses, notes and the scan cache |
| `BLOODPOOL_EDITOR` | VS Code | the program `e` runs, with the folder |

Plugins get Rex's environment, so set these where the Rex server starts.

| Keys | |
|---|---|
| `↑` `↓` / `j` `k`, `tab` | move, next pane |
| `enter`, `esc` | open, back to the list |
| `1` `2` `3` | Overview, Files, Git |
| `/`, `f` `t` `c`, `x` | search; filter by status, type, category; clear |
| `p` `s` `n` | pin, set status, edit note |
| `b` | pick a branch's log (Git) |
| `e` `o` `r` | editor, shell in the project, rescan |

The same through the API:

```sh
rex block call -b BLOCK ui
rex block call -b BLOCK read '{"source":"uncommitted"}'
rex block call -b BLOCK pin '{"project":"demo","pinned":true}'
rex block call -b BLOCK show '{"project":"demo","tab":"git"}'
```

Anyone who can call the block can read every file in your projects, secrets included.

## Summaries (optional)

Projects show as "Not indexed yet" until `index.json` in the data folder describes them. You can have an agent write it:

```json
{"projects": [{"dir": "demo", "title": "Demo", "summary": "What it is.", "category": "Tools",
  "stack": "Rust", "origin": "mine", "status": "active", "type": "cli"}]}
```
