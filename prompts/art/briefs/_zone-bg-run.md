---
id: BGZONE-glacier-run
kind: background-run-log
title: Glacier zone background set, executed prompts
version: 1.0.0
status: done (zone_glacier back/mid/front)
updated: 2026-12-05
---

What was actually executed (model: meta/muse-image-1.0). The
`BRIEF-bg-*.md` files are the plan; below is the run record.
Reuse verbatim for the boss arena, swapping the subject.

## Back layer (approved as the zone look)

```text
Wide 16:9 pixel-art background layer for a dark fantasy game combat
arena. Night glacier scene, distant view only: aurora-filled starry
sky, pale moon, far snowy mountain range with glaciers, tiny
silhouette of an ice fortress gate on the horizon. NOTHING in the
foreground or middle ground — keep the bottom half simple dark snow
gradient fading to black, completely clean and empty for game
sprites to stand on. No characters, no UI, no text. Crisp pixels,
limited palette of deep navy, steel blue, ice cyan and snow white
with faint ember-orange window lights on the far fortress.
```

Post: downscale to 640x360, save as `zone_glacier_back.png`.
No keying needed (opaque scene).

## Mid layer (pines and ruins)

```text
Wide 16:9 pixel-art game background MIDGROUND layer, dark fantasy
glacier. A row of dark ice pines and broken ancient stone ruins
with snow, occupying only the bottom third of the image; everything
above is a completely flat solid magenta background (#FF00FF), no
gradient, no stars, no sky. The trees and ruins are silhouetted
dark blue-black with snow highlights. No characters, no UI, no
text. Crisp pixels, limited palette.
```

Post: flood-fill key magenta from edges, 1px erode against halo,
resize 640x360, save as `zone_glacier_mid.png`.

## Front layer, take 1 (rejected: wings to x=42% cover heroes)

Full-width icy wings prompt. Rejected on review: left wing reached
x=870/2048 and would swallow the party lane.

## Front layer, take 2 (approved)

```text
Wide 16:9 pixel-art game background FOREGROUND frame, dark fantasy
glacier. Two VERY THIN dark rock-and-ice pillars hugging the extreme
left edge and extreme right edge of the image (no more than one
eighth of the image width each), plus a thin dark ground strip along
the very bottom; everything else is a completely flat solid magenta
background (#FF00FF), no gradient, no sky. Very dark, nearly black
silhouettes with a few snow highlights. No characters, no UI, no
text. Crisp pixels.
```

Post: same key and erode as mid, save as
`zone_glacier_front.png`.

## Verification

Composite back plus mid plus front at 640x360 and view before
committing. Accept bar: no magenta fringe, combat band y~60..300
free, wings clear of the party lane (x40..160).
