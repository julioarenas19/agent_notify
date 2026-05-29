#!/usr/bin/env bash
# Idempotent installer for agent-notify.
#
# What it does (all reversible, never sudo, never touches your shell rc):
#  1. Verifies required tools (python3, curl, osascript on macOS).
#  2. Optionally offers to install terminal-notifier via Homebrew (asks first).
#  3. Creates ~/.agent-notify/ and copies config.example.env to
#     ~/.agent-notify/config.env (only if it does not already exist).
#  4. Symlinks bin/agent-notify and bin/agent-notify-claude-hook into
#     ~/.local/bin/ so they're on your PATH.
#  5. Symlinks the standalone "notify-me" skill into
#     ~/.claude/skills/notify-me/SKILL.md so Claude Code picks it up
#     globally — even without installing the bundled plugin.
#  6. Warns (does not modify) if ~/.local/bin is not on PATH.
#  7. Runs a dry-run smoke test.
#
# Re-running the installer is safe. It never overwrites your config or
# replaces non-symlink files you have placed by hand.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_BIN="${SCRIPT_DIR}/bin/agent-notify"
SRC_HOOK="${SCRIPT_DIR}/bin/agent-notify-claude-hook"
SRC_CONFIG="${SCRIPT_DIR}/config.example.env"
SRC_SKILL="${SCRIPT_DIR}/skills/notify-me/SKILL.md"

CONFIG_DIR="${HOME}/.agent-notify"
CONFIG_FILE="${CONFIG_DIR}/config.env"
BIN_DIR="${HOME}/.local/bin"
BIN_LINK="${BIN_DIR}/agent-notify"
HOOK_LINK="${BIN_DIR}/agent-notify-claude-hook"
SKILL_DIR="${HOME}/.claude/skills/notify-me"
SKILL_LINK="${SKILL_DIR}/SKILL.md"

info()  { printf '[install] %s\n' "$*"; }
warn()  { printf '[install][warn] %s\n' "$*" >&2; }
fatal() { printf '[install][error] %s\n' "$*" >&2; exit 1; }

[ -f "${SRC_BIN}" ]    || fatal "Missing ${SRC_BIN}"
[ -f "${SRC_HOOK}" ]   || fatal "Missing ${SRC_HOOK}"
[ -f "${SRC_CONFIG}" ] || fatal "Missing ${SRC_CONFIG}"
[ -f "${SRC_SKILL}" ]  || fatal "Missing ${SRC_SKILL}"

# ----- 1. Required tools --------------------------------------------------
info "Checking required tools..."
missing=()
for tool in python3 curl; do
    command -v "${tool}" >/dev/null 2>&1 || missing+=("${tool}")
done
if [ "$(uname -s)" = "Darwin" ]; then
    command -v osascript >/dev/null 2>&1 || missing+=("osascript")
fi
if [ "${#missing[@]}" -gt 0 ]; then
    warn "Missing tools: ${missing[*]}"
    warn "agent-notify may not work fully without them."
    warn "On macOS these are normally preinstalled. Install via your package manager."
else
    info "All required tools present."
fi

# ----- 2. Optional terminal-notifier --------------------------------------
if [ "$(uname -s)" = "Darwin" ]; then
    if command -v terminal-notifier >/dev/null 2>&1; then
        info "terminal-notifier is installed (will use it for richer notifications)."
    else
        info "terminal-notifier not installed; notifications will use osascript (works fine)."
        if command -v brew >/dev/null 2>&1; then
            echo
            printf '[install] Install terminal-notifier via Homebrew now? [y/N]: '
            read -r answer || answer=""
            case "${answer}" in
                y|Y|yes|YES|si|SI|sí|SÍ)
                    if brew install terminal-notifier; then
                        info "terminal-notifier installed."
                    else
                        warn "brew install terminal-notifier failed; continuing without it."
                    fi
                    ;;
                *)
                    info "Skipping. You can install it later with: brew install terminal-notifier"
                    ;;
            esac
        else
            info "Homebrew not found. To enable terminal-notifier later: install brew (brew.sh) and run 'brew install terminal-notifier'."
        fi
    fi
fi

# ----- 3. Config directory + file -----------------------------------------
info "Ensuring ${CONFIG_DIR} exists"
mkdir -p "${CONFIG_DIR}"
if [ -f "${CONFIG_FILE}" ]; then
    info "Config already exists at ${CONFIG_FILE} (leaving as-is)."
else
    info "Creating default config at ${CONFIG_FILE}"
    cp "${SRC_CONFIG}" "${CONFIG_FILE}"
fi

# ----- 4. Symlink CLI scripts to ~/.local/bin -----------------------------
info "Ensuring ${BIN_DIR} exists"
mkdir -p "${BIN_DIR}"
info "Marking scripts executable"
chmod +x "${SRC_BIN}" "${SRC_HOOK}"

link_into() {
    local src="$1" link="$2"
    if [ -L "${link}" ] || [ -e "${link}" ]; then
        local current
        current="$(readlink "${link}" 2>/dev/null || echo "")"
        if [ "${current}" = "${src}" ]; then
            info "Already linked: ${link}"
            return 0
        fi
        if [ -L "${link}" ]; then
            info "Replacing symlink at ${link}"
            rm -f "${link}"
            ln -s "${src}" "${link}"
        else
            warn "${link} exists and is not a symlink. Leaving it untouched."
            warn "Move/remove it manually if you want this installer to manage it."
        fi
    else
        info "Creating symlink ${link} -> ${src}"
        ln -s "${src}" "${link}"
    fi
}

link_into "${SRC_BIN}"  "${BIN_LINK}"
link_into "${SRC_HOOK}" "${HOOK_LINK}"

# ----- 5. Symlink the standalone skill ------------------------------------
info "Ensuring ${SKILL_DIR} exists"
mkdir -p "${SKILL_DIR}"
link_into "${SRC_SKILL}" "${SKILL_LINK}"

# ----- 6. PATH check ------------------------------------------------------
case ":${PATH}:" in
    *":${BIN_DIR}:"*)
        info "${BIN_DIR} is already on PATH."
        ;;
    *)
        warn "${BIN_DIR} is NOT on your PATH."
        warn "Add this line to ~/.zshrc (or your shell's rc file) yourself:"
        warn ""
        warn "    export PATH=\"\$HOME/.local/bin:\$PATH\""
        warn ""
        warn "Then reload your shell: exec \$SHELL -l"
        ;;
esac

# ----- 7. Smoke test ------------------------------------------------------
info ""
info "Running a dry-run smoke test..."
"${SRC_BIN}" info --message "agent-notify instalado correctamente" --dry-run || \
    warn "Dry-run smoke test failed"

info ""
info "Done. Try:  agent-notify info --message \"Hola\""
info "Docs / next steps: see README.md"
