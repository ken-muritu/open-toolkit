#!/bin/bash
export PATH=$HOME/bin:$PATH
adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml $1 >/dev/null 2>&1
python3 -I - $1 <<'P'
import re,sys
t=open(sys.argv[1]).read()
for m in re.finditer(r'<node[^>]*?text="([^"]*)"[^>]*?content-desc="([^"]*)"[^>]*?bounds="(\[[^"]*)"',t):
    if m.group(1) or m.group(2): print(repr(m.group(1)),repr(m.group(2)),m.group(3))
P
