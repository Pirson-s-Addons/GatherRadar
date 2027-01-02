local ADDON_NAME, ns = ...
local L = ns.L

-- ==========================================
-- IMPORTAR NODOS CONOCIDOS
-- ==========================================
-- Solo si el jugador lo pide (boton en Opciones o /gr import), y solo los tipos
-- marcados en Datos (importKinds). Los nodos de cada cliente van en un addon
-- aparte, GatherRadar_Data, que se carga aqui: 1,5 MB que no ocupan nada hasta
-- que hacen falta. Deja sus datos en la global GatherRadarImportData, con el
-- mismo formato que nuestra base de datos. Si GatherMate2 esta instalado,
-- tambien se traen los nodos que el jugador guardo con el (GatherMate2HerbDB...).
-- Solo se anaden los que faltan: lo que ya tienes no se toca y lo que cae cerca
-- de un nodo tuyo se descarta.
-- Al final, lo que viaja en el codigo de Core/Share.lua.

local GM2_DBS = { herb = "GatherMate2HerbDB", ore = "GatherMate2MineDB", treasure = "GatherMate2TreasureDB", fish = "GatherMate2FishDB" }

local function Known(kind)
    return function(id) return ns.NODES[id] ~= nil and ns.NODES[id].kind == kind end
end

local function LoadData(quiet)
    if not GatherRadarImportData then
        local load = C_AddOns and C_AddOns.LoadAddOn or LoadAddOn
        local ok, reason = load("GatherRadar_Data")
        if not ok and not quiet then
            -- Falta o esta desactivado: el motivo, en el idioma del juego
            reason = tostring(reason)
            print(ns.PREFIX .. L.IMPORT_NO_DATA:format(_G["ADDON_" .. reason] or reason))
        end
    end
    return GatherRadarImportData or {}
end

-- Lo importado hasta la 1.10 con el encuadre viejo del mapa (data.moved): fuera si
-- el mismo nodo viene ahora en su sitio. Los de Wowhead van redondeados al 0,1 %;
-- los recogidos por el jugador, casi nunca, asi que no se tocan.
local function DropMoved(data, kind)
    for map, m in pairs(data.moved or {}) do
        local zone, known = ns.db.nodes[kind] and ns.db.nodes[kind][map], data[kind] and data[kind][map]
        if zone and known then
            local w, h = ns.MapSize(map)
            for coord, id in pairs(zone) do
                if math.floor(coord / 1000000) % 10 == 0 and math.floor(coord / 100) % 10 == 0 and known[coord] ~= id then
                    local x, y = ns.Decode(coord)
                    x, y = x * m[1] + m[2], y * m[3] + m[4]
                    for near, other in pairs(known) do
                        local nx, ny = ns.Decode(near)
                        if other == id and ((nx - x) * w) ^ 2 + ((ny - y) * h) ^ 2 < 64 then
                            zone[coord] = nil
                            break
                        end
                    end
                end
            end
        end
    end
end

function ns.ImportGatherMate()
    local data = LoadData()
    local lines = {}
    for _, kind in ipairs(ns.KIND_ORDER) do
        if ns.db.importKinds[kind] then
            local added = 0
            DropMoved(data, kind)
            for _, source in pairs({ data[kind], _G[GM2_DBS[kind]] }) do
                if type(source) == "table" then added = added + ns.ImportKind(kind, source, Known(kind)) end
            end
            table.insert(lines, L["KIND_" .. kind:upper()] .. ": " .. added)
        end
    end
    if #lines == 0 then return print(ns.PREFIX .. L.IMPORT_NONE) end
    print(ns.PREFIX .. L.IMPORT_DONE .. " " .. table.concat(lines, ", "))
end

-- ==========================================
-- LO QUE VIAJA EN EL CODIGO (Core/Share.lua)
-- ==========================================
-- Los nodos tuyos (los de GatherRadar_Data ya los tiene cualquiera, tambien la web) y las rutas.
-- shortcut: los aprendidos en tu juego (Core/Nodes.lua) no van: su ID solo vale en tu cuenta
function ns.ExportData()
    local data, nodes, routes = LoadData(true), {}, {}
    for kind, maps in pairs(ns.db.nodes) do
        nodes[kind] = {}
        for map, zone in pairs(maps) do
            local known, own = data[kind] and data[kind][map] or {}, {}
            for coord, id in pairs(zone) do
                if not known[coord] and ns.NODES[id] then own[coord] = id end
            end
            if next(own) then nodes[kind][map] = own end
        end
    end
    for i, route in ipairs(ns.db.routes) do routes[i] = ns.EncodeRoute(route) end
    return { nodes = nodes, routes = routes }
end

function ns.ImportData(data)
    for _, kind in ipairs(ns.KIND_ORDER) do
        local source = type(data.nodes) == "table" and data.nodes[kind]
        if type(source) == "table" then ns.ImportKind(kind, source, Known(kind)) end
    end
    for _, code in ipairs(type(data.routes) == "table" and data.routes or {}) do
        local route = type(code) == "string" and ns.DecodeRoute(code)
        if route then ns.SaveRoute(route) end
    end
    if ns.RefreshRoutes then ns.RefreshRoutes() end
end
