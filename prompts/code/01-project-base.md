---
id: 01-project-base
title: Project base and scenes
version: 1.0.0
status: done
updated: 2026-12-05
---

Implementá la base del proyecto según el plan aprobado.

Requisitos:
- Godot 4.x y GDScript.
- Escenas separadas para MainMenu, Run/Expedition, Preparation, Battle, Reward, Inventory/Character y Settings.
- Autoloads solo para servicios realmente globales: GameState, AudioManager, SaveManager y EventBus si está justificado.
- Datos de contenido separados de la lógica. Preferí Resources personalizados (.tres) o JSON cuando corresponda; explicá la elección.
- Carpetas claras: scenes/, scripts/, data/, assets/, audio/, shaders/, ui/, tests/ y docs/.
- Configurá resolución interna, escalado integer cuando sea posible, filtro nearest y stretch adecuado para pixel art.
- Configurá input actions para mouse, pausa, acelerar/reducir velocidad, confirmar, cancelar y navegación.
- Añadí una escena de prueba que permita ejecutar el proyecto desde el inicio.

No agregues sistemas de gameplay todavía. Creá placeholders simples para comprobar navegación entre escenas.
Documentá cómo ejecutar el proyecto y cómo importar assets. Ejecutá el proyecto o validaciones disponibles y corregí errores antes de terminar.
