---
id: 06-economy-inventory
title: Economy, shop, inventory and equipment
version: 1.0.0
status: pending
updated: 2026-12-05
---

Implementá economía, tienda, inventario y equipamiento.

Requisitos:
- Moneda de run y, si el diseño lo necesita, moneda meta separada.
- Tienda con ofertas configurables, reroll, compra y validación de fondos.
- Inventario con capacidad o reglas de almacenamiento configurables.
- Objetos consumibles, equipo, materiales y reliquias.
- Equipo con slots definidos por personaje; estadísticas planas, porcentuales y efectos especiales.
- Comparación entre objeto equipado y objeto seleccionado.
- Drag and drop opcional; también debe existir una interacción accesible por click.
- Reglas para vender, descartar, bloquear o mover objetos.
- Rarezas con color y marco coherentes.
- Tooltips que expliquen estadísticas, efectos, restricciones y sinergias.
- Persistencia correcta del inventario y equipo.

Los objetos deben estar definidos por datos. No implementes efectos especiales mediante cadenas de texto evaluadas ni código dinámico inseguro. Usá tipos de efecto explícitos y extensibles.
Creá ejemplos de armas, armaduras, accesorios, pociones y reliquias. Probá inventario lleno, compra sin oro, slot incompatible y reemplazo de equipo.
