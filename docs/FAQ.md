# Frequently asked questions

**Does this run forever?** No. SLURM allocations have time limits.

**Will everyone use the same account?** No. Every researcher needs their own authorized allocation account.

**Can it bypass VPN/Duo?** No.

**Can we use restricted research data with external AI?** Only when institutional, PI, grant and applicable IRB approvals permit it.

**Is this official UCI documentation?** No. Follow the linked UCI RCIC instructions.


**Can I connect from both my home and office laptops?** Yes, for the **same authorized account owner**, with **different, passphrase-protected private SSH keys on each device**, separately registered public keys, and independently configured local SSH aliases. Follow [multiple-laptop instructions](MULTIPLE_LAPTOPS.md).

**Should I copy my private key from office laptop to home laptop?** **Never.** RCIC explicitly requires a separate private key and password for every device.

**Will the same SLURM job be available from both devices?** The running user-mode SSH server may accept connections from multiple devices owned by the same user, but automatic job reuse and simultaneous Claude sessions have not been independently tested. Use the same approved work directory, and separate per-device Git worktrees to avoid conflicts.
