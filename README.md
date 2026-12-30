# Relic

A modern Roblox UI library focused on flexibility, customization, and clean design.

## Features

- Modern sidebar layout
- Theme system
- Config saving
- Runtime element API
- Custom components
- Compatibility layer for Rayfield, Fluent, Orion and Kavo coming soon. Half-implemented.

## Example

```lua
local Relic = loadstring(game:HttpGet("https://raw.githubusercontent.com/SHub-I/RelicUI/refs/heads/main/source.lua"))()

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

Normal Theme(<img width="850" height="442" alt="image" src="https://github.com/user-attachments/assets/e620b2c2-0145-4e23-a6dd-5289838a9c86" />

Aurora Theme<img width="883" height="462" alt="image" src="https://github.com/user-attachments/assets/5938de4e-56a6-48d3-b8bd-0f31090b4cd4" />



## Credits

### Development

Relic was primarily created with the assistance of AI.

GUI design ideas, feature planning, testing, bug fixing, refinement, and final implementation decisions were performed by human developers.

This project is a collaboration between AI-assisted development and human creativity.

### Icons

Lucide/Feather icons provided by:
https://lucide.dev/icons/
