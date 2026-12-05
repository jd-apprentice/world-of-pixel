---
id: 07-ui-ux
title: Full UI/UX
version: 1.0.0
status: pending
updated: 2026-12-05
---

Diseñá e implementá la interfaz del juego con una estética pixel art de fantasía oscura.

Referencias:
- HUD inferior con paneles compactos para los héroes, retrato, nombre, HP/recursos y estados.
- Centro inferior con slots de habilidades/consumibles y cooldowns.
- Panel lateral o superior para jefe, vida, fase y avisos.
- Controles visibles de pausa y velocidad 1x/2x/3x.
- Pantallas de preparación con party, tienda, equipo, inventario y estadísticas.
- Tipografía pixel legible, marcos ornamentales y paleta consistente.

Reglas:
- La UI debe ser responsive a distintas resoluciones manteniendo la resolución interna y la escala de píxel.
- No tapes personajes, proyectiles, indicadores de ataque ni telegraphs importantes.
- Diferenciá información primaria, secundaria y contextual.
- Usá componentes reutilizables: HealthBar, UnitCard, ItemSlot, Tooltip, StatusIcon, BossBar, RewardCard, CurrencyDisplay y Modal.
- Los botones deben tener estados normal, hover, pressed, disabled y focus.
- Añadí navegación básica por teclado.
- Evitá textos demasiado pequeños y colores con poco contraste.
- No uses controles nativos que rompan la estética.
- Los números deben estar alineados y ser fáciles de leer.

Primero creá un layout funcional con placeholders. Luego integrá los assets finales. Documentá márgenes, grillas, tamaños, paleta y reglas de escalado en docs/UI_GUIDELINES.md.
