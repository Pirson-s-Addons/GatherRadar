local ADDON_NAME, ns = ...
local L = ns.L

-- ==========================================
-- PINES DEL MINIMAPA
-- ==========================================
-- Cada nodo guardado cerca, de las profesiones que tienes, sale en el minimapa
-- con el color de la probabilidad de subir habilidad (rojo: aun no puedes).
-- Lo recordado sale como un aro hueco de ese color: si el nodo esta, el punto
-- del juego se ve dentro; si el aro esta vacio, ya no esta. Lo que avisa el
-- grupo (Core/Scanner.lua) sale con el icono de lo que da, mas grande y con
-- brillo.
-- Los pines dejan pasar el raton: debajo esta el punto del juego y su tooltip.
--
-- Se recolocan solo si te mueves, giras o cambia el zoom, o cada LIVE_EVERY
-- segundos (lo visto deja de estarlo).
-- ponytail: solo los nodos del mapa en el que estas; en el borde entre dos
-- zonas no salen los de la vecina.
--
-- Una zona tiene mas de mil nodos y esto corre 20 veces por segundo: sus
-- posiciones se guardan ya decodificadas (cache) y cada pin solo se vuelve a
-- pintar si cambia de nodo o de estado. ns.RefreshPins tira las dos cosas y la
-- llama todo lo que toca nodos (ns.NodesChanged) u opciones; el cambio de
-- habilidad sube ns.pinStyle (Core/Nodes.lua).

local INTERVAL = 0.05
local LIVE_EVERY = 0.5
local MAX_PINS = 150
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local HOLLOW = "Interface\\AddOns\\GatherRadar\\img\\ring_gr" -- aro blanco con borde oscuro
local HOLLOW_SCALE = 1.6 -- el hueco tiene que dejar ver el punto del juego
local LIVE_SCALE = 1.3 -- lo que esta ahora, mas grande

local pins, used = {}, 0
local elapsedSum, liveSum = 0, 0
local dirty = true
local last = {}
local cache = {} -- [tipo] = { map = mapa, x, y (yardas desde la esquina), coord, id, ... }

-- Nombre, habilidad que pide (en su color) y una linea gris opcional
function ns.NodeTooltip(owner, id, note)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(ns.NodeName(id))
    local need, _, color = ns.Difficulty(id)
    if need then
        local kind = ns.KindOf(id)
        local info = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID(ns.KINDS[kind].skill)
        local prof = info and not issecretvalue(info) and info.name or L["KIND_" .. kind:upper()]
        GameTooltip:AddLine(ITEM_MIN_SKILL:format(prof, need), color:GetRGB())
    end
    if note then GameTooltip:AddLine(note, 0.8, 0.8, 0.8, true) end
    GameTooltip:Show()
end

local function NewPin()
    local pin = CreateFrame("Frame", nil, Minimap)
    pin:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    pin:EnableMouse(false)

    pin.glow = pin:CreateTexture(nil, "BACKGROUND")
    pin.glow:SetTexture("Interface\\Cooldown\\star4")
    pin.glow:SetBlendMode("ADD")
    pin.glow:SetPoint("CENTER")
    ns.AddPinArt(pin)
    pin.hollow = pin:CreateTexture(nil, "ARTWORK")
    pin.hollow:SetTexture(HOLLOW)
    pin.hollow:SetPoint("CENTER")
    return pin
end

local function Round(frame, texture)
    local mask = frame:CreateMaskTexture()
    mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(texture)
    texture:AddMaskTexture(mask)
end

-- Icono redondo y, detras, un disco de color algo mayor que hace de aro.
-- Tambien para los pines del mapa del mundo.
function ns.AddPinArt(frame)
    frame.ring = frame:CreateTexture(nil, "BORDER")
    frame.ring:SetPoint("CENTER")
    frame.ring:SetColorTexture(1, 1, 1)
    Round(frame, frame.ring)
    frame.icon = frame:CreateTexture(nil, "ARTWORK")
    frame.icon:SetPoint("CENTER")
    Round(frame, frame.icon)
end

function ns.SetPinArt(frame, id, size)
    frame:SetSize(size, size)
    frame.icon:SetSize(size, size)
    frame.ring:SetSize(size + 3, size + 3)
    frame.ring:SetVertexColor(ns.RingColor(id))
    ns.SetNodeIcon(frame.icon, id)
end

-- El icono del nodo, o el del tipo si no hay
function ns.SetNodeIcon(texture, id)
    local icon = ns.NodeIcon(id)
    local kind = ns.KindOf(id)
    if icon then
        texture:SetTexture(icon)
        texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    elseif kind and ns.KINDS[kind].atlas then
        texture:SetAtlas(ns.KINDS[kind].atlas)
    else
        texture:SetTexture(kind and ns.KINDS[kind].icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end

-- Color del aro: dificultad en hierbas y menas, el del tipo en el resto
function ns.RingColor(id)
    local _, _, color = ns.Difficulty(id)
    if color then
        if color == RED_FONT_COLOR and not ns.db.hard then return 1, 1, 1 end
        return color:GetRGB()
    end
    local kind = ns.KindOf(id)
    local c = kind and ns.KINDS[kind].color
    if c then return c[1], c[2], c[3] end
    return 1, 1, 1
end

-- Aspecto de un pin: que nodo es, si esta ahora y las opciones
local function Style(pin, kind, map, coord, id, live)
    local size = ns.db.minimapSize * (live and LIVE_SCALE or 1)
    pin.kind, pin.map, pin.coord, pin.id, pin.live, pin.style = kind, map, coord, id, live, ns.pinStyle
    pin.glow:SetSize(size * 2.2, size * 2.2)
    pin.glow:SetShown(live)
    ns.SetPinArt(pin, id, size)
    pin:SetAlpha(live and 1 or ns.db.rememberedAlpha)
    -- Recordado: solo el aro hueco; lo que esta ahora: icono entero
    pin.icon:SetShown(live)
    pin.ring:SetShown(live)
    pin.hollow:SetShown(not live)
    if not live then
        pin.hollow:SetSize(size * HOLLOW_SCALE, size * HOLLOW_SCALE)
        pin.hollow:SetVertexColor(ns.RingColor(id))
    end
end

local function Place(kind, map, coord, id, px, py, live)
    if used >= MAX_PINS then return end
    used = used + 1
    local pin = pins[used] or NewPin()
    pins[used] = pin
    if pin.style ~= ns.pinStyle or pin.coord ~= coord or pin.id ~= id or pin.live ~= live
        or pin.kind ~= kind or pin.map ~= map then
        Style(pin, kind, map, coord, id, live)
    end
    pin:SetPoint("CENTER", Minimap, "CENTER", px, py)
    if not pin.placed then
        pin.placed = true
        pin:Show()
    end
end

-- Nodos de ese tipo en ese mapa, de cuatro en cuatro: x, y, coord, id
local function Positions(kind, map, w, h)
    local list = cache[kind]
    if not list or list.map ~= map then
        list = { map = map }
        cache[kind] = list
        ns.EachNode(kind, map, function(coord, id)
            local x, y = ns.Decode(coord)
            local n = #list
            list[n + 1], list[n + 2], list[n + 3], list[n + 4] = x * w, y * h, coord, id
        end)
    end
    return list
end

local function Update()
    used = 0
    local map, x, y = ns.PlayerPosition()
    local radius = ns.ViewRadius()
    if ns.db.minimap and map and radius and Minimap:IsVisible() then
        local half = Minimap:GetWidth() / 2
        local limit = (half - 2) ^ 2
        local w, h = ns.MapSize(map)
        local rotate = GetCVar("rotateMinimap") == "1"
        local f = rotate and ns.Facing() or 0
        local cos, sin = math.cos(-f), math.sin(-f)
        local scale = half / radius
        x, y = x * w, y * h
        for _, kind in ipairs(ns.KIND_ORDER) do
            if ns.KindShown(kind) and ns.HasProfession(kind) then
                local list = Positions(kind, map, w, h)
                for i = 1, #list, 4 do
                    -- Primero el cuadrado: descarta casi todos sin mas cuentas
                    local east, north = list[i] - x, y - list[i + 1]
                    if east < radius and east > -radius and north < radius and north > -radius then
                        if rotate then east, north = east * cos - north * sin, east * sin + north * cos end
                        local mx, my = east * scale, north * scale
                        if mx * mx + my * my <= limit then
                            local coord = list[i + 2]
                            Place(kind, map, coord, list[i + 3], mx, my, ns.IsLive(kind, map, coord))
                        end
                    end
                end
            end
        end
    end
    for i = used + 1, #pins do
        if pins[i].placed then
            pins[i].placed = false
            pins[i]:Hide()
        end
    end
end

-- Cada frame desde Core/GatherRadar.lua
function ns.MinimapPinsUpdate(elapsed)
    elapsedSum = elapsedSum + elapsed
    liveSum = liveSum + elapsed
    if elapsedSum < INTERVAL then return end
    elapsedSum = 0
    local map, x, y = ns.PlayerPosition()
    local f, r = ns.Facing(), ns.ViewRadius()
    local moved = map ~= last.map or x ~= last.x or y ~= last.y or r ~= last.r
        or (f ~= last.f and GetCVar("rotateMinimap") == "1")
    if not (dirty or moved or liveSum >= LIVE_EVERY) then return end
    last.map, last.x, last.y, last.f, last.r = map, x, y, f, r
    dirty, liveSum = false, 0
    Update()
end

-- Tras cambiar nodos u opciones: minimapa y mapa del mundo
function ns.RefreshPins()
    wipe(cache)
    ns.pinStyle = ns.pinStyle + 1
    dirty = true
    if ns.RefreshWorldMap then ns.RefreshWorldMap() end
end
