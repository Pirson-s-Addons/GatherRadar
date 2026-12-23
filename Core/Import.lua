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

local GM2_DBS = { herb = "GatherMate2HerbDB", ore = "GatherMate2MineDB", treasure = "GatherMate2TreasureDB", fish = "GatherMate2FishDB" }

local function Known(kind)
    return function(id) return ns.NODES[id] ~= nil and ns.NODES[id].kind == kind end
end

local function LoadData()
    if not GatherRadarImportData then
        local load = C_AddOns and C_AddOns.LoadAddOn or LoadAddOn
        local ok, reason = load("GatherRadar_Data")
        if not ok then
            -- Falta o esta desactivado: el motivo, en el idioma del juego
            reason = tostring(reason)
            print(ns.PREFIX .. L.IMPORT_NO_DATA:format(_G["ADDON_" .. reason] or reason))
        end
    end
    return GatherRadarImportData or {}
end

function ns.ImportGatherMate()
    local data = LoadData()
    local lines = {}
    for _, kind in ipairs(ns.KIND_ORDER) do
        if ns.db.importKinds[kind] then
            local added = 0
            for _, source in pairs({ data[kind], _G[GM2_DBS[kind]] }) do
                if type(source) == "table" then added = added + ns.ImportKind(kind, source, Known(kind)) end
            end
            table.insert(lines, L["KIND_" .. kind:upper()] .. ": " .. added)
        end
    end
    if #lines == 0 then return print(ns.PREFIX .. L.IMPORT_NONE) end
    print(ns.PREFIX .. L.IMPORT_DONE .. " " .. table.concat(lines, ", "))
end
