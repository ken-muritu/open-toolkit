# Usage: python -I article.py "<project dir>" <tweet id>  — X article -> "<handle> - article.md" with all figures
import json,urllib.request,os,sys
D,tid=sys.argv[1],sys.argv[2]; os.chdir(D)
tw=json.load(open(f'raw/{tid}.json',encoding='utf-8'))['tweet']; h=tw['author']['screen_name']; a=tw['article']
M=f'media/{h}-article'; os.makedirs(M,exist_ok=True)
em={str(e['key']):e['value'] for e in a['content']['entityMap']}
mi={m['media_id']:m['media_info'] for m in a['media_entities']}
def get(u,p):
    with urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'}),timeout=60) as r: open(p,'wb').write(r.read())
def fetch(info,base):
    if info.get('__typename')=='ApiGif':
        tid2=info['preview_image']['original_img_url'].split('/')[-1].split('.')[0]; p=base+'.mp4'; get(f'https://video.twimg.com/tweet_video/{tid2}.mp4',p); return p
    u=info['original_img_url']; p=base+os.path.splitext(u)[1]; get(u+'?name=orig',p); return p
out=[f"# {a['title']}",'',f"Source: {tw['url']}",'']
c=a.get('cover_media')
if c: out.append(f"![cover]({fetch(c['media_info'],M+'/00-cover')})")
n=fig=0; links=[]
for b in a['content']['blocks']:
    t,ty=b['text'],b['type']
    for r in b.get('entityRanges',[]):
        e=em.get(str(r['key']),{})
        if e.get('type')=='LINK': links.append((t[r['offset']:r['offset']+r['length']],e['data'].get('url')))
        if ty=='atomic' and e.get('type')=='MEDIA':
            for it in e['data'].get('mediaItems',[]):
                fig+=1; cap=e['data'].get('caption',''); p=fetch(mi[it['mediaId']],f'{M}/fig{fig:02d}')
                out.append(f"![{cap}]({p})\n\n*{cap}*")
    if ty=='atomic': continue
    pre={'header-one':'## ','header-two':'### ','unordered-list-item':'- ','blockquote':'> '}.get(ty,'')
    if ty=='ordered-list-item': n+=1; pre=f'{n}. '
    else: n=0
    out.append(pre+t)
if links: out+=['','## Links in the article','']+[f'- {x} -> {u}' for x,u in links]
open(f'{h} - article.md','w',encoding='utf-8').write('\n\n'.join(out)); print('figures',fig,'links',len(links))
