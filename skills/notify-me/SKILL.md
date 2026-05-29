---
name: notify-me
description: Use this skill when the user asks to be notified, alerted, warned, or told when a task finishes, fails, or needs user attention. Triggers on phrases like "notifícame", "avísame", "dime cuando", "mándame una alerta", "let me know", "notify me", "ping me", or any request to be pinged at a specific moment of the workflow.
---

# Notify Me Skill

Generic, project-agnostic notification skill. Works in any repository as
long as the `agent-notify` CLI is installed and on PATH.

Activate this skill whenever the user asks to be told something at any
moment of the workflow. Example trigger phrases (Spanish + English):

- "notifícame cuando termines"
- "avísame cuando acabes"
- "dime si necesitas algo"
- "mándame una alerta al terminar"
- "notifícame si los tests fallan"
- "avísame cuando hayas hecho el deploy"
- "let me know when you finish"
- "notify me when done"
- "ping me when X is ready"

The local notification command is:

agent-notify

It is normally installed at `~/.local/bin/agent-notify`. If the command is
missing, tell the user to run the installer from the agent-notify repo.

## Rules

When the requested moment is a successful completion, run:

agent-notify done --tool "claude-code" --project "$(basename "$PWD")" --message "<short summary of what was completed>"

When user attention is required (a question, a confirmation, a blocker), run:

agent-notify attention --tool "claude-code" --project "$(basename "$PWD")" --message "<short reason attention is needed>"

When the requested moment is a failure (tests failing, deploy broken, etc.), run:

agent-notify error --tool "claude-code" --project "$(basename "$PWD")" --message "<short error summary>"

For neutral status updates, run:

agent-notify info --tool "claude-code" --project "$(basename "$PWD")" --message "<short status>"

## How to interpret the user's intent

- If the user asks for a notification at a **specific milestone** ("when
  you finish step 3", "when the migration is ready for review", "cuando
  acabes el deploy"), fire `agent-notify` at exactly that moment with a
  message that names the milestone — not at the end of the response.
- If the user asks for notification only on **failure** ("avísame si
  fallan los tests"), only fire on the failure path.
- If the user asks to be told **both ways** ("avísame cuando termines o
  si algo falla"), fire `done` on success and `error` on failure.
- If the user says something like "si necesitas algo me avisas", fire
  `attention` only when you actually need their input — not pre-emptively.

When the user explicitly asks for notification, do not ask for confirmation.
Just use the skill.

## Constraints

- Keep messages short, under 500 characters. The CLI truncates beyond
  that.
- Never include secrets, tokens, credentials, private keys, full env
  vars, or raw logs in notifications. Always summarize.
- The `--project` value should be the current directory's basename, so
  the same skill works across every repo without changes.
- The `--tool` value is always `"claude-code"` when invoked from inside
  Claude Code.

## Examples

User says:
"haz los cambios y notifícame cuando termines"

At the end of the work, run:
agent-notify done --tool "claude-code" --project "$(basename "$PWD")" --message "Cambios completados."

User says:
"si necesitas algo me avisas"

When input is actually needed, run:
agent-notify attention --tool "claude-code" --project "$(basename "$PWD")" --message "Necesito confirmación para continuar con X."

User says:
"ejecuta los tests y dime si fallan"

Only if the tests fail, run:
agent-notify error --tool "claude-code" --project "$(basename "$PWD")" --message "Fallaron los tests. Revisa la salida del CLI."

User says:
"avísame cuando hayas hecho el deploy"

The moment the deploy completes, run:
agent-notify done --tool "claude-code" --project "$(basename "$PWD")" --message "Deploy listo."

User says:
"ping me when the long migration finishes"

When it finishes, run:
agent-notify done --tool "claude-code" --project "$(basename "$PWD")" --message "Migration finished."
