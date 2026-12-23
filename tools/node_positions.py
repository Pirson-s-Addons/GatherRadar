#!/usr/bin/env python3
"""Genera GatherRadar_Data/<Cliente>.lua: donde aparece cada nodo del catalogo.

  python3 -I tools/node_positions.py Vanilla mangos.sqlite    dir_wago 1.15.9.71313 dir_maps
  python3 -I tools/node_positions.py TBC     tbcmangos.sqlite dir_wago 2.5.6.71321  dir_maps
  python3 -I tools/node_positions.py Mists   world.sql        dir_wago 5.5.4.71317

Posiciones (el servidor da coordenadas del mundo):
  Vanilla  vmangos/core, volcado sqlite de la base de datos (GPL-2.0)
  TBC      cmangos/tbc-db, volcado sqlite (GPL-3.0)
  Mists    alexkulya/pandaria_5.4.8, volcado SQL (GPL-2.0); trae la zona de casi todas
Del mundo al mapa del juego, con los datos del propio cliente:
  dir_wago UiMap, UiMapAssignment, AreaTable y Map en CSV: <tabla>.<build>.csv (wago.tools)
  dir_maps rejilla de zonas de los mapas 0, 1 y 530: <mapa><x><y>.map (mapextractor de los emuladores)
"""
import collections, csv, math, os, re, sqlite3, struct, sys

DEDUPE = 15  # yardas: el radio por defecto del addon
KINDS = ("herb", "ore", "treasure", "fish")
FILES = {
    "Vanilla": ["Core/Nodes.lua"],
    "TBC": ["Core/Nodes.lua", "Data/NodesTBC.lua"],
    "Mists": ["Core/Nodes.lua", "Data/NodesTBC.lua", "Data/NodesMists.lua"],
}
ALIAS = {"Lesser Sagefish School": "Sagefish School"}
# Salen de vez en cuando en el punto de uno corriente
RARE = re.compile(r"Silver|Gold Vein|Truesilver|Ooze|Khorium|Titanium|Trillium|Rich |Pure |Golden Lotus|Black Lotus|Frost Lotus|Flame Cap")
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def catalogue(client):
    nodes = {}  # nombre -> (id, tipo)
    for path in FILES[client]:
        text = open(os.path.join(ROOT, path), encoding="utf8").read()
        for kind, block in re.findall(r'Add(?:Nodes)?\("(\w+)", \{\n(.*?)\n\}\)', text, re.S):
            for i, name in re.findall(r'\{ (\d+), "([^"]+)"', block):
                nodes[name] = (int(i), kind)
    assert len(nodes) > 70, "catalogo no reconocido"
    return nodes


def sqlite_spawns(path, names):
    """(nombre, mapa, x, y, zona) de una base de VMaNGOS o CMaNGOS; zona 0: no la trae"""
    db = sqlite3.connect("file:%s?mode=ro" % path, uri=True)
    tables = {t for t, in db.execute("select name from sqlite_master")}
    entry = {e: n for e, n in db.execute("select entry, name from gameobject_template where type in (3, 25, 5, 10, 50)") if n in names}
    event = {abs(g) for g, in db.execute("select guid from game_event_gameobject")}
    extra = collections.defaultdict(set)  # guid -> objetos que pueden salir ahi
    if "gameobject_spawn_entry" in tables:
        for g, e in db.execute("select guid, entry from gameobject_spawn_entry"):
            extra[g].add(e)
        for g, e in db.execute("select s.Guid, e.Entry from spawn_group g join spawn_group_spawn s on s.Id = g.Id"
                               " join spawn_group_entry e on e.Id = g.Id where g.Type = 1"):
            extra[g].add(e)
    last = "where patch_max >= 10" if "patch_max" in {c[1] for c in db.execute("pragma table_info(gameobject)")} else ""
    for g, e, m, x, y in db.execute("select guid, id, map, position_x, position_y from gameobject " + last):
        for e in {e} if e else extra[g]:
            if e in entry and g not in event:
                yield entry[e], m, x, y, 0


def dump_rows(path, table):
    """Filas de una tabla de un volcado de MySQL, como diccionarios"""
    value = re.compile(rb"'((?:[^'\\]|\\.|'')*)'|([^,()'\s][^,()]*)")
    row = re.compile(rb"\(((?:'(?:[^'\\]|\\.|'')*'|[^')])*)\)\s*[,;]")
    insert = re.compile(rb"insert\s+into\s+`(\w+)`\s*(?:\(([^)]*)\))?\s*values\s*", re.I)
    on = False
    with open(path, "rb") as f:
        for line in f:
            m = insert.match(line)
            if m:
                on = m[1].decode() == table
                if on and m[2]:
                    cols = [c.strip(b" `").decode() for c in m[2].split(b",")]
                line = line[m.end():]
            if on:
                for r in row.finditer(line):
                    yield dict(zip(cols, [(v[1] if v[2] is None else v[2]).decode("utf8", "replace").replace("\\'", "'").replace("''", "'")
                                          for v in value.finditer(r[1])]))
                on = not line.rstrip().endswith(b";")


def dump_spawns(path, names):
    entry = {t["entry"]: t["name"] for t in dump_rows(path, "gameobject_template") if t["name"] in names}
    event = {g["guid"].lstrip("-") for g in dump_rows(path, "game_event_gameobject")}
    for g in dump_rows(path, "gameobject"):
        if g["id"] in entry and g["guid"] not in event:
            yield entry[g["id"]], int(g["map"]), float(g["position_x"]), float(g["position_y"]), int(g["zoneId"])


class Zones:
    """Del punto del mundo al mapa de zona del juego"""

    def __init__(self, wago, build, maps):
        def rows(table):
            return csv.DictReader(open(os.path.join(wago, "%s.%s.csv" % (table, build)), encoding="utf8"))
        outdoor = {r["ID"] for r in rows("Map") if r["InstanceType"] == "0"}
        ui = {r["ID"] for r in rows("UiMap") if r["Type"] == "3"}
        self.parent = {int(r["ID"]): int(r["ParentAreaID"]) for r in rows("AreaTable")}
        self.rect = {}  # (mapa, area) -> uiMap, minX, minY, maxX, maxY
        for r in rows("UiMapAssignment"):
            if r["UiMapID"] in ui and r["MapID"] in outdoor and r["AreaID"] != "0":
                box = [float(r["Region_%d" % i]) for i in (0, 1, 3, 4)]
                self.rect.setdefault((int(r["MapID"]), int(r["AreaID"])), (int(r["UiMapID"]), *box))
        self.maps, self.tiles = maps, {}

    def cell(self, m, col, row):
        """Area de una celda de 33 yardas; 0 si no tiene"""
        key = (m, col // 16, row // 16)
        if key not in self.tiles:
            path = os.path.join(self.maps or "", "%03d%02d%02d.map" % key)
            areas = None
            if self.maps and os.path.exists(path):
                b = open(path, "rb").read()
                assert b[:4] == b"MAPS"
                at, = struct.unpack_from("<I", b, 12)
                magic, flags, whole = struct.unpack_from("<4sHH", b, at)
                assert magic == b"AREA"
                areas = [whole] * 256 if flags & 1 else struct.unpack_from("<256H", b, at + 8)
            self.tiles[key] = areas
        t = self.tiles[key]
        return t[col % 16 * 16 + row % 16] if t else 0

    def known(self, m, area):
        while area:
            if (m, area) in self.rect:
                return self.rect[m, area]
            area = self.parent.get(area, 0)

    def find(self, m, x, y, zone):
        if zone:
            return self.known(m, zone)
        col, row = int((32 - x / 533.33333) * 16), int((32 - y / 533.33333) * 16)
        # Costa y rios sin area: la celda con zona mas cercana, hasta unas 250 yardas
        for ring in range(9):
            near = [(i * i + j * j, i, j) for i in range(-ring, ring + 1) for j in range(-ring, ring + 1) if max(abs(i), abs(j)) == ring]
            for _, i, j in sorted(near):
                r = self.known(m, self.cell(m, col + i, row + j))
                if r:
                    return r


def main(client, db, wago, build, maps=None):
    nodes = catalogue(client)
    names = set(nodes) | set(ALIAS)
    zones = Zones(wago, build, maps)
    spawns = (sqlite_spawns if db.endswith("sqlite") else dump_spawns)(db, names)
    points, lost = collections.defaultdict(list), collections.Counter()
    for name, m, x, y, zone in spawns:
        name = ALIAS.get(name, name)
        r = zones.find(m, x, y, zone)
        if not r:
            lost[m] += 1
            continue
        ui, minx, miny, maxx, maxy = r
        w, h = maxy - miny, maxx - minx
        px, py = (maxy - y) / w, (maxx - x) / h
        if not (0 <= px < 0.99995 and 0 <= py < 0.99995):
            lost["borde"] += 1
            continue
        i, kind = nodes[name]
        points[kind, ui].append((bool(RARE.search(name)), i, round(px * 10000), round(py * 10000), w, h))

    data = {k: {} for k in KINDS}
    for (kind, ui), found in sorted(points.items()):
        grid, spots = collections.defaultdict(list), []  # sitio: x, y (yardas), coordenada, { (raro, id) }
        for rare, i, px, py, w, h in sorted(found):
            gx, gy = px / 10000 * w, py / 10000 * h
            cx, cy = int(gx // DEDUPE), int(gy // DEDUPE)
            for spot in (p for a in (-1, 0, 1) for b in (-1, 0, 1) for p in grid[cx + a, cy + b]):
                if math.dist(spot[:2], (gx, gy)) <= DEDUPE:
                    spot[3].add((rare, i))
                    break
            else:
                spot = (gx, gy, px * 1000000 + py * 100, {(rare, i)})
                grid[cx, cy].append(spot)
                spots.append(spot)
        # Un sitio, un nodo. Donde pueden salir varios se reparten, y uno raro se
        # queda uno de cada cinco: asi se sabe por donde sale sin tapar al corriente
        used, kept = collections.Counter(), {}
        for _, _, coord, ids in sorted(spots, key=lambda p: p[2]):
            rare, i = min(ids, key=lambda c: (used[c] * (4 if c[0] else 1), c))
            used[rare, i] += 1
            kept[coord] = i
        data[kind][ui] = kept

    count = collections.Counter(i for k in KINDS for z in data[k].values() for i in z.values())
    for k in KINDS:
        print(k, sum(map(len, data[k].values())), "nodos en", len(data[k]), "mapas")
    print("sin mapa de zona:", dict(lost))
    print("por nodo:", ", ".join("%s %d" % (n, count[i]) for n, (i, _) in sorted(nodes.items(), key=lambda n: n[1][0]) if count[i]))
    print("sin posiciones:", [n for n, (i, _) in nodes.items() if not count[i]])
    for k in KINDS:
        assert data[k], k
    out = ["-- Generado por tools/node_positions.py (%s, mapas de %s):" % (client, build),
           "-- [mapa][coordenada] = nodo, como GatherMate2.", "GatherRadarImportData = {"]
    for k in KINDS:
        out.append("%s={" % k)
        for ui, zone in sorted(data[k].items()):
            out.append("[%d]={%s}," % (ui, ",".join("[%d]=%d" % p for p in sorted(zone.items()))))
        out.append("},")
    out.append("}\n")
    open(os.path.join(ROOT, "GatherRadar_Data", client + ".lua"), "w", encoding="utf8").write("\n".join(out))


if __name__ == "__main__":
    main(*sys.argv[1:])
