---
name: x-post-raw-collection
description: Collect everything from a list of X (Twitter) post links before studying them — full text, quoted posts, X articles with figures, every image at original size, every video at highest quality (size-verified), author thread replies, other replies, linked sites and GitHub repos — into one folder with an INDEX.md. No login needed. Use for "go through these X posts end to end", "get all the raw data from these tweets", "download the videos/images from these posts", or a research rabbit hole that starts from X links.
---

# X post raw collection

Raw first, study later. Do not summarise until everything is on disk and verified.

## Output

`<your folder>/<Project> (<date>)/`

- `<handle>.md` — post text, links, quoted post, media list (X articles: `<handle> - article.md` with figures inline)
- `<handle> - replies.md` — author's own replies (threads, source links) + first page of other replies
- `media/` — images `?name=orig`, videos highest-bitrate mp4; article figures in `media/<handle>-article/`
- `repos/` — `git clone --depth 1`; README + `repo.json` only for huge engines (Blender, Godot, three.js, Babylon.js)
- `sites/` — homepage HTML snapshot per linked site + `index.txt` (url | status | bytes | title)
- `raw/` — untouched JSON per post and `raw/threads/` per conversation
- `INDEX.md` — table of posts, what each holds, and a **Gaps** section

## Steps

1. **Fetch JSON** (no login): `curl -s https://api.fxtwitter.com/status/<id> -o raw/<id>.json` for each post id (dedupe links first). Conversation (thread + replies): `https://api.fxtwitter.com/2/conversation/<id>` → `raw/threads/<id>.json`.
2. **Posts + media**: `python -I scripts/collect.py "<project dir>"` writes `<handle>.md` and downloads photos/videos (highest bitrate). Set `PYTHONIOENCODING=utf-8` on Windows.
3. **Verify videos** with `bash scripts/verify_videos.sh "<project dir>"` — compares each mp4 with the server `Content-Length` and resumes with `curl -C -` until equal. Required: Python urllib silently stopped one 113 MB video at exactly 25 MiB.
4. **Replies**: `python -I scripts/replies.py` (run inside the project dir) → `<handle> - replies.md`, downloads media in author replies.
5. **X articles**: `python -I scripts/article.py "<project dir>" <id>` → full article with figures. `ApiGif` figures are mp4 at `https://video.twimg.com/tweet_video/<thumb-id>.mp4`; PNG figures keep `.png`.
6. **Links**: snapshot each linked site (`curl -sL -A Mozilla/5.0`), shallow-clone each GitHub repo, YouTube links → metadata via YouTube Data API (your own `YOUTUBE_API_KEY`). Domains that do not resolve: try the obvious spelling fix, record both in Gaps.
7. **INDEX.md**. Report counts (posts, images, videos, repos, sites) and Gaps.

## Gotchas

- Windows Python writes `\r\n`; strip `\r` before feeding URLs to curl in a bash loop (empty Content-Length otherwise).
- `facets` of type `url` hold links in `replacement`/`original`, not `expanded_url`.
- Article blocks: `atomic` blocks point via `entityRanges[].key` to `content.entityMap[]` (list; match on `key`), MEDIA → `mediaItems[].mediaId` → `article.media_entities[].media_info.original_img_url`.
- DM-gated lead magnets ("comment X and I'll send it") cannot be collected — list in Gaps.
- Do not download YouTube videos; save metadata and link.
- Only the first page of other people's replies comes back; say so.

## Next stage (study)

Transcribe videos with the audio pipeline (`audio-series-transcription-compilation`, Modulate), read images in contact sheets, then study repos/sites.
