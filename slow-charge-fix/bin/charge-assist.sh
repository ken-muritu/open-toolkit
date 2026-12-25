#!/bin/bash
# charge-assist.sh status|on|off  - diagnose a slow/non-charging laptop and trade CPU speed for charge current.
# Safe for a live session: only changes the system76-power profile (EPP/turbo/max freq); kills nothing.
B=/sys/class/power_supply/BAT0; T=/sys/class/typec/port0-partner/usb_power_delivery/source-capabilities
STATE=${XDG_RUNTIME_DIR:-/tmp}/charge-assist.prev
snap(){ echo "battery: $(cat $B/status) $(( $(cat $B/capacity) ))%  rate=$(( $(cat $B/power_now)/1000 ))mW  energy=$(( $(cat $B/energy_now)/1000 ))mWh  load=$(cut -d' ' -f1 /proc/loadavg)"; echo "profile: $(system76-power profile 2>/dev/null | head -2 | tr '\n' ' ')"; }
case "$1" in
status|"")
  snap
  echo "charger offers (USB-C PD):"
  for p in $T/*:*; do [ -d "$p" ] || continue; n=$(basename $p)
    v=$(cat $p/voltage 2>/dev/null); [ -z "$v" ] && v="$(cat $p/minimum_voltage)-$(cat $p/maximum_voltage)"
    echo "  $n  $v  max $(cat $p/maximum_current)"; done
  echo "top CPU:"; ps -eo pcpu,args --sort=-pcpu | sed -n '2,5p' | cut -c1-110
  echo "verdict: no 15V/20V option above => charger too weak for this laptop; load eats the 15-25W. Use 'on' while charging."
  ;;
on)
  cur=$(system76-power profile 2>/dev/null | head -1 | sed 's/Power Profile: //')
  [ "$cur" != Battery ] && echo "$cur" > "$STATE"   # remember what to restore
  sudo -n system76-power profile battery 2>&1 | grep -v -e "scsi host" -e "Errors found" | grep -v '^$'   # scsi-host error is harmless
  sleep 8; snap ;;
off)
  p=$(cat "$STATE" 2>/dev/null); p=${p:-Balanced}; sudo -n system76-power profile "$(echo $p | tr 'A-Z' 'a-z')" 2>&1 | grep -v -e "scsi host" -e "Errors found" | grep -v '^$'
  sleep 3; snap ;;
*) echo "usage: $0 status|on|off"; exit 2;;
esac
