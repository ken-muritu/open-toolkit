---
name: android-phone-control
description: Control an Android phone from a Windows PC with a one-click panel (scrcpy + adb) that connects over the cable, the USB-tether network or the phone's Wi-Fi hotspot, opens the phone screen at its real-world size, and lets you choose whether phone sound plays on the PC or the phone. Also covers stabilising a phone used as the PC's internet (USB tethering and hotspot together, Bluetooth as a third link) and diagnosing drops. Use for "control my phone from the PC", "mirror my phone", "phone hotspot keeps dropping", "use USB tethering and hotspot together", "adb says offline/unauthorized", "phone sound plays on the PC", or setting up the Phone Control shortcut.
---

# Android phone control + tethering (Windows)

Built and verified on **29 November 2026** with a Samsung Galaxy A20s (SM-A207F, Android 11, 720x1560 at
265 dpi) and a Windows 11 laptop on a 1280x1024 monitor (34x27 cm). Every number below was measured then.

## What you get

- `scripts/install.ps1` downloads the latest scrcpy (it bundles its own adb), copies the panel next to it and
  adds "Phone Control" shortcuts on the Desktop and in the Start menu. Pinning to the taskbar must be done by
  hand (right-click > Pin to taskbar) because Windows 11 blocks programs from pinning.
- `scripts/PhoneControl.ps1` is the panel. On launch it:
  1. finds the phone over the cable, then the USB-tether gateway, then the hotspot gateway (port 5555), and
     opens the phone screen without any click (about 11 s from the shortcut);
  2. switches on Wi-Fi control (`adb tcpip 5555`) while the cable is in, so the phone stays reachable unplugged;
  3. opens the window at the phone's real size (phone px / phone dpi x monitor px-per-mm from EDID).
     Measured result: 260x564 px = 69x149 mm against the real 69x150 mm screen. The window stays resizable;
  4. offers **Phone sound plays on: This PC / The phone**. "The phone" adds `--no-audio`. The choice is saved in
     `%APPDATA%\PhoneControl\settings.json`, and switching reopens the window so it applies at once;
  5. allows one panel at a time, shows errors in the panel, and brings itself back to the front after each action.
- Mirroring uses `--max-size=1024 --max-fps=30 --video-bit-rate=4M` to keep the phone cooler.
- Set the window title with `install.ps1 -Title "Galaxy A20s"` (stored in `PHONE_CONTROL_TITLE`). The default is "Phone".

Install: `powershell -ExecutionPolicy Bypass -File scripts\install.ps1` (default folder `%USERPROFILE%\tools`).
The phone needs Developer options > USB debugging on and "Allow USB debugging?" accepted once.

## Phone as the PC's internet: run the links together

Android runs Wi-Fi hotspot, USB tethering and Bluetooth tethering at the same time. Windows prefers the wired
link automatically (measured interface metric 25 for USB vs 55 for Wi-Fi), so the hotspot becomes the fallback.

- Turn USB tethering on with the Settings switch: `adb shell am start -a android.settings.TETHER_SETTINGS`,
  dump the UI (`uiautomator dump`) and tap the third `android.widget.Switch` (hotspot, Bluetooth, USB, Ethernet).
  The new adapter ("Remote NDIS based Internet Sharing Device") takes a few seconds to come up.
- Unplugging the cable or restarting the phone turns USB tethering off. Turn it on again the same way.
- Bluetooth tethering also needs the PC paired with the phone and joined to it as an access point. It's slow
  (about 1-2 Mbps), so use it only as a last resort.
- **All the links share the phone's mobile data.** They protect against the hotspot or cable dropping, not
  against the signal dropping.

## Diagnosing drops (check these first)

1. Windows Wi-Fi log: `Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-WLAN-AutoConfig/Operational'; Id=8003,8001}`.
   "Disconnected by the driver" = the phone's hotspot dropped the PC. "By the user" = someone toggled Wi-Fi.
2. Phone data: `dumpsys telephony.registry` shows `mDataRegState` (per SIM) and signal level. On dual-SIM phones,
   one SIM can sit on weak 3G while the other has LTE; put mobile data on the LTE SIM.
3. Heat and battery: `dumpsys battery` (temperature is in tenths of °C). At about 48 °C and 12 % on a laptop
   USB port, the phone was throttling. Wall charger, no case, airflow.
4. Hotspot timeout: `dumpsys wifi | grep mTimeoutEnabled` (it was already false, so not the cause).

## Gotchas (each one cost time)

- **Never `svc usb setFunctions rndis`** to start tethering. It left adb stuck "offline" until the cable was
  replugged. Use the Settings switch.
- After `adb tcpip 5555` the phone stops answering adb on the USB cable itself. Connect to the USB-tether gateway
  IP instead (it still runs over the cable). The panel does this.
- Use scrcpy's bundled adb only. Two different adb versions fight over the server on port 5037.
- `Get-NetIPConfiguration` took **12.6 s** on this laptop. `Get-NetRoute -DestinationPrefix 0.0.0.0/0` plus
  `Get-NetAdapter` gives the same gateways in 0.06 s.
- PowerShell variables are case-insensitive: `$Mirror` and `$mirror` are the same variable (it wiped the scrcpy
  arguments). Windows PowerShell 5.1 also mangles quotes inside native arguments
  (`adb shell 'grep "a b"'` breaks), so parse adb output on the PC side.
- `Start-Process -ArgumentList` joins arguments without quoting. A window title with a space needs inner quotes.
- `Start-Process -WindowStyle Hidden` on scrcpy hides the phone window. Use `-NoNewWindow` from the hidden panel.
- Calling a function with `-and` straight after it (`Test-X -and $y`) passes `-and` as an argument. Wrap the call in parentheses.
- Android 11-12 can play sound on the PC or the phone, not both. `--audio-dup` needs Android 13+.
- When testing the panel by simulating clicks, make sure nobody else is using the mouse. Simulated clicks that
  happen alongside real ones give misleading results.

## Verify (don't call it done without these)

- Launch from the shortcut and time it until a `scrcpy` process has a main window with the expected title.
- Read the scrcpy command line (`Get-CimInstance Win32_Process -Filter "Name='scrcpy.exe'"`) to confirm the
  `--window-width/--window-height` and `--no-audio` flags match the panel settings.
- Measure the window client rect and convert it to mm with the monitor's px/mm.
- `curl https://www.google.com/generate_204` returns 204, and `Find-NetRoute -RemoteIPAddress 8.8.8.8` shows the USB adapter.
