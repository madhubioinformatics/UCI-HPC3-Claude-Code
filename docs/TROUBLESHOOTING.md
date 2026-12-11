# Troubleshooting

| Problem | Suggested check |
| --- | --- |
| SSH login fails | Check VPN, Duo, SSH key and authorized HPC3 account. |
| Claude proxy/jump host error | Verify ssh hpc3 works, then test ssh hpc3-cpu. |
| SLURM job TIMEOUT | The SSH server allocation expired; submit/reuse a new allocation. |
| New host fingerprint | Verify independently with RCIC before accepting. |
| Claude tries old port | Leave explicit port and key fields empty. |
| Directory denied | Verify worktree permissions and data authorization. |

Never publish private keys, passwords, or sensitive cluster logs.
