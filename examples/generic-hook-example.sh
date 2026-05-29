#!/usr/bin/env bash
# Generic example: how to call agent-notify from any CLI, hook, or script.
set -euo pipefail

PROJECT="$(basename "$PWD")"

# 1. Simple "done" notification.
agent-notify done \
    --tool "generic-cli" \
    --project "${PROJECT}" \
    --message "El proceso terminó"

# 2. Conditional success/failure pattern (e.g. after running tests):
#
#    make test \
#        && agent-notify done  --tool generic-cli --project "${PROJECT}" --message "Tests OK" \
#        || agent-notify error --tool generic-cli --project "${PROJECT}" --message "Tests fallaron"

# 3. Long-running job. Useful pattern for background tasks:
#
#    ( long_running_command && agent-notify done --message "Job listo" ) &

# 4. Request user attention from inside a script:
#
#    agent-notify attention \
#        --tool "generic-cli" \
#        --project "${PROJECT}" \
#        --message "Necesito que revises la salida"
