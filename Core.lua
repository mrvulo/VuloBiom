-- VuloBiom / Core
--
-- The biomes you stand in, as a line at the minimap, and the gear that works
-- there as icons under it.
--
-- The files in Shared/ are copies from VuloForeverUI (tools/sync.py). This file
-- gives them the few things they expect of their host: ns.L, ns.MM with the
-- settings and the event registration, and a handful of helpers.
local addonName, ns = ...

ns.NAME = addonName

-- ---------------------------------------------------------------- language --

ns.strings = {}

function ns.AddStrings(code, t)
    local into = ns.strings[code]
    if not into then into = {}; ns.strings[code] = into end
    for k, v in pairs(t) do into[k] = v end
end

ns.L = setmetatable({}, { __index = function(_, key)
    local code = GetLocale()
    if code == "esMX" then code = "esES" end
    local t = ns.strings[code]
    return t and t[key] or key
end })

-- ---------------------------------------------------------------- settings --

ns.DEFAULTS = {
    show          = true,
    biomeColor    = true,
    biomeLook     = "names",
    biomeCaption  = false,
    biomeTarget   = false,
    textSize      = 12,
    biomeGear     = true,
    biomeGearSize = 20,
    biomeKinds    = true,
    iconsAbove    = false,
}

-- ---------------------------------------------------------------- the host --

local mod = { db = {}, active = false }
local MM = { mod = mod, Elements = {} }
ns.MM = MM

local events, handlers = CreateFrame("Frame"), {}

function mod:RegisterEvent(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        events:RegisterEvent(event)
    end
    table.insert(handlers[event], fn)
end

events:SetScript("OnEvent", function(_, event, ...)
    for _, fn in ipairs(handlers[event]) do fn(event, ...) end
end)

function ns.NextFrame(fn) C_Timer.After(0, fn) end

-- Whether a value may be read: inside an instance some are secret.
function ns.CanRead(v)
    if not (issecretvalue and issecretvalue(v)) then return true end
    return canaccessvalue and canaccessvalue(v) or false
end

function ns:Print(text) print("|cff9b6cffVuloBiom|r: " .. text) end

function ns.CarriedBags()
    local out = {}
    for bag = 0, NUM_BAG_SLOTS or 4 do out[#out + 1] = bag end
    local reagents = Enum.BagIndex and Enum.BagIndex.ReagentBag
    if reagents then out[#out + 1] = reagents end
    return out
end

-- One physical pixel in the units of a frame.
function ns:Pixel(frame, n)
    local _, height = GetPhysicalScreenSize()
    if not height or height <= 0 then height = 1080 end
    local scale = frame:GetEffectiveScale()
    if not scale or scale <= 0 then scale = 1 end
    return n * (768 / height) / scale
end

-- A layout measured in pixels: runs now, and again when the scale changes.
local layouts = setmetatable({}, { __mode = "k" })

function ns.PixelLayout(frame, fn)
    layouts[frame] = fn
    fn(frame)
end

local function relayout() for frame, fn in pairs(layouts) do fn(frame) end end
mod:RegisterEvent("UI_SCALE_CHANGED", relayout)
mod:RegisterEvent("DISPLAY_SIZE_CHANGED", relayout)

-- ---------------------------------------------------------------- start --

mod:RegisterEvent("ADDON_LOADED", function(_, name)
    if name ~= addonName then return end
    if type(VuloBiomDB) ~= "table" then VuloBiomDB = {} end
    if type(VuloBiomCharDB) ~= "table" then VuloBiomCharDB = {} end
    for key, value in pairs(ns.DEFAULTS) do
        if type(VuloBiomDB[key]) ~= type(value) then VuloBiomDB[key] = value end
    end
    mod.db = VuloBiomDB
end)

-- VuloForeverUI has the same biome line built in and always comes first: beside
-- it nothing of ours is built. The one exception is its version 0.34.1, which
-- steps aside for us (BiomeElsewhere) -- both waiting would leave no line at all.
function ns.Resting()
    local suite = type(VuloForeverUI) == "table" and VuloForeverUI.MM
    return type(suite) == "table" and suite.Biome ~= nil and suite.BiomeElsewhere == nil
end

mod:RegisterEvent("PLAYER_LOGIN", function()
    if ns.Resting() then return end
    ns.Options.Register()
    -- Beside VuloForeverUI its riding trinket and fishing outfit borrow slots;
    -- the icon row asks it which, so it leaves those alone.
    ns.QoL = type(VuloForeverUI) == "table" and VuloForeverUI.QoL or nil
    mod.active = true
    MM.BiomeBar.Enable(mod)
    ns.Display.Enable()
    ns.Display.Apply()
end)
