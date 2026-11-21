# Pokémon: Senderos del Alba

Aventura 2D por turnos hecha con Godot. El capítulo actual permite elegir un inicial, explorar cinco zonas, capturar y entrenar Pokémon, resolver la misión del bosque y ganar la primera Medalla Alba.

## Abrir el proyecto

1. Instala Godot 4.7.2 (edición estándar; no requiere .NET).
2. Clona o descarga este repositorio.
3. Importa `project.godot` desde Godot y espera la importación de los recursos.
4. Presiona **F6** con la escena abierta o **F5** para ejecutar el proyecto.

No requiere Python para jugar. `recursos/crear_audio.py` es una utilidad opcional para regenerar el audio.

## Controles

**Nueva prueba visual 3D:** abre `Ver_Pueblo_3D.cmd` o ejecuta `escenas/pueblo_3d.tscn` con F6 en Godot. Consulta [PUEBLO_3D.md](PUEBLO_3D.md) para controles y archivos editables de Blender. La aventura original sigue siendo la escena principal.

| Tecla | Acción |
| --- | --- |
| WASD / flechas | Caminar |
| E | Interactuar y entrar/salir |
| T | Equipo y ficha |
| M | Mochila |
| J | Diario |
| Esc | Opciones |
| F5 dentro del juego | Guardar fuera del combate |

## Contenido

- Combates con tipos, precisión, PP, estados y cambios de Pokémon.
- Experiencia por ejemplar, aprendizaje y primera evolución de los iniciales.
- Entrenadores, rival, gimnasio, tienda, PC, Pokédex y guardado con respaldo.
- Mapas e interiores, sprites, música y animaciones sencillas.

Consulta [CAPITULO1.md](CAPITULO1.md) para el recorrido, las pruebas y las limitaciones. [LEEME.md](LEEME.md) conserva el historial del prototipo. Todavía no incluye ocho gimnasios, Liga ni multijugador.

## Pruebas

Con el ejecutable de Godot disponible como `godot`, desde esta carpeta:

```sh
godot --headless --path . --script pruebas/ruta_completa_test.gd
godot --headless --path . --script pruebas/equilibrio_test.gd
godot --headless --path . --script pruebas/recorrido_test.gd
```

Las pruebas usan archivos separados de la partida del jugador. Las capturas se pueden regenerar con `pruebas/capitulo_visual.gd`.

## Qué se conserva aquí

Código, escenas, recursos, configuración de exportación y pruebas. Se excluyen partidas personales, respaldos locales, cachés, capturas generadas y ejecutables. Para jugar desde una descarga del repositorio, abre el proyecto con Godot; los ejecutables locales de `exportaciones/` no forman parte del repositorio.

## Créditos

Proyecto de fans no oficial. Pokémon y sus personajes pertenecen a sus respectivos titulares. Los sprites proceden de PokeAPI; consulta [los créditos](recursos/CREDITOS.md). Este repositorio no concede derechos sobre esos recursos.
