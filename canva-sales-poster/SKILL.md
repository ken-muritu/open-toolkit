---
name: canva-sales-poster
description: Build or refine a premium product sales poster in Canva through the Canva MCP, then derive a WhatsApp Status (9:16) page and an A4/A3 print version, all fully editable. Covers design-class techniques (gradient, grain, glow, shadow, hand-drawn ring), price psychology (crossed-out price), size hierarchy, a WhatsApp QR with a pre-written message, and the Canva API gotchas that bite. Use for "make a poster for my product", "refine the poster", "status version", "print version", "QR code that opens WhatsApp", or any Canva poster edit.
---

# Canva sales poster

Worked example and full history: `reference/garbage-bags-case-study.md`.
Effect layers: `scripts/make-layers.sh`.

## Rules (non-negotiable)
1. **One master design, edited in place.** No version copies. Canva history covers rollback.
   Copies made by `resize-design` are working copies only: merge the page back or keep them as a clearly named format variant.
2. **Commit only after the owner says "save".** Show the thumbnail and a short change list first.
3. **Sell the product.** The product is the hero. No people cleaning, no brooms, no "event" imagery.
4. **Never invent facts.** Delivery, payment terms, sizes, guarantees: only what the owner gave.
   (A "Delivered to you · Pay on delivery" line was added once without approval and had to be removed.)
5. **Keep the owner's wording.** If the owner edits text in Canva (e.g. "Scan to Order"), that wins.
6. When something fails, find another route that keeps the intent, then say what changed.

## Workflow
1. **Inspiration → layers.** From Pinterest `pin.it` links, the page's og:image is a placeholder.
   Use `widgets.pinterest.com/v3/pidgets/pins/info/?pin_ids=ID` and swap `564x` for `originals`.
   Import into Canva and run separate-image-layers to get editable parts.
2. **Palette, max 3–4 colours.** Garbage bags: forest #0b3d20, cream #f6f3ea, gold #d4a72c, black. Dark gold text #7a5a0c is used for contrast on cream.
3. **Effects as uploaded PNGs** (`scripts/make-layers.sh`): gradient + grain, gold glow behind the product, soft contact shadow, hand-drawn ring around the offer.
   Upload: `create-upload-url` → `curl -X POST -H 'Content-Type: application/octet-stream' --data-binary @file '<uploadUrl>'` → mediaId.
4. **Price psychology:** bundle offer large; crossed-out single-unit total ("Ksh 120") beside it in grey #8c8a7c; "Save Ksh 10" under it; per-unit badge.
5. **Hierarchy** (2720×3264 canvas): headline 800/495 → offer 124 → contact 130 → badge/save/location 82–84 → features 72 → QR caption 44.
6. **QR:** `wa.me/<E164 without +>?text=<urlencoded message>`, made with `qrencode -l L`, in brand colours on cream with a quiet zone.
   No zbar on the machine. Ask the owner to test-scan a printout.
7. **Status page (9:16, 2160×3840):** use `resize-design` to make a copy, then rebuild the layout there:
   - leave about 250 px clear at the top for WhatsApp's bar
   - stack headline → product → cream panel → contact bar
   - add "Reply to this status to order"

   Then `merge-designs` into the master. It takes **one operation per call**: first insert the page, then verify, then delete the old page. The owner must approve the exact operations first.
8. **Print (A4 2480×3508; same ratio prints at A3):**
   - QR at 540 px or more (about 46 mm)
   - phone number at 120 px or more
   - nothing important within 110 px of the edges, because home printers add a border

   Export PDF with quality `pro`. Canva **ignores `size: a4`**, so the PDF comes out 656×928 mm. Fix it with
   `gs -o out.pdf -sDEVICE=pdfwrite -sPAPERSIZE=a4 -dFIXEDMEDIA -dPDFFitPage -dPDFSETTINGS=/prepress in.pdf`,
   then render with `pdftoppm` and look at it.

## Canva MCP gotchas
- Transactions: `read-design open_transaction` → `edit-design keep_open` (check the thumbnail every time) → `edit-design` with **empty** `operations` + `finalize: commit`.
  You cannot combine edits with commit.
- `insert_fill`/`insert_shape` land on top and hide text. Fix with `layer_element`.
- `update_fill` keeps the old imageBox. Follow it with `crop_media` reset to `0,0,frameW,frameH`.
- `recolor_element` fails on image-filled brush strokes. Recolour the PNG locally and re-upload it.
- `format_text` can't change font, and `add_text` always uses the default font (YACgEZ1cb1Q) at 16 px black.
  Style it right away, and tell the owner which lines need a font fix in Canva.
- `resize-design` always creates a NEW design. Elements stay editable but drift and overlap, so re-lay out every element.
- A flattened image page is not "editable". Rebuild it from real elements.
- `read-design` page text is the quickest way to tell pages apart before a delete.
- Export: PNG with `pages` + `width/height`; the signed URLs expire within about a day, so download them right away.

## Deliverables checklist
- [ ] Master saved (page 1 poster, page 2 Status), both editable
- [ ] `~/Pictures/<name>-poster.png`, `-status.png` (1080×1920), `-print-A4.pdf` (true A4)
- [ ] Font fixes listed for the owner
- [ ] Memory file updated with design IDs, media IDs and decisions
