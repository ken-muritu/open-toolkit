# Case study: garbage bags poster (Murang'a), Nov 2026

From the first draft to three finished outputs: the poster, a WhatsApp Status page and a print version. Built with Claude Code and the Canva MCP on a Pop!_OS live USB.

## Brief (from the owner)
- Product: small garbage bags, Murang'a.
- Prices:
  - Ksh 30 each
  - **4 for Ksh 110** (saves Ksh 10)
- Contact: Call / WhatsApp 0700 000 000.
- Goal: sell bags. One editable master that gets updated, never re-versioned.

## Timeline

### 1. v4 → v5 "Garbage bags v5"
- Palette: lime #7BDA1A, red #FF3131, text #121212. It followed a design-class rule of 3–4 colours at most.
- The owner: *"make it editable such that we can always update it instead of creating different versions every other time."*
  This set the edit-in-place rule.
- Lesson: `recolor_element` fails on brush-stroke images.
  - Recolour them with ImageMagick and upload again.
  - Then use `update_fill`, followed by a `crop_media` reset.

### 2. New sales poster "Garbage bags – sales poster"
- Built from four Pinterest inspirations, split into Magic Layers.
- **Rejected first draft:** it read like a clean-up event (people, brooms, rubbish). The owner wanted the product sold, with the bag as the hero.
- **Premium restyle** (the owner loved it):
  - Colours: forest #0b3d20, cream #f6f3ea, gold #d4a72c, black.
  - Red was dropped in favour of gold.

### 3. Design-class techniques (saved)
- Gradient background instead of a flat green panel. Later versions got grain:.
- Blurred gold glow behind the bin:.
- Soft contact shadow, first version.
- Hand-drawn ring around the offer:.
- Inner ring on the price badge.
- Darker contact bar: #06240f.
- Not possible through the API: text outlines and hollow fonts.

### 4. "Is there more?" pass (saved)
- Grain on the gradient.
- Crossed-out **Ksh 120** next to the offer, in grey #8c8a7c with strikethrough.
- "Save Ksh 10" darkened to #7a5a0c for contrast on cream.
- Ring flipped horizontally and re-centred, so it no longer cuts through the "4".
  Checked on full-size exports, not thumbnails.
- Shadow rebuilt. The first one showed a faint rectangle at full size because the blur was clipped at the image edge.
  The fix was a wider transparent margin, checked by sampling the corner pixels' alpha.

### 5. QR code
- First attempts were blocked:
  - pip/segno were missing.
  - npx was blocked by the coding agent's permission check.
  - apt had no universe lists.
- The owner ran `sudo apt update && sudo apt install -y qrencode`.
- v1 opened a plain chat.
- **v2** opens WhatsApp with a ready message:
  `https://wa.me/2547XXXXXXXX?text=Hi! I saw your poster. I'd like to order garbage bags.`
  It uses `-l L` error correction, so there are fewer modules and it scans when smaller.
- The owner renamed the caption "Scan to chat" to **"Scan to Order"** in Canva, and that wording is kept.

### 6. Size hierarchy (2720×3264)

| Element | Size (px) |
|---|---|
| GARBAGE | 800 |
| BAGS | 495 |
| Offer | 124 |
| Contact line | 130 |
| Save line | 84 |
| Badge | 82 |
| Murang'a | 84 |
| Features | 72 |
| Scan to Order | 44 |
| QR code | 340 |

### 7. WhatsApp Status 9:16, first version (flattened)
- Page 1 was exported and composed with ImageMagick onto dark top and bottom fills (#07140b / #06240f).
- A gold line was added: "Reply to this status to order".
- **Mistake caught before saving:** a "Delivered to you · Pay on delivery" line had been invented and was deleted.
  Never add claims the owner hasn't confirmed.

### 8. "Make both editable"
- `resize-design` to 2160×3840 gave a copy,. Its elements were editable but the layout was broken:
  - white gap in the middle
  - GARBAGE and BAGS overlapping
  - the bin had drifted out of place
- The page was rebuilt element by element:
  - gradient from 0 to 2240
  - cream panel from 2240 to 3200
  - contact bar from 3200 to 3840
  - clear space at the top for WhatsApp's status bar
  - call to action at 92 px gold
- Merged into the master with `merge-designs`, which allows **one operation per call**:
  1. Insert the new page after page 1.
  2. Check pages 2 and 3 with `read-design`. The old page 3 held only an image and one line of text.
  3. Delete page 3.

### 9. Print version, A4 2480×3508)
Laid out to be read from a distance:

| Element | Print size |
|---|---|
| Headline | 700 px |
| Offer | 120 px |
| Phone | 120 px |
| QR | 540 px (about 46 mm on A4) |

- "Scan to Order" sits beside the QR at 64 px.
- Edges are kept clear for printer borders.
- The PDF export ignored `size: a4` and came out 656×928 mm. It was scaled to a true A4 page with Ghostscript, then rendered back to check.

## Outputs
One editable master (poster page plus Status page), a print layout, a poster PNG (2160×2592), a Status PNG (1080×1920) and a true A4 print PDF that also prints at A3.

## Lesson for next time
Ask for a real product photo, size and delivery details up front, and test-scan the QR code on a real printout.
