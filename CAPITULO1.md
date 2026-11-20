# Pokémon: Senderos del Alba — Capítulo 1

## Alcance

Aventura local para Windows desde la elección del inicial hasta la Medalla Alba. Cinco zonas, interiores, misión del bosque, rival y gimnasio. No incluye todavía ocho gimnasios, Liga ni multijugador: pertenecen a la expansión futura.

## Jugar

En la copia local, abre `exportaciones/Capitulo1/SenderosDelAlba.exe` y conserva su `.pck` al lado. Esta distribución portátil incluye el motor completo Godot 4.7.2; no es un ejecutable release optimizado. Los ejecutables no se incluyen en GitHub: para ejecutar una descarga del repositorio, importa `project.godot` en Godot.

- WASD / flechas: caminar. Cruza los extremos del camino horizontal para viajar.
- E: puertas, personajes, objeto del bosque y salida inferior de interiores.
- T: equipo. Ficha muestra estadísticas y movimientos pendientes de aprender.
- M: mochila. J: diario. Esc: opciones. F5: guardar fuera del combate.
- Centro Pokémon y casa curan salud, estados y PP; el Centro también permite abrir el PC.
- La tienda está en Ciudad Aurora. Los Pokémon capturados con equipo lleno van al PC.

## Recorrido

1. Entra en el laboratorio central de Pueblo Alba y habla con el profesor.
2. Elige inicial, sal y combate con Lucía. Es un tutorial con Placaje.
3. Camina hacia el este. Captura Pokémon y practica con el Explorador de Ruta 1.
4. Ayuda al Guardabosques en Bosque Brisa. Su victoria resuelve la misión y entrega objetos.
5. En Ruta 2 vence al equipo de Lucía para entrar en la ciudad.
6. Cura, compra y prepara un equipo aproximadamente de nivel 10–12.
7. Entra en el gimnasio central y vence a Geodude y Pikachu de Aurora.
8. Recibe la medalla. Puedes seguir explorando, capturando y entrenando.

## Sistemas implementados

- Identidad, experiencia, nivel, variación de estadísticas, salud, estado y PP por ejemplar.
- Hasta cuatro movimientos. Prioridad, velocidad, precisión, daño físico/especial, ventaja de tipos dobles y bonificación por tipo propio.
- Veneno, quemadura y parálisis en ambos bandos. Cambiar y usar objetos consumen turno; relevar un debilitado no.
- Forcejeo cuando no quedan PP. Captura con probabilidad dependiente de salud y estado.
- Aprendizaje a niveles 7, 10 y 13; si ya hay cuatro movimientos, el jugador decide el reemplazo desde Ficha.
- Primera evolución de los tres iniciales al nivel 16, con presentación visual e identidad conservada.
- Equipos definidos de entrenadores, cambios de adversario, derrota con recuperación y continuación.
- Diario, misión del bosque, objeto opcional, dinero, compras, PC, Pokédex, opciones persistentes.
- Transiciones caminando, colisiones, interiores, acompañante, animación sencilla de paso, efectos de combate, barras de salud, música y volumen.

El balance y los conjuntos de movimientos son propios de esta aventura; no reproducen íntegramente una generación oficial. El aprendizaje genérico está elegido para este capítulo. Los mapas son pantallas conectadas, no un mundo continuo con cámara de seguimiento. La animación es sencilla, no un conjunto de animaciones únicas por ataque.

## Partidas

Se conserva la ubicación de guardado usada por el prototipo. La versión 5 migra los ejemplares antiguos y mantiene compañero, equipo, PC, dinero, objetos y avance. Los antiguos niveles por especie se aplican como nivel inicial de cada ejemplar; a partir de ahí avanzan por separado.

Se usa archivo temporal, respaldo `.bak`, recuperación de un respaldo válido y comprobación de versión para evitar sobrescribir desde otra ventana desactualizada. Un directorio `.lock` protege la escritura concurrente. Si el equipo se apaga durante el guardado y queda un `.lock`, debe revisarse y retirarse solo después de comprobar que no hay juego abierto. Las versiones antiguas del prototipo no conocen esta protección: ciérralas antes de jugar la nueva.

Nueva aventura pide confirmación y archiva la partida existente antes de comenzar. Cerrar antes de elegir inicial conserva el guardado anterior. El final de cada combate, las compras, el cambio de zona y la elección de compañero guardan automáticamente. Cerrar a mitad de combate vuelve al último guardado.

## Comprobaciones

`pruebas/ruta_completa_test.gd`: progreso individual, evolución, PP, estados, captura/inmunidades, migración, respaldo corrupto, conflicto de ventanas y recorrido por combates hasta la medalla, en archivos separados.

`pruebas/equilibrio_test.gd`: 50 semillas para cada inicial contra el rival tutorial con hasta dos pociones. No demuestra equilibrio de todas las combinaciones del juego.

`pruebas/recorrido_test.gd`: eventos de teclado para puertas, laboratorio, salidas y colisiones.

`pruebas/capitulo_visual.gd`: capturas reproducibles del menú, mapas, gimnasio, combate y equipo.

Las pruebas anteriores se conservan como referencia del prototipo; las de esta lista corresponden al capítulo actual.

## Recursos

Ver `recursos/CREDITOS.md`: sprites Pokémon procedentes de PokeAPI; mapas y melodía del prototipo creados para el proyecto. Existe respaldo de las fuentes anteriores en `respaldos/antes-ruta-completa.zip`.
