local _, ns = ...

local category

-- Opens the Blizzard settings window straight to our panel.
function ns.OpenOptions()
    if category then
        Settings.OpenToCategory(category:GetID())
    end
end

local function OpenColorPicker()
    local c = ns.Get("color")
    local r, g, b = c[1], c[2], c[3]

    local function Apply()
        local nr, ng, nb = ColorPickerFrame:GetColorRGB()
        ns.Set("color", {nr, ng, nb})
    end

    ColorPickerFrame:SetupColorPickerAndShow({
        r = r, g = g, b = b,
        hasOpacity = false,
        swatchFunc = Apply,
        -- The 10.2.5+ picker hands back a table; older builds used positional values.
        cancelFunc = function(prev)
            if not prev then return end
            ns.Set("color", {prev.r or prev[1], prev.g or prev[2], prev.b or prev[3]})
        end,
    })
end

function ns.InitOptions()
    if category then return end

    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("MouseFinder")

    -- Proxy settings route every change through ns.Set, which persists the value
    -- and re-applies it to the frame in one step.
    local function AddCheckbox(variable, key, name, tooltip)
        local setting = Settings.RegisterProxySetting(
            category, variable, Settings.VarType.Boolean, name,
            ns.defaults[key],
            function() return ns.Get(key) end,
            function(value) ns.Set(key, value) end
        )
        Settings.CreateCheckbox(category, setting, tooltip)
    end

    local function AddSlider(variable, key, name, tooltip, minV, maxV, step, formatter)
        local setting = Settings.RegisterProxySetting(
            category, variable, Settings.VarType.Number, name,
            ns.defaults[key],
            function() return ns.Get(key) end,
            function(value) ns.Set(key, value) end
        )
        local options = Settings.CreateSliderOptions(minV, maxV, step)
        if options.SetLabelFormatter and formatter then
            options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, formatter)
        end
        Settings.CreateSlider(category, setting, options, tooltip)
    end

    AddCheckbox("MOUSEFINDER_ENABLED", "enabled", "Enabled",
        "Show a circle at your mouse cursor.")

    AddCheckbox("MOUSEFINDER_ONLY_COMBAT", "onlyCombat", "Only in combat",
        "Hide the circle unless you are in combat.")

    AddSlider("MOUSEFINDER_SIZE", "circleSize", "Circle size",
        "Diameter of the circle, in pixels.", 10, 200, 5,
        function(value) return string.format("%d px", value) end)

    AddSlider("MOUSEFINDER_THICKNESS", "lineThickness", "Line thickness",
        "Width of the ring, in pixels. Stays the same no matter how large the circle is.",
        1, 30, 1,
        function(value) return string.format("%d px", value) end)

    AddSlider("MOUSEFINDER_ALPHA", "startAlpha", "Opacity",
        "How solid the circle appears.", 0.1, 1.0, 0.05,
        function(value) return string.format("%d%%", value * 100) end)

    -- No built-in Settings control for colour, so this is a button that opens
    -- the shared ColorPickerFrame.
    layout:AddInitializer(CreateSettingsButtonInitializer(
        "Circle colour",        -- label on the left
        "Choose colour...",     -- button text
        OpenColorPicker,        -- onClick
        "Pick the colour of the cursor circle.",
        true                    -- add search tags
    ))

    Settings.RegisterAddOnCategory(category)
end
