-- VuloBiom / Options: one page in the game's own settings window, /vulobiom
local _, ns = ...
local L = ns.L

local Options = {}
ns.Options = Options

local category

local function row(key, name)
    local setting = Settings.RegisterAddOnSetting(category, "VuloBiom_" .. key, key, VuloBiomDB,
        type(ns.DEFAULTS[key]), name, ns.DEFAULTS[key])
    setting:SetValueChangedCallback(function() ns.Display.Apply() end)
    return setting
end

local function slider(key, name, from, to)
    local options = Settings.CreateSliderOptions(from, to, 1)
    options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
    Settings.CreateSlider(category, row(key, name), options)
end

local function looks()
    local values = Settings.CreateControlTextContainer()
    values:Add("names", L["Full names"])
    values:Add("short", L["Short names"])
    values:Add("symbolsNames", L["Symbols and full names"])
    values:Add("symbolsShort", L["Symbols and short names"])
    values:Add("symbols", L["Only symbols"])
    return values:GetData()
end

function Options.Register()
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("VuloBiom")

    Settings.CreateCheckbox(category, row("show", L["Show the biome line"]))
    Settings.CreateCheckbox(category, row("biomeColor", L["Colour each biome"]),
        L["Each biome in its own colour: green forest, blue snow, sandy desert, gold cities."])
    Settings.CreateDropdown(category, row("biomeLook", L["Biomes as"]), looks,
        L["Short names are one word each: Forest, Snow, City. Symbols are small round pictures, one per biome; hover over the line for their names."])
    Settings.CreateCheckbox(category, row("biomeTarget", L["Show the target's kind"]),
        L["Beside the biomes: what kind of creature your target is, such as Undead or Beast."])
    Settings.CreateCheckbox(category, row("biomeCaption", L["Write Biome in front"]))
    slider("textSize", L["Text size"], 8, 24)
    Settings.CreateCheckbox(category, row("biomeGear", L["Show biome gear as icons"]),
        L["Green edge: you wear it and it works here.\nGold edge: in your bags and would work here; a click puts it on.\nBlue edge: what you wore before; a click puts it back.\n\nNothing is swapped without your click, and nothing can be swapped in a fight."])
    Settings.CreateCheckbox(category, row("biomeKinds", L["Gear against the creatures here"]),
        L["Also counts gear with a bonus against a kind of creature: in dungeons and raids the kinds found there, such as Undead in Stratholme, and out in the world the kind of the enemy you targeted last, such as a Demon."])
    slider("biomeGearSize", L["Icon size"], 14, 36)
    Settings.CreateCheckbox(category, row("iconsAbove", L["Icons above the line"]))
    layout:AddInitializer(CreateSettingsButtonInitializer(L["Position"], L["Back to the minimap"],
        ns.Display.ResetPlace, L["Shift-drag the biome line to put it anywhere else."], true))

    Settings.RegisterAddOnCategory(category)
end

SLASH_VULOBIOM1 = "/vulobiom"
SlashCmdList.VULOBIOM = function()
    if ns.Resting() then
        ns:Print(L["VuloForeverUI shows the biomes, so VuloBiom does nothing. Settings: /vfui, Minimap, Biome"])
        return
    end
    if InCombatLockdown() then
        ns:Print(L["Not possible in a fight."])
        return
    end
    Settings.OpenToCategory(category:GetID())
end
