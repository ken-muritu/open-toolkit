# Remote control: use a Windows laptop from your Linux laptop

You will be able to open a terminal on the Windows laptop, copy files both ways, and open its full desktop, from anywhere. Nothing is exposed to the internet: the two laptops talk over a private [Tailscale](https://tailscale.com) link.

Time: about 15 minutes. You need: the Windows laptop (call it **WIN**, Windows 10/11, ideally Pro) and your Linux laptop (**LIN**, Ubuntu/Debian/Fedora). Both on any Wi-Fi.

## 1. Tailscale on both laptops (5 min)
1. Make a free account at tailscale.com (sign in with Google or GitHub). **Use the same account on both laptops.**
2. WIN: download and install from tailscale.com/download, sign in.
3. LIN: `curl -fsSL https://tailscale.com/install.sh | sh` then `sudo tailscale up` and sign in.
4. On WIN open PowerShell and run `tailscale ip -4`. It prints an address like `100.x.y.z`. Write it down.

## 2. Get the toolkit on LIN
```
git clone https://github.com/ken-muritu/open-toolkit.git
cd open-toolkit/remote-control
sudo install -m 755 linux/remote /usr/local/bin/remote
```

## 3. Make your key and save the laptop (LIN)
```
remote add win <windows-username> <100.x.y.z>
remote key
```
`remote key` prints one long line starting with `ssh-ed25519`. Copy it. (This is your public key; it is safe to share. The private half never leaves LIN.)

## 4. One-time setup on WIN
Copy `remote-control/windows/setup.ps1` to WIN (USB stick, email to yourself, or download the repo ZIP from GitHub there). Open PowerShell **as administrator** and run:
```
Set-ExecutionPolicy -Scope Process Bypass
.\setup.ps1 -PublicKey "PASTE-THE-WHOLE-LINE-HERE"
```
It installs the SSH server, adds your key, turns password login off, lets in only Tailscale addresses, turns on Remote Desktop (Pro only) and stops the laptop sleeping while on power. It prints what it did. To reverse it: `.\setup.ps1 -Undo`.

## 5. Use it (LIN)
```
remote doctor win        # checks every link, tells you what to fix
remote ssh win           # terminal on the Windows laptop
remote ssh win dir       # run one command
remote put win notes.txt Documents   # send a file
remote get win Documents/notes.txt . # fetch a file
remote desktop win       # full desktop (asks for the Windows password)
```
For `remote desktop` install a client once: `sudo apt install freerdp3-x11` (or `remmina`).

## If something fails
`remote doctor win` names the broken step. Most common:
- **Does not answer ping:** WIN is off/asleep, offline, or on a different Tailscale account. Check the Tailscale icon on WIN.
- **SSH login refused:** WIN has no copy of your key: redo step 4 with the line from `remote key`.
- **Remote Desktop closed:** Windows Home cannot host it. Use `remote ssh`, or upgrade to Pro.
- **Windows asks to run as admin:** right-click PowerShell, "Run as administrator".

## Safety notes
- Only people signed in to *your* Tailscale account can reach the laptop. Do not share that login.
- Keep the Windows account password strong: Remote Desktop uses it.
- If the laptop is lent back or sold: run `.\setup.ps1 -Undo`, remove the key from `C:\ProgramData\ssh\administrators_authorized_keys`, and uninstall Tailscale.
