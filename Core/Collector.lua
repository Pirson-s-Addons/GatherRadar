local ADDON_NAME, ns = ...

-- ==========================================
-- RECOLECCION
-- ==========================================
-- Al saquear un objeto del mundo (GameObject) se apunta el nodo en tu posicion,
-- que es la buena: corrige la que diera el minimapa. Que nodo era sale del
-- botin (la hierba o la mena que da) y de su nombre, que llega con
-- UNIT_SPELLCAST_SENT (el objetivo del hechizo de recoger o abrir). Ese
-- nombre, en el idioma del cliente, se aprende para reconocerlo luego en el
-- minimapa.
--
-- Los bancos de peces no: el botin sale del corcho, no del banco. Se guardan
-- desde el minimapa (Buscar peces).

local TRADE_GOODS, HERB, METAL_AND_STONE = 7, 9, 7 -- clase y subclases de objeto
local CAST_VALID = 10 -- segundos que vale el nombre del ultimo objetivo

local castTarget, castTime = nil, 0
local lastSource

-- Objetos del botin: { item, icon, count, kind }
local function ReadLoot()
    local loot = {}
    for slot = 1, GetNumLootItems() do
        local link = GetLootSlotLink(slot)
        if link and not issecretvalue(link) then
            local item, _, _, _, icon, class, subclass = C_Item.GetItemInfoInstant(link)
            local _, _, count = GetLootSlotInfo(slot)
            if issecretvalue(count) then count = 1 end
            local kind = class == TRADE_GOODS and (subclass == HERB and "herb" or subclass == METAL_AND_STONE and "ore") or nil
            -- En Classic Era los materiales no tienen subclase: lo dice el catalogo
            local ids = not kind and ns.IdsByItem(item)
            if ids and ns.KindOf(ids[1]) ~= "fish" then kind = ns.KindOf(ids[1]) end
            table.insert(loot, { item = item, icon = icon, count = count or 1, kind = kind })
        end
    end
    return loot
end

-- Que nodo dio este botin: id y tipo
local function Identify(name, loot)
    -- Primero el nombre, si es del catalogo y el botin cuadra: un nodo puede dar
    -- ademas lo de otro (Demonsage da Salviargenta; un cofre, hierbas)
    local id = ns.CatalogId(name)
    local kind = id and ns.KindOf(id)
    if kind == "treasure" then return id, kind end
    for _, entry in ipairs(loot) do
        if kind and entry.kind == kind then return id, kind, entry.icon end
    end
    -- Si no, lo que da: el objeto del nodo que mas habilidad pide
    local known = ns.IdByName(name)
    local best, bestEntry
    for _, entry in ipairs(loot) do
        local ids = entry.kind and ns.IdsByItem(entry.item)
        if ids then
            local pick = ids[1]
            -- El nombre aprendido decide entre los que dan lo mismo (con limo, rico...)
            for _, same in ipairs(ids) do
                if same == known then pick = same end
            end
            if not best or (ns.NODES[pick].skill or 0) > (ns.NODES[best].skill or 0) then best, bestEntry = pick, entry end
        end
    end
    if best then return best, bestEntry.kind, bestEntry.icon end
    for _, entry in ipairs(loot) do
        if entry.kind then
            if known and ns.KindOf(known) == entry.kind then return known, entry.kind, entry.icon end
            -- Hierba o mena nueva de Forever
            if name then return ns.NewLearnedId(entry.kind, name, entry.icon), entry.kind, entry.icon end
            return nil
        end
    end
    -- Sin hierba ni mena: un tesoro, si el minimapa o el catalogo lo conocen
    if known and ns.KindOf(known) == "treasure" then return known, "treasure" end
    return nil
end

local function OnLootReady()
    local guid = GetLootSourceInfo(1)
    if not guid or issecretvalue(guid) or guid == lastSource or guid:sub(1, 11) ~= "GameObject-" then return end
    lastSource = guid
    local name = GetTime() - castTime < CAST_VALID and castTarget or nil
    castTarget = nil
    local loot = ReadLoot()
    local id, kind, icon = Identify(name, loot)
    if not id then return end
    -- Su nombre en tu idioma, para el minimapa (y el icono si el catalogo no lo trae)
    if name then ns.LearnName(id, name, icon) end
    if ns.SessionAdd then ns.SessionAdd(kind, loot) end
    local map, x, y = ns.PlayerPosition()
    if not map then return end
    local coord = ns.AddNode(kind, map, x, y, id, "gathered")
    if not coord then return end
    ns.ClearLive(kind, map, coord) -- recogido: ya no esta
    ns.AddStop(map, x, y, id) -- si se graba una ruta
    if ns.ShareNode then ns.ShareNode(kind, map, coord, id) end
end

function ns.SetupCollector()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("UNIT_SPELLCAST_SENT")
    frame:RegisterEvent("LOOT_READY")
    frame:SetScript("OnEvent", function(_, event, unit, target)
        if event == "LOOT_READY" then
            OnLootReady()
        elseif unit == "player" and target and not issecretvalue(target) and target ~= "" then
            castTarget, castTime = target, GetTime()
        end
    end)
end
