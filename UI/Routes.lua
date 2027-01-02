local ADDON_NAME, ns = ...
local L = ns.L

-- ==========================================
-- RUTAS: VENTANA Y DIBUJO EN EL MAPA
-- ==========================================
-- /gr route, o el menu del boton del mapa: pegar el codigo de una ruta, grabar
-- una, seguirla con la flecha y sacar su codigo para compartirla en la web.
-- shortcut: en el minimapa no se dibuja, alli guia la flecha; mirar el recorte al circulo si se pide

local WIDTH, ROWS, ROW = 440, 6, 40
local GOLD, WHITE = { 0.95, 0.77, 0.4 }, { 1, 1, 1 }
local window, offset = nil, 0

StaticPopupDialogs["GATHERRADAR_DELETE_ROUTE"] = {
    text = "", -- se pone al mostrarlo
    button1 = DELETE,
    button2 = CANCEL,
    OnAccept = function(_, route) ns.DeleteRoute(route) end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

local function Button(parent, text, width, onClick, tooltip)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetText(text)
    -- Un texto mas largo en otro idioma ensancha el boton
    b:SetWidth(math.max(width, b:GetFontString():GetStringWidth() + 20))
    b:SetScript("OnClick", onClick)
    if tooltip then
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip, nil, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return b
end

-- El codigo en la caja y seleccionado: falta Ctrl+C, que WoW no deja darlo a un addon
local function ShowCode(route)
    window.box:SetText(ns.EncodeRoute(route))
    window.box:SetFocus()
    window.box:HighlightText()
    window.status:SetText(L.ROUTE_COPY)
end

local function Import()
    local route = ns.DecodeRoute(window.box:GetText())
    if not route then return window.status:SetText(L.ROUTE_BAD) end
    route = ns.SaveRoute(route)
    window.box:SetText("")
    window.box:ClearFocus()
    offset = 0
    ns.FollowRoute(route)
    window.status:SetText(L.ROUTE_SAVED:format(route.name))
end

local function CreateRow(i)
    local row = CreateFrame("Frame", nil, window)
    row:SetSize(WIDTH - 24, ROW - 4)
    row:SetPoint("TOPLEFT", 12, -142 - (i - 1) * ROW)
    row.delete = Button(row, DELETE, 60, function()
        StaticPopupDialogs.GATHERRADAR_DELETE_ROUTE.text = L.ROUTE_DELETE_CONFIRM
        StaticPopup_Show("GATHERRADAR_DELETE_ROUTE", row.route.name, nil, row.route)
    end)
    row.delete:SetPoint("RIGHT")
    row.code = Button(row, L.ROUTE_CODE, 60, function() ShowCode(row.route) end, L.ROUTE_CODE_TOOLTIP)
    row.code:SetPoint("RIGHT", row.delete, "LEFT", -4, 0)
    row.follow = Button(row, L.ROUTE_FOLLOW, 80, function()
        ns.FollowRoute(not row.route.on and row.route or nil)
    end)
    row.follow:SetPoint("RIGHT", row.code, "LEFT", -4, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", 0, -3)
    row.name:SetPoint("RIGHT", row.follow, "LEFT", -8, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.zone = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.zone:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
    return row
end

function ns.RefreshRoutes()
    if ns.RefreshWorldMap then ns.RefreshWorldMap() end
    if not (window and window:IsShown()) then return end
    local recording = ns.db.recording
    window.record:SetText(recording and L.ROUTE_FINISH or L.ROUTE_RECORD)
    window.add:SetEnabled(recording ~= nil)
    window.status:SetText(recording and L.ROUTE_RECORDING:format(#recording.stops / 2) or "")
    local routes = ns.db.routes
    offset = math.max(0, math.min(offset, #routes - ROWS))
    for i, row in ipairs(window.rows) do
        local route = routes[i + offset]
        row.route = route
        row:SetShown(route ~= nil)
        if route then
            row.name:SetText(route.name)
            row.name:SetTextColor(unpack(route.on and GOLD or WHITE))
            row.zone:SetText(L.ROUTE_STOPS:format(ns.MapName(route.map), #route.stops / 2))
            row.follow:SetText(route.on and L.ROUTE_STOP or L.ROUTE_FOLLOW)
        end
    end
    window.empty:SetShown(#routes == 0)
    window.more:SetText(#routes > ROWS and ("%d-%d / %d"):format(offset + 1, offset + ROWS, #routes) or "")
end

local function CreateWindow()
    window = CreateFrame("Frame", "GatherRadarRoutes", UIParent, "BackdropTemplate")
    window:SetSize(WIDTH, 152 + ROWS * ROW + 16)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    window:SetBackdropColor(0.05, 0.02, 0.1, 0.95)
    window:SetBackdropBorderColor(0.77, 0.5, 0.95)
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window:EnableMouseWheel(true)
    window:SetScript("OnMouseWheel", function(_, delta)
        offset = offset - delta
        ns.RefreshRoutes()
    end)
    window:SetScript("OnShow", ns.RefreshRoutes)
    window:Hide()
    table.insert(UISpecialFrames, "GatherRadarRoutes") -- Escape la cierra

    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -12)
    title:SetText("|cffd597ffGatherRadar|r · " .. L.ROUTES)
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -3, -3)

    local help = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    help:SetPoint("TOPLEFT", 12, -34)
    help:SetWidth(WIDTH - 24)
    help:SetJustifyH("LEFT")
    help:SetText(L.ROUTES_PASTE)

    local import = Button(window, L.ROUTE_IMPORT, 90, Import)
    import:SetPoint("TOPRIGHT", -12, -62)
    window.box = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
    window.box:SetPoint("LEFT", window, "TOPLEFT", 18, -73)
    window.box:SetPoint("RIGHT", import, "LEFT", -8, 0)
    window.box:SetHeight(22)
    window.box:SetAutoFocus(false)
    window.box:SetScript("OnEnterPressed", Import)
    window.box:SetScript("OnEscapePressed", window.box.ClearFocus)

    window.record = Button(window, L.ROUTE_RECORD, 130, function()
        if not ns.db.recording then return ns.RecordRoute() end
        local route = ns.FinishRoute()
        if route then ShowCode(route) end
    end, L.ROUTE_RECORD_TOOLTIP)
    window.record:SetPoint("TOPLEFT", 12, -92)
    window.add = Button(window, L.ROUTE_ADD, 130, function() ns.AddStop(ns.PlayerPosition()) end, L.ROUTE_ADD_TOOLTIP)
    window.add:SetPoint("LEFT", window.record, "RIGHT", 6, 0)
    window.status = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    window.status:SetPoint("TOPLEFT", 12, -122)
    window.status:SetPoint("RIGHT", -12, 0)
    window.status:SetJustifyH("LEFT")

    window.rows = {}
    for i = 1, ROWS do window.rows[i] = CreateRow(i) end
    window.empty = window:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    window.empty:SetPoint("TOP", 0, -200)
    window.empty:SetWidth(WIDTH - 60)
    window.empty:SetText(L.ROUTE_NONE)
    window.more = window:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    window.more:SetPoint("BOTTOMRIGHT", -12, 8)
end

function ns.ToggleRoutes()
    if not window then CreateWindow() end
    window:SetShown(not window:IsShown())
end

-- ==========================================
-- EN EL MAPA DEL MUNDO
-- ==========================================
-- La que grabas o, si no, la que sigues, sobre el lienzo del mapa: se mueve y se acerca con el.
-- La llama el proveedor de UI/WorldMapPins.lua
local layer, lines = nil, {}

local function CreateLayer(map)
    layer = CreateFrame("Frame", nil, map:GetCanvas())
    layer:SetAllPoints()
    -- Al nivel de los pines: mas abajo la taparia lo explorado
    local levels = map.GetPinFrameLevelsManager and map:GetPinFrameLevelsManager()
    layer:SetFrameLevel(levels and levels:GetValidFrameLevel("PIN_FRAME_LEVEL_AREA_POI") or 2200)
    layer.start = layer:CreateTexture(nil, "OVERLAY")
    layer.start:SetTexture("Interface\\AddOns\\" .. ADDON_NAME .. "\\img\\ring_gr")
    layer.start:SetVertexColor(unpack(GOLD))
end

function ns.HideRoute()
    if layer then layer:Hide() end
end

function ns.DrawRoute(map)
    local recording = ns.db.recording
    local route = recording and #recording.stops > 0 and recording or ns.ActiveRoute()
    if not route or route.map ~= map:GetMapID() then return ns.HideRoute() end
    if not layer then CreateLayer(map) end
    local w, h = map:GetCanvas():GetSize()
    local scale = map:GetCanvasScale()
    local count = #route.stops / 2
    local function Point(i) return route.stops[i * 2 - 1] / 10000 * w, -route.stops[i * 2] / 10000 * h end
    -- Grabando aun no es una vuelta: la ultima parada no se une con la primera
    local drawn = route == recording and count - 1 or count
    for i = 1, math.max(drawn, #lines) do
        local line = lines[i]
        if i <= drawn then
            if not line then
                line = layer:CreateLine(nil, "ARTWORK")
                line:SetColorTexture(1, 1, 1, 0.85)
                lines[i] = line
            end
            line:SetThickness(3 / scale)
            line:SetStartPoint("TOPLEFT", layer, Point(i))
            line:SetEndPoint("TOPLEFT", layer, Point(i % count + 1))
            line:Show()
        else
            line:Hide()
        end
    end
    layer.start:SetSize(22 / scale, 22 / scale)
    layer.start:SetPoint("CENTER", layer, "TOPLEFT", Point(1))
    layer:Show()
end
