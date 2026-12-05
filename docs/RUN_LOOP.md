# Run loop (Prompt 05)

Fixed 5 node path for the slice: fight, event, rest, elite, boss.
Defined in `data/zones/zone_glacier.tres` as `{kind, ref}` entries.
Procedural generation later builds the same node shape.

```
Preparation hub -> Battle -> Reward -> next node ... -> Boss -> Victory
                   Event -> result -> next node
                   Rest -> result -> next node
                   Shop (stub) -> next node
                   Lose anywhere -> Summary (defeat)
```

## Rules

- `RunFlow` owns the `RunState` (seed, zone, nodes, index, gold,
  claimed uids, party snapshot). Battles only report win or lose.
- Rewards are rolled with a seeded RNG at victory time. Claim takes
  gold plus one boon (patch_up, training, war_chest). uid is
  `table_id:node_index`. A claimed uid never pays again, even if the
  reward screen is rebuilt.
- Events apply gold, heal, or xp, then wait for player confirm before
  advancing so the result text stays readable. Same for rest.
- Rest options: sleep (heal 50 percent) or drills (+100 xp).
- Boss node cleared means victory. All heroes dead means defeat.
- Summary screen shows zone, nodes cleared, battles won, gold earned.

## Continue and meta

- Every node transition autosaves a snapshot (`user://save/run_v1.cfg`).
  Snapshots serialize IDs and numbers only, never node refs.
- Continue is accepted only for `ongoing` runs. An unclaimed reward
  at quit time replays its fight instead of duplicating loot.
- Run end records `runs_completed` and `runs_won` in the meta file.

## Save versions

`SaveManager` stamps `format_version = 1`. Unknown versions load as
empty, which disables Continue instead of crashing.
