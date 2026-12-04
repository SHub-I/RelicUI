# Relic

A modern Roblox UI library focused on flexibility, customization, and clean design.

## Features

- Modern sidebar layout
- Tabs & Sections
- Buttons, Toggles, Sliders
- Dropdowns, Keybinds, Textboxes
- Colorpickers
- Notifications & Popups
- Theme system
- Config saving
- Runtime element API
- Custom components
- Compatibility layer for Rayfield, Fluent, Orion and Kavo

## Example

```lua
local Relic = loadstring(game:HttpGet("YOUR_URL"))()

local Window = Relic:MakeWindow({
    Name = "Relic Demo",
    ToggleKeybind = Enum.KeyCode.RightShift
})

local Main = Window:MakeTab({
    Name = "Main",
    Icon = "home"
})

Main:AddButton({
    Name = "Print Hello",
    Callback = function()
        print("Hello!")
    end
})

Main:AddToggle({
    Name = "Enabled",
    Default = false
})
```

## Themes

Built-in themes:

- Default
- Light
- Midnight
- Crimson
- Emerald
- Sand

```lua
Relic:SetTheme("Midnight")
```

## Styling

```lua
Relic:SetStyle("Rounded")
Relic:SetStyle("Casual")
Relic:SetStyle("Square")
```

## Credits

### Development

Relic was primarily created with the assistance of AI.

GUI design ideas, feature planning, testing, bug fixing, refinement, and final implementation decisions were performed by human developers.

This project is a collaboration between AI-assisted development and human creativity.

### Icons

Lucide/Feather icons provided by:
https://github.com/evoincorp/lucideblox
