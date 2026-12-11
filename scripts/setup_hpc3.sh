#!/usr/bin/env bash
# Local computer helper. Never overwrite existing SSH configuration.
set -euo pipefail
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
if [[ -e "$HOME/.ssh/config" ]]; then
  echo "Existing SSH config preserved. See docs/INSTALLATION.md."
  exit 0
fi
cat > "$HOME/.ssh/config" <<'CFG'
Host hpc3
    HostName hpc3.rcic.uci.edu
    User YOUR_UCINETID
    IdentityFile ~/.ssh/YOUR_PRIVATE_KEY
    IdentitiesOnly yes

Host hpc3-cpu
    HostName REPLACE_AFTER_SLURM_ALLOCATION
    Port 6000
    ProxyJump hpc3
    User YOUR_UCINETID
    IdentityFile ~/.ssh/YOUR_PRIVATE_KEY
    IdentitiesOnly yes
    StrictHostKeyChecking ask
CFG
chmod 600 "$HOME/.ssh/config"
echo 'Edit placeholders, then test ssh hpc3.'
