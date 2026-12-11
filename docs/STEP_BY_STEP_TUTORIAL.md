# Complete step-by-step tutorial: Claude Code ↔ UCI HPC3 (macOS)

**Audience:** First-time HPC3 and Claude Desktop users. **Platform tested:** macOS, UCI HPC3 (Rocky Linux 9), SSH/SLURM. **Time:** Depends on account and queue availability. **Maintainer:** Madhu Sudhana Saddala, Ph.D.

> **Community tutorial, not official RCIC/Anthropic documentation.** Start with [RCIC's login and VS Code guide](https://rcic.uci.edu/account/login.html#using-vscode) and [RCIC SLURM guide](https://rcic.uci.edu/slurm/slurm.html). Only use authorized cluster allocations and research data approved for your external AI workflow. Follow institutional VPN, Duo and SSH key security policies.

> **Using two laptops?** After this initial setup, use the [home/office and multiple-laptop guide](MULTIPLE_LAPTOPS.md) to register a separate SSH key per laptop and manage reconnections safely.

## What you will learn

![Setup diagram](../figures/02-setup.svg)

1. Log into HPC3 from your MacBook.
2. Configure a reusable SSH login alias, a compute alias, and a ProxyJump.
3. Find your authorized SLURM account and choose an approved work directory.
4. Submit RCIC's user-mode SSH server on a compute-node allocation.
5. Connect Claude Desktop and select a remote worktree.
6. Install the automated reconnection helper so subsequent sessions use one terminal command.
7. Recognize expiration, new nodes, host-key prompts and common problems.

**Where to run commands:** Every code block is labeled **LOCAL MAC** or **HPC3 LOGIN NODE**. Do not copy commands intended for one environment into the other.

---

## Step 0. Confirm prerequisites

**LOCAL MAC:** Open the macOS **Terminal** app and run:

```bash
ssh -V
command -v ssh
command -v bash
```

**You should see** an OpenSSH version and paths for ssh and bash. The exact versions vary.

You also need: a valid UCInetID with HPC3 access; a properly registered, **passphrase-protected** personal SSH key or authorized password/Duo access; permission to use a SLURM allocation account; a writable project directory; and Claude Desktop with the **New environment → SSH** feature. RCIC requires passphrases for generated SSH keys, and different devices should have their own keys. **Do not paste private keys into GitHub, terminal screenshots or chat.**

**Off-campus?** Connect the UCI campus VPN first where required. See [RCIC login instructions](https://rcic.uci.edu/account/login.html).

**Checkpoint:** You know your UCInetID, can authenticate to HPC3, and have authorization to use the relevant lab account and research files.

## Step 1. Test the normal HPC3 login

**LOCAL MAC:**

```bash
ssh YOUR_UCINETID@hpc3.rcic.uci.edu
```

Replace `YOUR_UCINETID` with *your own* login. Complete Duo or other requested authentication.

**Expected:** You see the RCIC login banner and a prompt similar to:

```text
[your_ucinetid@login-iXX ~]$
```

The node name is an example; it can change. Run **on the HPC3 login node**:

```bash
whoami
hostname
exit
```

**Expected:** Your UCInetID; a login-node hostname; then back to the Mac prompt.

If this fails, stop and fix VPN, account permissions, Duo or SSH authentication before continuing.

## Step 2. Prepare or reuse an SSH key

**LOCAL MAC:** If `ssh YOUR_UCINETID@hpc3.rcic.uci.edu` already works using your approved key, **keep using it**.

```bash
ls -l ~/.ssh
```

If you have no registered key, follow the [official RCIC key-based SSH instructions](https://rcic.uci.edu/account/login.html). Use a unique, passphrase-protected key for this device. Register only its **public** key as directed by RCIC. Never upload a private key.

**Checkpoint:** Your existing key works, or you have completed official key registration.

## Step 3. Configure persistent SSH aliases

**LOCAL MAC:**

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
touch ~/.ssh/config
chmod 600 ~/.ssh/config
cp ~/.ssh/config ~/.ssh/config.before_claude_setup
nano ~/.ssh/config
```

Preserve existing entries. Add these two **non-duplicated** blocks, replacing the placeholders:

```sshconfig
Host hpc3
    HostName hpc3.rcic.uci.edu
    User YOUR_UCINETID
    IdentityFile ~/.ssh/YOUR_PRIVATE_KEY
    IdentitiesOnly yes
    ServerAliveInterval 60

Host hpc3-cpu
    HostName REPLACE_AFTER_SLURM_ALLOCATION
    Port 6000
    ProxyJump hpc3
    User YOUR_UCINETID
    IdentityFile ~/.ssh/YOUR_PRIVATE_KEY
    IdentitiesOnly yes
    ServerAliveInterval 60
    ServerAliveCountMax 3
    StrictHostKeyChecking ask
```

`YOUR_PRIVATE_KEY` is the filename of your **existing working private key**, not a public `.pub` file. `HostName REPLACE_AFTER_SLURM_ALLOCATION` is a temporary placeholder; the script will replace it after the compute allocation starts. The placeholder port is also replaced.

On macOS, save in nano using **Control+O**, **Return**, then **Control+X**.

**LOCAL MAC:**

```bash
ssh -G hpc3 | grep -E '^(hostname|user|identityfile) '
ssh hpc3
```

**Expected:** The first command shows your desired login host/user/key; the second logs into HPC3. Type `exit` to return to the Mac.

**Why two aliases?** `hpc3` points at the login node. `hpc3-cpu` goes **through** the login node to an allocated compute node using `ProxyJump hpc3`.

## Step 4. Find your authorized SLURM account and partition

**LOCAL MAC:**

```bash
ssh hpc3
```

**HPC3 LOGIN NODE:**

```bash
sacctmgr show assoc where user="$USER" format=User,Account,Partition
sinfo -p highmem,maxmem -o '%P %l %a'
```

**Expected:** A set of SLURM accounts you are associated with, and available partition information. Actual available accounts and limits differ by user. Obtain PI/lab authorization when appropriate; **do not copy the account used by another researcher**.

Choose a directory on a writable, approved HPC3 filesystem, for example:

```text
/YOUR/APPROVED/PROJECT/claude_hpc3
```

**HPC3 LOGIN NODE:**

```bash
mkdir -p /YOUR/APPROVED/PROJECT/claude_hpc3
ls -ld /YOUR/APPROVED/PROJECT/claude_hpc3
```

Replace the example with your actual permitted path. Confirm it exists and you own or can write to it.

**Checkpoint:** You have recorded (a) your own SLURM account, (b) a partition you may use, (c) an approved absolute directory.

## Step 5. First compute-node SSH server allocation (optional manual walkthrough)

You can skip manual submission and go directly to **Step 7**, which performs the allocation for you. This step explains what the automation does.

![Architecture](../figures/01-architecture.svg)

**HPC3 LOGIN NODE:**

```bash
cd /YOUR/APPROVED/PROJECT/claude_hpc3

sbatch \
  --account=YOUR_AUTHORIZED_SLURM_ACCOUNT \
  --partition=highmem \
  --cpus-per-task=4 \
  --mem=16G \
  --time=08:00:00 \
  /opt/rcic/scripts/vscode-sshd.sh
```

**Expected:** A line like:

```text
Submitted batch job 12345678
```

The job number is illustrative. Resource values and wall time are examples, not guarantees of availability or policy approval.

**HPC3 LOGIN NODE:**

```bash
squeue -u "$USER"
```

`PD` means **pending**, `R` means **running**. After the job starts, inspect the SSH server output:

```bash
ls -lt vscode-sshd-*.out
cat vscode-sshd-YOUR_JOB_ID.out
```

Replace `YOUR_JOB_ID` with the actual job number. The log should report a compute hostname, SSH port and a line similar to **user mode sshd started on port 6000**. Hostnames, ports and job IDs can vary.

**Important:** A manual job and an automated job should not both be submitted unnecessarily. The automated helper may identify a matching running SSH job in the same directory, but reuse has not yet been independently validated for all account setups.

## Step 6. Connect Claude Desktop to HPC3

The automatic helper updates the hostname/port for you in Step 7. If following the **manual** path, update only `HostName` and `Port` in the local `Host hpc3-cpu` block using the actual values from the log, then run:

**LOCAL MAC:**

```bash
ssh hpc3-cpu
```

When a **new** host-key fingerprint appears, **independently verify it with a trusted RCIC source** before accepting. Avoid `StrictHostKeyChecking no` and do not blindly delete `known_hosts` entries.

**Expected:**

```text
[your_ucinetid@hpc3-XX-YY ~]$
```

Run `hostname`, `whoami`, `pwd`, then `exit`.

In **Claude Desktop**, use **Choose environment → New Environment → SSH**:

| Field | Enter |
| --- | --- |
| Name | UCI HPC3 (your choice) |
| SSH host | `hpc3-cpu` |
| SSH port | **Leave empty** |
| SSH key | **Leave empty** |
| Worktree folder | A writable approved HPC3 folder, e.g. `/YOUR/APPROVED/PROJECT/claude_hpc3/worktrees` |

Create the worktree directory through SSH if necessary; check filesystem permissions first. Click **Test connection**, then save. Claude uses `~/.ssh/config` when the port/key fields are left empty.

## Step 7. Install automated reconnection on your Mac

![Automated flow](../figures/03-reconnect.svg)

This is the recommended daily method. It reuses an active dedicated SSH server when possible, or requests a new SLURM job if the old one expired. It then updates your SSH alias and verifies the connection.

**LOCAL MAC:** From a clone/download of this repository:

```bash
mkdir -p ~/bin
cp scripts/reconnect_hpc3.sh ~/bin/hpc3-reconnect
chmod 700 ~/bin/hpc3-reconnect
grep -qxF 'export PATH="$HOME/bin:$PATH"' ~/.zshrc || \
  echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
export PATH="$HOME/bin:$PATH"
command -v hpc3-reconnect
```

**Expected:**

```text
/Users/YOUR_MAC_USER/bin/hpc3-reconnect
```

Set YOUR OWN settings in your **LOCAL MAC** terminal:

```bash
export HPC3_ACCOUNT="YOUR_AUTHORIZED_SLURM_ACCOUNT"
export HPC3_WORKDIR="/YOUR/APPROVED/PROJECT/claude_hpc3"
export HPC3_PARTITION="highmem"
```

If you prefer, save these `export` lines in your **private local** `~/.zshrc`; they must not be committed to a public repo.

**LOCAL MAC:**

```bash
hpc3-reconnect
```

If account, workdir or partition were not exported, the current script prompts for them. It will ask SSH/Duo questions as needed, and may present a host fingerprint for the new compute node.

**Example expected output** (values shown only as examples):

```text
HPC3 SSH job: 12345678
Backup: /Users/YOUR_MAC_USER/.ssh/config.before_reconnect.ABC123
Job 12345678 | hpc3-XX-YY:6000
...
hpc3-XX-YY
YOUR_UCINETID
/your/home/path
SSH test passed. Open Claude Code and select hpc3-cpu.
```

If the job is queued, scheduling may take time; follow the log and rerun after it is ready. The example says nothing about your actual current allocation.

**Checkpoint:** You see **SSH test passed** and Claude Desktop's saved **hpc3-cpu** environment connects.

## Step 8. Your normal daily workflow

![Daily use](../figures/04-daily.svg)

1. Connect UCI VPN if required.
2. Open the **LOCAL MAC** terminal.
3. Run `hpc3-reconnect`.
4. Confirm **SSH test passed**; verify a new fingerprint with RCIC if shown.
5. Open Claude Desktop and select your existing `hpc3-cpu` environment.

You do **not** manually edit the hostname/port or create a new SSH key each day. SLURM allocations still expire, and the command must be run again after they end.

## Step 9. Troubleshooting / how to check the result

| Problem | What to do |
| --- | --- |
| `ssh hpc3` fails | Check VPN, authorized login, SSH key, Duo and official RCIC status. |
| `squeue` shows `PD` | Job pending; available capacity and policies affect scheduling. |
| `sacct` shows `TIMEOUT` | Old allocation expired. Run the helper again. |
| Claude says “Proxy or jump host didn’t connect” | First test `ssh hpc3`; then run the helper; then `ssh hpc3-cpu`. |
| “Host authenticity can't be established” | Independently verify fingerprint with RCIC; then accept only if trusted. |
| “Expected exactly one hpc3-cpu block” | Inspect local `~/.ssh/config`; ensure only one exact `Host hpc3-cpu` block with HostName and Port. |
| Existing server was not reused | Check the correct HPC3_WORKDIR, job name, job status and Slurm logs. Avoid manual duplicate allocations. |
| Claude won't use the new port | Clear explicit **SSH port** and **SSH key** in Claude and reconnect using the alias. |

For more scenarios, see [Troubleshooting](TROUBLESHOOTING.md).

## Safety and limitations

- This setup uses RCIC's official **user-mode SSH** server script on a **time-limited** compute-node allocation; it is not a permanent service.
- RCIC charges/allocates SLURM resources to the associated account. Idle allocations can consume quota.
- The personalized reconnection workflow succeeded on **December 11, 2026**. This **generalized repository script has not yet been live-tested across independent user configurations**, and automatic reuse should be validated before broad rollout.
- SSH keys must remain private and passphrase protected. Use RCIC-supported key registration and independently verify new server fingerprints.
- Never assume external AI processing is approved for sensitive, unpublished or regulated data without the applicable approvals.

## Source references

- [UCI RCIC: Logging in, SSH, keys, VS Code](https://rcic.uci.edu/account/login.html)
- [UCI RCIC: SLURM resource management](https://rcic.uci.edu/slurm/slurm.html)
- [UCI RCIC: Acceptable use](https://rcic.uci.edu/account/acceptable-use.html)
