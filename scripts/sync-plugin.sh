#!/usr/bin/env bash
# Copy the canonical CLI scripts in bin/ into plugin/bin/.
# Run after editing bin/* so the plugin stays in sync.
# The plugin must ship real files (not symlinks) so it works when
# distributed via git-subdir or zipped.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for f in agent-notify agent-notify-claude-hook; do
    src="${ROOT}/bin/${f}"
    dst="${ROOT}/plugin/bin/${f}"
    [ -f "${src}" ] || { echo "Missing ${src}" >&2; exit 1; }
    mkdir -p "$(dirname "${dst}")"
    cp "${src}" "${dst}"
    chmod +x "${dst}"
    echo "synced: ${dst}"
done
