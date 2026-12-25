#!/usr/bin/env bash
# Usage: verify_videos.sh "<project dir>"  — make every media/*.mp4 match the server size (resume with curl -C -)
set -u; cd "$1"
PYTHONIOENCODING=utf-8 python -I - <<'PY' | tr -d '\r' > /tmp/xvids.tsv
import json,glob
for f in glob.glob('raw/*.json'):
    t=json.load(open(f,encoding='utf-8'))['tweet'];h=t['author']['screen_name']
    for tag,src in (('',t),('quote-',t.get('quote') or {})):
        for i,v in enumerate(((src.get('media') or {}).get('videos')) or [],1):
            mp4=sorted([x for x in v['variants'] if x.get('content_type')=='video/mp4'],key=lambda x:x['bitrate'])
            if mp4: print(f'media/{h}-{tag}video{i}.mp4\t{mp4[-1]["url"]}')
PY
while IFS=$'\t' read -r p u; do
  s=$(curl -sI "$u" | grep -i 'content-length' | head -1 | tr -dc 0-9)
  for i in 1 2 3 4 5 6 7 8; do l=$(stat -c%s "$p" 2>/dev/null || echo 0); [ -n "$s" ] && [ "$l" -ge "$s" ] && break; curl -s -C - -o "$p" "$u"; done
  echo "$p $(stat -c%s "$p")/$s"
done < /tmp/xvids.tsv
