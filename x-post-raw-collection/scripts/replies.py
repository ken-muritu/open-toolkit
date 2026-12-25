import json,glob,os,urllib.request,re
M='media'
def get(u,p):
    if os.path.exists(p) and os.path.getsize(p)>0: return
    try:
      req=urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})
      with urllib.request.urlopen(req,timeout=120) as r, open(p,'wb') as f: f.write(r.read())
    except Exception as e: print('FAILED',u,e)
alllinks={}
for f in sorted(glob.glob('raw/threads/*.json')):
    d=json.load(open(f,encoding='utf-8')); st=d['status']; a=st['author']['screen_name']
    rp=d.get('replies') or []; out=[f'# Replies to @{a}',st['url'],'','## Author\'s own replies','']; n=0
    for r in rp:
        if r['author']['screen_name']!=a: continue
        n+=1; out+=[f"**Reply {n}** ({r.get('created_at','')[:16]}) {r['url']}",'',r.get('text') or '']
        for e in ((r.get('raw_text') or {}).get('facets') or []):
            if e.get('type')=='url': out.append(f"- Link: {e.get('replacement') or e.get('original')}")
        for i,p in enumerate(((r.get('media') or {}).get('photos')) or [],1):
            fn=f"{a}-reply{n}-photo{i}.jpg"; get(p['url'],os.path.join(M,fn)); out.append(f'- Image: media/{fn}')
        for i,v in enumerate(((r.get('media') or {}).get('videos')) or [],1):
            mp4=sorted([x for x in v.get('variants',[]) if x.get('content_type')=='video/mp4'],key=lambda x:x.get('bitrate',0))
            if mp4: fn=f"{a}-reply{n}-video{i}.mp4"; get(mp4[-1]['url'],os.path.join(M,fn)); out.append(f'- Video: media/{fn}')
        out.append('')
    if n==0: out.append('(none)')
    out+=['',f'## Other replies (first page, {len(rp)-n})','']
    for r in rp:
        if r['author']['screen_name']==a: continue
        t=(r.get('text') or '').replace('\n',' ')
        out.append(f"- @{r['author']['screen_name']}: {t}")
        for l in re.findall(r'https?://\S+',t): alllinks.setdefault(a,[]).append(l)
    open(f'{a} - replies.md','w',encoding='utf-8').write('\n'.join(out)+'\n')
    print(a,'author replies',n)
print('links in others\' replies:',{k:len(v) for k,v in alllinks.items()})
