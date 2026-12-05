# Save format (Prompt 08)

Three files, all INI via ConfigFile, all versioned, all atomic
(tmp file plus rename). Never store node refs, only ids and numbers.

| File | Holds | Version |
|---|---|---|
| `user://player_config.cfg` | Template settings: audio volumes, video, locale, input bindings | template owned |
| `user://save/settings_v1.cfg` | Game settings (`reduced_flashes`) | 1 |
| `user://save/meta_v1.cfg` | runs, wins, best node, gold, unlocks | 1 |
| `user://save/run_v1.cfg` | Run snapshot: seed, zone, nodes, index, gold, fights, claimed uids, party, inventory | 1 |

## Rules

- Missing file means defaults. Corrupt file means defaults plus a
  warning, never a crash.
- Meta merges stored keys over defaults, so old files gain new keys.
- Run snapshots accept versionless legacy files, reject newer ones.
- Unknown setting keys return null. New settings arrive as defaults.
- Wipe deletes the run file and resets meta. Settings survive.
- Meta unlocks list exists for future progression; nothing reads it
  yet.

## Locations

`user://` maps per platform:

- Linux: `~/.local/share/godot/app_userdata/<name>/`
- Windows: `%APPDATA%/Godot/app_userdata/<name>/`
- macOS: `~/Library/Application Support/Godot/app_userdata/<name>/`
- Editor runs use the same folders as exported builds.

## What is not saved

Input bindings, volumes, and display mode live in the template
config. Mid-battle state is never snapshotted; continue resumes at
the current node with a fresh battle.
