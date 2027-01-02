<p align="center"><a href="https://www.curseforge.com/wow/addons/gather-radar"><img src="https://raw.githubusercontent.com/Pirson-s-Addons/.github/main/profile/assets/readme-gr-es.svg" width="100%" alt="Gather Radar"/></a></p>

<p align="center"><a href="README.md">English</a> · <b>Español</b></p>

<p align="center">
<a href="https://www.curseforge.com/wow/addons/gather-radar"><b>CurseForge</b></a> ·
<a href="https://github.com/Pirson-s-Addons/GatherRadar/releases/latest"><b>Descargar</b></a>
</p>

## Capturas

<table>
<tr>
<td align="center" width="50%"><img src="https://media.forgecdn.net/attachments/2087/104/minimap-show-png.png" alt="Nodos en el minimapa"><br><sub>Nodos en el minimapa</sub></td>
<td align="center" width="50%"><img src="https://media.forgecdn.net/attachments/2087/105/map-options-png.png" alt="Elige qué mostrar"><br><sub>Elige qué mostrar</sub></td>
</tr>
<tr>
<td align="center" width="50%"><img src="https://media.forgecdn.net/attachments/2087/107/ore-png.png" alt="Vetas de mineral"><br><sub>Vetas de mineral</sub></td>
<td align="center" width="50%"><img src="https://media.forgecdn.net/attachments/2087/108/herb-png.png" alt="Hierbas y la habilidad que piden"><br><sub>Hierbas y la habilidad que piden</sub></td>
</tr>
<tr>
<td align="center" width="50%"><img src="https://media.forgecdn.net/attachments/2087/106/chest-png.png" alt="Cofres de tesoro"><br><sub>Cofres de tesoro</sub></td>
<td align="center" width="50%"><img src="https://media.forgecdn.net/attachments/2087/109/fish-png.png" alt="Bancos de peces"><br><sub>Bancos de peces</sub></td>
</tr>
</table>

## Qué hace

**GatherRadar** convierte Buscar hierbas, Buscar minerales, Buscar tesoros y Buscar peces en un radar de recolección de verdad. Cada nodo guardado cerca de ti sale en el minimapa como un **aro hueco** del color de tu probabilidad de subir habilidad, de las profesiones que tienes: si el nodo está, el punto del rastreo se ve dentro del aro. Lo que encuentra tu grupo sale con el **icono de lo que da** (Flor de paz, Mineral de cobre, un cofre...), más grande y con brillo. Cada nodo que recoges se **recuerda** en el **mapa del mundo**, para que planees tu ruta de un vistazo.

Funciona en **WoW Forever**, **Classic Era**, **Burning Crusade Classic** y **Mists of Pandaria Classic**, cada uno con sus nodos, sus niveles de habilidad y sus posiciones conocidas.

## Funciones

- **Aros en el minimapa**: cada hierba, filón, cofre y banco de peces guardado a tu alrededor, del color de la ventana de profesión (naranja, amarillo, verde, gris; rojo si aún no tienes habilidad). Lo que encuentra tu grupo sale con el icono real del objeto.
- **Recuerda cada nodo**: los que recoges (posición exacta) y los que encuentra tu grupo, para encontrarlos luego en el mapa del mundo.
- **Pines en el mapa del mundo** con todos los nodos guardados de la zona. Mayús + clic derecho en un pin lo borra.
- **Sin duplicados**: dos nodos del mismo tipo a menos de 15 yardas (tú eliges) son el mismo sitio y se queda solo uno.
- **Nodos conocidos incluidos**: con un clic importas las hierbas, menas, tesoros y bancos de peces de tu versión del juego que te faltan, de los tipos que elijas, sin necesitar otro addon. Los tuyos nunca se sustituyen. Vienen en una segunda carpeta, `GatherRadar_Data`, que no ocupa memoria hasta que pulsas el botón.
- **Filtro de mapas**: un botón redondo en el mapa del mundo elige qué tipos (hierbas, menas, tesoros, bancos de peces) salen en el minimapa y en el mapa del mundo. La flecha también lo sigue.
- **Flecha 3D al nodo más cercano** con su nombre y distancia, dando prioridad a lo que está ahora. Se salta 5 minutos el nodo por el que acabas de pasar. Actívala o desactívala desde el botón del mapa del mundo.
- **Rutas de farmeo**: pega el código de una ruta de [wow.pirson.dev](https://wow.pirson.dev/es/tools/routes/), o graba la tuya mientras recoges, y la flecha te lleva de parada en parada. La vuelta entera se ve en el mapa del mundo.
- **Tus personajes y tus datos, contigo**: un código con las horas jugadas de cada personaje, tus nodos, tus rutas y tus ajustes, para llevarlo a la web o a otro ordenador.
- **Compartir con el grupo**: tus compañeros con GatherRadar ven los nodos que encuentras, y tú los suyos, en vivo.
- **Panel de sesión**: nodos recogidos y materiales conseguidos, con iconos, total y por hora.
- **Funciona en tu idioma**: hierbas, menas, tesoros y bancos de peces se reconocen por su nombre del juego en todos los idiomas oficiales; los pocos sin traducción todavía se aprenden al recoger.
- Opciones en el propio panel del juego **Opciones → AddOns**, 20 idiomas, sin librerías.

## Uso

- Activa **Buscar hierbas**, **Buscar minerales**, **Buscar tesoros** o **Buscar peces** en el menú de rastreo del minimapa. GatherRadar hace el resto.
- `/gr` abre las opciones. `/gr session` muestra el panel de sesión, `/gr arrow` la flecha, `/gr import` importa los nodos conocidos, `/gr route` abre tus rutas y `/pirson` importa y exporta tus datos.
- **Opciones → AddOns → GatherRadar → General**: qué se ve y dónde, el radar y el tamaño de los iconos.
- **Opciones → AddOns → GatherRadar → Datos**: nodos guardados, duplicados, importar (eligiendo los tipos), borrar y olvidar todo.

## Instalación

1. Descarga el zip de [CurseForge](https://www.curseforge.com/wow/addons/gather-radar) o de la [última versión](https://github.com/Pirson-s-Addons/GatherRadar/releases/latest).
2. Extrae las carpetas `GatherRadar` y `GatherRadar_Data` en `Interface/AddOns/` de tu versión del juego: `_forever_`, `_classic_era_`, `_anniversary_` (Burning Crusade) o `_classic_` (Mists), dentro de `World of Warcraft`.
3. Reinicia WoW y activa el addon.

## Notas

- Un addon no puede preguntar al juego dónde están los nodos y, desde los cambios de Blizzard en la API, tampoco puede leer el minimapa (el nombre del punto del rastreo es secreto, incluso bajo tu propio ratón). Un nodo recordado es solo un aro: si está vacío, puede que ya lo haya recogido alguien.
- Los bancos de peces llegan solo de la importación y de tu grupo (el botín de pesca sale del corcho, no del banco, y el minimapa no se puede leer).
- Algunos nodos nuevos de WoW Forever (Hyjal Silphium, Tomb Weed...) se reconocen solo en inglés; en otros idiomas su nombre se aprende la primera vez que los recoges. Las hierbas con una palabra de más (Flor de paz marchita) cuentan como la hierba.
- En Mists of Pandaria Classic las zonas de Cataclysm tienen pocos nodos conocidos, y las menas, tesoros y bancos de peces de Rasganorte en adelante salen con su nombre en inglés hasta que los recoges.
- Nodos conocidos: WoW Forever, datos de Wowhead (la mayoría, de GatherMate2_Data); Classic Era, [VMaNGOS](https://github.com/vmangos/core); Burning Crusade, [CMaNGOS](https://github.com/cmangos/tbc-db); Mists, [pandaria_5.4.8](https://github.com/alexkulya/pandaria_5.4.8). Generados con `tools/node_positions.py`.

**Autor**: Pirson · [GitHub](https://github.com/Pirson-s-Addons) · [CurseForge](https://www.curseforge.com/members/pirson/projects) · Licencia MIT

## Para autores de addons

<details>
<summary><b>API pública</b></summary>

De solo lectura, con versión y siempre devuelve copias. Añade `## OptionalDeps: GatherRadar` a tu TOC y llámala después de `PLAYER_LOGIN`. Las coordenadas van de 0 a 100 (como TomTom) y los IDs de nodo son los de GatherMate2.

```lua
local api = GatherRadarAPI
if api and api.version == 1 then
    api.KINDS                        -- { "herb", "ore", "treasure", "fish" }
    api.FindNode("Copper Vein")      -- nodeID, kind (en inglés o en el idioma del cliente)
    api.GetNodeInfo(201)             -- { nodeID, kind, name, englishName, item, skill }
    api.GetNodes(1426, "ore")        -- { { x, y, nodeID }, ... } conocidos en ese mapa
    api.GetMapsForNode(201)          -- { { mapID, count }, ... } primero el que más tiene
    api.GetNearest("herb")           -- { mapID, x, y, nodeID, yards } o nil
    api.HasProfession("ore")         -- true si el jugador puede recogerlo
end
```
</details>

<br/>

<p align="center"><a href="https://github.com/Pirson-s-Addons"><img src="https://raw.githubusercontent.com/Pirson-s-Addons/.github/main/profile/assets/readme-footer-es.svg" width="100%" alt="Parte de Pirson's Addons. Ver todos los addons."/></a></p>
