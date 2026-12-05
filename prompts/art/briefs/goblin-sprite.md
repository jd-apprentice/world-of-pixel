---
id: BRIEF-goblin-sprite
kind: sprite
target: assets/characters/enemies/goblin/goblin.png
size: 64x64 per frame, 4 frames (idle, move, attack, hit)
status: ready-for-muse
---

Design embedded (no separate sheet for commons). Same universe as the hero sheets, hostile read. Palette: _palette.md.

```text
Crear pixel art de fantasia oscura: pixel por pixel, sin blur ni antialiasing, fondo transparente, sin texto. Luz desde arriba/izquierda.

Enemigo melee "Goblin": piel verde enfermiza #6da544, taparrabos marron, cuchillo de hueso, ojos rojos de 2px, orejas picudas. Personalidad: cobarde pero veloz. Vista lateral mirando a la IZQUIERDA (hacia la party).

Sprite de combate 64x64 por frame, pies en linea base comun, pivote consistente, misma escala entre frames. 4 frames en tira horizontal:
1. idle: cuchillo golpeando el muslo, oreja temblando.
2. move: carrera agazapada pegada al suelo.
3. attack: agacharse + estocada a la izquierda, cuchillo llegando a x=4.
4. hit: giro con flash blanco parcial.
```
