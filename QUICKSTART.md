# Quick start: Claude Code on UCI HPC3

**Second laptop?** Start with the [multi-laptop home/office guide](docs/MULTIPLE_LAPTOPS.md). Generate a **new passphrase-protected SSH key on each device**.

> **First time?** Follow the detailed [step-by-step tutorial](docs/STEP_BY_STEP_TUTORIAL.md) with labeled Mac/HPC3 commands, expected outputs and graphical figures.

![Daily workflow](figures/04-daily.svg)

1. **LOCAL MAC:** Connect UCI VPN when required and confirm `ssh hpc3` succeeds.
2. **LOCAL MAC:** Configure `Host hpc3-cpu` with `ProxyJump hpc3` as shown in the [tutorial](docs/STEP_BY_STEP_TUTORIAL.md).
3. **LOCAL MAC:** Install the helper from this cloned repository:

   ```bash
   mkdir -p ~/bin
   cp scripts/reconnect_hpc3.sh ~/bin/hpc3-reconnect
   chmod 700 ~/bin/hpc3-reconnect
   ```

4. **LOCAL MAC:** Export **your own** authorized settings:

   ```bash
   export HPC3_ACCOUNT="YOUR_AUTHORIZED_SLURM_ACCOUNT"
   export HPC3_WORKDIR="/YOUR/APPROVED/PROJECT/claude_hpc3"
   export HPC3_PARTITION="highmem"
   ```

5. **LOCAL MAC:** Run `~/bin/hpc3-reconnect`. Verify new compute-node fingerprints through RCIC.
6. **Claude Desktop:** Select SSH host `hpc3-cpu`. Leave port and key fields blank; choose an approved writable remote worktree folder.

**Status:** The personalized helper has been live-tested; the generalized public version still requires wider validation. See [troubleshooting](docs/TROUBLESHOOTING.md) and [security](SECURITY.md).
