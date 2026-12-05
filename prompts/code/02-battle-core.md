---
id: 02-battle-core
title: Automatic combat core
version: 1.0.0
status: done
updated: 2026-12-05
---

Implementá el sistema central de combate automático para un juego 2D lateral en Godot 4.x.

Diseño:
- La party ocupa el lado izquierdo de la arena y los enemigos el derecho.
- Las unidades buscan objetivos válidos automáticamente.
- Cada unidad tiene HP, ataque, defensa, velocidad de ataque, alcance, velocidad de movimiento, tipo de daño, armadura/resistencias y estados.
- El combate avanza en ticks o mediante timers controlados; evitá lógica dependiente de FPS.
- Una unidad puede estar idle, moving, attacking, casting, hit, stunned, dead o en estados equivalentes.
- Los ataques pueden ser melee, proyectil o habilidad.
- Los proyectiles deben tener objetivo, velocidad, colisión y resolución de daño.
- Añadí telegraph/anticipación para ataques fuertes y jefes.
- Al morir una unidad, debe dejar de actuar, reproducir su animación y notificar al sistema.
- La batalla termina cuando todos los enemigos o todos los héroes quedan fuera de combate.
- Añadí pausa y velocidades 1x, 2x y 3x sin alterar incorrectamente timers, animaciones o cooldowns.

Arquitectura:
- Separá BattleController, UnitController, Targeting, DamageResolver, Projectile y StatusEffect.
- La UI no debe contener reglas de combate.
- Las estadísticas deben venir de datos configurables.
- Usá señales para eventos relevantes: unit_spawned, health_changed, damage_received, unit_died, status_applied, battle_started y battle_finished.
- Evitá que las unidades se referencien entre sí de forma rígida.

Entregá una batalla funcional con placeholders. Añadí logs de depuración opcionales y una escena de test con al menos dos aliados y dos enemigos. Probá edge cases: muerte simultánea, objetivo muerto antes del impacto, batalla pausada, velocidad acelerada y ausencia de objetivos.
