# agent-notify

Notificaciones locales (macOS) y opcionales por móvil (vía [ntfy](https://ntfy.sh/))
para [Claude Code](https://docs.anthropic.com/claude/code) y cualquier otra CLI o
agente que pueda ejecutar un comando shell.

- Sin servidor, sin daemon, sin base de datos.
- Una sola dependencia *opcional* (`terminal-notifier`) que el `install.sh`
  te ofrece instalar.
- Funciona como CLI suelta **o** como plugin nativo de Claude Code.

---

## Índice

1. [Qué problema resuelve](#qué-problema-resuelve)
2. [Dos formas de usarlo](#dos-formas-de-usarlo)
3. [Instalación rápida](#instalación-rápida)
4. [Qué hace `install.sh`](#qué-hace-installsh)
5. [Uso del CLI](#uso-del-cli)
6. [Uso con Claude Code (plugin)](#uso-con-claude-code-plugin)
7. [Uso con Claude Code (sin plugin)](#uso-con-claude-code-sin-plugin)
8. [Notificaciones al móvil con ntfy](#notificaciones-al-móvil-con-ntfy)
9. [Seguridad](#seguridad)
10. [Limitaciones](#limitaciones)
11. [Contribuir / publicar](#contribuir--publicar)

---

## Qué problema resuelve

Los agentes (Claude Code, Cursor, Codex, scripts largos) tardan. No queremos
quedarnos mirando la terminal. `agent-notify` es un comando muy pequeño que
sirve para tres cosas:

1. Avisarte cuando un agente **termina** una tarea.
2. Avisarte cuando un agente **necesita tu atención** (permiso, pregunta).
3. Avisarte cuando un agente **falla**.

Así es como se ven las notificaciones en el centro de notificaciones de macOS
— cada una muestra el `[proyecto]` para que sepas de inmediato cuál de tus
agentes pide algo:

![Notificaciones de agent-notify en macOS](docs/images/notifications.png)

Cualquier hook o script puede invocarlo así:

```bash
agent-notify done      --tool claude-code --project dm-kaido --message "Listo"
agent-notify attention --tool claude-code --project dm-kaido --message "Necesito permiso"
agent-notify error     --tool cursor      --project api      --message "Tests rojos"
agent-notify info      --message "Hola"
```

---

## Dos formas de usarlo

Elige según para qué lo necesites:

| Opción | Para qué sirve | Cómo se instala |
|---|---|---|
| **A. Plugin de Claude Code** | Hooks automáticos, skill `notify-me`, slash command `/notify`, todo bajo el namespace `agent-notify:`. | `claude --plugin-dir ./plugin` (o vía marketplace cuando esté publicado). |
| **B. CLI standalone + skill global** | El comando `agent-notify` queda en `~/.local/bin/`. Útil desde cualquier script, hook genérico o agente que no use Claude Code. | `./install.sh` |

Puedes usar las dos a la vez. No se pisan.

---

## Instalación rápida

```bash
git clone https://github.com/<tu-usuario>/agent-notify.git
cd agent-notify
./install.sh
```

Eso te deja la **Opción B** lista. Para la **Opción A** (plugin), continúa
en [Uso con Claude Code (plugin)](#uso-con-claude-code-plugin).

---

## Qué hace `install.sh`

El instalador es **idempotente** y nunca toca tu `.zshrc` ni usa `sudo`.
Hace exactamente esto:

1. **Verifica dependencias** que ya vienen con macOS: `python3`, `curl`,
   `osascript`. Solo avisa si falta alguna; nunca instala nada por su cuenta.
2. **Ofrece (opcional)** instalar `terminal-notifier` con Homebrew para
   notificaciones más bonitas. **Pregunta primero**; si dices que no, sigue
   sin tocarlo. Si no tienes `brew`, simplemente te explica cómo
   instalarlo después por tu cuenta.
3. **Crea `~/.agent-notify/`** y copia ahí `config.example.env` como
   `config.env` — solo si no existe ya (no pisa tu config).
4. **Linkea los binarios** a tu PATH:
   - `~/.local/bin/agent-notify` → `bin/agent-notify` del repo
   - `~/.local/bin/agent-notify-claude-hook` → `bin/agent-notify-claude-hook`
5. **Linkea el skill** `notify-me` a `~/.claude/skills/notify-me/SKILL.md`
   para que Claude Code lo cargue globalmente en cualquier proyecto.
6. **Avisa** (sin tocar nada) si `~/.local/bin` no está en tu `PATH`, con
   la línea exacta a añadir tú mismo.
7. **Ejecuta un dry-run** de prueba al final.

Todos los enlaces son symlinks: si actualizas el repo (`git pull`), los
binarios se actualizan automáticamente.

---

## Uso del CLI

```bash
agent-notify <event> [opciones]
```

**Eventos:** `done`, `attention`, `error`, `info`.

**Opciones:**

| Flag | Descripción |
|---|---|
| `--tool` | Nombre del agente origen (ej. `claude-code`, `cursor`). |
| `--project` | Nombre del proyecto/repo. |
| `--message` | Cuerpo del mensaje. Se trunca a 500 caracteres. |
| `--title` | Título opcional. Si no se pasa, se autogenera. |
| `--dry-run` | Imprime qué enviaría sin enviar nada. |
| `--help` / `-h` | Ayuda. |
| `--version` / `-v` | Versión. |

Ejemplos:

```bash
# Ping rápido
agent-notify info --message "Hola"

# Tras un build
make test && agent-notify done  --message "Tests OK" \
          || agent-notify error --message "Tests rotos"

# Vista previa sin enviar
agent-notify done --message "demo" --dry-run
```

Ver `examples/generic-hook-example.sh` para más patrones.

---

## Uso con Claude Code (plugin)

El plugin sigue el [layout oficial](https://code.claude.com/docs/en/plugins)
de Anthropic. Estructura:

```
plugin/
├── .claude-plugin/plugin.json
├── bin/                              # se añade al PATH del Bash tool
│   ├── agent-notify
│   └── agent-notify-claude-hook
├── hooks/hooks.json                  # Notification + Stop
├── skills/
│   ├── notify-me/SKILL.md            # model-invoked (frases "notifícame…")
│   └── notify/SKILL.md               # user-invoked (/agent-notify:notify)
└── README.md
```

### Probarlo localmente

```bash
claude --plugin-dir /ruta/a/agent-notify/plugin
```

Dentro de la sesión:

- `/agent-notify:notify info hola` — manda una notificación a mano.
- Di *"notifícame cuando termines"* — el skill `notify-me` lo programa
  para el momento adecuado.
- Cuando Claude pida tu atención (permisos, idle), recibirás un push con
  el texto real de lo que está pidiendo.
- Tras editar el plugin, `/reload-plugins` recarga sin reiniciar.

### Instalarlo permanentemente (marketplace)

Cuando lo publiques en GitHub puedes:

- Añadir tu repo como marketplace ad-hoc:
  ```
  /plugin marketplace add <tu-usuario>/agent-notify
  /plugin install agent-notify@agent-notify
  ```
- O mandarlo a la community marketplace oficial:
  `claude.ai/settings/plugins/submit`.
  El validador local que correrás antes es:
  ```bash
  claude plugin validate ./plugin
  ```

---

## Uso con Claude Code (sin plugin)

Si prefieres no usar el plugin (por ejemplo para controlar los hooks por
proyecto, o porque tus compañeros aún no tienen el plugin), añade hooks a
mano en cada repo. En `.claude/settings.local.json` del proyecto:

```json
{
  "permissions": {
    "allow": [
      "Bash(agent-notify:*)",
      "Bash(agent-notify-claude-hook:*)"
    ]
  },
  "hooks": {
    "Notification": [
      {
        "matcher": "",
        "hooks": [
          { "type": "command", "command": "agent-notify-claude-hook" }
        ]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          { "type": "command", "command": "agent-notify-claude-hook" }
        ]
      }
    ]
  }
}
```

El wrapper `agent-notify-claude-hook` lee el JSON que Claude Code manda
por stdin y extrae:

- En `Notification`: el texto real del prompt (ej. *"Claude está pidiendo
  permiso para ejecutar pytest"*).
- En `Stop`: el último mensaje del assistant del transcript (truncado a
  300 caracteres).

> **Aviso sobre el evento `Stop`:** Claude Code dispara `Stop` al final
> de **cada turno**, no solo cuando la tarea está realmente terminada.
> Si tu sesión tiene varios turnos, recibirás varias notificaciones. Si
> eso te molesta, elimina el bloque `Stop` y deja solo `Notification`;
> para avisos de "terminé", usa el skill `notify-me` diciéndole a Claude
> *"notifícame cuando termines"* — solo dispara en el momento semántico
> correcto.

Ver `examples/claude-code-settings.example.json` para una plantilla
completa con comentario explicativo.

---

## Notificaciones al móvil con ntfy

[ntfy](https://ntfy.sh/) es un servicio gratuito y sencillo de push.

1. Instala la app **ntfy** en tu móvil.
2. Suscríbete a un topic propio. **Importante:** el topic es tu única
   credencial en ntfy.sh. Elige una cadena larga y aleatoria, ej.
   `mi-agente-alertas-7f3a91b2d8`.
3. Edita `~/.agent-notify/config.env`:
   ```env
   AGENT_NOTIFY_NTFY=true
   AGENT_NOTIFY_NTFY_TOPIC="mi-agente-alertas-7f3a91b2d8"
   AGENT_NOTIFY_NTFY_SERVER="https://ntfy.sh"
   ```
4. Prueba:
   ```bash
   agent-notify info --message "Prueba desde mi Mac"
   ```

Para más privacidad puedes autoalojar ntfy y apuntar
`AGENT_NOTIFY_NTFY_SERVER` a tu instancia.

---

## Seguridad

- Inputs CLI y valores de config se tratan como texto. **Sin `eval`**, sin
  interpolación de comandos.
- Las cadenas que se mandan a `osascript` se escapan antes (backslash y
  comillas dobles).
- El mensaje se trunca a 500 caracteres para que un agente no pueda volcar
  logs grandes (y posibles secretos) en una notificación.
- El skill incluye la regla explícita de **no** incluir secretos, tokens,
  credenciales, env vars completas ni logs crudos en las notificaciones.
- `agent-notify` nunca lee archivos, nunca sube archivos, y solo abre
  socket al servidor ntfy que tú configuraste.
- El installer **nunca usa `sudo`**, nunca toca tu shell rc, y siempre
  pregunta antes de instalar `terminal-notifier`.

---

## Limitaciones

- **macOS only** para notificaciones locales (Linux/Windows requerirían
  adaptarlo a `notify-send`/Windows Toast).
- **Un solo canal remoto:** ntfy. Sin Slack/Discord/Telegram/email aún.
- **`Stop` es ruidoso** porque Claude Code lo dispara cada turno (ver
  nota arriba).
- **Sin historial** de notificaciones enviadas.
- **Sin reintentos** si ntfy está caído; falla silenciosamente con
  warning en stderr.

---

## Contribuir / publicar

### Para desarrollar

- Edita `bin/agent-notify` y/o `bin/agent-notify-claude-hook` libremente.
- Cuando vayas a publicar una versión nueva del plugin, ejecuta:
  ```bash
  ./scripts/sync-plugin.sh
  ```
  Eso copia `bin/*` → `plugin/bin/*` (el plugin distribuye copias reales,
  no symlinks, para sobrevivir a `git-subdir`).
- Sube la versión en `plugin/.claude-plugin/plugin.json`.

### Para mandar al marketplace público

1. Push a GitHub.
2. `claude plugin validate ./plugin` (mismo check que la pipeline de
   review oficial).
3. Submit en `claude.ai/settings/plugins/submit` o publica tu propio
   `marketplace.json` en el repo.

### Estructura del repo

```
agent-notify/
├── bin/                              # CLI canónico
├── examples/                         # ejemplos de hooks
├── plugin/                           # plugin de Claude Code (autocontenido)
├── scripts/sync-plugin.sh            # mantiene plugin/bin/ en sync con bin/
├── skills/notify-me/SKILL.md         # versión standalone del skill
├── config.example.env
├── install.sh
├── LICENSE                           # MIT
└── README.md
```

PRs e issues bienvenidos.
