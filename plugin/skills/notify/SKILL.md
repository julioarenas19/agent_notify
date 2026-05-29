---
name: notify
description: Send an ad-hoc notification via agent-notify. User-invoked only (slash command).
argument-hint: '[done|attention|error|info] <message>'
disable-model-invocation: true
allowed-tools: [Bash]
---

# /notify — manual notification

Send a notification using the `agent-notify` CLI shipped with this plugin.
The plugin's `bin/` directory is automatically on the Bash tool's `PATH`
while the plugin is enabled.

Raw slash-command arguments:
`$ARGUMENTS`

## How to parse the arguments

1. The first token, if it matches `done`, `attention`, `error`, or `info`,
   is the event type. Anything else (or missing) means the event is `info`.
2. The rest of the arguments is the message. If empty, use a sensible
   default like "Manual notification from /notify".
3. The project name is `$(basename "$PWD")`.

## How to invoke

Run via the Bash tool, do not explain the command to the user beforehand:

```bash
agent-notify <event> --tool "claude-code" --project "$(basename "$PWD")" --message "[<project>] <message>"
```

After the command succeeds, reply with one short line confirming what was
sent (event + message), nothing else.

## Examples

User runs: `/agent-notify:notify done deploy listo`
You run:   `agent-notify done --tool claude-code --project "$(basename "$PWD")" --message "[<project>] deploy listo"`

User runs: `/agent-notify:notify probando`
You run:   `agent-notify info --tool claude-code --project "$(basename "$PWD")" --message "[<project>] probando"`

User runs: `/agent-notify:notify error tests fallaron en module X`
You run:   `agent-notify error --tool claude-code --project "$(basename "$PWD")" --message "[<project>] tests fallaron en module X"`
