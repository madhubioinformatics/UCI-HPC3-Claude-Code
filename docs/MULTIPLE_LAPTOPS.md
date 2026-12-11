# Connect to UCI HPC3 from multiple laptops

**Use case:** One authorized researcher has an office MacBook, a home MacBook, or another personally managed laptop and wants to access the **same HPC3 account** through Claude Desktop and the automated reconnection helper.

![Multiple laptops connecting to one HPC3 account](../figures/05-multiple-laptops.svg)

> **Critical RCIC rule:** Generate a **different SSH private key and passphrase on each physical device**. Never copy a private key from one laptop to another and never add another person's public key to your own HPC3 account. [RCIC login and key policy](https://rcic.uci.edu/account/login.html#method-ii-key-based-authentication).

## What stays the same and what changes?

| Item | Office laptop | Home laptop |
| --- | --- | --- |
| HPC3 UCInetID | Your same account | Your same account |
| Authorized SLURM account | Same approved account | Same approved account |
| Project path on HPC3 | Same shared path if approved | Same shared path if approved |
| SSH private key | Office-only, passphrase protected | **Different**, home-only, passphrase protected |
| SSH configuration | Local to office laptop | Local to home laptop |
| `hpc3` and `hpc3-cpu` aliases | Local entries | Independently configured local entries |
| `hpc3-reconnect` | Installed locally | Installed locally |
| Claude Desktop environment | Configure on office laptop | Configure on home laptop |
| SSH server allocation | May be shared by same user | May reuse running allocation; see caveats below |

**Do not share one person's HPC3 account with another person.** This page is about **one account owner using their own different devices**.

## Part A — Office laptop (already configured)

**ON OFFICE LAPTOP** — Confirm:

```bash
ssh hpc3
# Once logged in, type:
exit
```

If your office setup already works, **do not replace or copy its SSH key**.

If the previously installed `~/bin/hpc3-reconnect` is working on that laptop, keep using it. The published generic helper is not yet validated as a drop-in replacement on every HPC3 system.

## Part B — Initial setup on a new home laptop

### Step 1. Network and local prerequisites

**ON HOME LAPTOP** — Connect UCI VPN if off campus/required, install the supported Claude Desktop application, and verify OpenSSH is present:

```bash
ssh -V
```

For Windows, use the official [RCIC Windows SSH key guide](https://rcic.uci.edu/account/generate-ssh-keys.html) and a compatible SSH client. Commands below are **macOS Terminal** commands; Linux/Windows behavior and Claude GUI support must be tested independently.

### Step 2. Generate a NEW passphrase-protected key on that laptop only

**ON HOME MAC**:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/hpc3-home-laptop -C "hpc3-home-laptop"
```

When prompted, choose a **strong non-empty passphrase**. Use the RCIC-approved key type and registration procedure if campus requirements differ. Do not overwrite an existing key file.

**Never send `~/.ssh/hpc3-home-laptop` to another laptop, another person, email, GitHub or a cloud sync directory.** Only its `.pub` file can be registered.

### Step 3. Register the HOME laptop's public key on YOUR HPC3 account

Follow the [official UCI RCIC instructions to copy/register a public key](https://rcic.uci.edu/account/generate-ssh-keys.html). If supported on your Mac, and you can authenticate with password + Duo, the RCIC guide describes `ssh-copy-id`:

```bash
ssh-copy-id -i ~/.ssh/hpc3-home-laptop.pub YOUR_UCINETID@hpc3.rcic.uci.edu
```

Replace `YOUR_UCINETID`. If `ssh-copy-id` is not installed, use RCIC's documented alternative; **do not** install arbitrary scripts or copy the private key. The public key goes into **your own** `~/.ssh/authorized_keys` on HPC3. Ensure authorized_keys permissions comply with RCIC guidance.

### Step 4. Configure SSH aliases independently on the HOME laptop

**ON HOME MAC:**

```bash
mkdir -p ~/.ssh
touch ~/.ssh/config
chmod 600 ~/.ssh/config
cp ~/.ssh/config ~/.ssh/config.before_hpc3_multi_laptop
nano ~/.ssh/config
```

Add these blocks **only if they do not already exist**:

```sshconfig
Host hpc3
    HostName hpc3.rcic.uci.edu
    User YOUR_UCINETID
    IdentityFile ~/.ssh/hpc3-home-laptop
    IdentitiesOnly yes
    ServerAliveInterval 60

Host hpc3-cpu
    HostName REPLACE_AFTER_SLURM_ALLOCATION
    Port 6000
    ProxyJump hpc3
    User YOUR_UCINETID
    IdentityFile ~/.ssh/hpc3-home-laptop
    IdentitiesOnly yes
    StrictHostKeyChecking ask
```

Use the home laptop's **own key path**. The office laptop will keep its own separate `IdentityFile`.

**ON HOME MAC:**

```bash
ssh hpc3
```

Complete any required authentication. You should reach the HPC3 **login node**. Type `exit` to return to the Mac. If it fails, stop and verify VPN/Duo/key registration before proceeding.

### Step 5. Install the helper on the HOME laptop

Clone/download this repository to the home Mac. From the repository root:

```bash
mkdir -p ~/bin
cp scripts/reconnect_hpc3.sh ~/bin/hpc3-reconnect
chmod 700 ~/bin/hpc3-reconnect
```

Set **your own authorized HPC3 allocation** and the **same approved SSH server work directory** that your office laptop uses:

```bash
export HPC3_ACCOUNT="YOUR_AUTHORIZED_SLURM_ACCOUNT"
export HPC3_WORKDIR="/YOUR/APPROVED/PROJECT/claude_hpc3"
export HPC3_PARTITION="highmem"
```

These variables are read by the public generic helper; store them in a private local shell startup file if desired. Neither your account nor working directory should be hard-coded into a public repository.

**ON HOME MAC:**

```bash
~/bin/hpc3-reconnect
```

The helper will attempt to reuse an active **dedicated SSH server** job in that directory; otherwise it requests a new SLURM allocation. **Automatic reuse has not been live validated across multiple laptops; do not assume it is guaranteed.** Always read the result. Example:

```text
HPC3 SSH job: 12345678
Job 12345678 | hpc3-XX-YY:6000
...
SSH test passed. Open Claude Code and select hpc3-cpu.
```

Job ID, node and port are variable. Independently verify unfamiliar compute-node fingerprints using a trusted RCIC source before accepting. Authentication, Duo and SLURM scheduling may require manual interaction.

### Step 6. Set up Claude Desktop on the HOME laptop

In Claude Desktop choose **New Environment → SSH** and enter:

| Claude field | Value |
| --- | --- |
| Name | UCI HPC3 — Home |
| SSH host | `hpc3-cpu` |
| SSH port | **Leave empty** |
| SSH key | **Leave empty** |
| Worktree folder | A writable approved remote path |

Test and save. This remote path may be the same top-level research project but, if Claude creates worktrees or writes files, **use separate worktree folders per laptop** (e.g. `.../worktrees/home` and `.../worktrees/office`) to prevent concurrent file edits or Git working-tree conflicts.

## Part C — Switching between office and home

![Home and office workflow](../figures/05-multiple-laptops.svg)

**Leaving office:** Save/commit/sync research code as appropriate; close or disconnect your Claude session. **Do not automatically cancel** a shared running SSH-server allocation that the home laptop may reuse. Be mindful of the eight-hour wall time.

**Arrive home:** Connect VPN if needed → run **on the home Mac**:

```bash
~/bin/hpc3-reconnect
```

Wait for the SSH success message, then open Claude Desktop's saved `hpc3-cpu` environment.

**Return to office:** Run **on the office Mac**:

```bash
hpc3-reconnect
```

Then open the office Claude environment. Re-run after SLURM job expiration.

**Key principle:** The compute node's hostname and port are saved in **each laptop's local** SSH config. Updating the office laptop's config does **not** automatically update the home laptop. Running the helper on the laptop you are using keeps its own alias up to date.

## Part D — Can both laptops connect simultaneously?

**Potentially yes**, when both are operated by the same authorized person and connect to the same active user-mode SSH server, subject to RCIC's SSH server capacity and allocation policy. This is **not a guarantee** of unlimited simultaneous sessions.

Avoid two researchers sharing one UCInetID, submitting unnecessary duplicate SLURM allocations, editing one file at the same time, or letting two Claude worktrees overwrite each other. Remember the compute allocation is time limited and consumes lab resources.

## Part E — Windows and Linux laptops

RCIC provides platform-specific public-key instructions for [macOS, Linux and Windows](https://rcic.uci.edu/account/login.html). The fundamental approach is the same: **unique passphrase-protected key per physical device, registered public key, login alias, compute ProxyJump alias, authorized Slurm job**.

The repository's `reconnect_hpc3.sh` assumes a Unix-style Bash, awk, flock **on HPC3**, and macOS/OpenSSH client behavior; Linux may work but needs testing. Windows may require WSL or an alternative SSH setup, and the Claude Desktop SSH UI may vary. **Do not claim the macOS script runs natively in Windows PowerShell.**

## If a laptop is lost or replaced

Remove that laptop's registered **public key** from your own HPC3 authorized_keys using RCIC-approved procedures, update relevant credentials, and create a new key on the replacement device. Do not reuse the lost device's private key.

## Troubleshooting

| Symptom | What it means / next step |
| --- | --- |
| Office laptop connects; home fails at `ssh hpc3` | Home laptop needs its own key registered, working VPN/Duo and SSH config. |
| Home laptop SSH works but compute alias fails | Run its own helper; the office laptop's updated SSH config is not shared. |
| Two laptops get different job IDs | Check workdir/account and SLURM job status; separate workdirs may create separate allocations. |
| Duplicate SLURM jobs | Stop and inspect `squeue` before cancelling only a confirmed unnecessary SSH server job. |
| Claude edits conflict | Use independent worktree folders, branches, Git commits and coordination. |
| New host fingerprint | Verify through RCIC before accepting. |
| Old allocation timed out | Run the helper again; it may submit a new job. |

**Official references:** [RCIC login and key policy](https://rcic.uci.edu/account/login.html), [RCIC generate SSH keys](https://rcic.uci.edu/account/generate-ssh-keys.html), [RCIC SLURM](https://rcic.uci.edu/slurm/slurm.html).
