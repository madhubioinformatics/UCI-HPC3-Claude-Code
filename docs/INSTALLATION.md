# Installation
![Setup](../figures/02-setup.svg)

## SSH config on your local computer

```sshconfig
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
```

The compute hostname and port are placeholders until SLURM allocates an SSH server.
Never overwrite an existing working key. Verify ssh hpc3 before connecting Claude.
You need a valid SLURM allocation account and a writable approved HPC3 working folder.
Use RCIC's official server script: /opt/rcic/scripts/vscode-sshd.sh.
In Claude SSH settings choose hpc3-cpu and leave the manually-entered port/key fields blank.
