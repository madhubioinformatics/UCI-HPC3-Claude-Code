#!/usr/bin/env bash
# Execute on HPC3 login node only.
set -euo pipefail
: "${HPC3_ACCOUNT:?Export HPC3_ACCOUNT with your authorized SLURM account}"
: "${HPC3_WORKDIR:?Export HPC3_WORKDIR with your approved absolute path}"
mkdir -p "$HPC3_WORKDIR"
cd "$HPC3_WORKDIR"
sbatch --account="$HPC3_ACCOUNT" --partition="${HPC3_PARTITION:-highmem}" --cpus-per-task=4 --mem=16G --time=08:00:00 /opt/rcic/scripts/vscode-sshd.sh
