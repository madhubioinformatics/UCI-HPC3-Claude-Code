# Architecture
![Architecture](../figures/01-architecture.svg)
Claude Desktop connects through local OpenSSH to the UCI HPC3 login node using a ProxyJump alias, then connects to an SSH server inside an active SLURM compute allocation. Each new allocation may have a different compute hostname and port.
![Reconnection workflow](../figures/03-reconnect.svg)
