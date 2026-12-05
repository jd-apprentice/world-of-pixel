---
id: 05-run-loop
title: Roguelite run, map, waves and rewards
version: 1.0.0
status: pending
updated: 2026-12-05
---

Implementá el loop roguelite de una expedición.

Loop esperado:
Preparación → encuentro → resultado → recompensa/elección → siguiente nodo → jefe de zona → nueva zona o fin de run.

Sistemas:
- RunState independiente del estado de una batalla.
- Mapa/nodos con combates, élites, eventos, tiendas, descanso y jefe.
- Generación procedural reproducible mediante seed.
- Recompensas configurables: oro, consumibles, equipo, mejoras, héroes o recursos.
- Eventos con opciones y consecuencias.
- Dificultad por piso/etapa y reglas de escalado visibles.
- Condiciones de victoria y derrota.
- Pantalla de resumen de run.
- Guardado de progreso meta y, si se decide, continuación de una run.

No generes un mapa procedural complejo antes de definir el formato de datos. Primero hacé una ruta corta fija de 5 nodos que demuestre el loop completo. Después dejá la arquitectura lista para agregar generación procedural.
Asegurate de que una recompensa no se entregue dos veces al recargar o cambiar de escena.
