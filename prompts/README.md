# Prompt library

Versioned, reusable prompts for this project. Extracted from
`PROMPT_PACK_AUTO_BATTLER_GODOT.md` (commit `ba02a92`), which stays in
the repo as the original source. This folder is canonical going forward.

New prompt iterations go here, not in the pack file. Prompt bodies stay
in Spanish (the working language with the AI tools). All metadata,
filenames, and this index stay in English per repo rules.

## Layout

```text
prompts/
  README.md            # this file: policy and index
  CHANGELOG.md         # version history of the library
  code/                # programming prompts, run in numeric order
	00-tech-director.md ... 12-build-release.md
  art/                 # LibreSprite and MUSE prompts
	_guia-visual-global.md  # shared style prefix, read first
	ART-01-...md ... BG-...md, UI-...md
  audio/               # SUNO prompts
	_naming-and-loops.md    # file naming and loop rules
	AUDIO-01-...md ...
  meta/                # session prompt, slice scope, checklist, decisions
```

## Frontmatter schema

Every prompt file starts with:

```yaml
---
id: 03-heroes            # stable identifier, never reused
title: Heroes, classes, roles and synergies
version: 1.0.0
status: pending           # pending | in-progress | done | superseded
updated: 2026-12-05
---
```

## Version policy

- MAJOR: prompt rewritten or its deliverable redefined.
- MINOR: new section, variant, or acceptance criterion added.
- PATCH: wording, examples, or formatting fixes.
- Every change gets a `CHANGELOG.md` entry. Git history is the audit trail.

## Status lifecycle

`pending` -> `in-progress` -> `done`. A prompt that is replaced gets
`superseded` and stays in place with a pointer to its replacement.
When a prompt is done, record the resulting commit hash in the
CHANGELOG entry.

## How to run a prompt

1. Copy the body of the file (below the frontmatter) as the AI request.
2. Respect the order in `code/`: each prompt assumes the previous ones.
3. Art and audio production can run in parallel with code once sizes
   are locked (640x360 viewport, heroes 48x48 or 64x64, boss 128x128).
4. Placeholders in `[BRACKETS]` must be filled before running.
5. After each prompt: run the project or tests, report changed files,
   leave pending items. Never replace working systems without reason.

## Index

| ID | File | Status | Version |
|---|---|---|---|
| 00 | `code/00-tech-director.md` | done | 1.0.0 |
| 01 | `code/01-project-base.md` | done | 1.0.0 |
| 02 | `code/02-battle-core.md` | done | 1.0.0 |
| 03 | `code/03-heroes-party.md` | done | 1.0.0 |
| 04 | `code/04-enemies-bosses.md` | done | 1.0.0 |
| 05 | `code/05-run-loop.md` | done | 1.0.0 |
| 06 | `code/06-economy-inventory.md` | done | 1.0.0 |
| 07 | `code/07-ui-ux.md` | done | 1.0.0 |
| 08 | `code/08-save-settings.md` | done | 1.0.0 |
| 09 | `code/09-art-integration.md` | pending | 1.0.0 |
| 10 | `code/10-audio-integration.md` | pending | 1.0.0 |
| 11 | `code/11-qa-balance.md` | pending | 1.0.0 |
| 12 | `code/12-build-release.md` | pending | 1.0.0 |
| ART-01..07, BG-01..04, UI-01..05 | `art/` | pending | 1.0.0 |
| Briefs (MUSE-ready) | `art/briefs/` + `art/libresprite/` | in-progress | — |
| AUDIO-01..08 | `audio/` | pending | 1.0.0 |
