import json,glob,os,sys,urllib.request
D=sys.argv[1]; R=os.path.join(D,'raw'); M=os.path.join(D,'media'); os.makedirs(M,exist_ok=True)
def get(u,p):
    if os.path.exists(p) and os.path.getsize(p)>0: return
    req=urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'})
    with urllib.request.urlopen(req,timeout=120) as r, open(p,'wb') as f:
        while True:
            b=r.read(1<<20)
            if not b: break
            f.write(b)
def blocks_md(c):
    out=[];n=0
    for b in c.get('blocks',[]):
        t=b.get('text','');ty=b.get('type','')
        if ty=='header-one': out.append('## '+t)
        elif ty=='header-two': out.append('### '+t)
        elif ty=='unordered-list-item': out.append('- '+t)
        elif ty=='ordered-list-item': n+=1; out.append(f'{n}. '+t); continue
        elif ty=='blockquote': out.append('> '+t)
        elif ty=='code-block': out.append('    '+t)
        elif ty=='atomic': out.append('[embedded media/code]')
        else: out.append(t)
        n=0
    return '\n\n'.join(out)
def media(t,h,tag):
    lines=[];m=t.get('media') or {}
    for i,p in enumerate(m.get('photos') or [],1):
        u=p['url']; fn=f"{h}-{tag}photo{i}.jpg"; get(u+('?name=orig' if '?' not in u else ''),os.path.join(M,fn)); lines.append(f'- Image: media/{fn}')
    for i,v in enumerate(m.get('videos') or [],1):
        mp4=[x for x in v.get('variants',[]) if x.get('content_type')=='video/mp4']
        mp4.sort(key=lambda x:x.get('bitrate',0))
        pick=mp4
        fn=f"{h}-{tag}video{i}.mp4"; get(pick[-1]['url'],os.path.join(M,fn))
        lines.append(f"- Video: media/{fn} ({v.get('duration',0)/60:.1f} min, original by @{(v.get('publisher') or {}).get('screen_name','?')})")
    return lines
idx=[]
for f in sorted(glob.glob(os.path.join(R,'*.json'))):
    t=json.load(open(f,encoding='utf-8'))['tweet']; h=t['author']['screen_name']
    md=[f"# @{h} — {t['author']['name']}",f"Posted: {t.get('created_at')}  ",f"URL: {t['url']}  ",f"Likes {t.get('likes')} · Reposts {t.get('retweets')} · Replies {t.get('replies')} · Bookmarks {t.get('bookmarks')}",'','## Post text','',t.get('text') or '']
    links=[(e.get('replacement') or e.get('original')) for e in ((t.get('raw_text') or {}).get('facets') or []) if e.get('type')=='url']
    if links: md+=['','## Links in post','']+[f'- {l}' for l in links]
    ml=media(t,h,'')
    if ml: md+=['','## Media','']+ml
    q=t.get('quote')
    if q:
        md+=['',f"## Quoted post: @{q['author']['screen_name']}",q['url'],'',q.get('text') or '']
        qm=media(q,h,'quote-')
        if qm: md+=['']+qm
    a=t.get('article')
    if a:
        md+=['',f"## Article: {a.get('title')}",'',blocks_md(a.get('content') or {})]
    p=os.path.join(D,f"{h}.md"); open(p,'w',encoding='utf-8').write('\n'.join(md)); idx.append(h)
print('done',len(idx)); print(sorted(os.listdir(M)).__len__(),'media files')
