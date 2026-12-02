-- Standdown options panel: Options -> AddOns -> Standdown.
-- Own canvas panel, so each row can have a slider, a box for an exact
-- value and its own reset button.

local ADDON, ns = ...

-- fonts that ship with the client
local BUILTIN_FONTS = {
    { "Friz Quadrata TT", "Fonts\\FRIZQT__.TTF" },
    { "Arial Narrow",     "Fonts\\ARIALN.TTF" },
    { "Skurri",           "Fonts\\skurri.ttf" },
    { "Morpheus",         "Fonts\\MORPHEUS.ttf" },
}

-- built-in fonts, plus LibSharedMedia-3.0 fonts if another addon loaded it
local function fontList()
    local list, seen = {}, {}
    local function add(name, path)
        if type(path) == "string" and not seen[path:lower()] then
            seen[path:lower()] = true
            list[#list + 1] = { name, path }
        end
    end
    for _, font in ipairs(BUILTIN_FONTS) do add(font[1], font[2]) end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM then
        for _, name in ipairs(LSM:List("font")) do add(name, LSM:Fetch("font", name, true)) end
    end
    -- keep the saved font in the list even if its addon is gone
    local current = ns.db.font
    add(current:match("([^\\/]+)$") or current, current)
    return list
end

local LABEL_X, CONTROL_X, ROW = 37, 230, 40

local panel = CreateFrame("Frame")
panel:Hide()

local refreshers = {}
local refreshing = false
local function refresh()
    refreshing = true
    for _, fn in ipairs(refreshers) do fn() end
    refreshing = false
end
ns.RefreshOptions = refresh
panel.OnRefresh = refresh
panel:SetScript("OnShow", refresh)
-- the game's "Defaults" dialog calls this
panel.OnDefault = function() ns.ResetAll() end

local y = -70

local function label(text)
    local fs = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs:SetPoint("TOPLEFT", LABEL_X, y - 12)
    fs:SetText(text)
end

local function resetButton(keys)
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(70, 22)
    b:SetPoint("TOPLEFT", CONTROL_X + 340, y - 8)
    b:SetText("Reset")
    b:SetScript("OnClick", function()
        for _, key in ipairs(keys) do ns.Set(key, ns.defaults[key]) end
    end)
end

-- Slider plus a box for an exact whole number. get() returns the shown
-- number, set(n) stores it.
local function sliderRow(text, key, minValue, maxValue, get, set, suffix)
    label(text)

    local slider = CreateFrame("Frame", nil, panel, "MinimalSliderWithSteppersTemplate")
    slider:SetWidth(250)
    slider:SetPoint("TOPLEFT", CONTROL_X, y)
    slider:Init(get(), minValue, maxValue, maxValue - minValue, nil)
    slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
        if refreshing then return end
        set(math.floor(value + 0.5))
    end, slider)

    local box = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    box:SetSize(50, 20)
    box:SetPoint("TOPLEFT", CONTROL_X + 268, y - 10)
    box:SetAutoFocus(false)
    box:SetJustifyH("CENTER")
    box:SetMaxLetters(6)
    box:SetScript("OnEnterPressed", function(self)
        local n = tonumber((self:GetText():gsub("[%s%%]", "")))
        if n then
            n = math.floor(n + 0.5)
            set(math.max(minValue, math.min(maxValue, n)))
        end
        self:ClearFocus()
        refresh()
    end)
    box:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        refresh()
    end)

    if suffix then
        local fs = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        fs:SetPoint("LEFT", box, "RIGHT", 4, 0)
        fs:SetText(suffix)
    end

    resetButton({ key })

    refreshers[#refreshers + 1] = function()
        local v = get()
        slider:SetValue(v)
        if not box:HasFocus() then box:SetText(tostring(v)) end
    end
    y = y - ROW
end

function ns.InitOptions(db)
    if not (Settings and Settings.RegisterCanvasLayoutCategory) then return end

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
    title:SetPoint("TOPLEFT", 7, -22)
    title:SetText("Standdown")

    local divider = panel:CreateTexture(nil, "ARTWORK")
    divider:SetAtlas("Options_HorizontalDivider", true)
    divider:SetPoint("TOP", 0, -50)

    -- Lock
    label("Lock")
    local lock = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    lock:SetPoint("TOPLEFT", CONTROL_X - 4, y - 4)
    lock:SetScript("OnClick", function(self) ns.Set("locked", self:GetChecked() and true or false) end)
    lock:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Untick to drag the box with the mouse. A dummy box is shown if no timer is running.", nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    lock:SetScript("OnLeave", GameTooltip_Hide)
    refreshers[#refreshers + 1] = function() lock:SetChecked(db.locked) end
    y = y - ROW

    -- Position
    local halfW = math.floor(UIParent:GetWidth() / 2)
    local halfH = math.floor(UIParent:GetHeight() / 2)
    sliderRow("Position X", "x", -halfW, halfW,
        function() return db.x end, function(n) ns.Set("x", n) end)
    sliderRow("Position Y", "y", -halfH, halfH,
        function() return db.y end, function(n) ns.Set("y", n) end)

    -- Text size
    sliderRow("Text size", "fontSize", 8, 48,
        function() return db.fontSize end, function(n) ns.Set("fontSize", n) end)

    -- Font
    label("Font")
    local dropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
    dropdown:SetWidth(250)
    dropdown:SetPoint("TOPLEFT", CONTROL_X, y - 6)
    local function isSelected(path) return db.font == path end
    local function setSelected(path) ns.Set("font", path) end
    dropdown:SetupMenu(function(_, root)
        root:SetScrollMode(400)
        for _, font in ipairs(fontList()) do
            root:CreateRadio(font[1], isSelected, setSelected, font[2])
        end
    end)
    resetButton({ "font" })
    refreshers[#refreshers + 1] = function() dropdown:GenerateMenu() end
    y = y - ROW

    -- Background opacity, shown in percent
    sliderRow("Background opacity", "bgAlpha", 0, 100,
        function() return math.floor(db.bgAlpha * 100 + 0.5) end,
        function(n) ns.Set("bgAlpha", n / 100) end, "%")

    -- Reset all (not the lock)
    y = y - 10
    local all = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    all:SetSize(160, 24)
    all:SetPoint("TOPLEFT", CONTROL_X, y)
    all:SetText("Reset all")
    all:SetScript("OnClick", function() ns.ResetAll() end)

    local category = Settings.RegisterCanvasLayoutCategory(panel, "Standdown")
    ns.category = category
    Settings.RegisterAddOnCategory(category)
end

function ns.OpenOptions()
    if not ns.category then return false end
    if InCombatLockdown() then
        print("|cffffd100Standdown:|r options can't be opened in combat.")
        return true
    end
    Settings.OpenToCategory(ns.category:GetID())
    return true
end
