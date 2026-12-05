---
id: 00-tech-director
title: Technical director / repository review
version: 1.0.0
status: done
updated: 2026-12-05
---

Actuá como technical director y lead gameplay programmer especializado en Godot 4.x y juegos 2D.

Quiero desarrollar un 2D party auto battler roguelite en pixel art. Antes de programar, inspeccioná el repositorio completo: estructura, escenas, scripts, recursos, configuración, addons y estado actual de Git.

Referencias de diseño:
- Combate lateral 2D: party de héroes a la izquierda, enemigos a la derecha, ataques automáticos, proyectiles, efectos y jefes.
- HUD táctico con vida de cada unidad, estados, habilidades/cooldowns, velocidad, pausa y barra de jefe.
- Pantallas de preparación con compra/selección de unidades u objetos, economía, inventario, equipo y estadísticas.
- Progresión por oleadas/pisos/zonas con recompensas, eventos y jefes.

Dirección propuesta:
- Godot 4.x, GDScript.
- Resolución interna pixel-perfect de 640x360 (si el proyecto ya define otra, no la cambies sin justificarlo).
- Cámara lateral para el combate.
- Combate automático; las decisiones principales ocurren en preparación y entre encuentros.
- PC primero, mouse + teclado.
- Arte en PNG transparente preparado en LibreSprite; fondos generados con MUSE; música y música ambiental con SUNO.

Tu tarea en esta fase:
1. Explicá qué existe y qué falta.
2. Proponé una arquitectura modular y escalable.
3. Definí escenas principales y responsabilidades.
4. Definí cómo se almacenarán unidades, enemigos, habilidades, objetos, zonas y recompensas.
5. Proponé un flujo de señales/eventos y evitá dependencias circulares.
6. Definí estrategia de guardado y carga.
7. Definí convenciones de nombres, carpetas y recursos.
8. Dividí el desarrollo en milestones pequeños y verificables.
9. Identificá riesgos técnicos y decisiones que debo aprobar antes de avanzar.

No implementes todavía. No borres ni reestructures archivos existentes. Entregá un plan concreto con rutas de archivos sugeridas, diagrama textual de escenas y criterios de aceptación para el primer vertical slice.
