#!/usr/bin/env bash
set -euo pipefail
umask 077
LOGIN=hpc3
account=${HPC3_ACCOUNT:-}
[[ -n "$account" ]] || read -r -p "Authorized SLURM account: " account
workdir=${HPC3_WORKDIR:-}
[[ -n "$workdir" ]] || read -r -p "Approved absolute SSH log directory: " workdir
partition=${HPC3_PARTITION:-}
[[ -n "$partition" ]] || read -r -p "Partition [highmem]: " partition
partition=${partition:-highmem}
[[ "$account" =~ ^[a-zA-Z0-9_-]+$ && "$partition" =~ ^[a-zA-Z0-9_-]+$ && "$workdir" =~ ^/[a-zA-Z0-9_./-]+$ ]] || { echo "Invalid settings" >&2; exit 1; }
ALIAS=hpc3-cpu
result=$(ssh "$LOGIN" "bash -s -- $account $partition $workdir" <<'REMOTE'
set -euo pipefail
umask 077
account=$1; partition=$2; workdir=$3
mkdir -p "$workdir"
cd "$workdir"
exec 9>.reconnect.lock
flock -w 30 9
job=""
if [[ -f .reconnect-job ]]; then
  read -r job < .reconnect-job || true
fi
active() { [[ "$1" =~ ^[0-9]+$ ]] && [[ $(squeue -h -j "$1" -u "$USER" -o '%T' 2>/dev/null) =~ ^(RUNNING|PENDING|CONFIGURING)$ ]]; }
if ! active "$job"; then
  job=""
  candidates=$(squeue -h -u "$USER" -o '%i')
  while read -r candidate; do
    [[ "$candidate" =~ ^[0-9]+$ ]] || continue
    details=$(scontrol show job -o "$candidate") || continue
    if [[ " $details " == *" WorkDir=$PWD "* && " $details " == *" JobName=vscode-sshd "* ]] && active "$candidate"; then
      job=$candidate; break
    fi
  done <<< "$candidates"
fi
if [[ -z "$job" ]]; then
  job=$(sbatch --parsable --account="$account" --partition="$partition" --cpus-per-task=4 --mem=16G --time=08:00:00 --job-name=vscode-sshd --output="$PWD/vscode-sshd-%j.out" /opt/rcic/scripts/vscode-sshd.sh)
  job=${job%%;*}
  [[ "$job" =~ ^[0-9]+$ ]] || exit 1
fi
printf '%s\n' "$job" > .reconnect-job
printf 'HPC3 SSH job: %s\n' "$job" >&2
log="vscode-sshd-$job.out"
for ((i=0;i<120;i++)); do
  if ! active "$job"; then echo 'Job is no longer active; inspect sacct.' >&2; exit 1; fi
  if [[ -f "$log" ]] && grep -q 'user mode sshd started on port' "$log"; then
    node=$(awk '$1=="HostName" {print $2; exit}' "$log")
    port=$(awk '$1=="Port" {print $2; exit}' "$log")
    if [[ "$node" =~ ^hpc3-[a-zA-Z0-9-]+$ && "$port" =~ ^[0-9]+$ ]] && (( port>=1 && port<=65535 )); then
      printf 'HPC3_READY %s %s %s\n' "$job" "$node" "$port"; exit 0
    fi
  fi
  sleep 5
done
echo 'Job not ready after 10 minutes; rerun to reuse it.' >&2
exit 1
REMOTE
)
record=$(printf '%s\n' "$result" | awk '$1=="HPC3_READY" {line=$0} END {print line}')
read -r marker job node port <<< "$record"
[[ "$marker" == HPC3_READY && "$job" =~ ^[0-9]+$ && "$node" =~ ^hpc3-[a-zA-Z0-9-]+$ && "$port" =~ ^[0-9]+$ ]] || { echo 'Invalid server response' >&2; exit 1; }
config="$HOME/.ssh/config"
[[ -f "$config" && ! -L "$config" ]] || { echo 'Expected a regular SSH config file' >&2; exit 1; }
tmp=$(mktemp "$HOME/.ssh/config.reconnect.XXXXXX")
trap 'rm -f "$tmp"' EXIT
awk -v node="$node" -v port="$port" '
 tolower($1)=="host" || tolower($1)=="match" {inside=(tolower($1)=="host" && NF==2 && $2=="hpc3-cpu"); if(inside) blocks++}
 inside && tolower($1)=="hostname" {$0="    HostName " node; hosts++}
 inside && tolower($1)=="port" {$0="    Port " port; ports++}
 {print}
 END {if(blocks!=1 || hosts!=1 || ports!=1) exit 1}
' "$config" > "$tmp" || { echo 'Expected exactly one hpc3-cpu block with HostName and Port.' >&2; exit 1; }
ssh -F "$tmp" -G "$ALIAS" >/dev/null
if ! cmp -s "$tmp" "$config"; then
  backup=$(mktemp "$HOME/.ssh/config.before_reconnect.XXXXXX")
  cp "$config" "$backup"
  chmod 600 "$tmp" "$backup"
  mv "$tmp" "$config"
  echo "Backup: $backup"
fi
printf 'Job %s | %s:%s\n' "$job" "$node" "$port"
echo 'Verify any new host fingerprint with RCIC before accepting it.'
ssh "$ALIAS" 'hostname; whoami; pwd'
echo 'SSH test passed. Open Claude Code and select hpc3-cpu.'
