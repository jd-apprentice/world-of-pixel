# UI guidelines

## Canvas and scale

- Internal resolution `640x360`, integer stretch. All pixel numbers
  below are internal pixels.
- Safe zones: top strip `0..60`, bottom strip `306..360`. The arena
  ground band is `y 224..300`: units walk the road, the sky stays
  decoration. Battle units clamp to `x 40..600, y 224..300`.
- `UiStyle.TOP_H` and `UiStyle.BOTTOM_Y` encode the UI zones.
  Telegraphs and VFX stay inside the ground band.

## Palette

- Background `#14101d`, light panel `#241c33`, border `#6b5a8e`.
- Text `#f2ead8` on background clears contrast 4.5 (checked in test).
- Gold `#e8c25a` for currency, highlights and focus. Green HP,
  red damage and warnings, dim `#9a8fb5` for disabled and secondary.
- Rarity: common gray, uncommon green, rare blue, epic purple,
  legendary orange (`Rarity`).

## Type and grid

- Sizes: S 12, M 14, L 20. Body text never below 12.
- Panels: 2 px borders, square corners, 6/4 px content margins.
- Numbers right side or centered, never mixed in one column.
- Pixel font arrives with the art pass. Until then the default font
  with these sizes holds the layout.

## Components (`scripts/ui/`)

- `HealthBar`: 0..1 fraction, green to gold to red.
- `UnitCard`: name, HP bar, status dots. Binds to live signals.
- `AbilitySlot`: role letter plus live cooldown or GO. Display only.
- `ItemSlot`: rarity frame, tooltip description, sold state.
- `Tooltip`: floating box near the mouse, auto hides.
- `CurrencyDisplay`: single gold readout, refreshed from state.
- `RewardCard`: gold plus one boon pick.
- `BossBar`: name, HP, phase, warning line.
- `Modal`: blocking confirm with dim background and focus on Confirm.
- `UiStyle.apply_button`: font colors, hover gold, disabled dim,
  keyboard focus on. Use it for every new button.

## Input

- Mouse and keyboard both work. Buttons take focus, Confirm starts
  focused in modals. Game keys: P pause, 1/2/3 speed, ui_accept and
  ui_cancel for confirm and cancel.
- Consumables and boons resolve through clicks. No drag and drop
  yet: every action has a click path by design.

## Rules

- Combat numbers come from data, never from UI code. UI reads state.
- New screens reuse the components above instead of raw Labels.
- Every new button gets `UiStyle.apply_button`.
- Arena band stays clear. Warnings use the boss bar line, not popups.
