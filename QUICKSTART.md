# Quick start
1. Follow the official [UCI HPC3 login guide](https://rcic.uci.edu/account/login.html#using-vscode) and confirm your SSH login works.
2. Configure two aliases in your computer's ~/.ssh/config: hpc3 for the login node, and hpc3-cpu for an allocated compute node through ProxyJump hpc3.
3. Use your authorized SLURM account and approved project directory. Do not copy another lab's account.
4. Run the tested reconnect script on your MacBook.
5. In Claude Desktop select the hpc3-cpu SSH alias; leave explicit SSH port and key fields empty.
6. Verify newly encountered SSH fingerprints independently with RCIC.
![Daily workflow](figures/04-daily.svg)
