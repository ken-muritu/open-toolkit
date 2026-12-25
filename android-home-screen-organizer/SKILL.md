---
name: android-home-screen-organizer
description: Organise a Samsung One UI (Android 11) home screen into folders over adb with no root: create/name/fill folders, tidy them into one page in a fixed grid, move items between pages, delete empty pages. Use when asked to organise, tidy or consolidate phone apps/folders.
---

# Android home-screen organiser (adb only, no root)

Proven 2026-10-12 on Galaxy A20s (SM-A207F, 720x1560, One UI). Coordinates are for that screen; re-derive with a screenshot on other devices. Scripts in `scripts/` (`export PATH=$HOME/bin:$PATH` for adb).

## Rules
- Never wipe/reset, never store the phone PIN. Screenshot (`adb exec-out screencap -p > x.png`) after every step and read it; never assume.
- Run each move script ONCE. Re-running a drag with stale coordinates long-presses empty space and opens edit mode.
- adb drops often: `adb kill-server; adb start-server` (twice if "offline"), replug and accept the USB prompt.

## Grid (normal view, 4 cols x 5 rows)
Icon centres x = 108, 276, 444, 612; y = 190, 430, 670, 910, 1150. Dock is below (leave it).

## 1. Build folders (reliable method)
Dragging an icon onto another is unreliable (swaps). Instead: long-press icon -> tap "Select" -> tap other icons ON THE SAME PAGE -> "Create folder" (515,125; needs 2+). In the editor: tap title (360,280) and type the name, tap "+" (523,457) for the app picker (search 200,200; clear X 662,202; first result circle 100,370), hide keyboard with chevron (680,1517), then Done (360,1485). Back before Done discards picks. The picker pulls an app into the folder from any page. `fill.sh "Name" term1 term2...` does this for a fresh editor. Search is fuzzy (e.g. "video" matches Camera) - verify the folder contents afterwards.
Check what each app really is before filing it (e.g. My OneApp = Safaricom M-PESA -> Money; "Safaricom"/"Airtel" apps are SIM toolkit).

## 2. Tidy into one page
Pick a fixed order and fill row by row. Drag within a page with `mv.sh sx sy dx dy` (long-press 1.2 s, move, release). Only drop on EMPTY slots, ordering moves so each target is free (use a temp slot if needed). Dropping on a folder puts the item inside it.
Example final layout: row1 Social, Media, Google, Web; row2 Money, Tools, Essentials, AI and Design; row3 Faith, loose app.

## 3. Move across pages
`edge.sh PAGE sx sy R|L hold dx dy` jumps to PAGE, drags to the screen edge (x=712 right / x=6 left) to flip one page, then drops at dx,dy. Use hold 0: any hold overshoots 1-2 pages. Target slot must be empty on the destination or the item lands in a folder; if so, drag it out of the open folder to above the panel (`mv.sh 360 610 360 250`). `edge.sh` assumes <=9 pages (it swipes back to page 1 first).

## 4. Delete empty pages
Long-press empty space (swipe 360 900 -> 360 900, 900 ms) opens page editor; trash icon at (360,264) is on the CURRENT page - only tap it on a screenshot-verified empty page (it deletes the page shown, then the next slides in). Swipe 600->150 / 150->600 to change page. HOME key twice exits.

## Verify
Open each folder (tap it) and screenshot; HOME to close. Report the final layout table to the user.
