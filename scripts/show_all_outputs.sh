#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_PATH="$ROOT_DIR/minikernal"

build_project() {
    gcc -fdiagnostics-color=never -g \
        -I"$ROOT_DIR/include" \
        "$ROOT_DIR/src/main.c" \
        "$ROOT_DIR/src/process.c" \
        "$ROOT_DIR/src/scheduler.c" \
        "$ROOT_DIR/src/command.c" \
        "$ROOT_DIR/src/stats.c" \
        -o "$BIN_PATH"
}

run_case() {
    local title="$1"
    local input="$2"

    printf '\n===== %s =====\n' "$title"
    printf '%s' "$input" | "$BIN_PATH"
}

print_reference_messages() {
    cat <<'EOF'

===== Rare Internal Messages In Source =====
The following messages exist in the code but are not normally triggered by the CLI flow:
Error: invalid process name.
Error: invalid burst.
Error: memory allocation failed
Error: invalid name.
Error: invalid search parameters.
ERROR: queue allocation failed
ERROR: queue grow failed
EOF
}

build_project

run_case "Default SJF Startup" $'\nexit\n'
run_case "FIFO Startup" $'1\nexit\n'
run_case "Round Robin Startup" $'2\n4\nexit\n'
run_case "Round Robin Invalid Quantum Falls Back To 2" $'2\n0\nexit\n'
run_case "Empty Stats" $'\nstats\nexit\n'
run_case "Interactive Command Coverage" $'\nhelp\nps\nrun alpha 5\nps\nrun dup 10\nrun dup 10\nkill dup\nkill 2\nkill 2\nkill 999\nkill ghost\nrun broken\nrun beta 4\nkill\nkill 0\nstats\nunknowncmd\nexit\n'

print_reference_messages
