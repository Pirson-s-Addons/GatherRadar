-- GatherRadar: hierbas, menas, tesoros y bancos de peces de WoW Forever, Classic
-- Era, Burning Crusade Classic y Mists of Pandaria Classic en el minimapa (con el icono de lo que dan) y en el mapa del mundo. Recuerda donde
-- estaba cada nodo (lo que recoges y lo que ve en el minimapa), comparte con el
-- grupo, guia con una flecha al mas cercano y lleva la cuenta de la sesion.
-- Importa los nodos conocidos (addon GatherRadar_Data), sin duplicar.
--
-- Valores secretos: posicion, orientacion y rastreo se comprueban con
-- issecretvalue antes de usarlos (dentro de instancias pueden serlo).

local ADDON_NAME, ns = ...
local L = ns.L

ns.PREFIX = "|cffd597ffGatherRadar|r: "

local DEFAULTS = {
    kinds = { herb = true, ore = true, treasure = true, fish = true },
    mapKinds = { herb = true, ore = true, treasure = true, fish = true }, -- menu del boton del mapa
    importKinds = { herb = true, ore = true, treasure = true, fish = true }, -- que importa "Importar"
    minimap = true,
    worldMap = true,
    arrow = false,
    session = false,
    saveSeen = true,
    share = true,
    trackingAlert = true, -- aviso al entrar o revivir sin Buscar hierbas/minerales
    trackingButton = true, -- boton para volver a lanzarlo
    trackingLocked = true,
    trackingX = 0, -- posicion del boton: desplazamiento desde el centro de la pantalla
    trackingY = 260,
    hard = true, -- aro rojo y la flecha se salta lo que no puedes recoger
    minimapSize = 14,
    worldMapSize = 14,
    rememberedAlpha = 0.8,
    dedupe = 15,
}
ns.DEFAULTS = DEFAULTS

local function CopyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

-- Vuelve a los valores por defecto sin tocar nodos, nombres ni posiciones
function ns.ResetSettings()
    for k, v in pairs(DEFAULTS) do
        if type(v) == "table" then
            ns.db[k] = {}
            CopyDefaults(v, ns.db[k])
        else
            ns.db[k] = v
        end
    end
    ns.ApplySettings()
end

-- ==========================================
-- POSICION
-- ==========================================
-- Mapa y posicion (0-1) del jugador, o nil (instancias, valores secretos)
function ns.PlayerPosition()
    local map = C_Map.GetBestMapForUnit("player")
    if not map or issecretvalue(map) then return nil end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if not pos or issecretvalue(pos) then return nil end
    local x, y = pos:GetXY()
    if not x or issecretvalue(x) or issecretvalue(y) or (x == 0 and y == 0) then return nil end
    return map, x, y
end

-- Radianes, antihorario desde el norte; nil si es secreto
function ns.Facing()
    local f = GetPlayerFacing()
    if not f or issecretvalue(f) then return nil end
    return f
end

-- Clientes Classic: yardas de lado a lado del minimapa en cada nivel de zoom.
-- shortcut: IsIndoors no acierta en todas las cuevas, medirlo en el juego si los pines se van
local OUTDOORS = { [0] = 466.67, 400, 333.33, 266.67, 200, 133.33 }
local INDOORS = { [0] = 300, 240, 180, 120, 80, 50 }

-- Yardas del centro al borde del minimapa
function ns.ViewRadius()
    if not (C_Minimap and C_Minimap.GetViewRadius) then
        local yards = (IsIndoors() and INDOORS or OUTDOORS)[Minimap:GetZoom()]
        return yards and yards / 2
    end
    local r = C_Minimap.GetViewRadius()
    if not r or issecretvalue(r) or r <= 0 then return nil end
    return r
end

-- ==========================================
-- ARRANQUE
-- ==========================================
function ns.ApplySettings()
    if ns.RefreshPins then ns.RefreshPins() end
    if ns.UpdateArrow then ns.UpdateArrow() end
    if ns.UpdateSession then ns.UpdateSession() end
    if ns.UpdateTracking then ns.UpdateTracking() end
end

local function OnAddonLoaded()
    GatherRadarDB = GatherRadarDB or {}
    local db = GatherRadarDB
    CopyDefaults(DEFAULTS, db)
    db.nodes = db.nodes or {} -- [tipo][mapa][coord] = id
    db.names = db.names or {} -- nombre local (minusculas) -> id
    db.learned = db.learned or {} -- [id] = { kind, name, icon }
    db.nextLearned = db.nextLearned or 100000
    db.arrowPos = db.arrowPos or {}
    db.sessionPos = db.sessionPos or {}
    db.routes = db.routes or {} -- Core/Routes.lua
    if db.dedupe < 5 then db.dedupe = 5 end
    ns.db = db

    ns.LoadItemNames()
    ns.SetupCollector()
    ns.SetupComm()
    ns.SetupWorldMapPins()
    ns.SetupTracking()
    ns.CreateOptions()
    ns.ApplySettings()
    PirsonShare.Register({ global = "GatherRadarDB", title = "Gather Radar", defaults = DEFAULTS,
        apply = ns.ApplySettings, export = ns.ExportData, import = ns.ImportData })
end

local driver = CreateFrame("Frame")
driver:RegisterEvent("ADDON_LOADED")
driver:RegisterEvent("PLAYER_ENTERING_WORLD")
driver:RegisterEvent("MINIMAP_UPDATE_TRACKING")
driver:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON_NAME then return end
        self:UnregisterEvent("ADDON_LOADED")
        OnAddonLoaded()
        -- Pines del minimapa, cada frame
        self:SetScript("OnUpdate", function(_, elapsed) ns.MinimapPinsUpdate(elapsed) end)
    elseif ns.db then
        ns.RefreshPins()
    end
end)

SLASH_GATHERRADAR1 = "/gr"
SLASH_GATHERRADAR2 = "/gatherradar"
SlashCmdList.GATHERRADAR = function(msg)
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    if msg == "session" or msg == "sesion" then
        ns.db.session = not ns.db.session
        ns.UpdateSession()
    elseif msg == "arrow" or msg == "flecha" then
        ns.db.arrow = not ns.db.arrow
        ns.UpdateArrow()
    elseif msg == "route" or msg == "ruta" then
        ns.ToggleRoutes()
    elseif msg == "import" then
        ns.ImportGatherMate()
    else
        ns.OpenOptions()
    end
end

-- Menu de addons del minimapa (## AddonCompartmentFunc del .toc): lo mismo que el comando
function GatherRadar_OnAddonCompartmentClick()
    local open = SlashCmdList and SlashCmdList.GATHERRADAR
    if open then open("") end
end
