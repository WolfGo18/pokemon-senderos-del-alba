# Pokémon: Senderos del Alba

**Versión actual:** consultar [CAPITULO1.md](CAPITULO1.md). El ejecutable actualizado está en `exportaciones/Capitulo1/SenderosDelAlba.exe`. Las secciones siguientes conservan el historial del prototipo anterior.

Primera etapa: prototipo de Pueblo Alba con gráficos geométricos provisionales.

Abre project.godot con Godot 4.7.2 y pulsa F6 o F5 para jugar.

- Flechas o WASD: caminar.
- E: interactuar cerca de puertas o de Lucía.
- Clic en un inicial: elegir compañero.
- Escape: cerrar la elección sin seleccionar.
- F5 dentro del juego: guardar el compañero.

La elección se recupera al abrir de nuevo el juego. Se guarda en user://partida.json, fuera del proyecto. Esta etapa no guarda posición ni incluye combate, capturas, inventario o interiores. El círculo de color que acompaña al entrenador es un marcador provisional del Pokémon elegido.

Prueba manual: caminar hasta la puerta del laboratorio central, pulsar E, seleccionar un inicial, cerrar y volver a abrir. Comprobar que el compañero sigue seleccionado y que no se atraviesan edificios.

## Etapa 2: combate provisional
Camina por la hierba oscura del sureste con un inicial elegido para encontrar Pidgey o Rattata. Usa los botones Luchar o Huir. Después del resultado pulsa Volver al pueblo. La derrota devuelve al Centro Pokémon y cura; también puedes curar acercándote a su puerta y pulsando E. Los PS duran durante la sesión y no se guardan todavía. El combate usa Placaje y daño simplificado: aún no hay PP, tipos, experiencia ni capturas. Esta etapa sustituye la indicación anterior de que no hay combate.
Prueba automática: Godot --headless --path . --script pruebas/combate_test.gd


## Etapa 3: captura y equipo
T abre el equipo de hasta seis Pokémon. En combate, Poké Ball consume una unidad; debilitar al rival mejora la captura. Fallar permite contraataque. Con equipo lleno o sin bolas no puedes capturar. El Centro cura a todos y repone gratuitamente hasta 10 bolas para probar. El inicial sigue siendo el único combatiente; cambio de Pokémon y PC quedan pendientes. Guardado versión 2 conserva equipo, salud y bolas al volver al pueblo, al curar y con F5; recupera partidas anteriores conservando el inicial. Termina el combate y pulsa Volver al pueblo antes de cerrar para guardar sus resultados. La posición aún no se guarda.
Prueba manual pendiente: capturar, pulsar Volver al pueblo, abrir T, cerrar y reabrir; comprobar equipo y bolas. Cerrar ventanas de versiones anteriores antes de jugar esta versión para evitar que sobrescriban la partida.


## Etapa 4: cambiar Pokémon
T permite elegir al compañero activo fuera de combate y lo guarda. En combate, Cambiar Pokémon consume un turno y el rival ataca al que entra. Si se debilita el activo, puedes relevarlo por uno sano sin ataque extra. Solo se vuelve al Centro por derrota cuando no hay reservas sanas. Los debilitados no se pueden seleccionar. Cada Pokémon conserva sus PS. Guardado versión 3 incluye el índice activo y conserva PS cero; admite partidas anteriores. El inicial elegido sigue registrado aunque cambies de compañero. Todos siguen usando Placaje y reglas provisionales; PC, tipos, movimientos y experiencia siguen pendientes.
Prueba manual: capturar, volver al pueblo, T, elegir al capturado, entrar en hierba, cambiar durante combate; volver al pueblo y reabrir para comprobar compañero y PS. Las pruebas automáticas de combate y equipo no escriben la partida.


## Etapa 5: aventura ampliada (en desarrollo)
Avanzar y Volver cambian la zona y los encuentros. Las cinco zonas reutilizan por ahora el mapa del pueblo. Lucía representa al entrenador de cada zona: Explorador, Guardabosques, Rival o Líder Aurora. Vencer al Rival desbloquea Ciudad Aurora; vencer a la líder entrega la medalla. Rival y líder usan dos Pokémon. Entrenadores no permiten captura ni huida. La tienda vende bolas y pociones; PC permite depositar y retirar; captura con equipo lleno envía al PC. El PC muestra los seis primeros almacenados y al retirarlos aparecen los siguientes. Se guardan zona, posición, inventario, dinero, Pokédex y medalla.
Combate experimental: ataque de tipo con 15 PP, precisión del 95%, daño dependiente del nivel y una tabla reducida de un tipo por especie. Veneno y parálisis se aplican al rival en el ataque especial; aún falta unificar sus efectos en todos los turnos. Experiencia provisional por especie: 50 por victoria, nivel inicial 5, sube cada 100; los iniciales evolucionan al 16. No es una implementación completa de las reglas oficiales; falta experiencia individual, estadísticas completas, aprendizaje, PP de todos los movimientos y estados de ambos bandos.
Pendiente: mapas e interiores diferentes, historia desarrollada, gimnasio propio, arte reconocible, animaciones, música, sonidos, menú de inicio/opciones, guardado atómico con respaldo y pruebas visuales de toda la aventura. No se encontró una carpeta de plantillas de exportación disponible en la ubicación comprobada; el ejecutable final todavía no está generado.
Pruebas: combate_test.gd y aventura_test.gd pasan. aventura_test usa una subclase que evita escribir la partida. Las pruebas no sustituyen el recorrido manual ni la revisión visual.


## Etapa 6: escenarios, interiores y entrega portátil
El juego principal usa mundo.gd. Ahora hay diseños distintos para pueblo, ruta con agua, bosque, ruta rocosa y ciudad. E cerca de una puerta abre el interior; E cerca del mostrador activa el servicio y E en la parte inferior sale. La líder está dentro del gimnasio. Esc abre controles, pantalla completa y volumen de música. Se agregaron sprites de PokeAPI (ver recursos/CREDITOS.md), melodía propia y efecto de acción. No son animaciones de ataques completas. Al continuar, una partida guardada dentro de un edificio vuelve a su puerta exterior.
Guardado: se escribe un temporal, se conserva la versión anterior como partida.json.bak y se reemplaza el archivo principal. Se probó la escritura y respaldo en archivos aislados; no hay recuperación automática de JSON corrupto todavía.
Versión portátil: exportaciones/SenderosDelAlba.exe junto con SenderosDelAlba.pck. Incluye el binario completo de Godot como motor, no una exportación release optimizada. No separar ambos archivos. Arranque verificado con salida 0. Se revisaron capturas del bosque y del combate; los controles aún requieren recorrido manual de esta versión.
Siguen pendientes las reglas de combate completas, experiencia individual (ahora por especie), aprender movimientos, estados consistentes en todos los turnos, equilibrio, historia ampliada y animaciones más completas. Esta entrega sigue siendo un prototipo jugable, no el juego final.

