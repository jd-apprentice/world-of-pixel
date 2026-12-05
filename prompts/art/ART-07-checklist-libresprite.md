---
id: ART-07-libresprite-checklist
title: LibreSprite editing checklist
version: 1.0.0
status: pending
updated: 2026-12-05
---

```text
Prepará el asset aprobado en LibreSprite:
1. Crear un documento con tamaño de lienzo y grilla especificados.
2. Alinear todas las celdas a la grilla.
3. Verificar transparencia real.
4. Eliminar píxeles aislados y errores de contorno.
5. Comprobar que el personaje no cambie de escala entre frames.
6. Alinear pies/pivote.
7. Nombrar tags de animación: idle, move, attack, hit, cast, death.
8. Exportar spritesheet PNG y conservar el archivo fuente .ase/.aseprite.
9. Crear una vista previa sobre fondo claro y oscuro.
10. Documentar dimensiones, cantidad de frames, FPS y origen/pivote.

No cambies el diseño aprobado ni agregues detalles nuevos sin autorización.
```

Recommended art folder convention:

```text
assets/
  characters/
    heroes/
      knight/
        knight.aseprite
        knight.png
        portrait.png
      priest/
      ranger/
    enemies/
      goblin/
      slime/
    bosses/
      frost_guardian/
  items/
    weapons/
    armor/
    consumables/
    relics/
  vfx/
    fire/
    ice/
    heal/
    impact/
  backgrounds/
  ui/
```

Initial size guide (validate at real resolution before mass production):

| Asset | Suggested size |
|---|---:|
| Standard hero | 48x48 or 64x64 per frame |
| Standard enemy | 48x48 or 64x64 per frame |
| Large enemy | 96x96 per frame |
| Boss | 128x128 or 160x160 per frame |
| Item icon | 32x32 |
| Status icon | 16x16 |
| Small VFX | 16x16 or 24x24 |
| UI portrait | 64x64 or 80x80 |
