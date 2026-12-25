#!/bin/bash
# fill.sh "Name" term... (folder editor open, fresh folder)
export PATH=$HOME/bin:$PATH
name=$1; shift
adb shell input tap 360 280; sleep 1; adb shell input text "$name"; sleep 0.5; adb shell input keyevent 66; sleep 1
adb shell input tap 523 457; sleep 2
first=1
for n in "$@"; do
  if [ $first = 0 ]; then adb shell input tap 662 202; sleep 0.5; else adb shell input tap 200 200; sleep 0.8; first=0; fi
  adb shell input text "$n"; sleep 1.3
  adb shell input tap 100 370; sleep 0.6
done
adb shell input tap 680 1517; sleep 1; adb shell input tap 360 1485; sleep 1.5
adb exec-out screencap -p > fill.png
