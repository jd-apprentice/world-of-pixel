---
id: 03-heroes-party
title: Heroes, classes, roles and synergies
version: 1.0.0
status: pending
updated: 2026-12-05
---

Implementá el sistema de héroes/party.

Cada héroe debe definirse mediante datos, no mediante lógica hardcodeada. Campos sugeridos:
- id, display_name, lore_short, class_id, rarity, portrait, sprite_set.
- base_stats: max_hp, attack, defense, attack_speed, range, move_speed, crit_chance, crit_damage.
- role: tank, melee_dps, ranged_dps, healer, support o hybrid.
- damage_type y resistencias.
- skills: habilidades activas/pasivas con cooldown, coste, objetivo y efectos.
- traits/factions para sinergias.
- equipment_slots y growth_curve.

Implementá:
1. Party con límite configurable de integrantes.
2. Formación/posiciones y prioridad de objetivos.
3. Clases y roles con comportamientos diferenciados.
4. Rasgos/sinergias que se activen al reunir cantidades específicas.
5. Experiencia, nivel y mejoras por héroe.
6. Estados de herido, derrotado o recuperable entre encuentros, si encaja con el diseño aprobado.
7. Una pantalla de roster con selección y comparación de estadísticas.

Incluí al menos cuatro héroes de prueba: tanque, combatiente melee, atacante a distancia y healer/support. Los datos deben poder ampliarse creando nuevos Resources sin modificar el código del sistema.
No balancees con números arbitrarios sin documentar el objetivo de cada estadística. Añadí tests o una escena de prueba.
