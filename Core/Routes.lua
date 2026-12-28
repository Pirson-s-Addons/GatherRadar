local ADDON_NAME, ns = ...
local L = ns.L

-- ==========================================
-- RUTAS DE FARMEO
-- ==========================================
-- Una vuelta por los nodos de una zona. Se importa de wow.pirson.dev, donde los
-- jugadores comparten las suyas, o se graba aqui: cada nodo que recoges es una
-- parada. La flecha lleva de parada en parada (UI/Arrow.lua) y el mapa del
-- mundo dibuja la vuelta (UI/Routes.lua).
--
--   GR1:<mapa>:<nodos, con comas>:<nombre>:<x>,<y>;<x>,<y>...   x e y sobre 10.000
--
-- La web lee y escribe lo mismo (src/lib/farm.ts): si cambia aqui, cambia alli.
--
-- db.routes = { { map, name, nodes = { id... }, stops = { x, y, x, y... }, on = la que sigues }, ... }
-- db.recording = la que se esta grabando (aguanta un /reload)

local MAX_STOPS, MAX_NODES, MAX_NAME, FEWEST = 150, 40, 60, 3
local REACH = 25 -- yardas: parada alcanzada
local AHEAD = 3 -- si atajas, tambien vale llegar a una de las siguientes

-- Lo que usa el codigo como separador, y el "|" del juego, no van en el nombre
local function CleanName(name)
    name = name:gsub("[|:;%c]", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
    local out, count = {}, 0
    for char in name:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        count = count + 1
        if count > MAX_NAME then break end
        out[count] = char
    end
    return table.concat(out)
end

function ns.EncodeRoute(route)
    local at = {}
    for i = 1, #route.stops, 2 do at[#at + 1] = route.stops[i] .. "," .. route.stops[i + 1] end
    return table.concat({ "GR1", route.map, table.concat(route.nodes, ","), CleanName(route.name), table.concat(at, ";") }, ":")
end

-- La ruta, o nil si no lo es o le falta algo
function ns.DecodeRoute(text)
    local map, nodes, name, stops = (text or ""):match("^%s*GR1:(%d+):([%d,]*):([^:]*):([%d,;]+)%s*$")
    if not map or #map > 5 then return nil end
    local route = { map = tonumber(map), name = CleanName(name), nodes = {}, stops = {} }
    for id in nodes:gmatch("%d+") do
        if #id > 7 or #route.nodes >= MAX_NODES then return nil end
        table.insert(route.nodes, tonumber(id))
    end
    for stop in stops:gmatch("[^;]+") do
        local x, y = stop:match("^(%d+),(%d+)$")
        x, y = tonumber(x), tonumber(y)
        if not (x and y) or x > 10000 or y > 10000 then return nil end
        table.insert(route.stops, x)
        table.insert(route.stops, y)
    end
    if #route.stops < FEWEST * 2 or #route.stops > MAX_STOPS * 2 then return nil end
    return route
end

function ns.MapName(map)
    local info = C_Map.GetMapInfo(map)
    return info and info.name or tostring(map)
end

-- Guarda la ruta, o devuelve la que ya hubiera con las mismas paradas
function ns.SaveRoute(route)
    local stops = table.concat(route.stops, ",")
    for _, saved in ipairs(ns.db.routes) do
        if saved.map == route.map and table.concat(saved.stops, ",") == stops then return saved end
    end
    if route.name == "" then route.name = ns.MapName(route.map) end
    table.insert(ns.db.routes, 1, route)
    return route
end

function ns.DeleteRoute(route)
    for i, saved in ipairs(ns.db.routes) do
        if saved == route then table.remove(ns.db.routes, i) break end
    end
    if ns.RefreshRoutes then ns.RefreshRoutes() end
end

-- ==========================================
-- SEGUIRLA
-- ==========================================
local at -- a que parada vas; nil: la mas cercana

function ns.ActiveRoute()
    for _, route in ipairs(ns.db.routes) do
        if route.on then return route end
    end
end

-- nil: deja de seguir la que hubiera. La flecha se enciende con ella
function ns.FollowRoute(route)
    for _, saved in ipairs(ns.db.routes) do saved.on = saved == route or nil end
    at = nil
    if route then ns.db.arrow = true end
    if ns.UpdateArrow then ns.UpdateArrow() end
    if ns.RefreshRoutes then ns.RefreshRoutes() end
end

-- Hacia donde apunta la flecha: dx este, dy sur (yardas), d (al cuadrado), la
-- parada y su texto; sin dx ni dy si estas en otra zona. nil: no sigues ninguna
function ns.RouteTarget()
    local route = ns.ActiveRoute()
    if not route then return nil end
    local map, x, y = ns.PlayerPosition()
    if map ~= route.map then return { text = L.ROUTE_GO:format(ns.MapName(route.map)) } end
    local w, h = ns.MapSize(map)
    local count = #route.stops / 2
    local function Gap(i)
        local dx, dy = (route.stops[i * 2 - 1] / 10000 - x) * w, (route.stops[i * 2] / 10000 - y) * h
        return dx * dx + dy * dy, dx, dy
    end
    if not at or at > count then
        at = 1
        for i = 2, count do
            if Gap(i) < Gap(at) then at = i end
        end
    end
    for step = 0, math.min(AHEAD, count - 1) do
        local i = (at - 1 + step) % count + 1
        if Gap(i) < REACH * REACH then
            at = i % count + 1
            break
        end
    end
    local d, dx, dy = Gap(at)
    return { d = d, dx = dx, dy = dy, stop = at, text = L.ROUTE_NEXT:format(at, count) }
end

-- ==========================================
-- GRABARLA
-- ==========================================
function ns.RecordRoute()
    ns.db.recording = { name = "", nodes = {}, stops = {} }
    if ns.RefreshRoutes then ns.RefreshRoutes() end
end

-- Una parada mas en la que se graba: al recoger (Core/Collector.lua, con el nodo) o
-- con el boton (sin el). La primera decide la zona; las de otras no cuentan
function ns.AddStop(map, x, y, id)
    local route = ns.db.recording
    if not route or not map then return end
    route.map = route.map or map
    if route.map ~= map then return print(ns.PREFIX .. L.ROUTE_GO:format(ns.MapName(route.map))) end
    if #route.stops >= MAX_STOPS * 2 then return print(ns.PREFIX .. L.ROUTE_FULL:format(MAX_STOPS)) end
    table.insert(route.stops, math.floor(x * 10000 + 0.5))
    table.insert(route.stops, math.floor(y * 10000 + 0.5))
    if id and #route.nodes < MAX_NODES and not tContains(route.nodes, id) then table.insert(route.nodes, id) end
    if ns.RefreshRoutes then ns.RefreshRoutes() end
end

-- La guarda y la devuelve, o nil si se queda corta
function ns.FinishRoute()
    local route = ns.db.recording
    ns.db.recording = nil
    if route and #route.stops >= FEWEST * 2 then
        route.name = CleanName(ns.MapName(route.map) .. " " .. date("%Y-%m-%d"))
        route = ns.SaveRoute(route)
    else
        print(ns.PREFIX .. L.ROUTE_FEW:format(FEWEST))
        route = nil
    end
    if ns.RefreshRoutes then ns.RefreshRoutes() end
    return route
end
