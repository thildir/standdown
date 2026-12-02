-- Standdown: shows the time left on your PvP flag in its own small box.
-- Type /standdown to open the options.

local ADDON, ns = ...

local DEFAULT_FONT = "Fonts\\FRIZQT__.TTF"

ns.defaults = {
    locked   = true,
    x        = 0,
    y        = 150,
    fontSize = 12,
    font     = DEFAULT_FONT,
    bgAlpha  = 0.5,
}

local db -- StanddownDB, set on ADDON_LOADED

local f = CreateFrame("Frame", "StanddownFrame", UIParent)
f:SetSize(86, 22)
f:SetFrameStrata("MEDIUM")
f:SetClampedToScreen(true)
f:SetMovable(true)
f:EnableMouse(false)
f:RegisterForDrag("LeftButton")
f:Hide()

local bg = f:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0, 0, 0, 0.5)

local text = f:CreateFontString(nil, "OVERLAY")
text:SetFontObject(GameFontNormal)
text:SetPoint("CENTER")

local function update()
    if not db then return end
    local ms = GetPVPTimer and GetPVPTimer() or 0
    local active = UnitIsPVP("player") and ms and ms > 0 and ms <= 300000
    if active then
        -- a real timer is running: show it (also while the box is unlocked)
        local s = math.floor(ms / 1000 + 0.5)
        text:SetText(string.format("PvP %d:%02d", math.floor(s / 60), s % 60))
        if s <= 60 then text:SetTextColor(0.3, 1, 0.3) else text:SetTextColor(1, 0.3, 0.3) end
        f:Show()
    elseif not db.locked then
        -- no timer: show a dummy box so there is something to drag
        text:SetText("PvP 4:32")
        text:SetTextColor(1, 0.82, 0)
        f:Show()
    else
        f:Hide()
    end
end

-- x/y are the box centre relative to the screen centre
function ns.ApplyPosition()
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
end

function ns.ApplyStyle()
    if not text:SetFont(db.font, db.fontSize, "") then
        text:SetFont(STANDARD_TEXT_FONT or DEFAULT_FONT, db.fontSize, "")
    end
    bg:SetColorTexture(0, 0, 0, db.bgAlpha)
    -- size the box to fit the text
    local old = text:GetText()
    text:SetText("PvP 4:44")
    f:SetSize(math.ceil(text:GetStringWidth()) + 18, math.ceil(text:GetStringHeight()) + 8)
    text:SetText(old)
    ns.ApplyPosition()
end

function ns.ApplyLock()
    f:EnableMouse(not db.locked)
    update()
end

function ns.ApplyAll()
    ns.ApplyStyle()
    ns.ApplyLock()
    if ns.RefreshOptions then ns.RefreshOptions() end
end

-- change a setting, apply it and update the options panel
function ns.Set(key, value)
    db[key] = value
    ns.ApplyAll()
end

function ns.ResetPosition()
    db.x, db.y = ns.defaults.x, ns.defaults.y
    ns.ApplyAll()
end

-- everything except the lock: after a reset you want to see the box
function ns.ResetAll()
    for key, value in pairs(ns.defaults) do
        if key ~= "locked" then db[key] = value end
    end
    ns.ApplyAll()
end

f:SetScript("OnDragStart", function(self)
    if not db.locked then self:StartMoving() end
end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    self:SetUserPlaced(false)
    local cx, cy = self:GetCenter()
    local ux, uy = UIParent:GetCenter()
    db.x = math.floor(cx - ux + 0.5)
    db.y = math.floor(cy - uy + 0.5)
    ns.ApplyAll()
end)

local function init()
    StanddownDB = StanddownDB or {}
    db = StanddownDB
    ns.db = db

    -- 0.1.x saved { point, relPoint, x, y }; turn it into centre offsets
    if db.pos then
        local p = db.pos
        f:ClearAllPoints()
        f:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        local cx, cy = f:GetCenter()
        local ux, uy = UIParent:GetCenter()
        if cx and ux then
            db.x = math.floor(cx - ux + 0.5)
            db.y = math.floor(cy - uy + 0.5)
        end
        db.pos = nil
    end
    db.scale = nil -- only in 0.2.0 test builds; text size does the job

    -- whole numbers only, so the value boxes show clean values
    db.x = db.x and math.floor(db.x + 0.5)
    db.y = db.y and math.floor(db.y + 0.5)

    for key, value in pairs(ns.defaults) do
        if db[key] == nil then db[key] = value end
    end

    if ns.InitOptions then ns.InitOptions(db) end
    ns.ApplyAll()
end

-- always-visible driver, so the box can reappear after it hid itself
local driver = CreateFrame("Frame")
local acc = 0
driver:SetScript("OnUpdate", function(_, elapsed)
    acc = acc + elapsed
    if acc >= 0.25 then
        acc = 0
        update()
    end
end)
driver:RegisterEvent("ADDON_LOADED")
driver:RegisterEvent("PLAYER_ENTERING_WORLD")
driver:RegisterEvent("PLAYER_FLAGS_CHANGED")
driver:RegisterEvent("UNIT_FACTION")
driver:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            driver:UnregisterEvent("ADDON_LOADED")
            init()
        end
        return
    end
    if event == "PLAYER_ENTERING_WORLD" and db then ns.ApplyStyle() end
    update()
end)

local function say(msg) print("|cffffd100Standdown:|r " .. msg) end

local function help()
    say("commands")
    print("  /standdown        - open the options")
    print("  /standdown move   - unlock or lock the box so you can drag it")
    print("  /standdown reset  - put the box back in the default place")
    print("  /standdown help   - show this list")
end

local function setLocked(locked)
    ns.Set("locked", locked)
    if locked then
        say("locked.")
    else
        say("unlocked. Drag the box, then type /standdown move again.")
    end
end

SLASH_STANDDOWN1 = "/standdown"
SlashCmdList["STANDDOWN"] = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)")
    if cmd == "" then
        if ns.OpenOptions and ns.OpenOptions() then return end
        help()
    elseif cmd == "move" then
        setLocked(not db.locked)
    elseif cmd == "unlock" then
        setLocked(false)
    elseif cmd == "lock" then
        setLocked(true)
    elseif cmd == "reset" then
        ns.ResetPosition()
        say("position reset.")
    else
        help()
    end
end
