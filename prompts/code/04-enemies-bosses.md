---
id: 04-enemies-bosses
title: Enemies, elites and bosses
version: 1.0.0
status: pending
updated: 2026-12-05
---

Implementá el sistema de enemigos y encuentros.

Necesito:
- Enemigos comunes con roles diferenciados: melee, ranged, tank, support y summoner.
- Enemigos élite con modificadores y recompensas mejores.
- Jefes con varias fases, ataques telegrafiados, habilidades especiales y barra de vida destacada.
- Definición data-driven de stats, AI profile, habilidades, resistencias, loot table y animaciones.
- EncounterDefinition para definir composición, posiciones, oleadas, dificultad y recompensas.
- Spawn/despawn seguro y soporte para oleadas consecutivas.
- La dificultad debe escalar con el progreso, sin depender de valores ocultos en scripts.
- Los jefes deben comunicar visualmente sus ataques: indicador, animación de preparación, ejecución y recuperación.

Creá un primer set de prueba: tres enemigos normales, un élite y un jefe con dos fases. Usá placeholders si todavía no existen sprites.
La UI debe poder mostrar nombre, HP, estados y avisos de habilidades del jefe. Añadí criterios de aceptación y pruebas para muerte, cambio de fase y fin del encuentro.
