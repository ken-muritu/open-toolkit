#!/bin/bash
# edge.sh PAGE_FROM sx sy direction(R|L) hold dx dy
export PATH=$HOME/bin:$PATH
goto(){ for i in $(seq 1 9); do adb shell input swipe 150 800 600 800 100; done; for i in $(seq 2 $1); do adb shell input swipe 600 800 150 800 100; sleep 0.5; done; sleep 0.8; }
goto $1; sx=$2; sy=$3; dir=$4; hold=$5; dx=$6; dy=$7
if [ $dir = R ]; then ex=712; back=560; else ex=6; back=160; fi
adb shell "input motionevent DOWN $sx $sy; sleep 1.3; input motionevent MOVE $((sx+12)) $((sy+10)); input motionevent MOVE $(( (sx+ex)/2 )) $sy; input motionevent MOVE $ex $sy; sleep $hold; input motionevent MOVE $back $((sy+10)); sleep 0.9; input motionevent MOVE $(( (back+dx)/2 )) $(( (sy+dy)/2 )); input motionevent MOVE $dx $dy; sleep 1.2; input motionevent UP $dx $dy"
sleep 1.5; adb exec-out screencap -p > edge.png
