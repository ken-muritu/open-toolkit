# YouTube Shorts playbook

How we run our channel, [Ken.M](https://youtube.com/@muri_tuu), with Claude Code. Cutting clips step by step is in the [clipping guide](../clipping/GUIDE.md).

On our channel, 30 videos have passed 1,000 views, about 453,000 between them. The best has about 126,000.

## What worked
- **Money and AI topics**, told by someone who knows them.
- **A first line that argues, counts or asks.** Story openings did less for us.
- **A direct title.** Our best: "Don't Buy That House".
- **Built for the Shorts feed.** That is where most of our views came from, so the first seconds matter most.
- **Older voices giving advice** drew strong likes and subscribes.

## One Short, end to end
1. **Source:** footage you may use (your own, licensed, CC BY or public domain). Keep the credit line.
2. **Cut** one complete idea. It should make sense with nothing before it.
3. **Caption** every word, then read them. Auto-captions leak `>>` and `[laughter]`.
4. **Sound:** voice clear, music well under it, about -14 LUFS overall.
5. **Ending:** a short subscribe card that looks like yours, not a template.
6. **Check:** a contact sheet of frames, the duration, the loudness, any number spoken or shown.
7. **Description:** a real quote, one line of context, a question, a few hashtags, then the credit.
8. **Approve, then schedule.** A person says yes before anything goes live.

## Copyright
- A commercial song or film clip can block a video in every country. It happened to us.
- Use music you own or licence, or YouTube's Audio Library. Test "free" tracks before trusting them.
- After uploading, open Studio and check restrictions, or ask the API for `contentDetails.regionRestriction`.
- A claim is not a strike, but a blocked video plays for nobody.

## Scheduling with the YouTube Data API
- Upload as `private` with `status.publishAt`; YouTube publishes it at that time.
- An upload or an update costs quota, and a channel also has its own daily upload limit. We hit it at about 100 in a day.
- Keep a `done.json` of uploaded IDs so a rerun never uploads twice.
- Run long queues on a server, not a laptop that sleeps.
- To pause everything: stop the scheduler first, then set videos to `private` (this also clears `publishAt`). Save the old settings so you can undo it.
- Prefer private over delete. Deleting loses views and comments for good.

## Comments
Draft replies with Claude, approve them yourself, then post. Hold anything abusive for review instead of answering it.

## Habits that saved us
- Change one thing per batch and compare after a week in Studio.
- Don't flood a channel with re-cuts before you know how the first few did.
- Verify on YouTube, not just in your script's log.
- Never buy or fake views or subscribers.
