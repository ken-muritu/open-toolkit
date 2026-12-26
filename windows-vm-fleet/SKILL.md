---
name: windows-vm-fleet
description: Run a small fleet of Azure Windows Server VMs from one "super VM" - clone them across regions, join them with Tailscale, fan PowerShell out over SSH with a retry queue, install many browsers for cross-browser testing, and watch the spend. Use for "set up several Windows VMs", "run a command on all my VMs", "control VMs from one machine", "test my site in many browsers".
---
# Windows VM fleet

One VM (the super VM) holds an SSH key and a hosts file, and drives the rest.

## Before you start
- **Work out the cost first.** Count compute *and* disks, per day, against your budget. A free-trial credit can vanish in days with ten VMs. Keep the spending limit on, and set a budget alert.
- Regional core quotas are small on new accounts. Spread VMs across regions, or ask for more quota.
- Only automate machines you own, and respect the terms of the sites you visit. This is for administration and testing, not for generating traffic or views.

## Steps
1. **Build one VM well**, then copy it: `scripts/clone.sh` (snapshot -> copy to region -> disk -> VM).
2. **Prepare each VM** with `scripts/prep.ps1 -PublicKey '<your ssh public key>'` through `az vm run-command`. It installs Tailscale (signature checked) and OpenSSH, and limits SSH to the tailnet.
3. **Join Tailscale** with a tagged auth key. Never print the key; revoke it if it appears in any log or chat. In the ACL allow `tag:vm -> tag:vm` on tcp:22.
4. **Close public RDP** (NSG deny on 3389) only after you have signed in over the tailnet.
5. **On the super VM** put `all.ps1` and `vms.ps1` in `C:\fleet`, with `hosts.txt` (`name ip` per line), the private key `id`, and `FLEET_USER` set to your admin account.

## Commands
    all 'cmd'               every VM, output per machine
    all -d 'cmd'            inside the signed-in desktop session
    all -on vm2,vm3 'cmd'   chosen VMs
    all -pending            commands queued for VMs that were unreachable
    vms                     who is online
To deliver the queue, schedule `all.ps1 -flush` every minute.

## Cross-browser testing
Copy these scripts to `C:\browsers` first. `scripts/browsers.ps1` installs about 40 browsers with winget and checks that each one really requests a page from a local server; results land in `C:\browsers\status.csv`. `scripts/close-all.ps1` closes them (register `polite.ps1` as an interactive scheduled task named `PoliteClose`; `tidy.ps1` clears the "restore session?" flags).

## Gotchas we hit
- The retry task must run as the admin user (S4U), not SYSTEM: SSH rejects the key's permissions.
- `-d` needs a signed-in desktop. After a reboot, sign in once.
- Clones keep the source's Windows computer name. Rename them, or key on your own names.
- Use tailnet IPs in `hosts.txt`. An exit node changes a VM's public source IP and silently breaks IP allow-lists.
- 64 GB OS disks fill up with many browsers, auto-updates and the pagefile. Use 256 GB and a fixed pagefile.
- 8 GB of RAM cannot show 40+ browser windows at once. Test in batches.
- A process count is not a window count. Verify with screenshots.
- Azure device-code login can be blocked by security defaults; use browser login.
- Passing scripts over SSH: use `-EncodedCommand` and filter the CLIXML noise.
