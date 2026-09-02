local ADDON_NAME, ns = ...

local DISC_TEXTURE = "Interface/AddOns/MouseFinder/Media/Disc_White.tga"
local HOLE_MASK    = "Interface/AddOns/MouseFinder/Media/Hole_Mask.tga"

local defaults = {
    enabled = true,
    onlyCombat = false,
    circleSize = 50,
    lineThickness = 5,
    opacity = 1.0,
    color = {1, 1, 1}, -- white
}
ns.defaults = defaults

MouseFinderDB = MouseFinderDB or {}

-- Live config table. Aliased to MouseFinderDB on ADDON_LOADED, so writes persist.
local cfg = {}

-- Main frame
local circle = CreateFrame("Frame", ADDON_NAME .. "Frame", UIParent)
circle:SetFrameStrata("TOOLTIP")
circle:Hide()

-- The ring is a filled disc with a circular hole punched through it by a mask.
-- The disc is always the full frame size and the mask is the inner diameter,
-- so line thickness is set in real pixels and does not scale with the circle.
local tex = circle:CreateTexture(nil, "ARTWORK")
tex:SetTexture(DISC_TEXTURE)
tex:SetAllPoints(circle)
tex:SetBlendMode("ADD")

local mask = circle:CreateMaskTexture()
-- CLAMPTOWHITE keeps everything outside the mask's rect visible, so the mask
-- removes only the inner circle instead of clipping the whole texture.
mask:SetTexture(HOLE_MASK, "CLAMPTOWHITE", "CLAMPTOWHITE")
mask:SetPoint("CENTER", circle, "CENTER")
tex:AddMaskTexture(mask)

local function ShouldShow()
    if not cfg.enabled then return false end
    if cfg.onlyCombat and not UnitAffectingCombat("player") then return false end
    return true
end

-- Runs every frame while the circle is shown, so it does the minimum possible.
local function UpdatePosition()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    circle:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
end

circle:SetScript("OnUpdate", UpdatePosition)

-- Single place that pushes cfg onto the frame. Both the options panel and the
-- slash commands go through this, so they can never drift apart.
local function ApplyConfig()
    local c = cfg.color or defaults.color
    local size = cfg.circleSize or defaults.circleSize
    local thickness = cfg.lineThickness or defaults.lineThickness

    circle:SetSize(size, size)

    -- Inner diameter. Once the line is half the circle wide the hole is gone
    -- and the ring becomes a solid dot, which is the sensible limit.
    local inner = size - (thickness * 2)
    if inner < 0.01 then inner = 0.01 end
    mask:SetSize(inner, inner)

    tex:SetVertexColor(c[1], c[2], c[3])
    tex:SetAlpha(cfg.opacity or defaults.opacity)

    if ShouldShow() then
        UpdatePosition()
        circle:Show()
    else
        circle:Hide()
    end
end

-- The one setter. cfg IS MouseFinderDB, so this both saves and applies.
local function Set(key, value)
    cfg[key] = value
    ApplyConfig()
end
ns.Set = Set

local function Get(key)
    local v = cfg[key]
    if v == nil then return defaults[key] end
    return v
end
ns.Get = Get

-- Events
local evt = CreateFrame("Frame", ADDON_NAME .. "Events")
evt:RegisterEvent("ADDON_LOADED")
evt:RegisterEvent("PLAYER_ENTERING_WORLD")
evt:RegisterEvent("PLAYER_REGEN_ENABLED")
evt:RegisterEvent("PLAYER_REGEN_DISABLED")

evt:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end

        MouseFinderDB = MouseFinderDB or {}

        -- startAlpha was named for a fade mode that never shipped; it has only
        -- ever meant opacity. Carry the saved value across before defaults fill in.
        if MouseFinderDB.opacity == nil and MouseFinderDB.startAlpha ~= nil then
            MouseFinderDB.opacity = MouseFinderDB.startAlpha
        end

        -- Before 12.1.0 the line was baked into a fixed image, so it always scaled
        -- with the circle: 25/256 of the diameter. Thickness is absolute now, so
        -- derive the equivalent for anyone upgrading. Without this, someone on
        -- circleSize 256 (the original default) would drop from a 25px line to 5px.
        -- A fresh install has no circleSize yet and correctly falls through to
        -- the default below.
        if MouseFinderDB.lineThickness == nil and MouseFinderDB.circleSize then
            local t = math.floor(MouseFinderDB.circleSize * 25 / 256 + 0.5)
            if t < 1 then t = 1 elseif t > 30 then t = 30 end
            MouseFinderDB.lineThickness = t
        end

        -- Keys belonging to removed features, cleared so saved files stop
        -- carrying them forward forever.
        MouseFinderDB.startAlpha = nil
        MouseFinderDB.alwaysVisible = nil
        MouseFinderDB.hollow = nil

        for k, v in pairs(defaults) do
            if MouseFinderDB[k] == nil then MouseFinderDB[k] = v end
        end
        cfg = MouseFinderDB

        -- Draw first: the circle must never depend on the options panel loading.
        ApplyConfig()
        if ns.InitOptions then ns.InitOptions() end
        return
    end

    -- Entering/leaving combat only matters for the onlyCombat filter, but
    -- ApplyConfig is cheap and keeps the show/hide decision in one place.
    ApplyConfig()
end)

-- Slash command
SLASH_MOUSEFINDER1 = "/mousefinder"
SLASH_MOUSEFINDER2 = "/mf"
SlashCmdList["MOUSEFINDER"] = function(msg)
    local cmd = strtrim(msg or "")
    local key, val = strsplit(" ", cmd, 2)
    key = key and key:lower() or ""

    if key == "toggle" then
        Set("enabled", not cfg.enabled)
        print(ADDON_NAME .. " enabled:", tostring(cfg.enabled))
    elseif key == "combat" then
        Set("onlyCombat", not cfg.onlyCombat)
        print(ADDON_NAME .. " onlyCombat:", tostring(cfg.onlyCombat))
    elseif key == "size" and tonumber(val) then
        Set("circleSize", tonumber(val))
        print(ADDON_NAME .. " circleSize:", cfg.circleSize)
    elseif key == "thickness" and tonumber(val) then
        Set("lineThickness", tonumber(val))
        print(ADDON_NAME .. " lineThickness:", cfg.lineThickness)
    elseif key == "alpha" and tonumber(val) then
        Set("opacity", tonumber(val))
        print(ADDON_NAME .. " opacity:", cfg.opacity)
    elseif key == "color" and val then
        local r, g, b = strsplit(" ", val)
        r, g, b = tonumber(r), tonumber(g), tonumber(b)
        if r and g and b then
            Set("color", {r, g, b})
            print(ADDON_NAME .. " color set")
        else
            print("Usage: /mf color r g b  (values 0-1)")
        end
    elseif key == "" and ns.OpenOptions then
        ns.OpenOptions()
    else
        print("/mf  (opens options) | toggle | combat | size N | thickness N | alpha N | color r g b")
    end
end
