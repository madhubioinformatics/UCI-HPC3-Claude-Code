# Claude Code on UCI HPC3

![Connection architecture](figures/01-architecture.svg)

**Visual, beginner-friendly community guide to connect Claude Desktop/Code with UCI HPC3 over SSH and SLURM.** Maintainer: **Madhu Sudhana Saddala, Ph.D.** Based on a workflow shared by lab colleague Sai. **Not official UCI RCIC or Anthropic documentation.**

> [!IMPORTANT]
> Use only authorized HPC3 allocations and seek institutional approval before sending unpublished, confidential, or regulated research data to an external AI service. SSH transport alone does not guarantee AI prompts or file content remain on HPC3.

## Start here: complete step-by-step tutorial

**New to SSH, SLURM or Claude Desktop?** Follow the **[10-step illustrated tutorial](docs/STEP_BY_STEP_TUTORIAL.md)** from initial HPC3 login through automatic daily reconnection. Each command is labeled for the **local Mac** or **HPC3 login node**, with example output and checkpoints.

[**Open the complete tutorial →**](docs/STEP_BY_STEP_TUTORIAL.md)

## Connect from different laptops (home and office)

![Two laptops and one authorized HPC3 account](figures/05-multiple-laptops.svg)

**Using an office laptop and a home laptop?** Follow the new [**step-by-step multiple-laptop tutorial**](docs/MULTIPLE_LAPTOPS.md). UCI RCIC requires a **different, passphrase-protected private SSH key for each device**; register each public key with your own HPC3 account. Each laptop must have its own SSH configuration and reconnection helper, but can connect to the same approved account, work directory and dedicated running SSH allocation when reuse works. Do not share SSH private keys or user accounts. The public helper's multi-laptop reuse is not yet independently verified.

## Daily workflow

![Daily](figures/04-daily.svg)

A dedicated compute-node SSH server is created with SLURM and is **time-limited**. Your personalized MacBook reconnection script successfully refreshed an expired allocation and connected to a new node on December 11, 2026. The public configurable reconnection script is included in [scripts/reconnect_hpc3.sh](scripts/reconnect_hpc3.sh), but it has **not yet been independently live-tested** across different HPC3 user accounts.

## First-time setup

![Setup](figures/02-setup.svg)

Follow the [installation instructions](docs/INSTALLATION.md) to set up personal SSH keys, the `hpc3` login alias and `hpc3-cpu` compute alias, then verify `ssh hpc3`. Use your own authorized allocation account and writable project folder. Read the [official RCIC VS Code/SSH guide](https://rcic.uci.edu/account/login.html#using-vscode), [SLURM guide](https://rcic.uci.edu/slurm/slurm.html) and [acceptable use policy](https://rcic.uci.edu/account/acceptable-use.html).

## Automated reconnection architecture

![Reconnection](figures/03-reconnect.svg)

The tested local helper checks for an active SSH server allocation, submits a new dedicated SLURM job if necessary, reads the allocated compute host and port, backs up and updates local SSH configuration, then tests SSH. **Never accept an unfamiliar SSH host fingerprint without independently verifying it with RCIC.** Cluster VPN and Duo interaction may still be necessary.

## Claude Desktop configuration

Select **Choose environment → New Environment → SSH**. Set **SSH host** to `hpc3-cpu`. Leave **SSH port** and **SSH key** empty to use your existing SSH configuration. Choose a writable approved worktree directory and test the connection.

## Documentation

[Multiple laptops tutorial](docs/MULTIPLE_LAPTOPS.md) · [Complete step-by-step tutorial](docs/STEP_BY_STEP_TUTORIAL.md) · [Quick start](QUICKSTART.md) · [Installation](docs/INSTALLATION.md) · [Architecture](docs/ARCHITECTURE.md) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [FAQ](docs/FAQ.md) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md)

Licensed under [MIT](LICENSE).
## Scripts

- [`reconnect_hpc3.sh`](scripts/reconnect_hpc3.sh): configurable daily helper; **generic version requires live testing**.
- [`setup_hpc3.sh`](scripts/setup_hpc3.sh): create starter SSH config only when no config exists.
- [`start_ssh_server.sh`](scripts/start_ssh_server.sh): manual SLURM submission on HPC3.
- [`check_connection.sh`](scripts/check_connection.sh): test compute alias.
- [`update_ssh_config.sh`](scripts/update_ssh_config.sh): manual endpoint fallback.
- [`stop_ssh_server.sh`](scripts/stop_ssh_server.sh): confirm and cancel one specific SSH allocation.

**Validation:** The original personalized helper passed an actual macOS-to-HPC3 test. The generic script, automated reuse and helper variants have not yet been fully validated in live HPC3 sessions.
