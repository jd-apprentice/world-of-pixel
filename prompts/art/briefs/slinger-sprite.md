---
id: BRIEF-slinger-sprite
kind: sprite
target: assets/characters/enemies/slinger/slinger.png
size: 64x64 per frame, 4 frames (idle, move, attack, hit)
status: ready-for-muse
---

Design embedded. Same universe, hostile read. Palette: _palette.md.

```text
Crear pixel art de fantasia oscura: pixel por pixel, sin blur ni antialiasing, fondo transparente, sin texto. Luz desde arriba/izquierda.

Enemigo ranged "Slinger": complexion delgada, gafas de cuero, honda de cuero con 3 piedras visibles en el zurron, tunica gris harapienta. Vista lateral mirando a la IZQUIERDA.

Sprite 64x64, linea base y pivote consistentes. 4 frames en tira:
1. idle: honda balanceandose, piedra visible.
2. move: paso lateral arrastrado, honda colgando.
3. attack: dos giros de honda (pixeles de movimiento, sin blur) + suelta hacia la izquierda en el frame 4.
4. hit: encogerse, flash blanco parcial.
```
