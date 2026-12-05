---
id: META-vertical-slice
title: Vertical slice scope
version: 1.0.0
status: in-progress
updated: 2026-12-05
---

Do not produce all content before validating the loop. The first goal is a small but complete version.

## Progress note (2026-12-05)

Covered: placeholder battle resolves automatically, pause and 1x/2x/3x work headless, telegraph exists on heavy units.
Missing: menu-to-run flow, real party and equipment, rewards, boss phases, save/load of progress, exported build.

## Content

- 1 zona: glaciar, bosque o ruinas.
- 4 héroes: tanque, melee DPS, ranged DPS y healer/support.
- 3 enemigos comunes.
- 1 enemigo élite.
- 1 jefe con 2 fases.
- 5 encuentros/nodos.
- 8–12 objetos.
- 4–6 habilidades.
- 1 tienda.
- 1 pantalla de recompensa.
- 1 pantalla de inventario/equipamiento.

## Arte

- 4 sprites de héroe con idle, move, attack, hit y death.
- 3 sprites de enemigos con animaciones básicas.
- 1 jefe con idle, telegraph, ataques, cambio de fase y death.
- 1 fondo de zona con 2–3 capas.
- 1 fondo de jefe o variante del fondo.
- Iconos de objetos, habilidades y estados.
- Kit de UI reutilizable.
- VFX básicos de impacto, fuego, hielo, curación y muerte.

## Audio

- Menú.
- Preparación.
- Combate normal.
- Jefe.
- Victoria/derrota.
- Paquete inicial de SFX.

## Criterios de aceptación del vertical slice

- Se puede iniciar una run desde el menú.
- Se puede formar una party y equiparla.
- La batalla se resuelve automáticamente.
- Se entienden objetivos, ataques, daño, vida y estados.
- Se puede pausar y cambiar velocidad.
- Se puede ganar o perder.
- Se recibe una recompensa y se puede continuar.
- El jefe tiene al menos dos fases legibles.
- El progreso básico se guarda y carga.
- No hay errores críticos en consola.
- La build exportada se puede ejecutar fuera del editor.
