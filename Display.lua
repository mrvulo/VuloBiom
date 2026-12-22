-- VuloBiom / Display
--
-- The line with the biomes: a small frame at the minimap that carries the text
-- and, through Shared/BiomeBar.lua, the icon row. It hangs on the minimap, so
-- it moves and hides with it; Shift-drag puts it anywhere else, saved as the
-- distance from the middle of the map's lower edge.
local _, ns = ...
local L = ns.L

local MM = ns.MM
local Display = {}
ns.Display = Display

local HOME_X, HOME_Y = 0, -22
local INTERVAL = 1

local box, ticker

local function db() return MM.mod.db end

function MM.Elements.Box() return box end

local function place()
    local pos = db().pos
    local x, y = HOME_X, HOME_Y
    if type(pos) == "table" and type(pos.x) == "number" and type(pos.y) == "number" then x, y = pos.x, pos.y end
    box:ClearAllPoints()
    box:SetPoint("TOP", Minimap, "BOTTOM", x, y)
end

local function savePlace()
    box:StopMovingOrSizing()
    local bx, top = box:GetCenter(), box:GetTop()
    local mx, bottom = Minimap:GetCenter(), Minimap:GetBottom()
    if bx and top and mx and bottom then
        -- the frame is a child of the map: both measure in the same units
        -- unless one is scaled itself, so carry the map's over
        local ratio = Minimap:GetEffectiveScale() / box:GetEffectiveScale()
        db().pos = { x = bx - mx * ratio, y = top - bottom * ratio }
    end
    place()
end

function Display.ResetPlace()
    db().pos = nil
    if box then place() end
end

local function update()
    local text = MM.Biome.Text(db().biomeColor)
    box.text:SetText(text or "")
    box:SetSize(math.max(box.text:GetStringWidth(), 16), math.max(box.text:GetStringHeight(), 10))
    MM.BiomeBar.Note(text)
end

local function create()
    box = CreateFrame("Frame", "VuloBiomFrame", Minimap)
    box:SetFrameLevel(Minimap:GetFrameLevel() + 20)
    box:SetSize(40, 14)
    box:SetMovable(true)
    box:SetClampedToScreen(true)
    box:EnableMouse(true)
    box:RegisterForDrag("LeftButton")
    box.text = box:CreateFontString(nil, "OVERLAY")
    box.text:SetPoint("TOP")
    box:SetScript("OnDragStart", function(self)
        if not IsShiftKeyDown() then return end
        GameTooltip:Hide()
        self.moving = true
        self:StartMoving()
        self:SetUserPlaced(false)      -- its place is saved here, not by the client
    end)
    box:SetScript("OnDragStop", function(self)
        if not self.moving then return end
        self.moving = nil
        savePlace()
    end)
    box:SetScript("OnEnter", function(self)
        if self.moving then return end
        MM.Biome.ShowTooltip(self)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["Shift-drag to move. Settings: /vulobiom"], 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    box:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- After a login and after every changed setting.
function Display.Apply()
    if not MM.mod.active then return end
    local d = db()
    -- the two names the shared icon row asks for
    d.biomeMode, d.biomePosition = "edge", d.iconsAbove and "TOP" or "BOTTOM"
    if not d.show then
        if ticker then ticker:Cancel(); ticker = nil end
        if box then box:Hide() end
        MM.BiomeBar.Refresh(true)
        return
    end
    if not box then create() end
    box.text:SetFont(STANDARD_TEXT_FONT, d.textSize, "OUTLINE")
    if not box.moving then place() end
    box:Show()
    update()
    if not ticker then ticker = C_Timer.NewTicker(INTERVAL, update) end
    MM.BiomeBar.Refresh(true)
end
