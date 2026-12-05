---
id: BG-01-zone-background
title: Zone background
version: 1.0.0
status: pending
updated: 2026-12-05
---

Backgrounds work as combat stages, not as illustrations with gameplay info. Characters, enemies, projectiles, HUD and effects render in Godot on top.

```text
Crear un fondo horizontal para un videojuego 2D pixel art de fantasía.

Zona: [NOMBRE]
Tema: [BOSQUE / GLACIAR / RUINAS / DESIERTO / CASTILLO / CAVERNA]
Atmósfera: [DESCRIPCIÓN]
Paleta: [COLORES]
Resolución objetivo: [1280x720 / 1920x1080], composición horizontal 16:9.

Composición:
- Reservar una franja inferior despejada para el suelo donde se apoyarán héroes y enemigos.
- Mantener la zona central relativamente limpia para que los sprites y efectos sean legibles.
- Los elementos visuales más detallados deben quedar en los laterales y el fondo.
- Crear profundidad mediante planos separados: background, midground y foreground.
- No incluir personajes, criaturas, armas, objetos interactivos, UI, texto, logos ni indicadores.
- No colocar elementos importantes justo donde irán las barras de vida o el HUD.

Estética: pixel art auténtico, clusters definidos, paleta limitada, bordes nítidos, sin blur ni antialiasing. Debe parecer parte del mismo videojuego, no una pintura digital con filtro pixel.
```
