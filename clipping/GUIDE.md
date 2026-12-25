# Clipping: turn a long video into a short one

A beginner's path. Do one step at a time.

## You need
A YouTube account, CapCut (some features may be paid) and earphones.

## Steps
1. **Find a video you may use.** On YouTube, filter by Creative Commons and check the description says "reuse allowed". Prefer the owner's own channel. Keep the title, channel and link.
2. **Pick one moment** of 30 to 60 seconds that makes sense on its own, opens strongly and ends on a finished thought.
3. **Get the file.** Use your own footage, a file the owner gives you, or a download button (Internet Archive, Wikimedia Commons). YouTube's terms do not allow downloading without permission.
4. **Cut and make it vertical** (9:16). Remove long silences. Keep the face in frame.
5. **Captions.** Use auto captions, then read every word. A few words at a time, big, away from the bottom and right edge.
6. **Sound.** The voice must be clear. Only use music from YouTube's Audio Library or music you have a licence for.
7. **Title, description, credit.** Credit the title, channel, link and licence, and say you edited it. No credit, no post.
8. **Upload as private first**, check for copyright or region blocks, then publish.
9. **Learn.** After a few days compare views, percentage viewed and subscribers. Change one thing at a time.

## What tripped us up
* Film music got videos blocked worldwide.
* Some "free" stock tracks were recognised as released songs. Play your final sound to Shazam.
* Auto captions left junk such as `>>` on screen.
* A title card that did not move for 2 seconds slipped through.
* Bulk uploading hits a daily limit (about 100 for us).
* Giving credit is not the same as having permission.

## One command for later
Cuts 45 seconds from minute 1 and makes it vertical (needs ffmpeg):

    ffmpeg -ss 00:01:00 -t 45 -i talk.mp4 -vf "crop=ih*9/16:ih,scale=1080:1920" short.mp4
