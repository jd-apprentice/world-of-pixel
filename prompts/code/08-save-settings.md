---
id: 08-save-settings
title: Save, settings and accessibility
version: 1.0.0
status: pending
updated: 2026-12-05
---

Implementá guardado y configuración.

Guardar:
- Ajustes de audio, video, idioma y controles.
- Progreso meta, desbloqueos y estadísticas.
- Estado de run si se habilita continuar una expedición.
- Party, inventario, equipamiento, moneda, nodo actual y seed de run.
- Versión del formato de guardado y migraciones básicas.

Requisitos:
- Guardado atómico o estrategia que evite archivos corruptos.
- Manejo de archivos inexistentes, inválidos o de una versión anterior.
- No guardar referencias a nodos de escena; serializar IDs y datos.
- Botón para borrar datos con confirmación.
- Opciones de volumen maestro, música, SFX, pantalla completa, resolución/escala si aplica.
- Controles de velocidad y pausa.
- Ajustes de legibilidad: shake, flashes y partículas reducidas si es viable.

Añadí pruebas para guardar/cargar, datos corruptos, campos faltantes y cambios de versión. Documentá la ubicación del archivo de guardado por plataforma.
