---
id: AUDIO-naming
title: Audio naming and loop rules
version: 1.0.0
status: pending
updated: 2026-12-05
---

Generate tracks by function, never one long song for the whole game. Instrumental only, no vocals or lyrics unless narrative design says otherwise. For loops, check start/end points in an audio editor and prepare a clean loop.

```text
audio/
  music/
    menu.ogg
    preparation.ogg
    battle_normal.ogg
    battle_boss.ogg
    zone_ice.ogg
    zone_forest.ogg
    victory.ogg
    defeat.ogg
  sfx/
    combat/
    magic/
    ui/
    rewards/
  ambient/
    ice_wind.ogg
    forest_ambience.ogg
```

Note: if SUNO delivers a track that does not loop cleanly, do not force it to repeat unedited. Trim and adjust the loop in an audio editor, checking for clicks or musical cuts.
