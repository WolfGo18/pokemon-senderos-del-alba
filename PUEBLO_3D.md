# Pueblo Alba: primera prueba 3D

Escenario independiente inspirado en una aventura Pokémon de estética 3D caricaturesca. Es una primera base visual, no una reproducción del acabado de Let's Go ni una conversión completa del capítulo 1.

## Abrir

- En esta computadora: doble clic en **Ver_Pueblo_3D.cmd**. Busca Godot en PATH o en su carpeta portátil de Descargas.
- Desde Godot: importa `project.godot`, abre `escenas/pueblo_3d.tscn` y pulsa **F6**. F5 sigue abriendo la aventura original.
- El botón **Volver al juego** abre el capítulo 1. La prueba 3D no lee ni escribe partidas.

## Controles

WASD o flechas para caminar; Shift para correr; E para leer el cartel o interactuar frente a las puertas; V para alternar vista aérea; rueda para acercar/alejar; Esc para información o cerrar un diálogo. Las puertas muestran mensajes: todavía no hay interiores 3D.

## Incluye

- Dos edificios con tejados, ventanas, jardineras, puertas y caminos.
- Árboles, flores, arbustos, farolas, banco, valla y estanque.
- Entrenador 3D con brazos y piernas animados durante el movimiento.
- Cámara de seguimiento, iluminación, sombras, límites y colisiones.
- Modelos originales creados en Blender y exportados a GLB para Godot.

## Editar en Blender

Abre `recursos/modelos_3d/fuentes/pueblo_alba.blend` para el escenario, o `entrenador.blend` para el personaje. Son archivos nuevos y no reemplazan ningún trabajo que estuviera abierto en Blender.

El archivo del pueblo incluye cámara y sol para trabajar en Blender. Al exportar a GLB, selecciona solo las mallas del escenario y usa **Selected Objects**; la iluminación jugable la controla Godot. Para el entrenador, exporta las mallas y sus pivotes, conservando los nombres `PiernaIzquierda`, `PiernaDerecha`, `BrazoIzquierda`, `BrazoDerecha`. La animación de caminar se ejecuta en Godot: aún no hay acciones de animación grabadas en Blender.

Los `.blend` se guardan en una carpeta con `.gdignore` para evitar la importación automática duplicada; Godot usa los `.glb` de la carpeta superior. Si cambias las dimensiones de edificios, actualiza sus colisiones en `scripts/pueblo_3d.gd`.

`herramientas/crear_pueblo_3d.py` permite regenerar los modelos con Blender en segundo plano. **Sobrescribe los modelos generados**: guarda con otro nombre cualquier edición manual antes de ejecutarlo.

## Verificación

`pruebas/pueblo_3d_test.gd` comprueba suelo, articulaciones, movimiento por teclado, animación, colisión de casa, interacción, diálogos y límites. Con ventana también comprueba la vista aérea y guarda capturas en `pruebas/capturas_3d/`.

## Recursos descargados y acompañante

Bulbasaur acompaña al entrenador siguiendo una lista de posiciones recorridas, con colisión contra el escenario. Reproduce sus animaciones originales de reposo, caminar y correr. El profesor junto al laboratorio usa el personaje Doctor_Male_Old de Quaternius y se puede hablar con él mediante E. Rocas y flores del estanque y jardines proceden de Kenney.

Consulta `recursos/externos/CREDITOS.md` para autores, licencias, archivos originales y modificaciones. Los paquetes completos siguen en Descargas; se ha importado una selección. Casual_Male y los dos archivos de Blender están preparados para futuras ediciones, pero Casual_Male aún no aparece en la escena.

`pruebas/companero_3d_test.gd` verifica seguimiento, animaciones, rodeo de una casa, reposo y pausa durante diálogos. Todavía no incluye combate 3D ni elección de otro acompañante.

## Siguiente etapa

Mejorar el entrenador; después, interiores y escenario de combate 3D. Los sistemas del capítulo 1 todavía no están conectados a esta escena.
