#!/bin/bash
export PATH=$HOME/bin:$PATH
sx=$1; sy=$2; dx=$3; dy=$4
adb shell "input motionevent DOWN $sx $sy; sleep 1.2; input motionevent MOVE $((sx+10)) $((sy+10)); sleep 0.3; input motionevent MOVE $(( (sx+dx)/2 )) $(( (sy+dy)/2 )); sleep 0.3; input motionevent MOVE $dx $dy; sleep 1.0; input motionevent UP $dx $dy"; sleep 1.2
