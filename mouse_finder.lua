-- ...existing code...
local ADDON_NAME = "MouseFinder"
local DB_NAME = "MouseFinderDB"

local defaults = {
    enabled = true,
    alwaysVisible = true, -- changed: show a static circle around the cursor by default
    onlyCombat = false,
    circleSize = 256,
    startAlpha = 1.0,
    color = {1, 1, 1}, -- white
    hollow = false,
}

MouseFinderDB = MouseFinderDB or {}

local function tblGetOrDefault(tbl, key, def) return (tbl[key] ~= nil) and tbl[key] or def end

-- Main frame
local circle = CreateFrame("Frame", ADDON_NAME .. "Frame", UIParent)
circle:SetSize(0, 0)
circle:Hide()
circle:SetFrameStrata("TOOLTIP")

local tex = circle:CreateTexture(nil, "ARTWORK")
tex:SetTexture("Interface\\Addons\\MouseFinder\\Media\\Circle_White.tga")
tex:SetAllPoints(circle)
tex:SetBlendMode("ADD")

-- state
local cfg = {}
local elapsedTotal = -1

local function GetCursorUIPosition()
    local x, y = GetCursorPosition()
    local s = UIParent:GetScale() or 1
    return x / s, y / s
end

local function ApplyConfig()
    cfg.color = cfg.color or defaults.color
    tex:SetVertexColor(cfg.color[1], cfg.color[2], cfg.color[3], 1)
end

local function UpdateCircle(self, elapsed)
    -- always-visible mode
    if cfg.alwaysVisible then
        if cfg.onlyCombat and not UnitAffectingCombat("player") then
            circle:Hide()
            return
        end
        circle:Show()
        circle:SetSize(cfg.circleSize, cfg.circleSize)
        tex:SetAlpha(cfg.startAlpha or 1)
        local cx, cy = GetCursorUIPosition()
        circle:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx, cy)
        return
    end
end

circle:SetScript("OnUpdate", UpdateCircle)

-- Events
local evt = CreateFrame("Frame", ADDON_NAME .. "Events")
evt:RegisterEvent("ADDON_LOADED")
evt:RegisterEvent("PLAYER_REGEN_ENABLED")
evt:RegisterEvent("PLAYER_REGEN_DISABLED")

evt:SetScript("OnEvent", function(self, event, arg1, ...)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        -- initialize saved vars with defaults
        MouseFinderDB = MouseFinderDB or {}
        for k, v in pairs(defaults) do
            if MouseFinderDB[k] == nil then MouseFinderDB[k] = v end
        end
        cfg = MouseFinderDB
        ApplyConfig()

        -- If alwaysVisible mode is enabled, set size, alpha and show immediately
        if cfg.enabled and cfg.alwaysVisible then
            circle:SetSize(cfg.circleSize, cfg.circleSize)
            tex:SetAlpha(cfg.startAlpha or 1)
            circle:Show()
            local cx, cy = GetCursorUIPosition()
            circle:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx, cy)
        end

        -- debug print (remove if you don't want chat output)
        print(ADDON_NAME .. " loaded.")
        return
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- left combat
        return
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- entered combat
        return
    end
end)

-- Slash command
SLASH_MOUSEFINDER1 = "/mousefinder"
SLASH_MOUSEFINDER2 = "/mf"
SlashCmdList["MOUSEFINDER"] = function(msg)
    local cmd = strtrim(msg or "")

    local key, val = strsplit(" ", cmd, 2)
    key = key and key:lower() or ""

    if key == "toggle" then
        cfg.enabled = not cfg.enabled
        MouseFinderDB.enabled = cfg.enabled
        print(ADDON_NAME .. " enabled:", tostring(cfg.enabled))
    elseif key == "always" then
        cfg.alwaysVisible = not cfg.alwaysVisible
        MouseFinderDB.alwaysVisible = cfg.alwaysVisible
        print(ADDON_NAME .. " alwaysVisible:", tostring(cfg.alwaysVisible))
    elseif key == "size" and tonumber(val) then
        cfg.circleSize = tonumber(val)
        MouseFinderDB.circleSize = cfg.circleSize
        print(ADDON_NAME .. " circleSize:", cfg.circleSize)
    elseif key == "color" and val then
        local r,g,b = strsplit(" ", val)
        r = tonumber(r); g = tonumber(g); b = tonumber(b)
        if r and g and b then
            cfg.color = {r,g,b}
            MouseFinderDB.color = cfg.color
            ApplyConfig()
            print(ADDON_NAME .. " color set")
        else
            print("Usage: /mf color r g b  (values 0-1)")
        end
    elseif key == "alpha" and tonumber(val) then
        cfg.startAlpha = tonumber(val)
        MouseFinderDB.startAlpha = cfg.startAlpha
        tex:SetAlpha(cfg.startAlpha)
        print(ADDON_NAME .. " startAlpha:", cfg.startAlpha)
    else
        print("/mf toggle | always | size N | color r g b | alpha N")
    end
end