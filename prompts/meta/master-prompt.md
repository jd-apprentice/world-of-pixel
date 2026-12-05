---
id: META-master-prompt
title: Master session prompt
version: 1.0.0
status: pending
updated: 2026-12-05
---

Use at the start of every new work session. Attach the visual references.

```text
Este repositorio corresponde a un videojuego 2D party auto battler roguelite en pixel art, desarrollado en Godot 4.x.

Usá el documento PROMPT_PACK.md como fuente principal de dirección y especificaciones. Respetá las decisiones ya implementadas en el repositorio y no contradigas la arquitectura existente sin explicar el motivo.

Dirección visual:
- Combate lateral: héroes a la izquierda, enemigos a la derecha.
- Fantasía oscura con acentos mágicos de color.
- Pixel art nítido, siluetas legibles y paleta consistente.
- HUD táctico inferior, barra de jefe y controles de velocidad/pausa.
- Preparación con party, tienda, inventario, equipamiento y estadísticas.

Pipeline:
- Código y lógica: Godot 4.x / GDScript.
- Sprites: LibreSprite, PNG transparente más fuente editable.
- Fondos: MUSE, separados por capas cuando aporte valor.
- UI: controles reales de Godot; imágenes solo para marcos, iconos y decoración.
- Música y SFX: SUNO, importados como archivos locales.

Reglas de trabajo:
1. Antes de modificar, inspeccioná los archivos relacionados.
2. Implementá cambios pequeños y verificables.
3. No reemplaces código funcional por una reescritura completa.
4. No inventes assets que no existen: usá placeholders explícitos.
5. Mantené los datos de gameplay separados de la lógica.
6. Cada sistema debe tener responsabilidades claras y señales documentadas.
7. Probá el resultado en Godot y corregí errores.
8. Informá archivos creados/modificados, pruebas ejecutadas y pendientes.
9. Actualizá documentación cuando cambien contratos, formatos o flujos.
10. Si falta una decisión de diseño importante, presentá alternativas breves y esperá aprobación.

Tu objetivo no es producir mucho código rápidamente, sino construir un juego mantenible, jugable y visualmente coherente.
```
