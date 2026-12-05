---
id: BRIEF-portrait-blueprint
kind: portrait-template
title: Portrait blueprint (proven on priest)
version: 1.0.0
status: done
updated: 2026-12-05
---

Standard all portraits must meet. The priest portrait is the reference.

## Composition (non-negotiable)

- Head AND shoulders, face fully inside the frame with margin.
- Eyes visible, looking at the viewer (or visor slit showing eyes).
- One distinctive gear piece (staff bell, bow limb, shield rim).
- Plain solid background, square 1:1.

## Template (image edit, sheet + priest portrait attached)

```text
Using the attached [CHARACTER] sheet as the identity reference and
the approved priest portrait as the composition reference, draw a
head-and-shoulders portrait icon in pixel art: the [CHARACTER]
head centered and FULLY inside the frame with margin on all sides,
[FACE NOTES], one signature gear piece visible ([GEAR]). Square 1:1,
plain solid background, steel and [ACCENT] palette. True pixel art:
clean clusters, no blur, no anti-aliasing, no text.
```

## Post

Key the solid background to transparent, downscale to 64x64,
target `assets/characters/<kind>/<id>/portrait.png`.
Reject and regenerate when: face cropped, gear missing, background
not solid, style drift from the priest.
