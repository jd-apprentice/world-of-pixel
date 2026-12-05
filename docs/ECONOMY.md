# Economy, shop and inventory (Prompt 06)

## Currencies

Run gold lives in `RunFlow.state`. Meta currency does not exist yet;
unlocks arrive with meta progression (Prompt 08), not as a second coin.

## Items

12 items in `data/items/`: 3 weapons, 2 armor, 2 accessories,
2 consumables, 2 relics, 1 material. New items need only a `.tres`;
no code changes.

- Equipment slots (weapon, armor, accessory) match hero
  `equipment_slots`. Slot mismatch and unknown heroes reject.
- Consumables (`heal`, `xp` effects) are used outside battle only.
- Relics with `party_wide` buff the whole party while owned.
  Materials are inert and sellable.
- Rarity colors: common gray, uncommon green, rare blue,
  epic purple, legendary orange (`Rarity`).

## Stats order

Base times growth, plus equipment flat, times equipment, trait and
relic pct, plus flat defense. Equipment and traits stack
multiplicatively on the pct side. Full formula in `Party`.

## Shop

`ShopStock` generates 4 distinct offers per visit from a fixed pool.
Reroll replaces unsold offers at 5, 10, 15 and so on. Sold offers
stay sold. Leaving advances the run, so stock never needs saving.
Buying validates funds first, then capacity, and refunds nothing
because gold only moves after both pass.

## Inventory rules

- 20 equipment pieces max, stacks cap at 99.
- Sell pays 40 percent, rounded, minimum 1. Locked or equipped
  pieces cannot be sold or discarded.
- Consumable use decrements the stack and heals or grants xp.
- Every run starts with 2 healing potions.

## Persistence

Inventory entries, stacks, uid counter, and each hero's equipped
map travel inside the run snapshot. Reload restores identical
battle stats, verified by test.
