#!/usr/bin/env bash
# Execute on HPC3; cancel only the explicit job ID.
set -euo pipefail
job="$1"
[[ "$job" =~ ^[0-9]+$ ]] || { echo 'Usage: stop_ssh_server.sh JOB_ID'; exit 2; }
scontrol show job "$job"
read -r -p "Cancel job $job? [y/N] " reply
[[ "$reply" == y || "$reply" == Y ]] && scancel "$job"
