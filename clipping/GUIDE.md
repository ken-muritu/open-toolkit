# Clipping: turn a long video into a short

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/steps-dark.svg">
  <img alt="Find, pick, cut, caption, sound, credit, check, learn" src="../assets/steps-light.svg" width="100%">
</picture>

You take a longer video (a talk or interview), cut out one strong moment, make it vertical, add captions and post it as a YouTube Short, Reel or TikTok.

**You need:** a YouTube account, CapCut (free editor; some features may be paid) and earphones. Everything in this path is free.

## Steps
### Step 1: Find a video you are allowed to use
- Search a topic you like on YouTube.
- Tap Filters, then choose Creative Commons.
- Open the description and check it says Creative Commons Attribution licence (reuse allowed).
- Prefer the original owner's channel (a university, a conference, the speaker). Some people mark videos they do not own.
- Keep the title, channel name and link. You will need them for credit.

**Done when: you have one video link.**

### Step 2: Pick one moment
- Watch and note the start time of a part that runs 30 to 60 seconds.
- It must make sense to someone who has not seen the rest.
- It should open with something that stops the thumb: a surprising number, a strong opinion, a question or a story.
- It should end on a finished thought.

**Done when: you can say in one sentence why a stranger would watch it.**

### Step 3: Cut and make it vertical
- First get the video file. Easiest and safest to practise with: a video you filmed yourself, or one the owner sends you or offers as a download (the Internet Archive and Wikimedia Commons have download buttons, so check each file's licence).
- About YouTube videos: we used a free command line tool called yt-dlp. YouTube's terms do not allow downloading without permission, even for many Creative Commons videos, so know that risk before you do it.
- In CapCut, start a new project and import the file.
- Set the ratio to 9:16.
- Cut to your start and end. Remove long silences.
- Zoom or move the picture so the speaker's face stays in the frame, a bit above the middle.

**Done when: it plays well with no dead air.**

### Step 4: Captions
- Use auto captions, then read every single word. Names and numbers are often wrong.
- Show only a few words at a time, big, bold, with a shadow or box behind them.
- Keep them away from the very bottom and right side, where the app buttons sit.
- Delete leftovers like >> or [laughter].

**Done when: you can follow it with the sound off.**

### Step 5: Sound
- The voice must be clear. Music is optional.
- If you add music, use YouTube's own Audio Library when uploading. Never use film or popular songs.

**Done when: you understand every word on your phone speaker.**

### Step 6: Title, description and credit
- Title: short and clear, about the one idea.
- Description: one exact quote from the clip, one line of context, one either-or question ending with Tell me below, 3 hashtags.
- Credit at the bottom: video title, channel name, link, the licence (CC BY) and that you edited it.

**Done when: the credit is in. No credit, no post.**

### Step 7: Upload and check
- Upload as private or unlisted first.
- Look for copyright or region blocks in YouTube Studio.
- Check facts and numbers that appear on screen.
- Then make it public or schedule it.

### Step 8: Learn from the results
- After a few days, look at views, average percentage viewed and subscribers gained.
- Change one thing at a time: the opening line, the length, the caption style or the ending.
- Compare similar clips, then keep what works.

## Results
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/youtube-dark.svg">
  <img alt="30 videos over 1,000 views, 453k views in total, 13 over 10,000, best 126k" src="../assets/youtube-light.svg" width="100%">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/top-videos-dark.svg">
  <img alt="Views for the eight most viewed videos" src="../assets/top-videos-light.svg" width="100%">
</picture>

- Top five: [Don't Buy That House](https://youtu.be/Aq-yx_uXwuc) (126k), [Google raised $85B](https://youtu.be/NihhdXPdJpc) (34k), [Michael Caine, Use the Difficulty](https://youtu.be/p0_eAA5L6aI) (31k), [Why this millionaire investor rents](https://youtu.be/SNRqgmGbPQQ) (28k), [AI doom is utter nonsense](https://youtu.be/iGIm49cLlww) (26k).
- What they share: one clear idea each, 33 to 60 seconds, and a title built on a strong opinion, a number or a quote.
- Subscribers went from 19 (27 November 2026) to 368 (10 December), with posters and messages running too, so the clips were not the only reason.
- Many of these came from interviews that were **not** Creative Commons. Giving credit is not the same as permission, so we do not recommend that route.

## Lessons
- Film music as background: three Shorts were blocked worldwide.
- Free stock music: the tracks we tried were recognised as released songs, so we dropped them.
- Auto captions: junk like >> showed up on screen until we cleaned it.
- Mass uploading: YouTube stopped us after about 100 uploads in a day, and the next day only one more got through before it refused again.
- Designs that looked like a template got rejected. Copy the quality of a video you admire, not its content.
- Stock footage sites: some clips are marked Restricted, so check each clip's page before using it.
- Numbers and names: check them against the source. We had to correct one claim about who paid for something.
- Posting the same footage again and again may be treated as repetitive content by YouTube.
- Low-end laptops: rendering was slow, so we moved it to the cloud.
- Before uploading in bulk, watch a few frames of every clip. Small mistakes repeat in every video.
- Loud and quiet: keep the voice clearly above any music.
- Subscribe endings: a plain card at the end looked generic, so we replaced it with a channel card, a click, a bell and a headline. We have not measured whether it wins more subscribers.
- Still pictures: a title card that did not move for 2 seconds got past our checks. Keep something moving, even a slow zoom.
- Talks that are mostly small slides do not work in a vertical video. We dropped one.
- Scheduling apps are one more thing that can break. Ours stopped, so we now schedule inside YouTube.

## Worth trying next (not proven)
- Ask for the subscribe with a reason, for example: subscribe for more on money.
- Put the subscribe card over the last 2 seconds while the clip still plays, not on a frozen frame.
- Split screen: proof footage on top, speaker at the bottom, 1 to 3 word captions on the join.

## Tools, when you want to go faster
| Tool | What we use it for |
|---|---|
| **Claude (Claude Code)** | helps pick moments and writes the editing code. Paid. |
| **Whisper (faster-whisper)** | free, turns speech into captions with timings. |
| **ffmpeg** | free, cuts and crops from a command line. |
| **Remotion** | video made with code, for animated captions and graphics. Check its licence if you use it for a company. |
| **Blender** | free 3D. Very slow on a weak laptop. |
| **ElevenLabs** | AI sound effects and music. Paid for the features we used. |
| **Canva** | covers and posters. |
| **Buffer** | schedules posts to several platforms. |
| **GitHub Actions** | renders videos in the cloud. One test took about 3 minutes, against 8 to 36 on a laptop. |
| **Shazam** | free. Play your finished sound to it. If it names a song, expect a copyright claim. |
| **HyperFrames** | free, makes video from web page code. We used it for title cards and captions. |
| **Other free video kits found on X** | we ran eight. One caught frozen pictures well, and one made the nicest promo but had no licence, so we built nothing on it. Skip these while you are learning. |

Cut 45 seconds from minute 1 and make it vertical:

    ffmpeg -ss 00:01:00 -t 45 -i talk.mp4 -vf "crop=ih*9/16:ih,scale=1080:1920" short.mp4

## Before every post
- [ ] Allowed to use the source.
- [ ] Makes sense on its own.
- [ ] Strong first 2 seconds.
- [ ] Face visible, captions correct.
- [ ] No risky music.
- [ ] Credit in the description.
- [ ] No blocks in YouTube Studio.

---
Made by **[Kennedy Muritu](https://linktr.ee/muri_tuu)** · [Daelus](https://www.daelus.co.ke), Nairobi. MIT licensed.
