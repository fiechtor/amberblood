# pi sessions

A block that lists your [pi](https://github.com/badlogic/pi-mono) sessions: newest first, pi-subagents children under their parents, with each session's working folder, model, size, cost and conversation.

```sh
blood build -o bin/pisessions
./bin/pisessions install          # then `rex config reload`
rex block new dev.rexkit.pisessions.pane
```

Keys: `/` search, `d` one folder, `s` show or hide subagents, `enter` or `o` resume in pi, `t` shell in the folder, `r` read everything again.

Scripts and agents can do the same:

```sh
rex block call -b BLOCK read '{"source":"shown"}'      # what the list shows now
rex block call -b BLOCK read '{"source":"sessions"}'   # every session and subagent
rex block call -b BLOCK read '{"source":"messages","session":"ID"}'
rex block call -b BLOCK search '{"text":"login"}'
```

It reads `~/.pi/agent/sessions` (or `PI_SESSIONS`) and never writes there. Summaries are cached in `~/.local/share/pi-sessions` (or `PI_SESSIONS_DATA`). ● marks a session written to in the last two minutes, which is not proof that pi is still running it.
