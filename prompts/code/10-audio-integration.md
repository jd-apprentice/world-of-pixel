---
id: 10-audio-integration
title: Audio manager and SUNO integration
version: 1.0.0
status: pending
updated: 2026-12-05
---

Implementá el sistema de audio e integrá música y efectos de sonido.

Necesito:
- AudioManager con buses Master, Music, SFX, UI y Ambient.
- Crossfade entre música de menú, preparación, combate, jefe, victoria y derrota.
- Volumen configurable y persistente.
- Evitar reiniciar una pista cada vez que se cambia de escena si pertenece al mismo estado musical.
- Reproducción de SFX con variación leve de pitch/volumen para evitar repetición mecánica.
- Límite de voces simultáneas y prioridad para sonidos importantes.
- Soporte para loops sin clicks audibles.
- Transiciones al pausar y reanudar.

Los temas de SUNO se importarán como archivos de audio finales. No dependas de conexión a SUNO en tiempo de ejecución. Definí nombres de archivos y puntos de integración; si todavía no hay audio, usá placeholders silenciosos o tonos temporales claramente identificados.
