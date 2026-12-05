# Prompt Pack — 2D Pixel Art Auto Battler (Godot)

> Documento de trabajo para usar con OpenCode. Incluye prompts para planificar, programar, producir sprites en LibreSprite, generar fondos con MUSE y crear música con SUNO.
>
> **Objetivo:** construir un auto battler 2D con estética pixel art, combates automáticos legibles, progresión roguelite, gestión de party/equipamiento y una interfaz rica en información.

---

## 0. Cómo usar este documento

No le pidas a OpenCode que haga todo el juego en un único prompt. Usá este orden:

1. **Prompt 00 — Director técnico:** analiza el proyecto y crea el plan.
2. **Prompt 01 — Base del proyecto:** estructura, escenas, configuración y arquitectura.
3. **Prompts 02–07 — Sistemas de juego:** combate, unidades, enemigos, progresión, inventario y UI.
4. **Prompts 08–10 — Integración de arte y audio:** importar assets y conectarlos al juego.
5. **Prompts 11–12 — QA y pulido:** balance, rendimiento, bugs y build.

Trabajá en iteraciones pequeñas. Después de cada prompt, pedile que ejecute el proyecto o los tests, informe qué archivos modificó y deje una lista de pendientes. No permitas que reemplace sistemas funcionales sin explicar antes por qué.

### Regla importante sobre los assets

Los modelos de imagen pueden producir imágenes visualmente atractivas pero no necesariamente sprites utilizables. Para personajes, enemigos, iconos y objetos:

- Generá arte de referencia y luego prepará/limpiá los sprites en **LibreSprite**.
- Usá una grilla y dimensiones consistentes.
- No aceptes spritesheets con personajes cortados, celdas de tamaño irregular, fondos horneados o elementos mezclados.
- Exportá PNG con transparencia.
- Mantené los archivos fuente `.aseprite`/`.ase` junto con los PNG exportados.
- No uses imágenes generadas como si fueran sprites finales sin verificar píxeles, transparencia, pivotes y animaciones.

---

# 1. Dirección del juego

## 1.1 Lectura de las referencias visuales

Las imágenes de referencia sugieren combinar estos elementos:

- **Combate lateral 2D:** grupo de héroes en un extremo, enemigos y jefes en el otro, ataques automáticos, proyectiles, efectos y barras de vida.
- **HUD táctico:** vida de cada miembro, estados, habilidades, cooldowns, velocidad del combate, pausa y datos del jefe.
- **Preparación entre encuentros:** selección/compra de unidades u objetos, economía, mejoras y composición de equipo.
- **Progresión tipo roguelite:** oleadas, pisos o capítulos, eventos, recompensas y jefes.
- **Gestión de personajes:** equipamiento, estadísticas, inventario, sinergias y afinidades.

Las referencias mezclan distintos diseños de interfaz y encuadres. Para que el juego tenga identidad y no parezca una colección de prototipos, mantené un solo lenguaje visual y una cámara principal coherente.

## 1.2 Propuesta de dirección inicial

Usá esto como punto de partida y ajustalo si el repositorio ya contiene decisiones tomadas:

- Género: **2D party auto battler + roguelite + gestión de equipo**.
- Cámara de combate: **lateral**, con la party a la izquierda y enemigos a la derecha.
- Combate: automático; el jugador decide la composición, formación, equipamiento, mejoras y cuándo usar consumibles o habilidades especiales si el diseño lo requiere.
- Loop: preparar equipo → combatir una oleada → elegir recompensa/evento → mejorar party → jefe → siguiente zona.
- Presentación: pixel art de fantasía oscura con acentos de color intensos y efectos mágicos.
- Resolución interna inicial: **640×360** o **480×270**, escalada a ventana/pantalla manteniendo aspecto y píxel nítido. Elegir una y documentarla.
- Orientación: horizontal.
- Plataforma inicial: PC; controles mouse y teclado. Diseñar UI adaptable para resoluciones 16:9.
- Engine: Godot 4.x, GDScript tipado cuando aporte claridad.

**No inventes todavía una historia enorme.** Primero construí un vertical slice jugable: una party pequeña, tres enemigos normales, un jefe, una zona, recompensas y una pantalla de preparación.

## 1.3 Pilares de diseño

1. **Legibilidad:** en una batalla se debe entender quién ataca, a quién, cuánto daño hace y qué estado tiene.
2. **Decisiones antes del combate:** la estrategia nace de la composición, sinergias, formación, equipamiento y mejoras.
3. **Progresión tangible:** cada encuentro debe ofrecer una recompensa o una decisión.
4. **Personalidad visual:** sprites pequeños con siluetas claras; jefes grandes y memorables.
5. **Datos desacoplados:** balance y contenido deben poder modificarse sin reescribir lógica.

---

# 2. Prompts para OpenCode — programación

## Prompt 00 — Director técnico / lectura del repositorio

```text
Actuá como technical director y lead gameplay programmer especializado en Godot 4.x y juegos 2D.

Quiero desarrollar un 2D party auto battler roguelite en pixel art. Antes de programar, inspeccioná el repositorio completo: estructura, escenas, scripts, recursos, configuración, addons y estado actual de Git.

Referencias de diseño:
- Combate lateral 2D: party de héroes a la izquierda, enemigos a la derecha, ataques automáticos, proyectiles, efectos y jefes.
- HUD táctico con vida de cada unidad, estados, habilidades/cooldowns, velocidad, pausa y barra de jefe.
- Pantallas de preparación con compra/selección de unidades u objetos, economía, inventario, equipo y estadísticas.
- Progresión por oleadas/pisos/zonas con recompensas, eventos y jefes.

Dirección propuesta:
- Godot 4.x, GDScript.
- Resolución interna pixel-perfect de 640x360 (si el proyecto ya define otra, no la cambies sin justificarlo).
- Cámara lateral para el combate.
- Combate automático; las decisiones principales ocurren en preparación y entre encuentros.
- PC primero, mouse + teclado.
- Arte en PNG transparente preparado en LibreSprite; fondos generados con MUSE; música y música ambiental con SUNO.

Tu tarea en esta fase:
1. Explicá qué existe y qué falta.
2. Proponé una arquitectura modular y escalable.
3. Definí escenas principales y responsabilidades.
4. Definí cómo se almacenarán unidades, enemigos, habilidades, objetos, zonas y recompensas.
5. Proponé un flujo de señales/eventos y evitá dependencias circulares.
6. Definí estrategia de guardado y carga.
7. Definí convenciones de nombres, carpetas y recursos.
8. Dividí el desarrollo en milestones pequeños y verificables.
9. Identificá riesgos técnicos y decisiones que debo aprobar antes de avanzar.

No implementes todavía. No borres ni reestructures archivos existentes. Entregá un plan concreto con rutas de archivos sugeridas, diagrama textual de escenas y criterios de aceptación para el primer vertical slice.
```

## Prompt 01 — Estructura base y escenas

```text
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
```

## Prompt 02 — Núcleo del combate automático

```text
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
```

## Prompt 03 — Héroes, clases, roles y sinergias

```text
Implementá el sistema de héroes/party.

Cada héroe debe definirse mediante datos, no mediante lógica hardcodeada. Campos sugeridos:
- id, display_name, lore_short, class_id, rarity, portrait, sprite_set.
- base_stats: max_hp, attack, defense, attack_speed, range, move_speed, crit_chance, crit_damage.
- role: tank, melee_dps, ranged_dps, healer, support o hybrid.
- damage_type y resistencias.
- skills: habilidades activas/pasivas con cooldown, coste, objetivo y efectos.
- traits/factions para sinergias.
- equipment_slots y growth_curve.

Implementá:
1. Party con límite configurable de integrantes.
2. Formación/posiciones y prioridad de objetivos.
3. Clases y roles con comportamientos diferenciados.
4. Rasgos/sinergias que se activen al reunir cantidades específicas.
5. Experiencia, nivel y mejoras por héroe.
6. Estados de herido, derrotado o recuperable entre encuentros, si encaja con el diseño aprobado.
7. Una pantalla de roster con selección y comparación de estadísticas.

Incluí al menos cuatro héroes de prueba: tanque, combatiente melee, atacante a distancia y healer/support. Los datos deben poder ampliarse creando nuevos Resources sin modificar el código del sistema.
No balancees con números arbitrarios sin documentar el objetivo de cada estadística. Añadí tests o una escena de prueba.
```

## Prompt 04 — Enemigos, élites y jefes

```text
Implementá el sistema de enemigos y encuentros.

Necesito:
- Enemigos comunes con roles diferenciados: melee, ranged, tank, support y summoner.
- Enemigos élite con modificadores y recompensas mejores.
- Jefes con varias fases, ataques telegrafiados, habilidades especiales y barra de vida destacada.
- Definición data-driven de stats, AI profile, habilidades, resistencias, loot table y animaciones.
- EncounterDefinition para definir composición, posiciones, oleadas, dificultad y recompensas.
- Spawn/despawn seguro y soporte para oleadas consecutivas.
- La dificultad debe escalar con el progreso, sin depender de valores ocultos en scripts.
- Los jefes deben comunicar visualmente sus ataques: indicador, animación de preparación, ejecución y recuperación.

Creá un primer set de prueba: tres enemigos normales, un élite y un jefe con dos fases. Usá placeholders si todavía no existen sprites.
La UI debe poder mostrar nombre, HP, estados y avisos de habilidades del jefe. Añadí criterios de aceptación y pruebas para muerte, cambio de fase y fin del encuentro.
```

## Prompt 05 — Run roguelite, mapa, oleadas y recompensas

```text
Implementá el loop roguelite de una expedición.

Loop esperado:
Preparación → encuentro → resultado → recompensa/elección → siguiente nodo → jefe de zona → nueva zona o fin de run.

Sistemas:
- RunState independiente del estado de una batalla.
- Mapa/nodos con combates, élites, eventos, tiendas, descanso y jefe.
- Generación procedural reproducible mediante seed.
- Recompensas configurables: oro, consumibles, equipo, mejoras, héroes o recursos.
- Eventos con opciones y consecuencias.
- Dificultad por piso/etapa y reglas de escalado visibles.
- Condiciones de victoria y derrota.
- Pantalla de resumen de run.
- Guardado de progreso meta y, si se decide, continuación de una run.

No generes un mapa procedural complejo antes de definir el formato de datos. Primero hacé una ruta corta fija de 5 nodos que demuestre el loop completo. Después dejá la arquitectura lista para agregar generación procedural.
Asegurate de que una recompensa no se entregue dos veces al recargar o cambiar de escena.
```

## Prompt 06 — Economía, tienda, inventario y equipamiento

```text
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
```

## Prompt 07 — UI/UX completa

```text
Diseñá e implementá la interfaz del juego con una estética pixel art de fantasía oscura.

Referencias:
- HUD inferior con paneles compactos para los héroes, retrato, nombre, HP/recursos y estados.
- Centro inferior con slots de habilidades/consumibles y cooldowns.
- Panel lateral o superior para jefe, vida, fase y avisos.
- Controles visibles de pausa y velocidad 1x/2x/3x.
- Pantallas de preparación con party, tienda, equipo, inventario y estadísticas.
- Tipografía pixel legible, marcos ornamentales y paleta consistente.

Reglas:
- La UI debe ser responsive a distintas resoluciones manteniendo la resolución interna y la escala de píxel.
- No tapes personajes, proyectiles, indicadores de ataque ni telegraphs importantes.
- Diferenciá información primaria, secundaria y contextual.
- Usá componentes reutilizables: HealthBar, UnitCard, ItemSlot, Tooltip, StatusIcon, BossBar, RewardCard, CurrencyDisplay y Modal.
- Los botones deben tener estados normal, hover, pressed, disabled y focus.
- Añadí navegación básica por teclado.
- Evitá textos demasiado pequeños y colores con poco contraste.
- No uses controles nativos que rompan la estética.
- Los números deben estar alineados y ser fáciles de leer.

Primero creá un layout funcional con placeholders. Luego integrá los assets finales. Documentá márgenes, grillas, tamaños, paleta y reglas de escalado en docs/UI_GUIDELINES.md.
```

## Prompt 08 — Guardado, configuración y accesibilidad

```text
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
```

## Prompt 09 — Integración de sprites, fondos y VFX

```text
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
```

## Prompt 10 — Audio manager e integración de SUNO

```text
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
```

## Prompt 11 — Balance, telemetría y pruebas

```text
Hacé una pasada de QA y balance sobre el vertical slice.

Revisá:
- Bugs de combate y estados imposibles.
- Unidades que no encuentran objetivos o quedan trabadas.
- Cooldowns y timers con pause/speed multipliers.
- Daño, defensa, curación, críticos, escudos y resistencias.
- Duración media de combate y tiempo muerto.
- Dificultad de oleadas, élites y jefe.
- Economía: oro recibido, precios, rerolls y poder de objetos.
- Sinergias dominantes o inútiles.
- Lectura visual de ataques y estados.
- UI desbordada, tooltips cortados y textos ilegibles.
- Pérdidas o duplicación de datos al cambiar de escena/guardar/cargar.

Añadí un modo debug que permita:
- Iniciar una batalla específica.
- Dar oro y objetos.
- Spawnear héroes/enemigos.
- Modificar velocidad.
- Mostrar hitboxes, objetivos y logs de daño.

No cambies el balance sin registrar el motivo y el efecto esperado. Entregá una lista priorizada de bugs, cambios aplicados y pruebas ejecutadas.
```

## Prompt 12 — Build y entrega

```text
Prepará una build distribuible para PC.

Tareas:
- Revisá Project Settings y configuración de exportación.
- Comprobá rutas y recursos para que no dependan de archivos locales externos.
- Verificá fuentes, audio, texturas, shaders y escenas.
- Configurá icono, nombre, versión y metadatos.
- Probá una exportación limpia desde el proyecto.
- Ejecutá la build exportada, no solamente el editor.
- Comprobá resolución, fullscreen, input, audio, guardado y carga.
- Añadí README con requisitos, controles, cómo ejecutar y cómo compilar.
- Añadí CHANGELOG y una lista de limitaciones conocidas.

No declares terminado algo que no hayas podido ejecutar. Si una exportación falla, incluí el error y los pasos reproducibles.
```

---

# 3. Prompts de producción de arte — LibreSprite

## 3.1 Guía visual global para todos los sprites

Usá esta guía como prefijo o referencia común para cada pedido de arte:

```text
Crear un asset para un videojuego 2D pixel art de fantasía oscura, con lectura clara a tamaño pequeño.

Estilo:
- Pixel art dibujado píxel por píxel, no una ilustración rasterizada que simule pixel art.
- Silueta reconocible incluso a tamaño reducido.
- Clusters de píxeles intencionales; evitar ruido, dithering excesivo y píxeles sueltos decorativos.
- Paleta limitada y consistente con el resto del juego.
- Luz direccional coherente desde arriba/izquierda.
- Contornos oscuros selectivos, no un borde negro uniforme obligatorio.
- Volumen mediante clusters de sombra y luz.
- Detalle concentrado en cara, arma y rasgos distintivos.
- Sin antialiasing, blur, glow rasterizado ni gradientes suaves.
- Fondo transparente.
- Sin texto, watermark, interfaz ni elementos fuera del personaje.
- Mantener proporciones, paleta y diseño consistentes entre animaciones.
```

## Prompt ART-01 — Hoja modelo de personaje

```text
Diseñá una hoja modelo de un personaje para un juego 2D pixel art.

Personaje: [NOMBRE]
Rol/clase: [TANQUE / MELEE / RANGED / HEALER / SUPPORT]
Personalidad: [DESCRIPCIÓN]
Silueta: [DESCRIPCIÓN]
Vestimenta/armadura: [DESCRIPCIÓN]
Arma/accesorios: [DESCRIPCIÓN]
Paleta: [COLORES]
Rasgo visual único: [DETALLE]

Necesito vistas frontal, lateral de combate y espalda, además de una vista ampliada de la cabeza y el arma. Las vistas deben representar exactamente el mismo diseño. Fondo liso neutro para la hoja de referencia; no incluir escenario.

El sprite final se preparará aparte. Priorizá una silueta que se pueda reconocer en un sprite de 48x48 o 64x64 píxeles. No agregues detalles imposibles de leer a ese tamaño.
```

## Prompt ART-02 — Sprite de combate y animaciones

```text
A partir del diseño aprobado de [PERSONAJE], prepará un sprite de combate lateral para pixel art.

Especificación:
- Celda: [48x48 / 64x64 / 96x96] px.
- Orientación: mirando hacia la derecha.
- Fondo transparente.
- Pies sobre una misma línea base.
- Centro y pivote consistentes en todas las celdas.
- No cortar arma, capa, pelo ni efectos que formen parte del personaje.
- Mantener la misma escala y proporciones entre frames.

Animaciones requeridas:
1. idle: 4–6 frames, respiración sutil.
2. move: 6–8 frames, desplazamiento lateral.
3. attack: 4–6 frames, anticipación, golpe y recuperación.
4. hit: 2–3 frames.
5. cast: 4–6 frames.
6. death: 5–8 frames.
7. victory: 4–6 frames, opcional.

Entregá cada animación en una tira o grilla regular, con todas las celdas del mismo tamaño y orden de lectura izquierda a derecha. No mezcles animaciones en una misma grilla sin separadores ni etiquetas externas. No incluyas texto dentro del sprite.
```

## Prompt ART-03 — Enemigos y variantes

```text
Diseñá un enemigo para el mismo juego y estilo visual que la hoja de referencia aprobada.

Nombre: [NOMBRE]
Tipo: [MELEE / RANGED / TANK / SUPPORT / SUMMONER / ELITE]
Tamaño objetivo: [48x48 / 64x64 / 96x96]
Silueta: [DESCRIPCIÓN]
Ataque principal: [DESCRIPCIÓN]
Rasgo identificador: [DESCRIPCIÓN]
Paleta: [COLORES]

Debe distinguirse claramente de los héroes por silueta y paleta, pero pertenecer al mismo universo visual. Vista lateral mirando hacia la izquierda (hacia la party). Fondo transparente. Preparar idle, move, attack, hit y death con grilla uniforme y pivote consistente.
```

## Prompt ART-04 — Jefe

```text
Diseñá un jefe de zona para un auto battler 2D pixel art.

Nombre: [NOMBRE]
Tema: [HIELO / FUEGO / VACÍO / BOSQUE / NECROMANCIA]
Silueta: grande, imponente y reconocible.
Tamaño objetivo: [128x128 / 160x160 / 192x192] px por frame, sujeto a la escala del juego.
Orientación: mirando hacia la izquierda.
Rasgos: [CUERNOS / ARMADURA / ALAS / ARMA / ETC.]
Ataques: [ATAQUE 1], [ATAQUE 2], [ATAQUE ESPECIAL].
Fases: [FASE 1] y [FASE 2].

Diseñar animaciones idle, telegraph, attack_1, attack_2, phase_change, hit y death. Los ataques deben tener poses anticipatorias claras para que el jugador pueda leerlos. No incluir texto ni barras de vida en el sprite. Fondo transparente y celdas regulares.
```

## Prompt ART-05 — Objetos, equipo e iconos

```text
Creá una colección coherente de iconos pixel art para inventario de un RPG de fantasía.

Categoría: [ARMAS / ARMADURAS / POCIONES / RELIQUIAS / MATERIALES]
Lista de objetos: [LISTA]
Tamaño por icono: 32x32 px (o 24x24 si la UI lo requiere).
Cada icono debe ocupar visualmente el centro de su celda, con margen consistente.
Fondo transparente.
Silueta clara y contraste suficiente a tamaño pequeño.
Paleta compartida y contorno coherente.
No incluir texto, números, marcos de rareza ni fondo de slot; esos elementos pertenecen a la UI.
Entregar una grilla regular y un archivo separado por icono al finalizar la edición.
```

## Prompt ART-06 — Efectos y proyectiles

```text
Diseñá spritesheets de VFX pixel art para el juego.

Efecto: [IMPACTO / FUEGO / HIELO / CURACIÓN / ESCUDO / CRÍTICO / EXPLOSIÓN / PROYECTIL]
Tamaño de celda: [16x16 / 24x24 / 32x32 / 48x48].
Frames: [CANTIDAD].
Duración objetivo: [DURACIÓN APROXIMADA].
Paleta: [COLORES].
Dirección: [SI APLICA].

Animación clara, con inicio, punto máximo y disipación. Cada frame debe estar en una celda idéntica. Fondo transparente. Sin glow borroso ni partículas fuera de la grilla. El efecto debe leerse sobre fondos claros y oscuros.
```

## Prompt ART-07 — Checklist de edición en LibreSprite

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

### Convención recomendada de carpetas de arte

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

### Especificación inicial de tamaños

| Asset | Tamaño inicial sugerido |
|---|---:|
| Héroe estándar | 48×48 o 64×64 por frame |
| Enemigo estándar | 48×48 o 64×64 por frame |
| Enemigo grande | 96×96 por frame |
| Jefe | 128×128 o 160×160 por frame |
| Icono de objeto | 32×32 |
| Icono de estado | 16×16 |
| VFX pequeño | 16×16 o 24×24 |
| Retrato UI | 64×64 o 80×80 |

Estos tamaños son un punto de partida: probalos dentro de la resolución real del juego antes de producir decenas de assets.

---

# 4. Prompts para fondos — MUSE

Los fondos deben funcionar como escenarios de combate, no como ilustraciones con información de gameplay. Los personajes, enemigos, proyectiles, HUD y efectos se renderizan en Godot por encima.

## Prompt BG-01 — Fondo de zona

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

## Prompt BG-02 — Capas para parallax

```text
A partir del escenario [NOMBRE], generar tres capas independientes que encajen perfectamente:

1. BACKGROUND: cielo, montañas lejanas, luna, estrellas o arquitectura distante. Bajo contraste.
2. MIDGROUND: árboles, ruinas, columnas, edificios o elementos de profundidad. Contraste medio.
3. FOREGROUND: elementos laterales y detalles cercanos, evitando tapar la franja de combate.

Las tres capas deben compartir exactamente la misma paleta, perspectiva, iluminación y escala de píxel. Mantener el horizonte y las posiciones alineados para que puedan apilarse en Godot. No incluir personajes ni interfaz. Exportar cada capa por separado con transparencia donde corresponda.
```

## Prompt BG-03 — Escenario de jefe

```text
Crear un escenario de combate de jefe para [NOMBRE DEL JEFE], zona [ZONA].

Composición panorámica 16:9. El centro debe permitir ver claramente un jefe grande y varios héroes pequeños. Dejar una línea de suelo continua y plana en la zona inferior. La arquitectura y los elementos temáticos deben enmarcar la batalla sin competir con los sprites.

Paleta: [PALETA].
Iluminación: [DIRECCIÓN Y COLOR].
Atmósfera: [DESCRIPCIÓN].
Estilo: pixel art nítido, clusters grandes y pequeños bien controlados, sin antialiasing, sin blur, sin texto, sin UI y sin personajes.
```

## Prompt BG-04 — Pantalla de menú / selección de zona

```text
Crear una ilustración de fondo para el menú de un videojuego 2D pixel art de fantasía oscura.

Tema: [DESCRIPCIÓN].
Composición horizontal 16:9.
Reservar espacio negativo en [IZQUIERDA/DERECHA/CENTRO] para colocar logo, botones y textos desde Godot.
La ilustración debe tener profundidad y una silueta visual fuerte, pero no incluir letras, botones, iconos, marcos ni interfaz.
Mantener la estética y paleta de los escenarios de combate.
```

### Checklist de fondos antes de integrarlos

- ¿La línea del suelo coincide con la posición de los pies de los sprites?
- ¿El fondo tiene suficiente contraste sin competir con las unidades?
- ¿La zona de combate queda libre de detalles excesivos?
- ¿El HUD puede leerse encima?
- ¿Las capas coinciden en tamaño y alineación?
- ¿El archivo se ve bien a la resolución interna del juego?
- ¿El pixel art mantiene píxeles nítidos después de importarlo en Godot?

---

# 5. Prompts para UI, menús y elementos visuales

La UI se puede construir principalmente con **Godot Control nodes** para que sea escalable y funcional. Generá con MUSE o prepará en LibreSprite solamente marcos, fondos, ornamentos, iconos y texturas decorativas. Los textos, números, barras y estados dinámicos deben ser controles reales de Godot.

## Prompt UI-01 — Dirección visual de interfaz

```text
Diseñá una guía visual de UI para un 2D pixel art auto battler de fantasía oscura.

Referencias funcionales:
- Paneles inferiores con retrato, nombre, vida y estados de cada héroe.
- Slots de habilidades y consumibles con cooldown.
- Barra de jefe con nombre, vida y fase.
- Controles de pausa y velocidad.
- Paneles de inventario y equipamiento tipo RPG.
- Tienda y selección de recompensas.

Dirección artística:
- Marcos ornamentales de fantasía, metal envejecido, piedra o madera según la zona.
- Bordes pixel-perfect y esquinas consistentes.
- Paleta base oscura con acentos por rareza/elemento.
- Tipografía pixel legible.
- Jerarquía clara y espacios generosos.
- No usar brillos, gradientes ni texturas que destruyan la lectura.

Entregá un moodboard de componentes y especificaciones: paleta HEX, grosor de borde, padding, tamaños de iconos, tipografías sugeridas y estados de botones. No inventes textos finales ni valores de gameplay.
```

## Prompt UI-02 — Kit de paneles y marcos

```text
Crear un kit de elementos decorativos para UI de videojuego pixel art.

Elementos separados:
- Panel horizontal.
- Panel vertical.
- Panel grande.
- Marco de retrato cuadrado.
- Slot de inventario.
- Slot de habilidad.
- Botón normal y botón destacado.
- Separadores y esquinas.
- Marcos de rareza: común, poco común, raro, épico y legendario.

Todos deben compartir la misma escala de píxel, bordes y paleta. Exportar piezas separadas con fondo transparente y dimensiones compatibles con nine-patch/9-slice. No incluir texto, números, retratos ni iconos dentro de los marcos.
```

## Prompt UI-03 — Pantalla de combate

```text
Diseñá un mockup de pantalla de combate para un auto battler 2D pixel art, resolución 16:9.

La arena ocupa la mayor parte del área central. La party aparece a la izquierda y los enemigos a la derecha.
HUD:
- Arriba: nombre de zona y barra de jefe.
- Esquina superior: pausa y velocidad 1x/2x/3x.
- Abajo a la izquierda: tarjetas compactas de héroes con retrato, nombre, HP y estados.
- Abajo al centro: habilidades, cooldowns y consumibles.
- Abajo a la derecha: información contextual del héroe seleccionado o evento de combate.

Dejar libres las siluetas de unidades y los indicadores de ataques. La UI debe ser legible y no ocupar más espacio del necesario. Usar placeholders visuales, no texto ilegible generado. Este mockup es una referencia de layout, no una imagen para usar directamente como UI final.
```

## Prompt UI-04 — Inventario y equipamiento

```text
Diseñá un mockup de inventario/equipamiento para un RPG pixel art.

Composición:
- Panel del personaje con retrato y estadísticas.
- Silueta/equip slots alrededor del personaje.
- Inventario en grilla con slots uniformes.
- Tooltip de objeto con nombre, rareza, atributos y descripción.
- Comparación de objeto equipado vs. objeto seleccionado.
- Espacio para oro y capacidad de inventario.

Estética de fantasía oscura, marcos ornamentales, fondo oscuro, acentos de rareza. La grilla debe ser muy clara y los iconos deben tener suficiente espacio. No incluir textos generados ilegibles; usar bloques placeholder donde después se colocará texto real en Godot.
```

## Prompt UI-05 — Tienda y recompensas

```text
Diseñá un mockup de tienda/recompensas para un auto battler roguelite pixel art.

Mostrar:
- Moneda disponible.
- Tres a cinco ofertas.
- Precio por oferta.
- Botón de reroll.
- Recompensa destacada.
- Opción de continuar.
- Estados visuales para comprado, no disponible y seleccionado.

Usar marcos e iconos consistentes con la UI de combate e inventario. Priorizar lectura rápida y jerarquía. No incrustar texto final: dejar áreas limpias para texto renderizado por Godot.
```

---

# 6. Prompts de audio — SUNO

Generá pistas por función y no una única canción larga para todo el juego. Pedí instrumentales, sin voces ni letras, salvo que el diseño narrativo decida lo contrario. Para loops, revisá el punto de inicio/final en un editor de audio y prepará un loop limpio.

## Prompt AUDIO-01 — Menú principal

```text
Instrumental fantasy game main menu theme for a dark whimsical pixel-art roguelite auto battler. Memorable but restrained melody, warm medieval instrumentation, delicate celesta and plucked strings, soft choir-like pads without vocals, subtle bells, mysterious atmosphere with a sense of adventure. Mid-slow tempo, elegant arrangement, no lyrics, no spoken words, no sound effects. Designed to sit comfortably under menu navigation and loop seamlessly.
```

## Prompt AUDIO-02 — Preparación / campamento

```text
Instrumental fantasy RPG preparation and camp theme. Calm, intimate medieval ambience with lute, soft harp, muted strings, gentle hand percussion and a few magical chimes. A feeling of planning, resting and preparing for the next dangerous expedition. Relaxed tempo, subtle melodic variation, no vocals, no lyrics, no spoken words. Seamless loop, not too dramatic, suitable for a strategy/inventory screen.
```

## Prompt AUDIO-03 — Combate normal

```text
Instrumental fantasy action game battle soundtrack for a pixel-art roguelite auto battler. Energetic driving percussion, rhythmic low strings, plucked medieval instruments, punchy orchestral accents and a memorable heroic motif. Exciting but not excessively cinematic; leave room for gameplay sound effects. No vocals, no lyrics, no spoken words. Consistent energy and seamless looping.
```

## Prompt AUDIO-04 — Combate contra jefe

```text
Instrumental dark fantasy boss battle soundtrack. Powerful low drums, tense strings, brass accents, ominous choir textures without words, dramatic rhythmic pulses and a strong threatening motif. Build tension and communicate a dangerous multi-phase encounter. No vocals, no lyrics, no spoken words. Avoid an overly long cinematic intro; gameplay should feel intense immediately. Loop-friendly structure.
```

## Prompt AUDIO-05 — Zona de hielo

```text
Instrumental dark fantasy ice-region exploration music for a pixel-art RPG. Frozen, mysterious atmosphere with crystalline bells, airy pads, delicate piano, cold strings and restrained percussion. Beautiful but dangerous, like an ancient glacier hiding a powerful guardian. No vocals, no lyrics, no spoken words. Seamless ambient loop, moderate dynamics.
```

## Prompt AUDIO-06 — Zona de bosque

```text
Instrumental fantasy forest exploration music. Enchanted woodland atmosphere with soft flutes, plucked strings, wooden percussion, subtle harp and warm natural ambience. Wonder and curiosity with a faint sense of danger. No vocals, no lyrics, no spoken words. Seamless loop suitable for a pixel-art roguelite game.
```

## Prompt AUDIO-07 — Victoria / derrota

```text
Short instrumental fantasy game victory or defeat cue, approximately 5 to 12 seconds. [VICTORY: uplifting heroic resolution with bright bells and a confident orchestral flourish] OR [DEFEAT: somber low strings, distant bell and restrained unresolved ending]. Clear ending, no vocals, no lyrics, no spoken words. Designed as a short gameplay transition cue, not a full song.
```

## Prompt AUDIO-08 — Paquete de SFX

```text
Create a collection of clean, short video game sound effects, each as a separate sound:
- sword hit
- heavy impact
- arrow/projectile launch
- magic cast
- fire burst
- ice burst
- healing
- shield activation
- critical hit
- enemy death
- item pickup
- coin reward
- button hover
- button confirm
- UI error

Style: retro fantasy RPG, crisp and readable, slightly pixel-era inspired but with modern clarity. No music, no voice, no speech. Keep each sound short and avoid excessive reverb. Export each effect separately and normalized to a consistent perceived loudness.
```

### Organización de audio

```text
audio/
  music/
    menu.ogg
    preparation.ogg
    battle_normal.ogg
    battle_boss.ogg
    zone_ice.ogg
    zone_forest.ogg
    victory.ogg
    defeat.ogg
  sfx/
    combat/
    magic/
    ui/
    rewards/
  ambient/
    ice_wind.ogg
    forest_ambience.ogg
```

**Nota:** si SUNO entrega una pista que no loopea bien, no la fuerces a repetirse sin edición. Recortá y ajustá el loop en un editor de audio, verificando que no haya clicks ni cortes musicales.

---

# 7. Prompt maestro para mantener consistencia entre herramientas

Usá este prompt al comienzo de cada nueva sesión de trabajo con OpenCode. Adjuntale este documento y las referencias visuales.

```text
Este repositorio corresponde a un videojuego 2D party auto battler roguelite en pixel art, desarrollado en Godot 4.x.

Usá el documento PROMPT_PACK.md como fuente principal de dirección y especificaciones. Respetá las decisiones ya implementadas en el repositorio y no contradigas la arquitectura existente sin explicar el motivo.

Dirección visual:
- Combate lateral: héroes a la izquierda, enemigos a la derecha.
- Fantasía oscura con acentos mágicos de color.
- Pixel art nítido, siluetas legibles y paleta consistente.
- HUD táctico inferior, barra de jefe y controles de velocidad/pausa.
- Preparación con party, tienda, inventario, equipamiento y estadísticas.

Pipeline:
- Código y lógica: Godot 4.x / GDScript.
- Sprites: LibreSprite, PNG transparente más fuente editable.
- Fondos: MUSE, separados por capas cuando aporte valor.
- UI: controles reales de Godot; imágenes solo para marcos, iconos y decoración.
- Música y SFX: SUNO, importados como archivos locales.

Reglas de trabajo:
1. Antes de modificar, inspeccioná los archivos relacionados.
2. Implementá cambios pequeños y verificables.
3. No reemplaces código funcional por una reescritura completa.
4. No inventes assets que no existen: usá placeholders explícitos.
5. Mantené los datos de gameplay separados de la lógica.
6. Cada sistema debe tener responsabilidades claras y señales documentadas.
7. Probá el resultado en Godot y corregí errores.
8. Informá archivos creados/modificados, pruebas ejecutadas y pendientes.
9. Actualizá documentación cuando cambien contratos, formatos o flujos.
10. Si falta una decisión de diseño importante, presentá alternativas breves y esperá aprobación.

Tu objetivo no es producir mucho código rápidamente, sino construir un juego mantenible, jugable y visualmente coherente.
```

---

# 8. Vertical slice: alcance mínimo recomendado

No produzcas todo el contenido antes de validar el loop. El primer objetivo es una versión pequeña pero completa.

## Contenido

- 1 zona: glaciar, bosque o ruinas.
- 4 héroes: tanque, melee DPS, ranged DPS y healer/support.
- 3 enemigos comunes.
- 1 enemigo élite.
- 1 jefe con 2 fases.
- 5 encuentros/nodos.
- 8–12 objetos.
- 4–6 habilidades.
- 1 tienda.
- 1 pantalla de recompensa.
- 1 pantalla de inventario/equipamiento.

## Arte

- 4 sprites de héroe con idle, move, attack, hit y death.
- 3 sprites de enemigos con animaciones básicas.
- 1 jefe con idle, telegraph, ataques, cambio de fase y death.
- 1 fondo de zona con 2–3 capas.
- 1 fondo de jefe o variante del fondo.
- Iconos de objetos, habilidades y estados.
- Kit de UI reutilizable.
- VFX básicos de impacto, fuego, hielo, curación y muerte.

## Audio

- Menú.
- Preparación.
- Combate normal.
- Jefe.
- Victoria/derrota.
- Paquete inicial de SFX.

## Criterios de aceptación del vertical slice

- Se puede iniciar una run desde el menú.
- Se puede formar una party y equiparla.
- La batalla se resuelve automáticamente.
- Se entienden objetivos, ataques, daño, vida y estados.
- Se puede pausar y cambiar velocidad.
- Se puede ganar o perder.
- Se recibe una recompensa y se puede continuar.
- El jefe tiene al menos dos fases legibles.
- El progreso básico se guarda y carga.
- No hay errores críticos en consola.
- La build exportada se puede ejecutar fuera del editor.

---

# 9. Checklist de consistencia y calidad

## Gameplay
- [ ] El jugador toma decisiones interesantes antes y entre batallas.
- [ ] Los roles de héroes se distinguen en combate.
- [ ] Los ataques y habilidades son legibles.
- [ ] Los jefes tienen patrones reconocibles.
- [ ] La progresión no depende de grind obligatorio.
- [ ] La economía tiene decisiones y trade-offs.

## Arte
- [ ] Todos los sprites comparten escala y línea base.
- [ ] Las siluetas se entienden a resolución real.
- [ ] Las animaciones no cambian de tamaño accidentalmente.
- [ ] Los fondos no compiten con personajes ni HUD.
- [ ] Los VFX se distinguen sobre fondos claros y oscuros.
- [ ] La UI mantiene la misma paleta, bordes y escala de píxel.

## Audio
- [ ] La música no tapa los SFX importantes.
- [ ] Los loops no producen clicks.
- [ ] Los cambios de escena usan transiciones suaves.
- [ ] Los volúmenes se guardan.
- [ ] Hay opción para bajar música y efectos por separado.

## Ingeniería
- [ ] Los datos de unidades/objetos/encuentros están desacoplados.
- [ ] No hay dependencias circulares innecesarias.
- [ ] Pausa y velocidad no rompen timers.
- [ ] Guardado/carga no duplica recompensas.
- [ ] Los errores de assets faltantes son claros.
- [ ] La build exportada fue probada.

---

# 10. Decisiones que conviene cerrar antes de producir contenido en masa

1. **Cámara:** lateral (recomendada por las primeras referencias) o vista superior/isométrica (como las referencias de tienda/arena).
2. **Control del jugador:** 100% auto battler o posibilidad de activar habilidades/consumibles durante el combate.
3. **Estructura:** run roguelite corta o progresión persistente por pisos/campaña.
4. **Formación:** posiciones fijas, filas/columnas o formación libre.
5. **Estética:** fantasía oscura, fantasía colorida o mezcla de ambas.
6. **Escala de sprites:** 48×48, 64×64 u otra, según la resolución interna.
7. **Plataforma:** PC solamente al principio o soporte futuro para Steam Deck/control.

**Recomendación de producción:** cerrá primero cámara, resolución y escala de sprites. Esas tres decisiones afectan casi todos los assets y el layout de la UI. Después hacé un único combate completo con placeholders antes de encargar decenas de sprites y fondos.
