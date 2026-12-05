---
id: ART-02-combat-sprite
title: Combat sprite and animations
version: 1.0.0
status: pending
updated: 2026-12-05
---

> Apply the global style guide first: [_guia-visual-global.md](_guia-visual-global.md).

```text
A partir del diseño aprobado de [PERSONAJE], prepará un sprite de combate lateral para pixel art.

Especificación:
- Celda: [48x48 / 64x64 / 96x96] px.
- Orientación: mirando hacia la derecha.
- Fondo transparente.
- Pies sobre una misma línea base.
- Centro y pivote consistentes en todas las celdas.
- No cortar arma, capa, pelo ni efectos que formen parte del personaje.
- Mantener la misma escala y proporciones entre frames.

Animaciones requeridas:
1. idle: 4–6 frames, respiración sutil.
2. move: 6–8 frames, desplazamiento lateral.
3. attack: 4–6 frames, anticipación, golpe y recuperación.
4. hit: 2–3 frames.
5. cast: 4–6 frames.
6. death: 5–8 frames.
7. victory: 4–6 frames, opcional.

Entregá cada animación en una tira o grilla regular, con todas las celdas del mismo tamaño y orden de lectura izquierda a derecha. No mezcles animaciones en una misma grilla sin separadores ni etiquetas externas. No incluyas texto dentro del sprite.
```
