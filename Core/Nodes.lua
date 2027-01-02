local ADDON_NAME, ns = ...

-- ==========================================
-- CATALOGO DE NODOS
-- ==========================================
-- Cada nodo tiene el mismo ID que en GatherMate2 (401 = Flor de paz, 201 = Filon
-- de cobre...), asi lo que el jugador guardo con el entra tal cual. Aqui van los
-- del juego clasico, comunes a todos los clientes; los propios de cada uno los
-- suma su archivo (Data/NodesForever.lua, NodesTBC.lua, NodesMists.lua), que
-- solo lista el .toc de ese cliente. Los de Forever que GatherMate2 no tiene
-- llevan IDs 90000+.
--
-- El minimapa solo da el nombre del nodo. Se reconoce por:
--   * su nombre en ingles (este catalogo),
--   * el nombre del objeto que da, en el idioma del cliente (hierbas: el nodo se
--     llama como la hierba),
--   * lo aprendido al recolectar (GatherRadarDB.names): el nombre que tenia el
--     nodo y el objeto que dio. Asi se aprenden las menas en otros idiomas.

-- kind: finder = hechizo de rastreo, skill = linea de habilidad, gm2 = global
-- de GatherMate2_Data, atlas/color = icono y aro por defecto
local KINDS = {
    herb = { finder = 2383, skill = 182, gm2 = "GatherMateData2HerbDB", atlas = "Professions_Tracking_Herb" },
    ore = { finder = 2580, skill = 186, gm2 = "GatherMateData2MineDB", atlas = "Professions_Tracking_Ore" },
    treasure = { finder = 2481, gm2 = "GatherMateData2TreasureDB", icon = "Interface\\Icons\\INV_Box_02", color = { 1, 0.82, 0 } },
    fish = { finder = 43308, skill = 356, gm2 = "GatherMateData2FishDB", icon = "Interface\\Icons\\INV_Misc_Fish_02", color = { 0.3, 0.7, 1 } },
}
ns.KINDS = KINDS
-- Los iconos de rastreo de Forever no estan en los clientes Classic
if C_Texture and C_Texture.GetAtlasInfo then
    if not C_Texture.GetAtlasInfo(KINDS.herb.atlas) then KINDS.herb.atlas = "Mobile-Herbalism" end
    if not C_Texture.GetAtlasInfo(KINDS.ore.atlas) then KINDS.ore.atlas = "Mobile-Mining" end
end
ns.KIND_ORDER = { "herb", "ore", "treasure", "fish" }

-- [id] = { kind, nombre en ingles, objeto (icono y nombre local), habilidad }
local NODES = {}
ns.NODES = NODES

local byName = {} -- nombre (en minusculas) -> id
local byItem = {} -- objeto -> { ids }
local herbNames = {} -- nombre de hierba en minusculas -> id (ver PartialHerb)

-- Nombres del juego en el idioma del cliente (Data/NodeNames*.lua): menas,
-- tesoros y peces se reconocen sin recogerlos antes
local localNames = ns.NODE_NAMES or {}

local function Key(name) return name and name:lower() end

local function Add(kind, list)
    for _, n in ipairs(list) do
        local id, item = n[1], n[3]
        NODES[id] = { id = id, kind = kind, name = n[2], item = item, skill = n[4] }
        for _, name in pairs({ n[2], localNames[id] }) do
            byName[Key(name)] = id
            if kind == "herb" then herbNames[Key(name)] = id end
        end
        if item then
            byItem[item] = byItem[item] or {}
            table.insert(byItem[item], id)
            -- El primero de cada objeto es el nodo normal, no su version con limo
            table.sort(byItem[item])
        end
    end
end
ns.AddNodes = Add

Add("herb", {
    { 401, "Peacebloom", 2447, 1 }, { 402, "Silverleaf", 765, 1 }, { 403, "Earthroot", 2449, 15 },
    { 404, "Mageroyal", 785, 50 }, { 405, "Briarthorn", 2450, 70 }, { 407, "Stranglekelp", 3820, 85 },
    { 408, "Bruiseweed", 2453, 100 }, { 409, "Wild Steelbloom", 3355, 115 }, { 410, "Grave Moss", 3369, 120 },
    { 411, "Kingsblood", 3356, 125 }, { 412, "Liferoot", 3357, 150 }, { 413, "Fadeleaf", 3818, 160 },
    { 414, "Goldthorn", 3821, 170 }, { 415, "Khadgar's Whisker", 3358, 185 }, { 416, "Wintersbite", 3819, 195 },
    { 417, "Firebloom", 4625, 205 }, { 418, "Purple Lotus", 8831, 210 }, { 420, "Arthas' Tears", 8836, 220 },
    { 421, "Sungrass", 8838, 230 }, { 422, "Blindweed", 8839, 235 }, { 423, "Ghost Mushroom", 8845, 245 },
    { 424, "Gromsblood", 8846, 250 }, { 425, "Golden Sansam", 13464, 260 }, { 426, "Dreamfoil", 13463, 270 },
    { 427, "Mountain Silversage", 13465, 280 }, { 428, "Plaguebloom", 13466, 285 }, { 429, "Icecap", 13467, 290 },
    { 431, "Black Lotus", 13468, 300 },
})

Add("ore", {
    { 201, "Copper Vein", 2770, 1 }, { 202, "Tin Vein", 2771, 65 }, { 203, "Iron Deposit", 2772, 125 },
    { 204, "Silver Vein", 2775, 75 }, { 205, "Gold Vein", 2776, 155 }, { 206, "Mithril Deposit", 3858, 175 },
    { 207, "Ooze Covered Mithril Deposit", 3858, 175 }, { 208, "Truesilver Deposit", 7911, 230 },
    { 209, "Ooze Covered Silver Vein", 2775, 75 }, { 210, "Ooze Covered Gold Vein", 2776, 155 },
    { 211, "Ooze Covered Truesilver Deposit", 7911, 230 }, { 212, "Ooze Covered Rich Thorium Vein", 10620, 275 },
    { 213, "Ooze Covered Thorium Vein", 10620, 245 }, { 214, "Small Thorium Vein", 10620, 245 },
    { 215, "Rich Thorium Vein", 10620, 275 }, { 217, "Dark Iron Deposit", 11370, 230 },
    { 218, "Lesser Bloodstone Deposit", 4278, 75 }, { 219, "Incendicite Mineral Vein", 3340, 65 },
    { 220, "Indurium Mineral Vein", 5833, 150 }, { 216, "Hakkari Thorium Vein", 10620, 275 },
    { 225, "Large Obsidian Chunk", 22203, 305 }, { 226, "Small Obsidian Chunk", 22202, 305 },
})

Add("treasure", {
    { 501, "Giant Clam" }, { 502, "Battered Chest" }, { 503, "Tattered Chest" }, { 504, "Solid Chest" },
    { 505, "Large Iron Bound Chest" }, { 506, "Large Solid Chest" }, { 507, "Large Battered Chest" },
    { 508, "Buccaneer's Strongbox" }, { 509, "Large Mithril Bound Chest" }, { 510, "Large Darkwood Chest" },
    { 511, "Un'Goro Dirt Pile" }, { 512, "Bloodpetal Sprout" }, { 513, "Blood of Heroes" },
    { 514, "Practice Lockbox" }, { 515, "Battered Footlocker" }, { 516, "Waterlogged Footlocker" },
    { 517, "Dented Footlocker" }, { 518, "Mossy Footlocker" }, { 519, "Scarlet Footlocker" },
})

-- Bancos: los peces que dan ponen el icono
Add("fish", {
    { 101, "Floating Wreckage" }, { 102, "Patch of Elemental Water", 7070 }, { 103, "Floating Debris" },
    { 104, "Oil Spill" }, { 105, "Firefin Snapper School", 6359 },
    { 106, "Greater Sagefish School", 21153 }, { 107, "Oily Blackmouth School", 6358 },
    { 108, "Sagefish School", 21071 }, { 109, "School of Deviate Fish", 6522 },
    { 110, "Stonescale Eel Swarm", 13422 }, { 113, "Pure Water", 7070 },
    { 120, "School of Tastyfish", 19807 },
})

-- ==========================================
-- NOMBRES -> ID
-- ==========================================
-- Hierbas con algo mas en el nombre ("Wilted Peacebloom", "Flor de paz marchita",
-- nuevas de Forever): la hierba cuyo nombre (ingles o del cliente) va dentro, la
-- mas larga. Con cifras, ":" o "/" es el progreso de una mision ("Flor de paz 3/8").
local partial = {} -- cache: nombre -> id o false

local function PartialHerb(key)
    if partial[key] == nil then
        local best, bestLen = false, 0
        if not key:find("[%d:/]") then
            for herb, id in pairs(herbNames) do
                if #herb > bestLen and key:find(herb, 1, true) then best, bestLen = id, #herb end
            end
        end
        partial[key] = best
    end
    return partial[key]
end

-- Nombres de los objetos en el idioma del cliente: llegan sin orden tras pedirlos
local itemNames = {}

function ns.LoadItemNames()
    for id, node in pairs(NODES) do
        if node.item and Item and Item.CreateFromItemID then
            local item = Item:CreateFromItemID(node.item)
            item:ContinueOnItemLoad(function()
                local name = item:GetItemName()
                if not name then return end
                itemNames[id] = name
                -- Hierbas: el nodo se llama como la hierba en todos los idiomas
                if node.kind == "herb" and not byName[Key(name)] then
                    byName[Key(name)] = id
                    herbNames[Key(name)] = id
                    wipe(partial)
                end
            end)
        end
    end
end

-- ID del nodo del catalogo con este nombre, o nil
function ns.CatalogId(name)
    local key = Key(name)
    return key and (byName[key] or PartialHerb(key)) or nil
end

-- ID del nodo con este nombre, o nil. El catalogo manda sobre lo aprendido, que
-- hasta la 1.10 podia estar mal ("Demonsage" se aprendia como Salviargenta)
function ns.IdByName(name)
    local key = Key(name)
    if not key then return nil end
    return byName[key] or ns.db and ns.db.names[key] or PartialHerb(key) or nil
end

-- IDs del catalogo que dan este objeto
function ns.IdsByItem(item) return byItem[item] end

-- Nombre a mostrar: lo aprendido al recogerlo, la hierba en tu idioma o el ingles
function ns.NodeName(id)
    local node = NODES[id]
    local learned = ns.db and ns.db.learned[id]
    if not node then return learned and learned.name or "?" end
    -- Salvo que ese nombre sea el de otro nodo (ver ns.IdByName)
    if learned and learned.name and (byName[Key(learned.name)] or id) == id then return learned.name end
    if localNames[id] then return localNames[id] end
    if node.kind == "herb" and itemNames[id] then return itemNames[id] end
    return node.name
end

-- Apunta el nombre local de un nodo (y su icono si el catalogo no lo trae)
function ns.LearnName(id, name, icon)
    if not (id and name) then return end
    ns.db.names[Key(name)] = id
    local learned = ns.db.learned[id] or {}
    learned.name = name
    if icon and not (NODES[id] and NODES[id].item) then learned.icon = icon end
    ns.db.learned[id] = learned
end

-- Icono del nodo: el del objeto, el aprendido o el generico de su tipo
function ns.NodeIcon(id)
    local node = NODES[id]
    if node and node.item and C_Item and C_Item.GetItemIconByID then
        local icon = C_Item.GetItemIconByID(node.item)
        if icon then return icon end
    end
    local learned = ns.db and ns.db.learned[id]
    if learned and learned.icon then return learned.icon end
    return nil -- el llamador pone el del tipo (atlas)
end

function ns.KindOf(id)
    local node = NODES[id]
    if node then return node.kind end
    local learned = ns.db and ns.db.learned[id]
    return learned and learned.kind
end

-- Nodo nuevo de Forever que no esta en el catalogo: ID propio 100000+
function ns.NewLearnedId(kind, name, icon)
    local id = ns.db.nextLearned
    ns.db.nextLearned = id + 1
    ns.db.learned[id] = { kind = kind, name = name, icon = icon }
    ns.db.names[Key(name)] = id
    return id
end

-- ==========================================
-- HABILIDAD
-- ==========================================
local skills, readAt = {}, {}
ns.pinStyle = 0 -- sube cuando hay que volver a pintar los pines del minimapa

-- Nombre de la profesion de ese tipo en el idioma del cliente
function ns.SkillName(kind)
    local line = KINDS[kind].skill
    local name
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then
        local info = C_SkillInfo.GetSkillLineInfoByID(line)
        name = info and not issecretvalue(info) and info.name
    elseif C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName then
        name = C_TradeSkillUI.GetTradeSkillDisplayName(line)
    end
    return name or ns.L["KIND_" .. kind:upper()]
end

-- Habilidad con su bonus; false si no tienes la profesion, nil si no se sabe
local function ReadRank(kind)
    local line = KINDS[kind].skill
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then -- Forever
        local info = C_SkillInfo.GetSkillLineInfoByID(line)
        local rank = info and not issecretvalue(info) and info.rank
        if not rank or issecretvalue(rank) or rank <= 0 then return false end
        local bonus = info.modifier
        if issecretvalue(bonus) then bonus = 0 end
        return rank + (bonus or 0)
    end
    if GetProfessions then -- Mists
        for _, index in pairs({ GetProfessions() }) do
            local _, _, rank, _, _, _, id, bonus = GetProfessionInfo(index)
            if id == line then return rank + (bonus or 0) end
        end
    end
    if not GetNumSkillLines then return false end
    -- Era y Burning Crusade: la lista de habilidades del personaje, por nombre
    local name, folded = ns.SkillName(kind), false
    for i = 1, GetNumSkillLines() do
        local skill, header, expanded, rank, _, bonus = GetSkillLineInfo(i)
        if header then
            folded = folded or not expanded
        elseif skill == name then
            return rank + (bonus or 0)
        end
    end
    -- shortcut: con un grupo plegado en esa ventana no se ve; vale lo ultimo leido
    if folded then return nil end
    return false
end

-- Se relee cada 2 segundos; si cambia, los aros cambian de color
local function Skill(kind)
    if not readAt[kind] or GetTime() - readAt[kind] > 2 then
        readAt[kind] = GetTime()
        local rank = ReadRank(kind)
        if rank == nil then rank = skills[kind] or false end
        if rank ~= skills[kind] then
            skills[kind] = rank
            ns.pinStyle = ns.pinStyle + 1
        end
    end
    return skills[kind]
end

-- Habilidad que pide, la tuya (false si no la tienes) y el color de la
-- probabilidad de subir: rojo no puedes, naranja/amarillo/verde/gris como en
-- la ventana de profesion (25, 50 y 100 puntos por encima)
function ns.Difficulty(id)
    local node = NODES[id]
    local kind = ns.KindOf(id)
    local need = node and node.skill
    if not (kind and need and KINDS[kind].skill) then return nil end
    local skill = Skill(kind)
    if not skill then return need, false, RED_FONT_COLOR end
    local over = skill - need
    local color = over < 0 and RED_FONT_COLOR or over < 25 and DIFFICULT_DIFFICULTY_COLOR
        or over < 50 and FAIR_DIFFICULTY_COLOR or over < 100 and EASY_DIFFICULTY_COLOR or TRIVIAL_DIFFICULTY_COLOR
    return need, skill, color
end

-- Tienes la profesion de ese tipo (los tesoros no piden ninguna)
function ns.HasProfession(kind)
    return not KINDS[kind].skill or Skill(kind) ~= false
end

function ns.TooHard(id)
    local need, skill = ns.Difficulty(id)
    return need ~= nil and (skill == false or skill < need)
end
