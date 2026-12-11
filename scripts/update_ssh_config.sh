#!/usr/bin/env bash
# Prefer scripts/reconnect_hpc3.sh; this is a manual endpoint fallback.
set -euo pipefail
node="$1"; port="$2"
[[ "$node" =~ ^hpc3-[A-Za-z0-9-]+$ && "$port" =~ ^[0-9]+$ ]] || exit 1
cfg="$HOME/.ssh/config"
[[ -f "$cfg" ]] || exit 1
tmp=$(mktemp "$HOME/.ssh/config.update.XXXXXX")
trap 'rm -f "$tmp"' EXIT
awk -v node="$node" -v port="$port" '
tolower($1)=="host" || tolower($1)=="match" {inside=(tolower($1)=="host" && NF==2 && $2=="hpc3-cpu"); if(inside) blocks++}
inside && tolower($1)=="hostname" {$0="    HostName " node; hosts++}
inside && tolower($1)=="port" {$0="    Port " port; ports++}
{print}
END {if(blocks!=1 || hosts!=1 || ports!=1) exit 1}
' "$cfg" > "$tmp"
chmod 600 "$tmp"
cp "$cfg" "$cfg.before_manual_update.$(date +%Y%m%d_%H%M%S)"
mv "$tmp" "$cfg"
