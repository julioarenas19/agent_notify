# agent-notify Claude Code plugin

Local + optional ntfy notifications for Claude Code. Self-contained: ships
its own scripts under `bin/`, hooks under `hooks/`, and skills under
`skills/`. Conforms to the canonical layout in Anthropic's
[plugin docs](https://code.claude.com/docs/en/plugins).

## What you get

- **Hooks** on `Notification` and `Stop` that read Claude Code's JSON
  payload and notify with the **real** prompt text (Notification) or a
  snippet of the **last assistant message** (Stop).
- **Skill `notify-me`** (model-invoked) that triggers on "notifícame
  cuando…", "avísame…", "let me know…", etc., firing a notification at
  the exact semantic moment.
- **Slash command `/agent-notify:notify [event] <message>`**
  (user-invoked-only skill) for ad-hoc pings.

## Layout

```
plugin/
├── .claude-plugin/
│   └── plugin.json
├── bin/
│   ├── agent-notify              # auto-added to Bash PATH while enabled
│   └── agent-notify-claude-hook
├── hooks/
│   └── hooks.json
├── skills/
│   ├── notify-me/
│   │   └── SKILL.md              # model-invoked
│   └── notify/
│       └── SKILL.md              # user-invoked-only (slash command)
└── README.md
```

`bin/` is a special directory: Claude Code adds it to the Bash tool's
`PATH` automatically while the plugin is enabled, so hooks and skills can
call `agent-notify` and `agent-notify-claude-hook` directly without any
PATH setup.

## Test locally

```bash
claude --plugin-dir /Volumes/Datos/Trabajo/Proyectos/Datamart/Proyects/Otros/agent_notify/plugin
```

Inside the session:

```
/agent-notify:notify info hola
```

Or just say *"notifícame cuando termines"* and the `notify-me` skill will
fire at the right moment.

After editing the plugin, run `/reload-plugins` (no restart needed).

## Install permanently (via marketplace)

From the parent repo (`agent_notify`):

```
/plugin marketplace add /Volumes/Datos/Trabajo/Proyectos/Datamart/Proyects/Otros/agent_notify
/plugin install agent-notify@<marketplace-name>
```

You need a `.claude-plugin/marketplace.json` at the repo root that lists
this plugin. See Anthropic's
[create a plugin marketplace docs](https://code.claude.com/docs/en/plugin-marketplaces).

## Config

Reuses `~/.agent-notify/config.env` for ntfy + sound options. See
`config.example.env` in the parent repo. The plugin does not require any
env file to exist — defaults are applied when missing.

## Stop event noise

Claude Code fires `Stop` at the end of **every turn**, not only when the
whole task is done. The hook wrapper enriches the message with the last
assistant snippet, but it will still fire multiple times in a multi-turn
conversation. If you find that noisy, remove the `Stop` block from
`hooks/hooks.json` and rely on the `notify-me` skill instead — say
"notifícame cuando termines" and Claude will fire one notification at the
right semantic moment.

## Disable per project

Plugins are global once enabled. To silence notifications in a particular
repo, disable the plugin for that workspace via `/plugin` or set
`disabledPlugins` in `.claude/settings.local.json`.

## Publishing checklist

`bin/agent-notify` and `bin/agent-notify-claude-hook` are **relative
symlinks** into `../../bin/` of the parent repo. This works for local
`--plugin-dir` install. Before distributing via a marketplace:

1. Replace the symlinks with file copies:
   ```bash
   rm plugin/bin/agent-notify plugin/bin/agent-notify-claude-hook
   cp bin/agent-notify             plugin/bin/agent-notify
   cp bin/agent-notify-claude-hook plugin/bin/agent-notify-claude-hook
   chmod +x plugin/bin/*
   ```
2. Bump `version` in `.claude-plugin/plugin.json`.
3. Tag the repo.
4. Add an entry to your marketplace's `marketplace.json` pointing to the
   tag's SHA, or open a PR to `anthropics/claude-plugins-community` to
   submit it to the public community marketplace.

Run `claude plugin validate ./plugin` before submitting — it runs the
same checks the marketplace review pipeline uses.
