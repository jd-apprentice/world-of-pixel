---
id: 09-art-integration
title: Sprite, background and VFX integration
version: 1.0.0
status: pending
updated: 2026-12-05
---

Prepará el proyecto para integrar los assets finales creados externamente.

Fuentes:
- Personajes, enemigos, objetos, iconos y animaciones: LibreSprite, exportados como PNG.
- Fondos y escenarios: MUSE, exportados como imágenes de fondo.
- UI: elementos exportados como PNG con transparencia o construidos con controles de Godot.
- Efectos: spritesheets pequeños o partículas de Godot.

Necesito:
1. Un AssetRegistry o convención clara de rutas e IDs.
2. AnimatedSprite2D/SpriteFrames o AnimationPlayer según convenga.
3. Import settings nearest-neighbor y sin filtrado borroso.
4. Pivotes/orígenes coherentes para que las unidades apoyen sobre el suelo.
5. Capas de fondo, parallax y foreground sin afectar el orden de combate.
6. Animaciones mínimas: idle, run/move, attack, hit, cast, death y victory cuando corresponda.
7. Efectos de impacto, proyectil, curación, crítico, escudo, fuego, hielo y muerte.
8. Fallback visible si falta un asset, sin romper la escena.

No renombres ni sobrescribas assets existentes sin verificar referencias. Creá un documento de especificaciones de importación y un checker que liste archivos faltantes o dimensiones inesperadas.
