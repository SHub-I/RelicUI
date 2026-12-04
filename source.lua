

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local HttpService = game:GetService("HttpService")

--// Built-in icon pack //--
-- Element "Icon" values can be an icon name from this pack, a full asset
-- id string ("rbxassetid://..."), or a bare numeric asset id. Extend the
-- pack by adding entries before the UI is built.
local IconPack = {
	Close = "rbxassetid://7072725342",
	Minimize = "rbxassetid://7072720870",
	Maximize = "rbxassetid://7072719338",
	Restore = "rbxassetid://7072719338",
	Settings = "rbxassetid://7059346373",
	Gear = "rbxassetid://7059346373",
	Chevron = "rbxassetid://3944703587",
	Arrow = "rbxassetid://7072706796",
	Dropdown = "rbxassetid://7072706796",
	Logo = "rbxassetid://8834748103",
	Lock = "rbxassetid://3610239960",
	Premium = "rbxassetid://4483345875",
}

local function ResolveIcon(Icon)
	if type(Icon) ~= "string" then return nil end
	if IconPack[Icon] then return IconPack[Icon] end
	if Icon:match("^rbxasset") or Icon:match("^https?://") then return Icon end
	if Icon:match("^%d+$") then return "rbxassetid://" .. Icon end
	return Icon
end

local RelicLib = {
	Icons = IconPack,
	Elements = {},
	ThemeObjects = {},
	Connections = {},
	Flags = {},
	Components = {},
	ElementRegistry = {},
	CornerRegistry = setmetatable({}, {__mode = "k"}),
	Style = {},
	Themes = {
		Default = {
			-- Modern style: deep black window with layered blacks for panels,
			-- subtle dark borders and warm gold accents on all elements
			Main = Color3.fromRGB(15, 15, 15),
			Second = Color3.fromRGB(26, 26, 26),
			Stroke = Color3.fromRGB(48, 48, 48),
			Divider = Color3.fromRGB(38, 38, 38),
			Text = Color3.fromRGB(245, 245, 245),
			TextDark = Color3.fromRGB(150, 150, 150),
			Accent = Color3.fromRGB(230, 190, 60), -- Gold
			Toggle = Color3.fromRGB(230, 190, 60),
			Slider = Color3.fromRGB(230, 190, 60),
			IconColor = Color3.fromRGB(230, 190, 60), -- Gold
			Font = Enum.Font.Ubuntu,
			-- Optional style keys any theme can define:
			-- Font, FontSemibold, FontBold, FontBlack (Enum.Font)
			-- TextScale (number, scales every text size)
			-- StrokeThickness (number, overrides every UIStroke)
		},
		Light = {
			Main = Color3.fromRGB(240, 240, 244),
			Second = Color3.fromRGB(255, 255, 255),
			Stroke = Color3.fromRGB(210, 210, 218),
			Divider = Color3.fromRGB(225, 225, 230),
			Text = Color3.fromRGB(30, 30, 36),
			TextDark = Color3.fromRGB(110, 110, 122),
			Accent = Color3.fromRGB(99, 102, 241),
			Toggle = Color3.fromRGB(37, 99, 235),
			Slider = Color3.fromRGB(22, 163, 74),
			IconColor = Color3.fromRGB(99, 102, 241)
		},
		Midnight = {
			Main = Color3.fromRGB(10, 12, 24),
			Second = Color3.fromRGB(16, 19, 35),
			Stroke = Color3.fromRGB(35, 40, 65),
			Divider = Color3.fromRGB(28, 32, 52),
			Text = Color3.fromRGB(235, 238, 250),
			TextDark = Color3.fromRGB(140, 148, 175),
			Accent = Color3.fromRGB(56, 130, 246),
			Toggle = Color3.fromRGB(56, 130, 246),
			Slider = Color3.fromRGB(34, 197, 94),
			IconColor = Color3.fromRGB(56, 130, 246)
		},
		Crimson = {
			Main = Color3.fromRGB(20, 14, 16),
			Second = Color3.fromRGB(28, 20, 22),
			Stroke = Color3.fromRGB(55, 38, 42),
			Divider = Color3.fromRGB(46, 32, 36),
			Text = Color3.fromRGB(248, 240, 240),
			TextDark = Color3.fromRGB(175, 145, 150),
			Accent = Color3.fromRGB(239, 68, 68),
			Toggle = Color3.fromRGB(239, 68, 68),
			Slider = Color3.fromRGB(239, 68, 68),
			IconColor = Color3.fromRGB(239, 68, 68)
		},
		Emerald = {
			Main = Color3.fromRGB(13, 20, 17),
			Second = Color3.fromRGB(18, 27, 23),
			Stroke = Color3.fromRGB(36, 55, 46),
			Divider = Color3.fromRGB(30, 46, 38),
			Text = Color3.fromRGB(238, 248, 242),
			TextDark = Color3.fromRGB(145, 175, 158),
			Accent = Color3.fromRGB(16, 185, 129),
			Toggle = Color3.fromRGB(16, 185, 129),
			Slider = Color3.fromRGB(16, 185, 129),
			IconColor = Color3.fromRGB(16, 185, 129)
		},
		Sand = {
			Main = Color3.fromRGB(26, 23, 18),
			Second = Color3.fromRGB(35, 31, 25),
			Stroke = Color3.fromRGB(60, 53, 42),
			Divider = Color3.fromRGB(50, 44, 35),
			Text = Color3.fromRGB(248, 244, 235),
			TextDark = Color3.fromRGB(178, 168, 148),
			Accent = Color3.fromRGB(234, 179, 8),
			Toggle = Color3.fromRGB(234, 179, 8),
			Slider = Color3.fromRGB(234, 179, 8),
			IconColor = Color3.fromRGB(234, 179, 8)
		}
	},
	SelectedTheme = "Default",
	Folder = nil,
	SaveCfg = false
}

--Feather/Lucide Icons https://github.com/evoincorp/lucideblox - Created by 7kayoh
local Icons = {}

local Success, Response = pcall(function()
	Icons = HttpService:JSONDecode(game:HttpGetAsync("https://raw.githubusercontent.com/SHub-I/Relic-Renewed/refs/heads/main/Icons.lua")).icons
end)

if not Success then
	warn("\nRelic - Failed to load Feather Icons. Error code: " .. Response .. "\n")
end

-- Merge the icon pack into the element IconPack so element "Icon" options
-- can use lucide/feather icon names directly (e.g. "settings", "star").
for IconName, IconId in pairs(Icons) do
	if IconPack[IconName] == nil then
		IconPack[IconName] = IconId
	end
end

local function GetIcon(IconName)
	if Icons[IconName] ~= nil then
		return Icons[IconName]
	else
		return nil
	end
end   

local Relic = Instance.new("ScreenGui")
Relic.Name = "Relic"

-- Parent the GUI safely: exploit gethui() -> CoreGui -> PlayerGui fallback
local Parented = pcall(function()
	if syn then
		syn.protect_gui(Relic)
	end
	Relic.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)

if not Parented or Relic.Parent == nil then
	Relic.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local GuiRoot = Relic.Parent

for _, Interface in ipairs(GuiRoot:GetChildren()) do
	if Interface.Name == Relic.Name and Interface ~= Relic then
		Interface:Destroy()
	end
end

function RelicLib:IsRunning()
	return Relic.Parent == GuiRoot
end

local function AddConnection(Signal, Function)
	if (not RelicLib:IsRunning()) then
		return
	end
	local SignalConnect = Signal:Connect(Function)
	table.insert(RelicLib.Connections, SignalConnect)
	return SignalConnect
end

--// Click sound played when interacting with UI elements //--
local ClickSound

local function PlayClickSound()
	if not ClickSound then
		ClickSound = Instance.new("Sound")
		ClickSound.SoundId = "rbxassetid://139719503904449"
		ClickSound.Volume = 0.2
		ClickSound.Parent = game:GetService("SoundService")
	end
	ClickSound:Play()
end

task.spawn(function()
	while (RelicLib:IsRunning()) do
		task.wait()
	end

	for _, Connection in next, RelicLib.Connections do
		Connection:Disconnect()
	end
end)

--// Lightweight signal system: hookable events for every interaction //--
local function CreateSignal()
	local Signal = {_Handlers = {}}
	function Signal:Connect(Callback)
		local Handler = {Connected = true, _Callback = Callback}
		table.insert(self._Handlers, Handler)
		local Connection = {Connected = true}
		function Connection:Disconnect()
			self.Connected = false
			Handler.Connected = false
		end
		return Connection
	end
	function Signal:Fire(...)
		for _, Handler in ipairs(self._Handlers) do
			if Handler.Connected then
				task.spawn(Handler._Callback, ...)
			end
		end
	end
	function Signal:Wait()
		local Thread = coroutine.running()
		local Connection
		Connection = Signal:Connect(function(...)
			Connection:Disconnect()
			task.spawn(Thread, ...)
		end)
		return coroutine.yield()
	end
	return Signal
end

RelicLib.Events = {}

function RelicLib:On(EventName, Callback)
	if not RelicLib.Events[EventName] then
		RelicLib.Events[EventName] = CreateSignal()
	end
	return RelicLib.Events[EventName]:Connect(Callback)
end

function RelicLib:Fire(EventName, ...)
	if RelicLib.Events[EventName] then
		RelicLib.Events[EventName]:Fire(...)
	end
end

function RelicLib:Wait(EventName)
	if not RelicLib.Events[EventName] then
		RelicLib.Events[EventName] = CreateSignal()
	end
	return RelicLib.Events[EventName]:Wait()
end

--// Smooth tween helper used by every animation in the library //--
local function Tween(Object, Time, Props, Style, Direction)
	local TweenObject = TweenService:Create(Object, TweenInfo.new(Time or 0.25, Style or Enum.EasingStyle.Quint, Direction or Enum.EasingDirection.Out), Props)
	TweenObject:Play()
	return TweenObject
end

--// Clamps a GuiObject so it stays fully inside its parent's bounds //--
local function ClampFrameToParent(Frame)
	local Parent = Frame.Parent
	if not Parent then return end
	local ParentPos = Parent.AbsolutePosition
	local ParentSize = Parent.AbsoluteSize
	local Pos = Frame.Position
	local AbsX = ParentPos.X + Pos.X.Scale * ParentSize.X + Pos.X.Offset
	local AbsY = ParentPos.Y + Pos.Y.Scale * ParentSize.Y + Pos.Y.Offset
	local MaxX = math.max(ParentPos.X + ParentSize.X - Frame.AbsoluteSize.X, ParentPos.X)
	local MaxY = math.max(ParentPos.Y + ParentSize.Y - Frame.AbsoluteSize.Y, ParentPos.Y)
	local NewAbsX = math.clamp(AbsX, ParentPos.X, MaxX)
	local NewAbsY = math.clamp(AbsY, ParentPos.Y, MaxY)
	Frame.Position = UDim2.new(Pos.X.Scale, NewAbsX - ParentPos.X - Pos.X.Scale * ParentSize.X, Pos.Y.Scale, NewAbsY - ParentPos.Y - Pos.Y.Scale * ParentSize.Y)
end

--// When true, the window cannot be dragged fully off screen (settings toggle) //--
RelicLib.KeepWindowOnScreen = true

local function AddDraggingFunctionality(DragPoint, Main)
	pcall(function()
		local Dragging, DragInput, MousePos, FramePos = false
		DragPoint.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 then
				Dragging = true
				MousePos = Input.Position
				FramePos = Main.Position

				Input.Changed:Connect(function()
					if Input.UserInputState == Enum.UserInputState.End then
						Dragging = false
					end
				end)
			end
		end)
		DragPoint.InputChanged:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseMovement then
				DragInput = Input
			end
		end)
		UserInputService.InputChanged:Connect(function(Input)
			if Input == DragInput and Dragging then
				local Delta = Input.Position - MousePos
				local NewX = FramePos.X.Offset + Delta.X
				local NewY = FramePos.Y.Offset + Delta.Y
				if RelicLib.KeepWindowOnScreen then
					-- Keep the whole window inside its parent (the screen area):
					-- the absolute position is clamped so no part of the window
					-- can leave the screen. Parent-based math stays correct even
					-- when the GUI inset or scale components are involved.
					local Parent = Main.Parent
					if Parent then
						local ParentPos = Parent.AbsolutePosition
						local ParentSize = Parent.AbsoluteSize
						local AbsX = ParentPos.X + FramePos.X.Scale * ParentSize.X + NewX
						local AbsY = ParentPos.Y + FramePos.Y.Scale * ParentSize.Y + NewY
						local MaxX = math.max(ParentPos.X + ParentSize.X - Main.AbsoluteSize.X, ParentPos.X)
						local MaxY = math.max(ParentPos.Y + ParentSize.Y - Main.AbsoluteSize.Y, ParentPos.Y)
						AbsX = math.clamp(AbsX, ParentPos.X, MaxX)
						AbsY = math.clamp(AbsY, ParentPos.Y, MaxY)
						NewX = AbsX - ParentPos.X - FramePos.X.Scale * ParentSize.X
						NewY = AbsY - ParentPos.Y - FramePos.Y.Scale * ParentSize.Y
					end
				end
				TweenService:Create(Main, TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position  = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)}):Play()
			end
		end)
	end)
end  

local function Create(Name, Properties, Children)
	local Object = Instance.new(Name)
	for i, v in next, Properties or {} do
		Object[i] = v
	end
	for i, v in next, Children or {} do
		v.Parent = Object
	end
	return Object
end

local function CreateElement(ElementName, ElementFunction)
	RelicLib.Elements[ElementName] = function(...)
		return ElementFunction(...)
	end
end

local function MakeElement(ElementName, ...)
	local NewElement = RelicLib.Elements[ElementName](...)
	return NewElement
end

local function SetProps(Element, Props)
	table.foreach(Props, function(Property, Value)
		Element[Property] = Value
	end)
	return Element
end

local function SetChildren(Element, Children)
	table.foreach(Children, function(_, Child)
		Child.Parent = Element
	end)
	return Element
end

local function Round(Number, Factor)
	local Result = math.floor(Number/Factor + (math.sign(Number) * 0.5)) * Factor
	if Result < 0 then Result = Result + Factor end
	return Result
end

local function ReturnProperty(Object)
	if Object:IsA("Frame") or Object:IsA("TextButton") then
		return "BackgroundColor3"
	end 
	if Object:IsA("ScrollingFrame") then
		return "ScrollBarImageColor3"
	end 
	if Object:IsA("UIStroke") then
		return "Color"
	end 
	if Object:IsA("TextLabel") or Object:IsA("TextBox") then
		return "TextColor3"
	end   
	if Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
		return "ImageColor3"
	end   
end

local function GetThemeValue(Key)
	local Theme = RelicLib.Themes[RelicLib.SelectedTheme]
	local Value = Theme and Theme[Key]
	if Value == nil then
		Value = RelicLib.Themes.Default[Key]
	end
	return Value
end

local function AddThemeObject(Object, Type)
	if not RelicLib.ThemeObjects[Type] then
		RelicLib.ThemeObjects[Type] = {}
	end    
	table.insert(RelicLib.ThemeObjects[Type], Object)
	local Value = GetThemeValue(Type)
	if Value ~= nil then
		Object[ReturnProperty(Object)] = Value
	end
	return Object
end    

--// Adds a left-side icon to an element frame and shifts its title label //--
local function ApplyElementIcon(Icon, IconParent, ContentLabel)
	local Resolved = ResolveIcon(Icon)
	if not Resolved or not IconParent then return nil end
	-- Vertically center the icon on the title label when it has a fixed
	-- height, so it stays aligned with the title even when the parent
	-- frame grows (Paragraph/Section resize to fit their content).
	local IconYScale, IconYOffset = 0.5, 0
	if ContentLabel then
		local LPos, LSize = ContentLabel.Position, ContentLabel.Size
		if LPos.Y.Scale == 0 and LSize.Y.Scale == 0 then
			IconYScale, IconYOffset = 0, LPos.Y.Offset + LSize.Y.Offset / 2
		end
	end
	local IconImage = AddThemeObject(SetProps(MakeElement("Image", Resolved), {
		Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0, 11, IconYScale, IconYOffset),
		AnchorPoint = Vector2.new(0, 0.5),
		Name = "ElementIcon"
	}), "IconColor")
	IconImage.Parent = IconParent
	if ContentLabel then
		local Pos = ContentLabel.Position
		local Size = ContentLabel.Size
		-- Place the label at a fixed offset past the icon (iconX 11 + 18 wide
		-- + 7 gap = 36) instead of a relative +24 shift, which left the
		-- Section title (originally at X 0) overlapping the icon.
		local NewX = Pos.X.Offset
		if Pos.X.Scale == 0 then
			NewX = math.max(Pos.X.Offset + 24, 36)
		else
			NewX = Pos.X.Offset + 24
		end
		ContentLabel.Position = UDim2.new(Pos.X.Scale, NewX, Pos.Y.Scale, Pos.Y.Offset)
		ContentLabel.Size = UDim2.new(Size.X.Scale, Size.X.Offset - (NewX - Pos.X.Offset), Size.Y.Scale, Size.Y.Offset)
	end
	return IconImage
end

--// Convenience wrapper: attaches Config.Icon to an element frame //--
local function AddElementIcon(Config, Frame)
	if Config and Config.Icon and Frame then
		local Label = Frame:FindFirstChild("Content", true)
		if Label then
			ApplyElementIcon(Config.Icon, Label.Parent, Label)
		end
	end
end

--// Shared tooltip shown when hovering an element with Config.Tooltip //--
local TooltipFrame
local TooltipTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

local function GetTooltipFrame()
	if not TooltipFrame then
		TooltipFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(40, 40, 40), 0, 4), {
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 100,
			AutomaticSize = Enum.AutomaticSize.XY,
			Parent = Relic
		}), {
			AddThemeObject(SetProps(MakeElement("Label", "", 15), {
				Name = "Text",
				Size = UDim2.new(0, 0, 0, 20),
				AutomaticSize = Enum.AutomaticSize.XY,
				Font = Enum.Font.Ubuntu,
				ZIndex = 101
			}), "Text"),
			MakeElement("Padding", 6, 12, 12, 6)
		}), "Divider")
	end
	return TooltipFrame
end

--// Attaches a hover tooltip to an element frame from its config //--
local function HideTooltip()
	if not TooltipFrame or not TooltipFrame.Visible then return end
	local FadeOut = TweenService:Create(TooltipFrame, TooltipTweenInfo, {BackgroundTransparency = 1})
	TweenService:Create(TooltipFrame.Text, TooltipTweenInfo, {TextTransparency = 1}):Play()
	FadeOut.Completed:Once(function()
		-- Only hide once fully transparent; a re-hover cancels this tween
		-- mid-flight and the transparency check keeps the tooltip visible.
		if TooltipFrame and TooltipFrame.Visible and TooltipFrame.BackgroundTransparency >= 1 then
			TooltipFrame.Visible = false
		end
	end)
	FadeOut:Play()
end

local function ApplyTooltip(Config, Frame)
	local Tip = type(Config) == "table" and Config.Tooltip
	if not Tip or Tip == "" or not Frame then return end
	Tip = tostring(Tip)
	AddConnection(Frame.MouseEnter, function()
		local TipFrame = GetTooltipFrame()
		TipFrame.Text.Text = Tip
		TipFrame.Visible = true
		-- Place the tooltip above the element (or below when it would
		-- run off the top of the screen) and clamp it to the viewport.
		local Cam = workspace.CurrentCamera
		local Viewport = Cam and Cam.ViewportSize or Vector2.new(1920, 1080)
		local Pos = Frame.AbsolutePosition
		local Size = TipFrame.AbsoluteSize
		local X = math.clamp(Pos.X, 8, math.max(8, Viewport.X - Size.X - 8))
		local Y = Pos.Y - Size.Y - 6
		if Y < 8 then
			Y = Pos.Y + Frame.AbsoluteSize.Y + 6
		end
		TipFrame.Position = UDim2.new(0, X, 0, Y)
		-- Exponential fade-in
		TipFrame.BackgroundTransparency = 1
		TipFrame.Text.TextTransparency = 1
		TweenService:Create(TipFrame, TooltipTweenInfo, {BackgroundTransparency = 0.1}):Play()
		TweenService:Create(TipFrame.Text, TooltipTweenInfo, {TextTransparency = 0}):Play()
	end)
	AddConnection(Frame.MouseLeave, HideTooltip)
	AddConnection(Frame.Destroying, HideTooltip)
end

local FontKeyMap = {
	Gotham = "Font",
	Ubuntu = "Font",
	GothamMedium = "FontMedium",
	GothamSemibold = "FontSemibold",
	GothamBold = "FontBold",
	GothamBlack = "FontBlack"
}

-- Applies optional style overrides (fonts, text scale, stroke thickness)
-- to every object in the GUI. Base values are remembered per object so
-- switching themes back and forth always restores the original look.
local function ApplyThemeStyles(Theme)
	for _, Obj in ipairs(Relic:GetDescendants()) do
		if Obj:IsA("TextLabel") or Obj:IsA("TextButton") or Obj:IsA("TextBox") then
			if Obj:GetAttribute("RelicBaseFont") == nil then
				Obj:SetAttribute("RelicBaseFont", Obj.Font.Name)
				Obj:SetAttribute("RelicBaseTextSize", Obj.TextSize)
			end
			local FontKey = FontKeyMap[Obj:GetAttribute("RelicBaseFont")]
			if FontKey then
				local NewFont = Theme[FontKey] or RelicLib.Themes.Default[FontKey]
				if NewFont then
					Obj.Font = NewFont
				end
			end
			local Scale = Theme.TextScale or RelicLib.Themes.Default.TextScale
			if Scale then
				Obj.TextSize = math.floor(Obj:GetAttribute("RelicBaseTextSize") * Scale + 0.5)
			end
		elseif Obj:IsA("UIStroke") then
			if Obj:GetAttribute("RelicBaseThickness") == nil then
				Obj:SetAttribute("RelicBaseThickness", Obj.Thickness)
			end
			local Thickness = Theme.StrokeThickness or RelicLib.Themes.Default.StrokeThickness
			if Thickness then
				Obj.Thickness = Thickness
			end
		end
	end
end

--// State-aware elements (toggles) register refreshers here so their
--// on/off colors survive theme changes; SetTheme would otherwise paint
--// every toggle box with the active accent color regardless of state //--
local StateRefreshers = {}

local function SetTheme()
	local Theme = RelicLib.Themes[RelicLib.SelectedTheme] or RelicLib.Themes.Default
	for Name, Type in pairs(RelicLib.ThemeObjects) do
		local Value = Theme[Name]
		if Value == nil then
			Value = RelicLib.Themes.Default[Name]
		end
		if Value ~= nil then
			for _, Object in pairs(Type) do
				Object[ReturnProperty(Object)] = Value
			end
		end
	end
	ApplyThemeStyles(Theme)
	for _, Refresh in ipairs(StateRefreshers) do
		pcall(Refresh)
	end
end

local function PackColor(Color)
	return {R = Color.R * 255, G = Color.G * 255, B = Color.B * 255}
end    

local function UnpackColor(Color)
	return Color3.fromRGB(Color.R, Color.G, Color.B)
end

local function LoadCfg(Config)
	local Data = HttpService:JSONDecode(Config)
	table.foreach(Data, function(a,b)
		if RelicLib.Flags[a] then
			task.spawn(function() 
				if RelicLib.Flags[a].Type == "Colorpicker" then
					RelicLib.Flags[a]:Set(UnpackColor(b))
				else
					RelicLib.Flags[a]:Set(b)
				end    
			end)
		else
			warn("Relic Config Loader - Could not find ", a ,b)
		end
	end)
end

local function SaveCfg(Name)
	-- writefile only exists in exploit environments; skip saving when unavailable.
	if not writefile then
		return
	end
	local Data = {}
	for i,v in pairs(RelicLib.Flags) do
		if v.Save then
			if v.Type == "Colorpicker" then
				Data[i] = PackColor(v.Value)
			else
				Data[i] = v.Value
			end
		end	
	end
	writefile(RelicLib.Folder .. "/" .. Name .. ".txt", tostring(HttpService:JSONEncode(Data)))
end

local WhitelistedMouse = {Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2,Enum.UserInputType.MouseButton3}
local BlacklistedKeys = {Enum.KeyCode.Unknown,Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Up,Enum.KeyCode.Left,Enum.KeyCode.Down,Enum.KeyCode.Right,Enum.KeyCode.Slash,Enum.KeyCode.Tab,Enum.KeyCode.Backspace,Enum.KeyCode.Escape}

local function CheckKey(Table, Key)
	for _, v in next, Table do
		if v == Key then
			return true
		end
	end
end

CreateElement("Corner", function(Scale, Offset)
	local Corner = Create("UICorner", {
		CornerRadius = UDim.new(Scale or 0, Offset or 10)
	})
	return Corner
end)

CreateElement("Stroke", function(Color, Thickness)
	local Stroke = Create("UIStroke", {
		Color = Color or Color3.fromRGB(255, 255, 255),
		Thickness = Thickness or 1,
		Transparency = 0.6
	})
	return Stroke
end)

CreateElement("List", function(Scale, Offset)
	local List = Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(Scale or 0, Offset or 0)
	})
	return List
end)

CreateElement("Padding", function(Bottom, Left, Right, Top)
	local Padding = Create("UIPadding", {
		PaddingBottom = UDim.new(0, Bottom or 4),
		PaddingLeft = UDim.new(0, Left or 4),
		PaddingRight = UDim.new(0, Right or 4),
		PaddingTop = UDim.new(0, Top or 4)
	})
	return Padding
end)

CreateElement("TFrame", function()
	local TFrame = Create("Frame", {
		BackgroundTransparency = 1
	})
	return TFrame
end)

CreateElement("Frame", function(Color)
	local Frame = Create("Frame", {
		BackgroundColor3 = Color or Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0
	})
	return Frame
end)

CreateElement("RoundFrame", function(Color, Scale, Offset)
	local Frame = Create("Frame", {
		BackgroundColor3 = Color or Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0
	}, {
		Create("UICorner", {
			CornerRadius = UDim.new(Scale, Offset)
		})
	})
	-- Remember the designed radius so global styles (SetStyle/SetCornerRadius)
	-- can reshape every frame and still restore the originals later
	local Corner = Frame:FindFirstChildOfClass("UICorner")
	if Corner then
		RelicLib.CornerRegistry[Corner] = UDim.new(Scale, Offset)
		-- Active style or theme CornerRadius key overrides pixel-based corners;
		-- fully round (scale 1) frames like dots keep their circle shape
		local StyleRadius = RelicLib.Style.CornerRadius
		if StyleRadius == nil then
			StyleRadius = GetThemeValue("CornerRadius")
		end
		if StyleRadius ~= nil and Scale == 0 then
			Corner.CornerRadius = UDim.new(0, StyleRadius)
		end
	end
	-- Relic sheen: panel-radius frames (the "gui future" panel style) get
	-- the signature thin white stroke washed by a diagonal gradient
	if Offset >= 21 then
		local SheenStroke = Instance.new("UIStroke")
		SheenStroke.Name = "SheenStroke"
		SheenStroke.Color = Color3.fromRGB(255, 255, 255)
		SheenStroke.Thickness = 1.3
		SheenStroke.Transparency = 0.85
		SheenStroke.LineJoinMode = Enum.LineJoinMode.Round
		local SheenGradient = Instance.new("UIGradient")
		SheenGradient.Rotation = 80
		SheenGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(49, 49, 49)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(135, 135, 135)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(49, 49, 49))
		})
		SheenGradient.Parent = SheenStroke
		SheenStroke.Parent = Frame
	end
	return Frame
end)

CreateElement("Button", function()
	local Button = Create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0
	})
	return Button
end)

CreateElement("ScrollFrame", function(Color, Width)
	local ScrollFrame = Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		MidImage = "rbxassetid://7445543667",
		BottomImage = "rbxassetid://7445543667",
		TopImage = "rbxassetid://7445543667",
		ScrollBarImageColor3 = Color,
		BorderSizePixel = 0,
		ScrollBarThickness = Width,
		CanvasSize = UDim2.new(0, 0, 0, 0)
	})
	return ScrollFrame
end)

CreateElement("Image", function(ImageID)
	-- Accept plain Roblox asset ids (numbers or digit strings) as images
	if type(ImageID) == "number" then
		ImageID = "rbxassetid://" .. ImageID
	elseif type(ImageID) == "string" and ImageID:match("^%d+$") then
		ImageID = "rbxassetid://" .. ImageID
	end

	local ImageNew = Create("ImageLabel", {
		Image = ImageID,
		BackgroundTransparency = 1
	})

	if GetIcon(ImageID) ~= nil then
		ImageNew.Image = GetIcon(ImageID)
	end	

	return ImageNew
end)

CreateElement("ImageButton", function(ImageID)
	-- Accept plain Roblox asset ids (numbers or digit strings) as images
	if type(ImageID) == "number" then
		ImageID = "rbxassetid://" .. ImageID
	elseif type(ImageID) == "string" and ImageID:match("^%d+$") then
		ImageID = "rbxassetid://" .. ImageID
	end

	local Image = Create("ImageButton", {
		Image = ImageID,
		BackgroundTransparency = 1
	})
	return Image
end)

CreateElement("Label", function(Text, TextSize, Transparency)
	local Label = Create("TextLabel", {
		Text = Text or "",
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextTransparency = Transparency or 0,
		TextSize = TextSize or 15,
		Font = Enum.Font.Ubuntu,
		RichText = true,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left
	})
	return Label
end)

local NotificationHolder = SetProps(SetChildren(MakeElement("TFrame"), {
	SetProps(MakeElement("List"), {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 5)
	})
}), {
	Position = UDim2.new(1, -25, 1, -25),
	Size = UDim2.new(0, 340, 1, -25),
	AnchorPoint = Vector2.new(1, 1),
	Parent = Relic
})

function RelicLib:MakeNotification(NotificationConfig)
	-- Object handle returned to the caller: :Update/:Close/:SetVariant
	local NotificationObject = {}
	task.spawn(function()
		NotificationConfig.Name = NotificationConfig.Name or "Notification"
		NotificationConfig.Content = NotificationConfig.Content or "Test"
		NotificationConfig.Image = NotificationConfig.Image or "rbxassetid://4384403532"
		NotificationConfig.Time = NotificationConfig.Time or 5

		local NotificationParent = SetProps(MakeElement("TFrame"), {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = NotificationHolder
		})

		local Dismissed = false
		local ProgressTween

		-- GUI2LUA-style flat 340x100 card: bare 20x20 icon, left-aligned
		-- title beside it, wrapped content, and a gradient progress line
		-- along the bottom edge
		local NotificationFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
			Parent = NotificationParent,
			Size = UDim2.new(0, 340, 0, 100),
			Position = UDim2.new(0, 0, 0, 70),
			BackgroundTransparency = 1,
			ClipsDescendants = true
		}), {
			AddThemeObject(MakeElement("Stroke", Color3.fromRGB(93, 93, 93), 1.2), "Stroke"),
			AddThemeObject(SetProps(MakeElement("Image", NotificationConfig.Image), {
				Size = UDim2.new(0, 20, 0, 20),
				Position = UDim2.new(0, 12, 0, 12),
				ImageColor3 = Color3.fromRGB(245, 245, 245),
				Name = "Icon"
			}), "Text"),
			AddThemeObject(SetProps(MakeElement("Label", NotificationConfig.Name, 15), {
				Size = UDim2.new(1, -52, 0, 20),
				Position = UDim2.new(0, 40, 0, 10),
				Font = Enum.Font.Ubuntu,
				Name = "Title",
				TextXAlignment = Enum.TextXAlignment.Left
			}), "Text"),
			AddThemeObject(SetProps(MakeElement("Label", NotificationConfig.Content, 13), {
				Size = UDim2.new(1, -24, 0, 48),
				Position = UDim2.new(0, 12, 0, 40),
				Font = Enum.Font.Ubuntu,
				Name = "Content",
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top
			}), "TextDark"),
			SetChildren(SetProps(MakeElement("TFrame"), {
				Name = "ProgressHolder",
				Position = UDim2.new(0, 6, 1, -8),
				Size = UDim2.new(1, -12, 0, 2),
				ClipsDescendants = true
			}), {
				AddThemeObject(SetChildren(SetProps(MakeElement("Frame"), {
					Name = "Progress",
					Size = UDim2.new(1, 0, 0, 3),
					BorderSizePixel = 0
				}), {
					Create("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(
								0,
								Color3.fromRGB(255,255,255)
							),
							ColorSequenceKeypoint.new(
								1,
								Color3.fromRGB(170,170,170)
							)
						})
					})
				}), "Accent")
			}),
			SetProps(MakeElement("Button"), {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Name = "Dismiss"
			})
		}), "Second")

		-- Capture the detail children up front: if the window is destroyed
		-- before this notification dismisses, the children are removed and
		-- child lookups on the frame would throw.
		local NotificationIcon = NotificationFrame:FindFirstChild("Icon")
		local NotificationTitle = NotificationFrame:FindFirstChild("Title")
		local NotificationContent = NotificationFrame:FindFirstChild("Content")

		local Dismissing = false

		local function Dismiss()
			if Dismissed or Dismissing then
				return
			end

			Dismissed = true
			Dismissing = true

			-- The whole GUI may already have been destroyed by the time the
			-- progress tween completes; there is nothing left to animate.
			if not NotificationFrame.Parent then
				return
			end

			if ProgressTween then
				ProgressTween:Cancel()
			end

			Tween(
				NotificationFrame.ProgressHolder.Progress,
				0.15,
				{
					Size = UDim2.new(0,0,0,3)
				},
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)

			task.wait(0.15)

			Tween(
				NotificationFrame,
				0.35,
				{
					Position = UDim2.new(0,0,0,70),
					BackgroundTransparency = 1
				},
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.In
			)

			-- GUI2LUA-style staged fade-out for the details
			local ExitStroke = NotificationFrame:FindFirstChildOfClass("UIStroke")
			if ExitStroke then
				Tween(ExitStroke, 0.2, {Transparency = 1})
			end
			if NotificationIcon then Tween(NotificationIcon, 0.2, {ImageTransparency = 1}) end
			if NotificationTitle then Tween(NotificationTitle, 0.2, {TextTransparency = 1}) end
			if NotificationContent then Tween(NotificationContent, 0.2, {TextTransparency = 1}) end

			task.wait(0.4)

			NotificationParent:Destroy()
		end

		AddConnection(NotificationFrame.Dismiss.MouseButton1Click, function()
			PlayClickSound()
			Dismiss()
		end)

		-- GUI2LUA-style staged entrance: the frame slides in first, then
		-- the icon, title and content fade in one after another
		NotificationIcon.ImageTransparency = 1
		NotificationTitle.TextTransparency = 1
		NotificationContent.TextTransparency = 1
		local EnterStroke = NotificationFrame:FindFirstChildOfClass("UIStroke")
		if EnterStroke then
			EnterStroke.Transparency = 1
			Tween(EnterStroke, 0.35, {Transparency = 0})
		end

		Tween(NotificationFrame, 0.5, {Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

		task.delay(0.08, function()
			Tween(NotificationIcon, 0.25, {ImageTransparency = 0})
			Tween(NotificationTitle, 0.25, {TextTransparency = 0})
			Tween(NotificationContent, 0.3, {TextTransparency = 0})
		end)
		ProgressTween = Tween(
			NotificationFrame.ProgressHolder.Progress,
			NotificationConfig.Time,
			{
				Size = UDim2.new(0, 0, 0, 3)
			},
			Enum.EasingStyle.Linear
		)

		ProgressTween.Completed:Connect(function()
			if not Dismissed and NotificationFrame.Parent then
				Dismiss()
			end
		end)

		-- Live update API: notif:Update("50%") or a config table
		function NotificationObject:Update(UpdateConfig)
			if type(UpdateConfig) == "string" then
				UpdateConfig = {Content = UpdateConfig}
			end
			if type(UpdateConfig) ~= "table" then return NotificationObject end
			if UpdateConfig.Title and NotificationTitle then
				NotificationTitle.Text = UpdateConfig.Title
			end
			if UpdateConfig.Content and NotificationContent then
				NotificationContent.Text = UpdateConfig.Content
			end
			if UpdateConfig.Image and NotificationIcon then
				NotificationIcon.Image = UpdateConfig.Image
			end
			return NotificationObject
		end

		function NotificationObject:Close()
			Dismiss()
			return NotificationObject
		end

		-- Preset variants tint the notification icon
		local VariantColors = {
			Success = Color3.fromRGB(52, 199, 89),
			Warning = Color3.fromRGB(255, 159, 10),
			Error = Color3.fromRGB(255, 69, 58),
			Info = Color3.fromRGB(10, 132, 255)
		}

		function NotificationObject:SetVariant(Variant)
			local Color = VariantColors[Variant]
			if Color and NotificationIcon then
				NotificationIcon.ImageColor3 = Color
			end
			return NotificationObject
		end

		if NotificationConfig.Variant then
			NotificationObject:SetVariant(NotificationConfig.Variant)
		end
	end)
	return NotificationObject
end    

function RelicLib:Init()
	if RelicLib.SaveCfg then	
		pcall(function()
			if isfile(RelicLib.Folder .. "/" .. game.GameId .. ".txt") then
				LoadCfg(readfile(RelicLib.Folder .. "/" .. game.GameId .. ".txt"))
				RelicLib:MakeNotification({
					Name = "Configuration",
					Content = "Auto-loaded configuration for the game " .. game.GameId .. ".",
					Time = 5
				})
			end
		end)		
	end	
end	

--// Shared element lifecycle controller: the unified element API.
-- Every element gets Hide/Show/ToggleVisible/IsVisible, Enable/Disable/IsEnabled,
-- Destroy, SetName, SetTooltip, SetIcon, metadata (SetTag/SetData) and is
-- registered for RelicLib:Find. All methods return the element for chaining. //--
local function AddLifecycle(Object, Frame, Config)
	local Disabled = false
	local TooltipText = nil
	Config = (type(Config) == "table") and Config or nil

	-- Universal Event System: every element exposes OnChanged, OnHovered,
	-- OnFocused, OnClicked and OnDestroyed signals. Elements that already
	-- carry a Changed signal share it through OnChanged.
	Object.OnHovered = Object.OnHovered or CreateSignal()
	Object.OnFocused = Object.OnFocused or CreateSignal()
	Object.OnClicked = Object.OnClicked or CreateSignal()
	Object.OnDestroyed = Object.OnDestroyed or CreateSignal()
	Object.OnChanged = Object.Changed or CreateSignal()

	-- Track the element so RelicLib:Find can locate it by name
	if Frame then
		local Content = Frame:FindFirstChild("Content", true)
		if Content and Content:IsA("TextLabel") and Content.Text ~= "" then
			Object.Name = Object.Name or Content.Text
		end
	end
	table.insert(RelicLib.ElementRegistry, Object)

	local function SetInteraction(State)
		if not Frame then return end
		for _, Descendant in ipairs(Frame:GetDescendants()) do
			if Descendant:IsA("TextButton") or Descendant:IsA("ImageButton") then
				Descendant.Active = State
			end
		end
	end

	local function SetVisualState(Faded)
		if not Frame then return end
		for _, Descendant in ipairs(Frame:GetDescendants()) do
			if Descendant:IsA("TextLabel") then
				Tween(Descendant, 0.2, {TextTransparency = Faded and 0.5 or 0})
			elseif Descendant:IsA("ImageLabel") then
				Tween(Descendant, 0.2, {ImageTransparency = Faded and 0.5 or 0})
			end
		end
	end

	-- Wire clicks and focus inside the element frame to the event signals,
	-- including controls added after the element is built
	local function WatchDescendant(Descendant)
		if Descendant:IsA("TextButton") or Descendant:IsA("ImageButton") then
			AddConnection(Descendant.MouseButton1Click, function()
				Object.OnClicked:Fire()
			end)
		elseif Descendant:IsA("TextBox") then
			AddConnection(Descendant.Focused, function()
				Object.OnFocused:Fire(true)
			end)
			AddConnection(Descendant.FocusLost, function()
				Object.OnFocused:Fire(false)
			end)
		end
	end

	function Object:Hide()
		if Frame then Frame.Visible = false end
		return Object
	end

	function Object:Show()
		if Frame then Frame.Visible = true end
		return Object
	end

	function Object:ToggleVisible()
		if Frame then Frame.Visible = not Frame.Visible end
		return Object
	end

	function Object:IsVisible()
		return Frame == nil or Frame.Visible == true
	end

	function Object:Enable()
		if not Disabled then return Object end
		Disabled = false
		SetInteraction(true)
		SetVisualState(false)
		RelicLib:Fire("ElementEnabled", Object.Name)
		return Object
	end

	function Object:Disable()
		if Disabled then return Object end
		Disabled = true
		SetInteraction(false)
		SetVisualState(true)
		RelicLib:Fire("ElementDisabled", Object.Name)
		return Object
	end

	function Object:IsEnabled()
		return not Disabled
	end

	function Object:Destroy()
		Object.OnDestroyed:Fire()
		if Frame then Frame.Parent = nil end
		local Index = table.find(RelicLib.ElementRegistry, Object)
		if Index then
			table.remove(RelicLib.ElementRegistry, Index)
		end
		return Object
	end

	function Object:SetName(NewName)
		if not Frame then return Object end
		-- Paragraph keeps its heading in "Title"; other elements use "Content"
		local Content = Frame:FindFirstChild("Title")
		if not Content then Content = Frame:FindFirstChild("Content") end
		if not Content and Frame:FindFirstChild("F") then
			Content = Frame.F:FindFirstChild("Content")
		end
		if Content then Content.Text = NewName end
		Object.Name = NewName
		return Object
	end

	function Object:Get()
		return Object.Value
	end

	function Object:SetTooltip(Text)
		TooltipText = tostring(Text or "")
		return Object
	end

	function Object:GetTooltip()
		return TooltipText
	end

	function Object:SetIcon(Icon)
		if not Frame or not Icon then return Object end
		local Existing = Frame:FindFirstChild("ElementIcon")
		if Existing then Existing.Parent = nil end
		local Label = Frame:FindFirstChild("Content", true)
		if Label then
			ApplyElementIcon(Icon, Label.Parent, Label)
		end
		return Object
	end

	function Object:GetIcon()
		local Existing = Frame and Frame:FindFirstChild("ElementIcon")
		return Existing and Existing.Image or nil
	end

	function Object:SetTag(Tag)
		Object.Tag = Tag
		return Object
	end

	function Object:GetTag()
		return Object.Tag
	end

	function Object:SetData(Data)
		Object.Data = Data
		return Object
	end

	function Object:GetData()
		return Object.Data
	end

	-- Runtime API (Universal Element Standard): SetTitle/SetDesc/SetColor/
	-- SetVisible/SetLocked/SetValue are available on every element.
	function Object:SetTitle(Title)
		return Object:SetName(Title)
	end

	function Object:SetDesc(Desc)
		local Text = tostring(Desc or "")
		Object.Desc = Text
		if not Frame then return Object end
		local DescLabel = Frame:FindFirstChild("Desc", true)
		if Text == "" then
			if DescLabel then DescLabel.Text = Text end
			return Object
		end
		local OldHeight = DescLabel and DescLabel.Size.Y.Offset or 0
		if not DescLabel then
			DescLabel = AddThemeObject(SetProps(MakeElement("Label", "", 13), {
				Size = UDim2.new(1, -24, 0, 14),
				Position = UDim2.new(0, 12, 1, -17),
				Font = Enum.Font.Ubuntu,
				Name = "Desc",
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left
			}), "TextDark")
			DescLabel.Parent = Frame
		end
		DescLabel.Text = Text
		local NewHeight = math.max(14, DescLabel.TextBounds.Y)
		if NewHeight ~= OldHeight then
			Frame.Size = Frame.Size + UDim2.new(0, 0, 0, NewHeight - OldHeight + (OldHeight == 0 and 3 or 0))
		end
		DescLabel.Size = UDim2.new(1, -24, 0, NewHeight)
		DescLabel.Position = UDim2.new(0, 12, 1, -(NewHeight + 3))
		return Object
	end

	function Object:SetColor(Color)
		Object.Color = Color
		if Frame then
			local Icon = Frame:FindFirstChild("ElementIcon", true)
			if Icon then Icon.ImageColor3 = Color end
		end
		return Object
	end

	function Object:SetVisible(State)
		if State == nil then
			State = not Object:IsVisible()
		end
		if Frame then Frame.Visible = State end
		return Object
	end

	function Object:SetLocked(State, LockedTitle)
		if State == nil then
			State = Object:IsEnabled()
		end
		if LockedTitle then
			Object:SetTooltip(LockedTitle)
		end
		if State then
			Object:Disable()
		else
			Object:Enable()
		end
		return Object
	end

	function Object:SetValue(Value)
		if Object.Set then
			Object:Set(Value)
		else
			Object.Value = Value
		end
		if Object.OnChanged ~= Object.Changed then
			Object.OnChanged:Fire(Value)
		end
		return Object
	end

	-- Hover tooltip driven by the current SetTooltip value
	if Frame then
		AddConnection(Frame.MouseEnter, function()
			Object.OnHovered:Fire(true)
			if TooltipText and TooltipText ~= "" and not Disabled then
				local TipFrame = GetTooltipFrame()
				TipFrame.Text.Text = TooltipText
				TipFrame.Visible = true
				local Cam = workspace.CurrentCamera
				local Viewport = Cam and Cam.ViewportSize or Vector2.new(1920, 1080)
				local Pos = Frame.AbsolutePosition
				local Size = TipFrame.AbsoluteSize
				local X = math.clamp(Pos.X, 8, math.max(8, Viewport.X - Size.X - 8))
				local Y = Pos.Y - Size.Y - 6
				if Y < 8 then
					Y = Pos.Y + Frame.AbsoluteSize.Y + 6
				end
				TipFrame.Position = UDim2.new(0, X, 0, Y)
				TipFrame.BackgroundTransparency = 1
				TipFrame.Text.TextTransparency = 1
				TweenService:Create(TipFrame, TooltipTweenInfo, {BackgroundTransparency = 0.1}):Play()
				TweenService:Create(TipFrame.Text, TooltipTweenInfo, {TextTransparency = 0}):Play()
			end
		end)
		AddConnection(Frame.MouseLeave, function()
			Object.OnHovered:Fire(false)
			HideTooltip()
		end)
		for _, Descendant in ipairs(Frame:GetDescendants()) do
			WatchDescendant(Descendant)
		end
		AddConnection(Frame.DescendantAdded, WatchDescendant)
	end

	-- Universal Element Standard config: Title, Desc, Color, IconColor,
	-- Visible, Locked, LockedTitle, Flag and Border apply to every element.
	if Config then
		if Config.Flag ~= nil then Object.Flag = Config.Flag end
		if Config.Title ~= nil then Object:SetTitle(Config.Title) end
		if Config.Desc ~= nil then Object:SetDesc(Config.Desc) end
		if Config.Color ~= nil then Object:SetColor(Config.Color) end
		if Config.Visible == false then Object:Hide() end
		if Config.Locked == true then Object:SetLocked(true, Config.LockedTitle) end
		if Config.Border == true and Frame then
			AddThemeObject(MakeElement("Stroke"), "Stroke").Parent = Frame
		end
		if Config.IconColor ~= nil and Frame then
			local Icon = Frame:FindFirstChild("ElementIcon", true)
			if Icon then Icon.ImageColor3 = Config.IconColor end
		end
	end

	return Object
end

--// Custom reusable components: RegisterComponent("PlayerCard", Function)
-- makes Tab:AddPlayerCard(...) work on tabs and sections //--
function RelicLib:RegisterComponent(Name, Function)
	if type(Name) ~= "string" or Name == "" or type(Function) ~= "function" then
		return false
	end
	RelicLib.Components["Add" .. Name] = Function
	RelicLib:Fire("ComponentRegistered", Name)
	return true
end

function RelicLib:UnregisterComponent(Name)
	if type(Name) ~= "string" or Name == "" then
		return false
	end
	RelicLib.Components["Add" .. Name] = nil
	return true
end

--// Falls back to registered components for unknown Add* methods on
-- tab and section element containers //--
local function EnableComponentLookup(ElementFunction)
	return setmetatable(ElementFunction, {
		__index = function(_, Key)
			local Component = RelicLib.Components[Key]
			if Component then
				return function(_, ...)
					return Component(ElementFunction, ...)
				end
			end
			return nil
		end
	})
end

--// Global styling: reshape every rounded frame at once //--
local function ApplyCornerRadius(Radius)
	for Corner, Original in pairs(RelicLib.CornerRegistry) do
		if Corner.Parent and Original.X.Scale == 0 then
			Corner.CornerRadius = UDim.new(0, Radius)
		end
	end
end

local function RestoreCorners()
	for Corner, Original in pairs(RelicLib.CornerRegistry) do
		if Corner.Parent and Original.X.Scale == 0 then
			Corner.CornerRadius = Original
		end
	end
end

function RelicLib:SetStyle(StyleName)
	if StyleName == "Square" then
		RelicLib.Style.CornerRadius = 0
		ApplyCornerRadius(0)
	elseif StyleName == "Casual" then
		RelicLib.Style.CornerRadius = 12
		ApplyCornerRadius(12)
	elseif StyleName == "Rounded" then
		RelicLib.Style.CornerRadius = nil
		RestoreCorners()
	else
		return false
	end
	RelicLib.Style.Name = StyleName
	RelicLib:Fire("StyleChanged", StyleName)
	return true
end

function RelicLib:SetCornerRadius(Radius)
	Radius = math.clamp(tonumber(Radius) or 0, 0, 20)
	RelicLib.Style.CornerRadius = Radius
	ApplyCornerRadius(Radius)
	RelicLib:Fire("StyleChanged", "Custom")
	return true
end

function RelicLib:MakeWindow(WindowConfig)
	local FirstTab = true
	local Minimized = false
	local Loaded = false
	local UIHidden = false

	WindowConfig = WindowConfig or {}
	WindowConfig.Name = WindowConfig.Name or "Relic"
	WindowConfig.ConfigFolder = WindowConfig.ConfigFolder or WindowConfig.Name
	WindowConfig.SaveConfig = WindowConfig.SaveConfig or false
	WindowConfig.HidePremium = WindowConfig.HidePremium or false
	if WindowConfig.IntroEnabled == nil then
		WindowConfig.IntroEnabled = true
	end
	WindowConfig.IntroText = WindowConfig.IntroText or "Relic"
	WindowConfig.CloseCallback = WindowConfig.CloseCallback or function() end
	WindowConfig.ShowIcon = WindowConfig.ShowIcon or false
	WindowConfig.Icon = WindowConfig.Icon or "rbxassetid://101208360819397"
	WindowConfig.IntroIcon = WindowConfig.IntroIcon or "rbxassetid://101208360819397"
	--// Keybind that toggles the whole interface open/closed. Accepts an
	-- Enum.KeyCode (e.g. Enum.KeyCode.K) or a key name string (e.g. "K") //--
	if typeof(WindowConfig.ToggleKeybind) == "string" then
		WindowConfig.ToggleKeybind = Enum.KeyCode[WindowConfig.ToggleKeybind]
	end
	WindowConfig.ToggleKeybind = WindowConfig.ToggleKeybind or Enum.KeyCode.RightShift
	RelicLib.Folder = WindowConfig.ConfigFolder
	RelicLib.SaveCfg = WindowConfig.SaveConfig

	if WindowConfig.SaveConfig then
		-- isfolder/makefolder only exist in exploit environments;
		-- guard so the window still builds when they are unavailable.
		if isfolder and makefolder and not isfolder(WindowConfig.ConfigFolder) then
			makefolder(WindowConfig.ConfigFolder)
		end	
	end

	local TabHolder = AddThemeObject(SetChildren(SetProps(MakeElement("ScrollFrame", Color3.fromRGB(255, 255, 255), 4), {
		Size = UDim2.new(1, -12, 1, -58),
		Position = UDim2.new(0, 6, 0, 48)
	}), {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 4),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}), "Divider")

	AddConnection(TabHolder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		TabHolder.CanvasSize = UDim2.new(0, 0, 0, TabHolder.UIListLayout.AbsoluteContentSize.Y + 16)
	end)

	--// Circular window controls: standalone round buttons with a hover
	-- fill, replacing the segmented three-button block //--
	local function MakeControlButton(IconId, Offset)
		local Button = SetChildren(SetProps(MakeElement("Button"), {
			Size = UDim2.new(0, 28, 0, 28),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, Offset, 0.5, 0)
		}), {
			AddThemeObject(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 1, 0), {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Name = "Circle"
			}), "Second"),
			AddThemeObject(SetProps(MakeElement("Image", IconId), {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 14, 0, 14),
				Name = "Ico"
			}), "Text")
		})
		AddConnection(Button.MouseEnter, function()
			TweenService:Create(Button.Circle, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
		end)
		AddConnection(Button.MouseLeave, function()
			TweenService:Create(Button.Circle, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
		end)
		return Button
	end

	local CloseBtn = MakeControlButton("rbxassetid://7072725342", -14)
	local MinimizeBtn = MakeControlButton("rbxassetid://7072719338", -50)

	--// Settings (gear) button: opens the built-in settings page //--
	local SettingsBtn = MakeControlButton("rbxassetid://7059346373", -86)
	local DragPoint = SetProps(MakeElement("TFrame"), {
		Size = UDim2.new(1, 0, 0, 50)
	})

	--// Tab sidebar: a vertical pill on the left holding the icon tab
	-- buttons, matching the "gui future" layout //--
	local WindowStuff = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
		Size = UDim2.new(0, 148, 1, -70),
		Position = UDim2.new(0, 10, 0, 60)
	}), {
		TabHolder
	}), "Second")

	--// Content panel: the big rounded panel on the right of the sidebar
	-- that holds the active tab's elements //--
	local ContentPanel = AddThemeObject(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
		Size = UDim2.new(1, -178, 1, -70),
		Position = UDim2.new(0, 168, 0, 60),
		Name = "ContentPanel"
	}), "Main")

	local TitleStartX = WindowConfig.ShowIcon and 44 or 16
	local WindowName = AddThemeObject(SetProps(MakeElement("Label", WindowConfig.Name, 14), {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(1, -(TitleStartX + 130), 0, 30),
		Position = UDim2.new(0, TitleStartX, 0.5, 0),
		Font = Enum.Font.Ubuntu,
		TextSize = 24,
		TextTruncate = Enum.TextTruncate.AtEnd
	}), "Text")
	local WindowTopBarLine = AddThemeObject(SetProps(MakeElement("Frame"), {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1)
	}), "Stroke")

	local MainWindow = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 11), {
		Parent = Relic,
		Position = UDim2.new(0.5, -404, 0.5, -204),
		Size = UDim2.new(0, 808, 0, 408),
		ClipsDescendants = true
	}), {
		--SetProps(MakeElement("Image", "rbxassetid://3523728077"), {
		--	AnchorPoint = Vector2.new(0.5, 0.5),
		--	Position = UDim2.new(0.5, 0, 0.5, 0),
		--	Size = UDim2.new(1, 80, 1, 320),
		--	ImageColor3 = Color3.fromRGB(33, 33, 33),
		--	ImageTransparency = 0.7
		--}),
		--// Title bar: big icon + title on the left, search and round
		-- window controls on the right //--
		SetChildren(SetProps(MakeElement("TFrame"), {
			Size = UDim2.new(1, 0, 0, 50),
			Name = "TopBar"
		}), {
			WindowName,
			WindowTopBarLine,
			SettingsBtn,
			MinimizeBtn,
			CloseBtn
		}),
		DragPoint,
		WindowStuff,
		ContentPanel
	}), "Main")

	--// Relic sheen: gradient border taken from the "gui future" design —
	-- a thin white stroke washed by a diagonal dark/light/dark gradient //--
	local SheenStroke = Instance.new("UIStroke")
	SheenStroke.Name = "SheenStroke"
	SheenStroke.Color = Color3.fromRGB(255, 255, 255)
	SheenStroke.Thickness = 1.3
	SheenStroke.Transparency = 0.85
	SheenStroke.LineJoinMode = Enum.LineJoinMode.Round
	SheenStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	local SheenGradient = Instance.new("UIGradient")
	SheenGradient.Rotation = 80
	SheenGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(49, 49, 49)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(135, 135, 135)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(49, 49, 49))
	})
	SheenGradient.Parent = SheenStroke
	SheenStroke.Parent = MainWindow

	if WindowConfig.ShowIcon then
		local WindowIcon = AddThemeObject(SetProps(MakeElement("Image", WindowConfig.Icon), {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.new(0, 24, 0, 24),
			Position = UDim2.new(0, 10, 0.5, 0),
			Name = "WindowIcon"
		}), "Text")
		WindowIcon.Parent = MainWindow.TopBar
	end	
	AddDraggingFunctionality(DragPoint, MainWindow)

	-- Re-clamp the window whenever the screen size changes so a resolution
	-- or device change can never leave the window outside the screen
	AddConnection(Relic:GetPropertyChangedSignal("AbsoluteSize"), function()
		if RelicLib.KeepWindowOnScreen and not UIHidden then
			ClampFrameToParent(MainWindow)
		end
	end)

	--// Search bar: filters elements in every tab by name //--
	local SearchBox = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
		Size = UDim2.new(1, -16, 0, 30),
		Position = UDim2.new(0, 8, 0, 8),
		Name = "SearchFrame"
	}), {
		AddThemeObject(MakeElement("Stroke"), "Stroke"),
		AddThemeObject(Create("TextBox", {
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.new(0, 8, 0, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = Color3.fromRGB(120, 120, 130),
			Font = Enum.Font.Ubuntu,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Name = "Box"
		}), "Text")
	}), "Main")	SearchBox.Parent = WindowStuff

	local function GetElementText(Element)
		local Content = Element:FindFirstChild("Content")
		if Content and Content:IsA("TextLabel") then
			return Content.Text
		end
		for _, Child in Element:GetChildren() do
			if Child:IsA("TextLabel") then
				return Child.Text
			end
		end
		return Element.Name
	end

	--// Tab switching animation and tab search mapping //--
	local TabContainerMap = {}
	local FadeOriginals = setmetatable({}, {__mode = "k"})
	local FadingElements = setmetatable({}, {__mode = "k"})
	local SelectToken = 0

	local function GetTabElements(TabContainer)
		local Elements = {}
		for _, Child in TabContainer:GetChildren() do
			if Child:IsA("GuiObject") and Child.Name ~= "UIListLayout" and Child.Name ~= "UIPadding" then
				table.insert(Elements, Child)
			end
		end
		return Elements
	end

	local function GetFadeTargets(Element)
		local Targets = {Element}
		for _, Descendant in Element:GetDescendants() do
			if Descendant:IsA("GuiObject") or Descendant:IsA("UIStroke") then
				table.insert(Targets, Descendant)
			end
		end
		return Targets
	end

	local function RememberOriginals(Object)
		local Originals = FadeOriginals[Object]
		if not Originals then
			Originals = {}
			if Object:IsA("UIStroke") then
				Originals.StrokeTransparency = Object.Transparency
			else
				Originals.BackgroundTransparency = Object.BackgroundTransparency
				if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
					Originals.TextTransparency = Object.TextTransparency
				end
				if Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
					Originals.ImageTransparency = Object.ImageTransparency
				end
			end
			FadeOriginals[Object] = Originals
		end
		return Originals
	end

	-- Refreshes the saved values of an element while it is in its real state,
	-- so things like the toggle stroke (which changes when toggled) restore correctly
	local function CaptureOriginals(Element)
		for _, Object in GetFadeTargets(Element) do
			local Originals = RememberOriginals(Object)
			if Object:IsA("UIStroke") then
				Originals.StrokeTransparency = Object.Transparency
			else
				Originals.BackgroundTransparency = Object.BackgroundTransparency
				Originals.TextTransparency = (Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox")) and Object.TextTransparency or nil
				Originals.ImageTransparency = (Object:IsA("ImageLabel") or Object:IsA("ImageButton")) and Object.ImageTransparency or nil
			end
		end
	end

	local function FadeTabElement(Element, Hiding, Duration)
		for _, Object in GetFadeTargets(Element) do
			local Originals = RememberOriginals(Object)
			local Props = {}
			if Originals.StrokeTransparency ~= nil then
				Props.Transparency = Hiding and 1 or Originals.StrokeTransparency
			else
				Props.BackgroundTransparency = Hiding and 1 or Originals.BackgroundTransparency
				if Originals.TextTransparency ~= nil then
					Props.TextTransparency = Hiding and 1 or Originals.TextTransparency
				end
				if Originals.ImageTransparency ~= nil then
					Props.ImageTransparency = Hiding and 1 or Originals.ImageTransparency
				end
			end
			Tween(Object, Duration, Props, Enum.EasingStyle.Quint)
		end
	end

	local function RestoreElement(Element)
		for _, Object in GetFadeTargets(Element) do
			local Originals = FadeOriginals[Object]
			if Originals then
				if Originals.StrokeTransparency ~= nil then
					Object.Transparency = Originals.StrokeTransparency
				else
					Object.BackgroundTransparency = Originals.BackgroundTransparency
					if Originals.TextTransparency ~= nil then
						Object.TextTransparency = Originals.TextTransparency
					end
					if Originals.ImageTransparency ~= nil then
						Object.ImageTransparency = Originals.ImageTransparency
					end
				end
			end
		end
	end

	local function SetTabElementHidden(Element, Hidden)
		if not Hidden then
			RestoreElement(Element)
			return
		end
		for _, Object in GetFadeTargets(Element) do
			local Originals = RememberOriginals(Object)
			if Originals.StrokeTransparency ~= nil then
				Object.Transparency = 1
			else
				Object.BackgroundTransparency = 1
				if Originals.TextTransparency ~= nil then
					Object.TextTransparency = 1
				end
				if Originals.ImageTransparency ~= nil then
					Object.ImageTransparency = 1
				end
			end
		end
	end

	local function AnimateTabSwitch(NewContainer)
		SelectToken = SelectToken + 1
		local Token = SelectToken
		local Stagger = 0.045
		-- Each element used to fade for 0.22s; trimmed to 0.02s so every
		-- element comes in 0.2s faster than before
		local FadeTime = 0.02
		local BasePosition = UDim2.new(0, 10, 0, 10)

		-- A previous switch may still be mid-animation. Snap every element back
		-- to its real values first so nothing stays stuck faded (this is what
		-- used to break the toggle knob when switching quickly).
		for Element in pairs(FadingElements) do
			RestoreElement(Element)
		end
		table.clear(FadingElements)
		-- Snap containers back onto the base position so an interrupted
		-- slide never leaves a tab stuck offset
		for _, ItemContainer in next, ContentPanel:GetChildren() do
			if ItemContainer.Name == "ItemContainer" then
				ItemContainer.Position = BasePosition
			end
		end

		local OldContainers = {}
		for _, ItemContainer in next, ContentPanel:GetChildren() do
			if ItemContainer.Name == "ItemContainer" and ItemContainer.Visible and ItemContainer ~= NewContainer then
				table.insert(OldContainers, ItemContainer)
			end
		end
		if #OldContainers == 0 and NewContainer.Visible then
			return
		end

		-- Going to an empty tab still animates: the old tab's elements
		-- stagger-fade out via the normal path below, which is the visible
		-- part of the transition (the empty container itself has nothing
		-- to show, so there's nothing to fast-path)

		task.spawn(function()
			local OldElements = {}
			for _, OldContainer in OldContainers do
				for _, Element in GetTabElements(OldContainer) do
					table.insert(OldElements, Element)
				end
			end

			-- The old elements are at their real values right now, so save them
			for _, Element in OldElements do
				CaptureOriginals(Element)
				FadingElements[Element] = true
			end

			-- The old tab drifts upward while its elements stagger-fade,
			-- so it reads as sliding away rather than blinking out
			local OutDuration = (#OldElements > 0 and (#OldElements - 1) or 0) * Stagger + FadeTime
			for _, OldContainer in OldContainers do
				Tween(OldContainer, OutDuration, {Position = BasePosition - UDim2.new(0, 0, 0, 12)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
			for Index, Element in OldElements do
				task.delay((Index - 1) * Stagger, function()
					if Token == SelectToken then
						FadeTabElement(Element, true, FadeTime)
					end
				end)
			end
			task.wait(OutDuration + 0.03)
			if Token ~= SelectToken then return end
			for _, OldContainer in OldContainers do
				OldContainer.Visible = false
				OldContainer.Position = BasePosition
			end
			for _, Element in OldElements do
				RestoreElement(Element)
				FadingElements[Element] = nil
			end

			local NewElements = GetTabElements(NewContainer)
			for _, Element in NewElements do
				CaptureOriginals(Element)
				FadingElements[Element] = true
				SetTabElementHidden(Element, true)
			end
			-- The new tab starts slightly low and slides up into place
			-- while its elements stagger in
			NewContainer.Position = BasePosition + UDim2.new(0, 0, 0, 14)
			NewContainer.Visible = true
			local InDuration = (#NewElements > 0 and (#NewElements - 1) or 0) * Stagger + FadeTime
			Tween(NewContainer, InDuration, {Position = BasePosition}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			for Index, Element in NewElements do
				task.delay((Index - 1) * Stagger, function()
					if Token == SelectToken then
						FadeTabElement(Element, false, FadeTime)
					end
				end)
			end
			task.delay(InDuration + 0.05, function()
				if Token == SelectToken then
					NewContainer.Position = BasePosition
					for _, Element in NewElements do
						FadingElements[Element] = nil
					end
				end
			end)
		end)
	end

	local function ApplySearch(Query)
		for _, ItemContainer in ContentPanel:GetChildren() do
			if ItemContainer.Name == "ItemContainer" then
				for _, Element in ItemContainer:GetChildren() do
					if Element:IsA("GuiObject") and Element.Name ~= "UIListLayout" and Element.Name ~= "UIPadding" then
						local Holder = Element:FindFirstChild("Holder")
						if Holder then
							-- Section: match by its own title, otherwise show it only if a child matches
							Element.Visible = Query == "" or string.find(string.lower(GetElementText(Element)), Query, 1, true) ~= nil
							if not Element.Visible then
								for _, Child in Holder:GetChildren() do
									if Child:IsA("GuiObject") and Child.Name ~= "UIListLayout" and string.find(string.lower(GetElementText(Child)), Query, 1, true) then
										Element.Visible = true
										break
									end
								end
							end
							for _, Child in Holder:GetChildren() do
								if Child:IsA("GuiObject") and Child.Name ~= "UIListLayout" then
									Child.Visible = Query == "" or string.find(string.lower(GetElementText(Child)), Query, 1, true) ~= nil
								end
							end
						else
							Element.Visible = Query == "" or string.find(string.lower(GetElementText(Element)), Query, 1, true) ~= nil
						end
					end
				end
			end
			end
			--// Hide tab buttons whose tab has no matching content (hidden tabs stay hidden) //--
			for _, Tab in next, TabHolder:GetChildren() do
				if Tab:IsA("TextButton") and not Tab:GetAttribute("HiddenTab") then
					local TabMatches = Query == "" or string.find(string.lower(Tab.Title.Text), Query, 1, true) ~= nil
					if not TabMatches then
						local TabContainer = TabContainerMap[Tab]
						if TabContainer then
							for _, Element in TabContainer:GetChildren() do
								if Element:IsA("GuiObject") and Element.Name ~= "UIListLayout" and Element.Name ~= "UIPadding" and Element.Visible then
									TabMatches = true
									break
								end
							end
						end
					end
					Tab.Visible = TabMatches
				end
			end
	end

	AddConnection(SearchBox.Box:GetPropertyChangedSignal("Text"), function()
		ApplySearch(string.lower(SearchBox.Box.Text))
	end)

	--// Window resizing: corner grip inside the bottom-right corner //--
	local ResizeHandle = SetProps(MakeElement("Button"), {
		Size = UDim2.new(0, 16, 0, 16),
		BackgroundTransparency = 1,
		Name = "ResizeHandle",
		ZIndex = 100,
		Parent = Relic
	})

	-- Resize corner dots: three small circles along the diagonal
	local ResizeDots = {}
	for Dot = 1, 3 do
		local DotFrame = AddThemeObject(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 1, 0), {
			Size = UDim2.new(0, 3, 0, 3),
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -(Dot - 1) * 4, 1, -(3 - Dot) * 4),
			ZIndex = 100,
			Name = "Dot" .. Dot,
			Parent = ResizeHandle
		}), "TextDark")
		table.insert(ResizeDots, DotFrame)
	end

	-- Keep the handle glued to the window's corner as it moves/resizes
	local function UpdateResizeHandle()
		local Pos, Size = MainWindow.Position, MainWindow.Size
		ResizeHandle.Position = UDim2.new(Pos.X.Scale, Pos.X.Offset + Size.X.Offset - 17, Pos.Y.Scale, Pos.Y.Offset + Size.Y.Offset - 17)
	end
	UpdateResizeHandle()
	AddConnection(MainWindow:GetPropertyChangedSignal("Size"), UpdateResizeHandle)
	AddConnection(MainWindow:GetPropertyChangedSignal("Position"), UpdateResizeHandle)

	-- Presets matching the slider knob: idle is opaque, hover is 0.24,
	-- held is 0.48
	local function SetResizeState(State)
		local Transparency = 0
		if State == "Hover" then
			Transparency = 0.24
		elseif State == "Held" then
			Transparency = 0.48
		end
		for _, DotFrame in ipairs(ResizeDots) do
			TweenService:Create(DotFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = Transparency}):Play()
		end
	end

	local Resizing = false
	local ResizeStartPos, ResizeStartSize
	AddConnection(ResizeHandle.MouseEnter, function()
		if not Resizing then
			SetResizeState("Hover")
		end
	end)
	AddConnection(ResizeHandle.MouseLeave, function()
		if not Resizing then
			SetResizeState("Idle")
		end
	end)
	AddConnection(ResizeHandle.InputBegan, function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Minimized then
			Resizing = true
			SetResizeState("Held")
			ResizeStartPos = Input.Position
			ResizeStartSize = MainWindow.Size
			Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					Resizing = false
					SetResizeState("Hover")
				end
			end)
		elseif Input.UserInputType == Enum.UserInputType.MouseButton2 and not Minimized then
			-- Right-click resets the window to its default size
			Resizing = false
			SetResizeState("Hover")
			Tween(MainWindow, 0.25, {Size = UDim2.new(0, 615, 0, 344)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			RelicLib:Fire("WindowReset")
		end
	end)
	AddConnection(UserInputService.InputChanged, function(Input)
		if Resizing and Input.UserInputType == Enum.UserInputType.MouseMovement then
			local Delta = Input.Position - ResizeStartPos
			local NewX = math.clamp(ResizeStartSize.X.Offset + Delta.X, 480, 1000)
			local NewY = math.clamp(ResizeStartSize.Y.Offset + Delta.Y, 220, 800)
			Tween(MainWindow, 0.05, {Size = UDim2.new(0, NewX, 0, NewY)}, Enum.EasingStyle.Linear)
			if RelicLib.KeepWindowOnScreen then
				ClampFrameToParent(MainWindow)
			end
		end
	end)

	local SavedSize = UDim2.new(0, 615, 0, 344)
	local MinimizeSavedSize = UDim2.new(0, 615, 0, 344)

	local function HideUI()
		if UIHidden then return end
		UIHidden = true
		SavedSize = MainWindow.Size
		ResizeHandle.Visible = false
		MainWindow.ClipsDescendants = true
		-- Two-stage close: fold the content away leaving the title bar,
		-- then slide the bar shut
		local FoldTween = Tween(MainWindow, 0.3, {Size = UDim2.new(0, SavedSize.X.Offset, 0, 50)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		FoldTween.Completed:Connect(function()
			local ShutTween = Tween(MainWindow, 0.28, {Size = UDim2.new(0, 0, 0, 50)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			ShutTween.Completed:Connect(function()
				MainWindow.Visible = false
				MainWindow.Size = SavedSize
				MainWindow.ClipsDescendants = false
			end)
		end)
		RelicLib:MakeNotification({
			Name = "Interface Hidden",
			Content = "Tap " .. WindowConfig.ToggleKeybind.Name .. " to reopen the interface",
			Time = 5
		})
		WindowConfig.CloseCallback()
	end

	local function ShowUI()
		if not UIHidden then return end
		UIHidden = false
		ResizeHandle.Visible = not Minimized
		MainWindow.Visible = true
		MainWindow.ClipsDescendants = true
		MainWindow.Size = UDim2.new(0, SavedSize.X.Offset, 0, 0)
		local ShowTween = Tween(MainWindow, 0.45, {Size = SavedSize}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		ShowTween.Completed:Connect(function()
			MainWindow.ClipsDescendants = false
			if RelicLib.KeepWindowOnScreen then
				ClampFrameToParent(MainWindow)
			end
		end)
	end

	AddConnection(CloseBtn.MouseButton1Up, HideUI)

	--// Toggle keybind: hides the interface when open, shows it when hidden //--
	AddConnection(UserInputService.InputBegan, function(Input)
		if Input.KeyCode == WindowConfig.ToggleKeybind then
			if UIHidden then
				ShowUI()
			else
				HideUI()
			end
		end
	end)

	AddConnection(MinimizeBtn.MouseButton1Up, function()
		if Minimized then
			TweenService:Create(MainWindow, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = MinimizeSavedSize}):Play()
			MinimizeBtn.Ico.Image = "rbxassetid://7072719338"
			task.wait(0.02)
			MainWindow.ClipsDescendants = false
			WindowStuff.Visible = true
			ContentPanel.Visible = true
			WindowTopBarLine.Visible = true
			SearchBox.Visible = true
			ResizeHandle.Visible = true
			if RelicLib.KeepWindowOnScreen then
				ClampFrameToParent(MainWindow)
				task.delay(0.5, function()
					ClampFrameToParent(MainWindow)
				end)
			end
		else
			MinimizeSavedSize = MainWindow.Size
			MainWindow.ClipsDescendants = true
			WindowTopBarLine.Visible = false
			SearchBox.Visible = false
			MinimizeBtn.Ico.Image = "rbxassetid://7072720870"
			ResizeHandle.Visible = false

			TweenService:Create(MainWindow, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, WindowName.TextBounds.X + 210, 0, 50)}):Play()
			task.wait(0.1)
			WindowStuff.Visible = false	
			ContentPanel.Visible = false
		end
		Minimized = not Minimized    
	end)

	local function LoadSequence()
		MainWindow.Visible = false
		local LoadSequenceLogo = SetProps(MakeElement("Image", WindowConfig.IntroIcon), {
			Parent = Relic,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.4, 0),
			Size = UDim2.new(0, 28, 0, 28),
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = 1
		})

		local LoadSequenceText = SetProps(MakeElement("Label", WindowConfig.IntroText, 14), {
			Parent = Relic,
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 19, 0.5, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			Font = Enum.Font.Ubuntu,
			TextTransparency = 1
		})

		TweenService:Create(LoadSequenceLogo, TweenInfo.new(.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {ImageTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
		task.wait(0.8)
		TweenService:Create(LoadSequenceLogo, TweenInfo.new(.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -(LoadSequenceText.TextBounds.X/2), 0.5, 0)}):Play()
		task.wait(0.3)
		TweenService:Create(LoadSequenceText, TweenInfo.new(.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
		task.wait(2)
		local ExitInfo = TweenInfo.new(.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		TweenService:Create(LoadSequenceText, ExitInfo, {TextTransparency = 1}):Play()
		TweenService:Create(LoadSequenceLogo, ExitInfo, {ImageTransparency = 1, Position = UDim2.new(0.5, 0, 0.56, 0)}):Play()
		task.wait(0.35)
		MainWindow.Visible = true
		MainWindow.ClipsDescendants = true
		local FinalSize = MainWindow.Size
		MainWindow.Size = UDim2.new(0, FinalSize.X.Offset, 0, 0)
		local EntranceTween = TweenService:Create(MainWindow, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = FinalSize})
		EntranceTween.Completed:Connect(function()
			MainWindow.ClipsDescendants = false
		end)
		EntranceTween:Play()
		LoadSequenceLogo:Destroy()
		LoadSequenceText:Destroy()
	end 

	if WindowConfig.IntroEnabled then
		LoadSequence()
	end	

	local TabFunction = {}
	local TabList = {}
	function TabFunction:MakeTab(TabConfig)
		TabConfig = TabConfig or {}
		TabConfig.Name = TabConfig.Name or "Tab"
		TabConfig.Icon = TabConfig.Icon or ""
		TabConfig.PremiumOnly = TabConfig.PremiumOnly or false

		--// Tab button: a full-width sidebar row with the icon on the left
		-- and the title beside it; icon and title fade to white when
		-- selected, with no background highlight on the row itself //--
		local TabFrame = SetChildren(SetProps(MakeElement("Button"), {
			Size = UDim2.new(1, 0, 0, 30),
			Parent = TabHolder
		}), {
			AddThemeObject(SetProps(MakeElement("Label", TabConfig.Name, 13), {
				Size = UDim2.new(1, -56, 1, 0),
			Position = UDim2.new(0, 44, 0, 0),
			Font = Enum.Font.GothamBlack,
				TextXAlignment = Enum.TextXAlignment.Left,
				Name = "Title"
			}), "TextDark"),
			SetProps(MakeElement("Image", TabConfig.Icon), {
				AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.new(0, 18, 0, 18),
			Position = UDim2.new(0, 12, 0.5, 0),
				ImageColor3 = GetThemeValue("TextDark"),
				Name = "Ico"
			})
		})

		local ResolvedTabIcon = ResolveIcon(TabConfig.Icon)
		if ResolvedTabIcon and ResolvedTabIcon ~= "" then
			TabFrame.Ico.Image = ResolvedTabIcon
		else
			TabFrame.Ico.Visible = false
		end

		--// Appear animation: a newly created tab row slides in slightly from
		-- the left while its icon and title fade in, so tabs don't just pop in //--
		do
			local AppearInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			TabFrame.Title.TextTransparency = 1
			TabFrame.Title.Position = UDim2.new(0, 37, 0, 0)
			TweenService:Create(TabFrame.Title, AppearInfo, {TextTransparency = 0, Position = UDim2.new(0, 44, 0, 0)}):Play()
			if TabFrame.Ico.Visible then
				TabFrame.Ico.ImageTransparency = 1
				TabFrame.Ico.Position = UDim2.new(0, 5, 0.5, 0)
				TweenService:Create(TabFrame.Ico, AppearInfo, {ImageTransparency = 0, Position = UDim2.new(0, 12, 0.5, 0)}):Play()
			end
		end

		-- Row selection state: icon and title fade between gray and white
		local function ApplyTabSelection(Tab, Selected)
			Tab:SetAttribute("Selected", Selected)
			-- Icon and title fade between gray and white; the button itself is not highlighted
			local Info = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			TweenService:Create(Tab.Ico, Info, {ImageColor3 = Selected and GetThemeValue("Text") or GetThemeValue("TextDark")}):Play()
			TweenService:Create(Tab.Title, Info, {TextColor3 = Selected and GetThemeValue("Text") or GetThemeValue("TextDark"), TextTransparency = 0}):Play()
		end

		--// Content area: fills the content panel beside the sidebar //--
		local Container = AddThemeObject(SetChildren(SetProps(MakeElement("ScrollFrame", Color3.fromRGB(255, 255, 255), 5), {
			Size = UDim2.new(1, -20, 1, -20),
			Position = UDim2.new(0, 10, 0, 10),
			Parent = ContentPanel,
			Visible = false,
			Name = "ItemContainer"
		}), {
			MakeElement("List", 0, 6),
			MakeElement("Padding", 15, 10, 10, 15)
		}), "Divider")

		AddConnection(Container.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			Container.CanvasSize = UDim2.new(0, 0, 0, Container.UIListLayout.AbsoluteContentSize.Y + 30)
		end)

		TabContainerMap[TabFrame] = Container
		local InitialSelected = false
		if FirstTab then
			FirstTab = false
			InitialSelected = true
			ApplyTabSelection(TabFrame, true)
			Container.Visible = true
		end    

		AddConnection(TabFrame.MouseButton1Click, function()
			-- Locked tabs ignore user interaction
			if TabConfig.Locked then return end
			PlayClickSound()
			for _, Tab in next, TabHolder:GetChildren() do
				if Tab:IsA("TextButton") then
					ApplyTabSelection(Tab, false)
				end
			end
			ApplyTabSelection(TabFrame, true)
			AnimateTabSwitch(Container)
		end)

		local function GetElements(ItemParent)
			local ElementFunction = EnableComponentLookup({})
			function ElementFunction:AddLabel(Config)
				local Text = Config
				local Icon = nil
				if type(Config) == "table" then
					Text = Config.Text or Config.Name
					Icon = Config.Icon
				end
				Text = Text or "Label"

				local LabelFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 30),
					BackgroundTransparency = 0.7,
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", Text, 15), {
						Size = UDim2.new(1, -12, 1, 0),
						Position = UDim2.new(0, 12, 0, 0),
						Font = Enum.Font.Ubuntu,
						Name = "Content"
					}), "Text"),
					AddThemeObject(MakeElement("Stroke"), "Stroke")
				}), "Second")

				if Icon then
					ApplyElementIcon(Icon, LabelFrame, LabelFrame.Content)
				end
				ApplyTooltip(Config, LabelFrame)

				local LabelFunction = {}
				function LabelFunction:Set(ToChange)
					LabelFrame.Content.Text = ToChange
				end
				AddLifecycle(LabelFunction, LabelFrame, type(Config) == "table" and Config or nil)
				return LabelFunction
			end
			function ElementFunction:AddParagraph(Text, Content)
				local Icon = nil
				local ParagraphConfig = nil
				if type(Text) == "table" then
					ParagraphConfig = Text
					Text = ParagraphConfig.Text or ParagraphConfig.Name
					Content = ParagraphConfig.Content
					Icon = ParagraphConfig.Icon
				end
				Text = Text or "Text"
				Content = Content or "Content"

				local ParagraphFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 30),
					BackgroundTransparency = 0.7,
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", Text, 15), {
						Size = UDim2.new(1, -12, 0, 14),
						Position = UDim2.new(0, 12, 0, 10),
						Font = Enum.Font.Ubuntu,
						Name = "Title"
					}), "Text"),
					AddThemeObject(SetProps(MakeElement("Label", "", 13), {
						Size = UDim2.new(1, -24, 0, 0),
						Position = UDim2.new(0, 12, 0, 26),
						Font = Enum.Font.Ubuntu,
						Name = "Content",
						TextWrapped = true
					}), "TextDark"),
					AddThemeObject(MakeElement("Stroke"), "Stroke")
				}), "Second")

				if Icon then
					ApplyElementIcon(Icon, ParagraphFrame, ParagraphFrame.Title)
				end
				ApplyTooltip(ParagraphConfig, ParagraphFrame)

				local function UpdateParagraphSize()
					ParagraphFrame.Content.Size = UDim2.new(1, -24, 0, ParagraphFrame.Content.TextBounds.Y)
					ParagraphFrame.Size = UDim2.new(1, 0, 0, ParagraphFrame.Content.TextBounds.Y + 35)
				end

				-- Recompute on text changes AND when the wrapped text reflows,
				-- which happens when the window is resized narrower. Without the
				-- TextBounds listener the frame kept a stale height and the
				-- content clipped into the paragraph title.
				AddConnection(ParagraphFrame.Content:GetPropertyChangedSignal("Text"), UpdateParagraphSize)
				AddConnection(ParagraphFrame.Content:GetPropertyChangedSignal("TextBounds"), UpdateParagraphSize)

				ParagraphFrame.Content.Text = Content

				local ParagraphFunction = {}
				function ParagraphFunction:Set(ToChange)
					ParagraphFrame.Content.Text = ToChange
				end
				AddLifecycle(ParagraphFunction, ParagraphFrame, ParagraphConfig)
				return ParagraphFunction
			end    
			function ElementFunction:AddButton(ButtonConfig)
				ButtonConfig = ButtonConfig or {}
				ButtonConfig.Name = ButtonConfig.Name or "Button"
				ButtonConfig.Callback = ButtonConfig.Callback or function() end
				ButtonConfig.Icon = ButtonConfig.Icon or "rbxassetid://3944703587"

				local Button = {Clicked = CreateSignal()}

				local Click = SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 1, 0)
				})

				local ButtonFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 33),
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", ButtonConfig.Name, 15), {
						Size = UDim2.new(1, -12, 1, 0),
						Position = UDim2.new(0, 12, 0, 0),
						Font = Enum.Font.Ubuntu,
						Name = "Content"
					}), "Text"),
					AddThemeObject(SetProps(MakeElement("Image", ResolveIcon(ButtonConfig.Icon) or ButtonConfig.Icon), {
						Size = UDim2.new(0, 20, 0, 20),
						Position = UDim2.new(1, -30, 0, 7),
					}), "IconColor"),
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					Click
				}), "Second")

				ApplyTooltip(ButtonConfig, ButtonFrame)

				-- Variant-aware base color: SetVariant overrides the theme color
				-- the hover states lighten from
				local VariantColor = nil
				local function GetBaseColor()
					if VariantColor then
						return VariantColor
				end
					return RelicLib.Themes[RelicLib.SelectedTheme].Second
				end

				AddConnection(Click.MouseEnter, function()
					local Base = GetBaseColor()
					TweenService:Create(ButtonFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.new(Base.R + 3/255, Base.G + 3/255, Base.B + 3/255)}):Play()
				end)

				AddConnection(Click.MouseLeave, function()
					TweenService:Create(ButtonFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = GetBaseColor()}):Play()
				end)

				AddConnection(Click.MouseButton1Up, function()
					PlayClickSound()
					local Base = GetBaseColor()
					TweenService:Create(ButtonFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.new(Base.R + 3/255, Base.G + 3/255, Base.B + 3/255)}):Play()
					RelicLib:Fire("ButtonClicked", ButtonConfig.Name)
					Button.Clicked:Fire()
					task.spawn(function()
						ButtonConfig.Callback()
					end)
				end)

				AddConnection(Click.MouseButton1Down, function()
					local Base = GetBaseColor()
					TweenService:Create(ButtonFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.new(Base.R + 6/255, Base.G + 6/255, Base.B + 6/255)}):Play()
				end)

				function Button:Set(ButtonText)
					ButtonFrame.Content.Text = ButtonText
					return Button
				end

				-- Preset color variants: Primary/Danger/Success/Warning/Default
				function Button:SetVariant(Variant)
					local Theme = RelicLib.Themes[RelicLib.SelectedTheme]
					if Variant == "Primary" then
						VariantColor = Theme.Accent
					elseif Variant == "Danger" then
						VariantColor = Color3.fromRGB(235, 53, 71)
					elseif Variant == "Success" then
						VariantColor = Color3.fromRGB(52, 199, 89)
					elseif Variant == "Warning" then
						VariantColor = Color3.fromRGB(255, 159, 10)
					else
						VariantColor = nil
					end
					Tween(ButtonFrame, 0.2, {BackgroundColor3 = GetBaseColor()})
					return Button
				end

				function Button:Fire()
					RelicLib:Fire("ButtonClicked", ButtonFrame.Content.Text)
					task.spawn(function()
						ButtonConfig.Callback()
					end)
				end

				AddLifecycle(Button, ButtonFrame, ButtonConfig)	

				return Button
			end    
			function ElementFunction:AddToggle(ToggleConfig)
				ToggleConfig = ToggleConfig or {}
				ToggleConfig.Name = ToggleConfig.Name or "Toggle"
				ToggleConfig.Default = ToggleConfig.Default or false
				ToggleConfig.Callback = ToggleConfig.Callback or function() end
				local ExplicitToggleColor = ToggleConfig.Color ~= nil
				ToggleConfig.Color = ToggleConfig.Color or GetThemeValue("Toggle") or Color3.fromRGB(9, 99, 195)
				ToggleConfig.Flag = ToggleConfig.Flag or nil
				ToggleConfig.Save = ToggleConfig.Save or false

				local Toggle = {Value = ToggleConfig.Default, Save = ToggleConfig.Save, Changed = CreateSignal()}

				local Click = SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 1, 0)
				})

				local ToggleBox = SetChildren(SetProps(MakeElement("RoundFrame", ToggleConfig.Color, 0, 12), {
					Size = UDim2.new(0, 44, 0, 24),
					-- Center the pill 14px from the right edge so its gap matches
					-- the 12px label padding on the left instead of hugging the border
					Position = UDim2.new(1, -36, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5)
				}), {
					SetProps(MakeElement("Stroke"), {
						Color = ToggleConfig.Color,
						Name = "Stroke",
						Transparency = 0.5
					}),
					SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
						Size = UDim2.new(0, 18, 0, 18),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0, 12, 0.5, 0),
						Name = "Knob"
					}), {
						SetProps(MakeElement("Stroke"), {
							Color = Color3.fromRGB(0, 0, 0),
							Name = "Stroke",
							Transparency = 0.85
						})
					})
				})

				local ToggleFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 38),
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", ToggleConfig.Name, 15), {
						Size = UDim2.new(1, -12, 1, 0),
						Position = UDim2.new(0, 12, 0, 0),
						Font = Enum.Font.Ubuntu,
						Name = "Content"
					}), "Text"),
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					ToggleBox,
					Click
				}), "Second")

				AddElementIcon(ToggleConfig, ToggleFrame)
				ApplyTooltip(ToggleConfig, ToggleFrame)

				-- The knob follows the theme text color so it stays visible on
				-- both light and dark toggle track colors
				AddThemeObject(ToggleBox.Knob, "Text")

				local function ApplyToggleVisuals(Instant)
					-- Follow the live theme color unless an explicit color was configured
					local ActiveColor = ExplicitToggleColor and ToggleConfig.Color or (GetThemeValue("Toggle") or ToggleConfig.Color)
					local BoxColor = Toggle.Value and ActiveColor or GetThemeValue("Divider")
					local StrokeColor = Toggle.Value and ActiveColor or GetThemeValue("Stroke")
					local StrokeTransparency = Toggle.Value and 0.2 or 0.5
					local KnobPosition = Toggle.Value and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 12, 0.5, 0)
					if Instant then
						ToggleBox.BackgroundColor3 = BoxColor
						ToggleBox.Stroke.Color = StrokeColor
						ToggleBox.Stroke.Transparency = StrokeTransparency
						ToggleBox.Knob.Position = KnobPosition
					else
						TweenService:Create(ToggleBox, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundColor3 = BoxColor}):Play()
						TweenService:Create(ToggleBox.Stroke, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Color = StrokeColor, Transparency = StrokeTransparency}):Play()
						TweenService:Create(ToggleBox.Knob, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = KnobPosition}):Play()
					end
				end

				function Toggle:Set(Value, Instant)
					Toggle.Value = Value
					ApplyToggleVisuals(Instant)
					Toggle.Changed:Fire(Toggle.Value)
					RelicLib:Fire("ToggleChanged", ToggleConfig.Name, Toggle.Value)
					ToggleConfig.Callback(Toggle.Value)
				end  

				-- Paint the initial state immediately so default-off toggles
				-- don't flash the active color before the first tween runs
				Toggle:Set(Toggle.Value, true)

				-- Re-apply the correct on/off colors after a theme change;
				-- SetTheme would otherwise paint every toggle box with the
				-- active accent color regardless of its state
				table.insert(StateRefreshers, function()
					if ToggleFrame.Parent ~= nil then
						ApplyToggleVisuals(true)
					end
				end)

				AddConnection(Click.MouseEnter, function()
					TweenService:Create(ToggleFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 3)}):Play()
				end)

				AddConnection(Click.MouseLeave, function()
					TweenService:Create(ToggleFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = RelicLib.Themes[RelicLib.SelectedTheme].Second}):Play()
				end)

				AddConnection(Click.MouseButton1Up, function()
					PlayClickSound()
					TweenService:Create(ToggleFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 3)}):Play()
					SaveCfg(game.GameId)
					Toggle:Set(not Toggle.Value)
				end)

				AddConnection(Click.MouseButton1Down, function()
					TweenService:Create(ToggleFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 6, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 6, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 6)}):Play()
				end)

				if ToggleConfig.Flag then
					RelicLib.Flags[ToggleConfig.Flag] = Toggle
				end	
				AddLifecycle(Toggle, ToggleFrame, ToggleConfig)
				return Toggle
			end  
			function ElementFunction:AddSlider(SliderConfig)
				SliderConfig = SliderConfig or {}
				SliderConfig.Name = SliderConfig.Name or "Slider"
				SliderConfig.Min = SliderConfig.Min or 0
				SliderConfig.Max = SliderConfig.Max or 100
				SliderConfig.Increment = SliderConfig.Increment or 1
				SliderConfig.Default = SliderConfig.Default or 50
				SliderConfig.Callback = SliderConfig.Callback or function() end
				SliderConfig.ValueName = SliderConfig.ValueName or ""
				local ExplicitSliderColor = SliderConfig.Color ~= nil
				SliderConfig.Color = SliderConfig.Color or GetThemeValue("Slider") or Color3.fromRGB(9, 149, 98)
				SliderConfig.Flag = SliderConfig.Flag or nil
				SliderConfig.Save = SliderConfig.Save or false

				local Slider = {Value = SliderConfig.Default, Save = SliderConfig.Save, Changed = CreateSignal()}
				local Dragging = false

				-- Custom slider style (from StarterGui/slider): pill track,
				-- pill fill from the left, overhanging pill knob
				local SliderTrack = AddThemeObject(SetProps(MakeElement("RoundFrame", Color3.fromRGB(51, 51, 57), 0, 5), {
					Size = UDim2.new(1, -24, 0, 10),
					Position = UDim2.new(0, 12, 0, 34),
					Name = "Track"
				}), "Divider")

				local SliderFill = SetProps(MakeElement("RoundFrame", SliderConfig.Color, 0, 5), {
					Size = UDim2.new(0, 0, 1, 0),
					Parent = SliderTrack,
					Name = "Fill"
				})

				local SliderKnob = SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 18), {
					Size = UDim2.new(0, 16, 0, 16),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					ZIndex = 2,
					Parent = SliderTrack,
					Name = "Knob"
				}), {
					Create("UIShadow", {
						Color = Color3.fromRGB(255, 255, 255),
						Transparency = 0.5,
						BlurRadius = UDim.new(0, 10),
						ShowBehindParent = false
					})
				})

				local KnobCorner = SliderKnob:FindFirstChildOfClass("UICorner")
				if KnobCorner then
					KnobCorner.CornerRadius = UDim.new(1, 0)
				end

				local SliderValue = AddThemeObject(SetProps(MakeElement("Label", "value", 13), {
					Size = UDim2.new(0, 60, 0, 14),
					Position = UDim2.new(1, -12, 0, 10),
					AnchorPoint = Vector2.new(1, 0),
					Font = Enum.Font.Ubuntu,
					Name = "Value",
					TextXAlignment = Enum.TextXAlignment.Right
				}), "Text")

				local SliderFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 60),
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", SliderConfig.Name, 15), {
						Size = UDim2.new(1, -84, 0, 14),
						Position = UDim2.new(0, 12, 0, 10),
						Font = Enum.Font.Ubuntu,
						Name = "Content"
					}), "Text"),
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					SliderValue,
					SliderTrack
				}), "Second")

				AddElementIcon(SliderConfig, SliderFrame)
				ApplyTooltip(SliderConfig, SliderFrame)

				-- When no explicit color was given the slider fill follows the theme
				if not ExplicitSliderColor then
					AddThemeObject(SliderFill, "Slider")
				end

				-- Knob presets: idle 16px opaque; hover 18px, 0.24
				-- transparent; held 14px, 0.48 transparent
				local function SetKnobState(State)
					local Size = UDim2.new(0, 16, 0, 16)
					local Transparency = 0
					if State == "Hover" then
						Size = UDim2.new(0, 18, 0, 18)
						Transparency = 0.24
					elseif State == "Held" then
						Size = UDim2.new(0, 14, 0, 14)
						Transparency = 0.48
					end
					TweenService:Create(SliderKnob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = Size, BackgroundTransparency = Transparency}):Play()
				end

				local MouseOver = false
				SliderTrack.MouseEnter:Connect(function()
					MouseOver = true
					if not Dragging then
						SetKnobState("Hover")
					end
				end)
				SliderTrack.MouseLeave:Connect(function()
					MouseOver = false
					if not Dragging then
						SetKnobState("Idle")
					end
				end)

				SliderTrack.InputBegan:Connect(function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 then
						Dragging = true
						SetKnobState("Held")
					end
				end)
				SliderTrack.InputEnded:Connect(function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 then
						Dragging = false
						-- The mouse may have left the track while dragging, so
						-- only stay hovered if it is still over the track
						SetKnobState(MouseOver and "Hover" or "Idle")
					end
				end)

				UserInputService.InputChanged:Connect(function(Input)
					if Dragging and Input.UserInputType == Enum.UserInputType.MouseMovement then 
						local SizeScale = math.clamp((Input.Position.X - SliderTrack.AbsolutePosition.X) / SliderTrack.AbsoluteSize.X, 0, 1)
						Slider:Set(SliderConfig.Min + ((SliderConfig.Max - SliderConfig.Min) * SizeScale)) 
						SaveCfg(game.GameId)
					end
				end)

				function Slider:Set(Value)
					self.Value = math.clamp(Round(Value, SliderConfig.Increment), SliderConfig.Min, SliderConfig.Max)
					local Scale = (self.Value - SliderConfig.Min) / (SliderConfig.Max - SliderConfig.Min)
					TweenService:Create(SliderFill,TweenInfo.new(.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{Size = UDim2.fromScale(Scale, 1)}):Play()
					-- Knob uses the same pure-scale position as the fill so the
					-- two can never drift apart when the window is resized
					TweenService:Create(SliderKnob,TweenInfo.new(.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{Position = UDim2.new(Scale, 0, 0.5, 0)}):Play()
					SliderValue.Text = tostring(self.Value) .. " " .. SliderConfig.ValueName
					Slider.Changed:Fire(self.Value)
					RelicLib:Fire("SliderChanged", SliderConfig.Name, self.Value)
					SliderConfig.Callback(self.Value)
				end      

				Slider:Set(Slider.Value)
				if SliderConfig.Flag then				
					RelicLib.Flags[SliderConfig.Flag] = Slider
				end
				AddLifecycle(Slider, SliderFrame, SliderConfig)
				return Slider
			end  
			function ElementFunction:AddDropdown(DropdownConfig)
				DropdownConfig = DropdownConfig or {}
				DropdownConfig.Name = DropdownConfig.Name or "Dropdown"
				DropdownConfig.Options = DropdownConfig.Options or {}
				DropdownConfig.Default = DropdownConfig.Default or ""
				DropdownConfig.Callback = DropdownConfig.Callback or function() end
				DropdownConfig.Flag = DropdownConfig.Flag or nil
				DropdownConfig.Save = DropdownConfig.Save or false
				-- Multiple = true turns the dropdown into a multi-select: the
				-- value becomes a table of options and clicking toggles them.
				DropdownConfig.Multiple = DropdownConfig.Multiple or false

				local Dropdown = {Value = DropdownConfig.Default, Options = DropdownConfig.Options, Buttons = {}, Toggled = false, Type = "Dropdown", Save = DropdownConfig.Save, Changed = CreateSignal()}
				local MaxElements = 5

				if DropdownConfig.Multiple then
					local Defaults = type(DropdownConfig.Default) == "table" and DropdownConfig.Default or {DropdownConfig.Default}
					Dropdown.Value = {}
					for _, Option in pairs(Defaults) do
						if table.find(Dropdown.Options, Option) then
							table.insert(Dropdown.Value, Option)
						end
					end
					elseif not table.find(Dropdown.Options, Dropdown.Value) then
					Dropdown.Value = "..."
				end

				local DropdownList = MakeElement("List")

				local DropdownContainer = AddThemeObject(SetProps(SetChildren(MakeElement("ScrollFrame", Color3.fromRGB(40, 40, 40), 4), {
					DropdownList
				}), {
					Parent = ItemParent,
					Position = UDim2.new(0, 0, 0, 38),
					Size = UDim2.new(1, 0, 1, -38),
					ClipsDescendants = true
				}), "Divider")

				local Click = SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 1, 0)
				})

				local DropdownFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 38),
					Parent = ItemParent,
					ClipsDescendants = true
				}), {
					DropdownContainer,
					SetProps(SetChildren(MakeElement("TFrame"), {
						AddThemeObject(SetProps(MakeElement("Label", DropdownConfig.Name, 15), {
							Size = UDim2.new(1, -12, 1, 0),
							Position = UDim2.new(0, 12, 0, 0),
							Font = Enum.Font.Ubuntu,
							Name = "Content"
						}), "Text"),
						AddThemeObject(SetProps(MakeElement("Image", "rbxassetid://7072706796"), {
							Size = UDim2.new(0, 20, 0, 20),
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(1, -30, 0.5, 0),
							ImageColor3 = Color3.fromRGB(240, 240, 240),
							Name = "Ico"
						}), "TextDark"),
						AddThemeObject(SetProps(MakeElement("Label", "Selected", 13), {
							Size = UDim2.new(1, -40, 1, 0),
							Font = Enum.Font.Ubuntu,
							Name = "Selected",
							TextXAlignment = Enum.TextXAlignment.Right
						}), "TextDark"),
						AddThemeObject(SetProps(MakeElement("Frame"), {
							Size = UDim2.new(1, 0, 0, 1),
							Position = UDim2.new(0, 0, 1, -1),
							Name = "Line",
							Visible = false
						}), "Stroke"), 
						Click
					}), {
						Size = UDim2.new(1, 0, 0, 38),
						ClipsDescendants = true,
						Name = "F"
					}),
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					MakeElement("Corner")
				}), "Second")

				AddElementIcon(DropdownConfig, DropdownFrame)
				ApplyTooltip(DropdownConfig, DropdownFrame)

				AddConnection(DropdownList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
					DropdownContainer.CanvasSize = UDim2.new(0, 0, 0, DropdownList.AbsoluteContentSize.Y)
				end)  

				local function AddOptions(Options)
					for _, Option in pairs(Options) do
						local OptionBtn = AddThemeObject(SetProps(SetChildren(MakeElement("Button", Color3.fromRGB(40, 40, 40)), {
							MakeElement("Corner", 0, 6),
							AddThemeObject(SetProps(MakeElement("Label", Option, 13, 0.4), {
								Position = UDim2.new(0, 8, 0, 0),
								Size = UDim2.new(1, -8, 1, 0),
								Name = "Title"
							}), "Text")
						}), {
							Parent = DropdownContainer,
							Size = UDim2.new(1, 0, 0, 28),
							BackgroundTransparency = 1,
							ClipsDescendants = true
						}), "Divider")

						AddConnection(OptionBtn.MouseButton1Click, function()
							PlayClickSound()
							Dropdown:Set(Option)
							SaveCfg(game.GameId)
						end)

						Dropdown.Buttons[Option] = OptionBtn
					end
				end	

				function Dropdown:Add(Option)
					if not table.find(Dropdown.Options, Option) then
						table.insert(Dropdown.Options, Option)
						AddOptions({Option})
					end
				end

				function Dropdown:Remove(Option)
					local Index = table.find(Dropdown.Options, Option)
					if Index then
						table.remove(Dropdown.Options, Index)
						if Dropdown.Buttons[Option] then
							Dropdown.Buttons[Option]:Destroy()
							Dropdown.Buttons[Option] = nil
						end
						if DropdownConfig.Multiple then
							local ValueIndex = table.find(Dropdown.Value, Option)
							if ValueIndex then
								Dropdown:Set(Dropdown.Value)
							end
						elseif Dropdown.Value == Option then
							Dropdown:Set("...")
						end
					end
				end

				function Dropdown:Refresh(Options, Delete)
					if Delete then
						for _,v in pairs(Dropdown.Buttons) do
							v:Destroy()
						end    
						table.clear(Dropdown.Options)
						table.clear(Dropdown.Buttons)
					end
					Dropdown.Options = Options
					AddOptions(Dropdown.Options)
				end  

				function Dropdown:Set(Value)
					if DropdownConfig.Multiple then
						-- Strings toggle one option in/out; tables replace the whole
						-- selection (invalid options are filtered out).
						if type(Value) == "string" then
							local Index = table.find(Dropdown.Value, Value)
							if Index then
								table.remove(Dropdown.Value, Index)
							elseif table.find(Dropdown.Options, Value) then
								table.insert(Dropdown.Value, Value)
							end
						elseif type(Value) == "table" then
							-- Build a fresh table instead of clearing Dropdown.Value in place:
							-- callers may pass Dropdown.Value itself (the initial setup and
							-- Remove both do), which would otherwise wipe the selection
							-- mid-iteration and leave the dropdown empty.
							local NewValue = {}
							for _, Option in pairs(Value) do
								if table.find(Dropdown.Options, Option) then
									table.insert(NewValue, Option)
								end
							end
							Dropdown.Value = NewValue
						end

					-- Fade the updated selection text into place
					local SelectedLabel = DropdownFrame.F.Selected
					SelectedLabel.Text = #Dropdown.Value > 0 and table.concat(Dropdown.Value, ", ") or "..."
					SelectedLabel.TextTransparency = 1
					TweenService:Create(SelectedLabel, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
						for Opt, OptBtn in pairs(Dropdown.Buttons) do
							local Selected = table.find(Dropdown.Value, Opt) ~= nil
							TweenService:Create(OptBtn, TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = Selected and 0 or 1}):Play()
							TweenService:Create(OptBtn.Title, TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {TextTransparency = Selected and 0 or 0.4}):Play()
						end
						local Copy = table.clone(Dropdown.Value)
						Dropdown.Changed:Fire(Copy)
						RelicLib:Fire("DropdownChanged", DropdownConfig.Name, Copy)
						return DropdownConfig.Callback(Copy)
					end
					if not table.find(Dropdown.Options, Value) then
						Dropdown.Value = "..."
						DropdownFrame.F.Selected.Text = Dropdown.Value
						for _, v in pairs(Dropdown.Buttons) do
							TweenService:Create(v,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{BackgroundTransparency = 1}):Play()
							TweenService:Create(v.Title,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{TextTransparency = 0.4}):Play()
						end	
						return
					end

					Dropdown.Value = Value
					DropdownFrame.F.Selected.Text = Dropdown.Value

					for _, v in pairs(Dropdown.Buttons) do
						TweenService:Create(v,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{BackgroundTransparency = 1}):Play()
						TweenService:Create(v.Title,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{TextTransparency = 0.4}):Play()
					end	
					TweenService:Create(Dropdown.Buttons[Value],TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{BackgroundTransparency = 0}):Play()
					TweenService:Create(Dropdown.Buttons[Value].Title,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{TextTransparency = 0}):Play()
					Dropdown.Changed:Fire(Dropdown.Value)
					RelicLib:Fire("DropdownChanged", DropdownConfig.Name, Dropdown.Value)
					return DropdownConfig.Callback(Dropdown.Value)
				end

				AddConnection(Click.MouseButton1Click, function()
					PlayClickSound()
					Dropdown.Toggled = not Dropdown.Toggled
					DropdownFrame.F.Line.Visible = Dropdown.Toggled
					TweenService:Create(DropdownFrame.F.Ico,TweenInfo.new(.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),{Rotation = Dropdown.Toggled and 180 or 0}):Play()
					if #Dropdown.Options > MaxElements then
						TweenService:Create(DropdownFrame,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{Size = Dropdown.Toggled and UDim2.new(1, 0, 0, 38 + (MaxElements * 28)) or UDim2.new(1, 0, 0, 38)}):Play()
					else
						TweenService:Create(DropdownFrame,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{Size = Dropdown.Toggled and UDim2.new(1, 0, 0, DropdownList.AbsoluteContentSize.Y + 38) or UDim2.new(1, 0, 0, 38)}):Play()
					end
				end)

				Dropdown:Refresh(Dropdown.Options, false)
				Dropdown:Set(Dropdown.Value)
				if DropdownConfig.Flag then				
					RelicLib.Flags[DropdownConfig.Flag] = Dropdown
				end

				AddLifecycle(Dropdown, DropdownFrame, DropdownConfig)
				return Dropdown
			end
			function ElementFunction:AddBind(BindConfig)
				BindConfig = BindConfig or {}
				BindConfig.Name = BindConfig.Name or "Bind"
				BindConfig.Default = BindConfig.Default or Enum.KeyCode.Unknown
				BindConfig.Hold = BindConfig.Hold or false
				BindConfig.Callback = BindConfig.Callback or function() end
				BindConfig.Flag = BindConfig.Flag or nil
				BindConfig.Save = BindConfig.Save or false

				local Bind = {Value, Binding = false, Type = "Bind", Save = BindConfig.Save, Changed = CreateSignal()}
				local Holding = false

				local Click = SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 1, 0)
				})

				local BindBox = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(0, 24, 0, 24),
					Position = UDim2.new(1, -12, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5)
				}), {
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					AddThemeObject(SetProps(MakeElement("Label", BindConfig.Name, 14), {
						Size = UDim2.new(1, 0, 1, 0),
						Font = Enum.Font.Ubuntu,
						TextXAlignment = Enum.TextXAlignment.Center,
						Name = "Value"
					}), "Text")
				}), "Main")

				local BindFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 38),
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", BindConfig.Name, 15), {
						Size = UDim2.new(1, -12, 1, 0),
						Position = UDim2.new(0, 12, 0, 0),
						Font = Enum.Font.Ubuntu,
						Name = "Content"
					}), "Text"),
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					BindBox,
					Click
				}), "Second")

				AddElementIcon(BindConfig, BindFrame)
				ApplyTooltip(BindConfig, BindFrame)

				AddConnection(BindBox.Value:GetPropertyChangedSignal("Text"), function()
					--BindBox.Size = UDim2.new(0, BindBox.Value.TextBounds.X + 16, 0, 24)
					TweenService:Create(BindBox, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, BindBox.Value.TextBounds.X + 16, 0, 24)}):Play()
				end)

				AddConnection(Click.InputEnded, function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 then
						if Bind.Binding then return end
						Bind.Binding = true
						BindBox.Value.Text = ""
					end
				end)

				AddConnection(UserInputService.InputBegan, function(Input)
					if UserInputService:GetFocusedTextBox() then return end
					if (Input.KeyCode.Name == Bind.Value or Input.UserInputType.Name == Bind.Value) and not Bind.Binding then
						if BindConfig.Hold then
							Holding = true
							RelicLib:Fire("BindPressed", BindConfig.Name, true)
							BindConfig.Callback(Holding)
						else
							RelicLib:Fire("BindPressed", BindConfig.Name, false)
							BindConfig.Callback()
						end
					elseif Bind.Binding then
						local Key
						pcall(function()
							if not CheckKey(BlacklistedKeys, Input.KeyCode) then
								Key = Input.KeyCode
							end
						end)
						pcall(function()
							if CheckKey(WhitelistedMouse, Input.UserInputType) and not Key then
								Key = Input.UserInputType
							end
						end)
						Key = Key or Bind.Value
						Bind:Set(Key)
						SaveCfg(game.GameId)
					end
				end)

				AddConnection(UserInputService.InputEnded, function(Input)
					if Input.KeyCode.Name == Bind.Value or Input.UserInputType.Name == Bind.Value then
						if BindConfig.Hold and Holding then
							Holding = false
							BindConfig.Callback(Holding)
						end
					end
				end)

				AddConnection(Click.MouseEnter, function()
					TweenService:Create(BindFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 3)}):Play()
				end)

				AddConnection(Click.MouseLeave, function()
					TweenService:Create(BindFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = RelicLib.Themes[RelicLib.SelectedTheme].Second}):Play()
				end)

				AddConnection(Click.MouseButton1Up, function()
					TweenService:Create(BindFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 3)}):Play()
				end)

				AddConnection(Click.MouseButton1Down, function()
					TweenService:Create(BindFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 6, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 6, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 6)}):Play()
				end)

				function Bind:Set(Key)
					Bind.Binding = false
					Bind.Value = Key or Bind.Value
					Bind.Value = Bind.Value.Name or Bind.Value
					BindBox.Value.Text = Bind.Value
					Bind.Changed:Fire(Bind.Value)
					RelicLib:Fire("BindChanged", BindConfig.Name, Bind.Value)
				end

				Bind:Set(BindConfig.Default)
				if BindConfig.Flag then				
					RelicLib.Flags[BindConfig.Flag] = Bind
				end
				AddLifecycle(Bind, BindFrame, BindConfig)
				return Bind
			end  
			function ElementFunction:AddTextbox(TextboxConfig)
				TextboxConfig = TextboxConfig or {}
				TextboxConfig.Name = TextboxConfig.Name or "Textbox"
				TextboxConfig.Default = TextboxConfig.Default or ""
				TextboxConfig.TextDisappear = TextboxConfig.TextDisappear or false
				TextboxConfig.Callback = TextboxConfig.Callback or function() end

				local Textbox = {Value = TextboxConfig.Default, Changed = CreateSignal()}

				local Click = SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 1, 0)
				})

				local TextboxActual = AddThemeObject(Create("TextBox", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					PlaceholderColor3 = Color3.fromRGB(210,210,210),
					PlaceholderText = "Input",
					Font = Enum.Font.Ubuntu,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextSize = 14,
					ClearTextOnFocus = false
				}), "Text")

				local TextContainer = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(0, 24, 0, 24),
					Position = UDim2.new(1, -12, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5)
				}), {
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					TextboxActual
				}), "Main")


				local TextboxFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 38),
					Parent = ItemParent
				}), {
					AddThemeObject(SetProps(MakeElement("Label", TextboxConfig.Name, 15), {
						Size = UDim2.new(1, -12, 1, 0),
						Position = UDim2.new(0, 12, 0, 0),
						Font = Enum.Font.Ubuntu,
						Name = "Content"
					}), "Text"),
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
					TextContainer,
					Click
				}), "Second")

				AddElementIcon(TextboxConfig, TextboxFrame)
				ApplyTooltip(TextboxConfig, TextboxFrame)

				AddConnection(TextboxActual:GetPropertyChangedSignal("Text"), function()
					--TextContainer.Size = UDim2.new(0, TextboxActual.TextBounds.X + 16, 0, 24)
					TweenService:Create(TextContainer, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, TextboxActual.TextBounds.X + 16, 0, 24)}):Play()
				end)

				AddConnection(TextboxActual.FocusLost, function()
					Textbox.Value = TextboxActual.Text
					Textbox.Changed:Fire(TextboxActual.Text)
					RelicLib:Fire("TextboxChanged", TextboxConfig.Name, TextboxActual.Text)
					TextboxConfig.Callback(TextboxActual.Text)
					if TextboxConfig.TextDisappear then
						TextboxActual.Text = ""
					end	
				end)

				TextboxActual.Text = TextboxConfig.Default

				AddConnection(Click.MouseEnter, function()
					TweenService:Create(TextboxFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 3)}):Play()
				end)

				AddConnection(Click.MouseLeave, function()
					TweenService:Create(TextboxFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = RelicLib.Themes[RelicLib.SelectedTheme].Second}):Play()
				end)

				AddConnection(Click.MouseButton1Up, function()
					TweenService:Create(TextboxFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 3, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 3)}):Play()
					TextboxActual:CaptureFocus()
				end)

				AddConnection(Click.MouseButton1Down, function()
					TweenService:Create(TextboxFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(RelicLib.Themes[RelicLib.SelectedTheme].Second.R * 255 + 6, RelicLib.Themes[RelicLib.SelectedTheme].Second.G * 255 + 6, RelicLib.Themes[RelicLib.SelectedTheme].Second.B * 255 + 6)}):Play()
				end)

				function Textbox:Set(Text)
					Textbox.Value = Text
					TextboxActual.Text = Text
					Textbox.Changed:Fire(Text)
					RelicLib:Fire("TextboxChanged", TextboxConfig.Name, Text)
					TextboxConfig.Callback(Text)
				end

				AddLifecycle(Textbox, TextboxFrame, TextboxConfig)
				return Textbox
			end 
			function ElementFunction:AddColorpicker(ColorpickerConfig)
				ColorpickerConfig = ColorpickerConfig or {}
				ColorpickerConfig.Name = ColorpickerConfig.Name or "Colorpicker"
				ColorpickerConfig.Default = ColorpickerConfig.Default or Color3.fromRGB(255,255,255)
				ColorpickerConfig.Callback = ColorpickerConfig.Callback or function() end
				ColorpickerConfig.Flag = ColorpickerConfig.Flag or nil
				ColorpickerConfig.Save = ColorpickerConfig.Save or false

				local ColorH, ColorS, ColorV = Color3.toHSV(ColorpickerConfig.Default)
				local ColorInput, HueInput
				local Colorpicker = {Value = ColorpickerConfig.Default, Toggled = false, Type = "Colorpicker", Save = ColorpickerConfig.Save, Changed = CreateSignal()}

				local ColorSelection = Create("ImageLabel", {
					Size = UDim2.new(0, 18, 0, 18),
					Position = UDim2.new(ColorS, 0, 1 - ColorV, 0),
					ScaleType = Enum.ScaleType.Fit,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "http://www.roblox.com/asset/?id=4805639000"
				})

				local HueSelection = Create("ImageLabel", {
					Size = UDim2.new(0, 18, 0, 18),
					Position = UDim2.new(0.5, 0, 1 - ColorH, 0),
					ScaleType = Enum.ScaleType.Fit,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "http://www.roblox.com/asset/?id=4805639000"
				})

				local Color = Create("ImageLabel", {
					Size = UDim2.new(1, -25, 1, 0),
					Visible = false,
					Image = "rbxassetid://4155801252"
				}, {
					Create("UICorner", {CornerRadius = UDim.new(0, 5)}),
					ColorSelection
				})

				local Hue = Create("Frame", {
					Size = UDim2.new(0, 20, 1, 0),
					Position = UDim2.new(1, -20, 0, 0),
					Visible = false
				}, {
					Create("UIGradient", {Rotation = 270, Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 4)), ColorSequenceKeypoint.new(0.20, Color3.fromRGB(234, 255, 0)), ColorSequenceKeypoint.new(0.40, Color3.fromRGB(21, 255, 0)), ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 255, 255)), ColorSequenceKeypoint.new(0.80, Color3.fromRGB(0, 17, 255)), ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 0, 251)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 4))},}),
					Create("UICorner", {CornerRadius = UDim.new(0, 5)}),
					HueSelection
				})

				local ColorpickerContainer = Create("Frame", {
					Position = UDim2.new(0, 0, 0, 32),
					Size = UDim2.new(1, 0, 1, -32),
					BackgroundTransparency = 1,
					ClipsDescendants = true
				}, {
					Hue,
					Color,
					Create("UIPadding", {
						PaddingLeft = UDim.new(0, 35),
						PaddingRight = UDim.new(0, 35),
						PaddingBottom = UDim.new(0, 10),
						PaddingTop = UDim.new(0, 17)
					})
				})

				local Click = SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 1, 0)
				})

				local ColorpickerBox = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(0, 24, 0, 24),
					Position = UDim2.new(1, -12, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5)
				}), {
					AddThemeObject(MakeElement("Stroke"), "Stroke")
				}), "Main")

				local ColorpickerFrame = AddThemeObject(SetChildren(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
					Size = UDim2.new(1, 0, 0, 38),
					Parent = ItemParent
				}), {
					SetProps(SetChildren(MakeElement("TFrame"), {
						AddThemeObject(SetProps(MakeElement("Label", ColorpickerConfig.Name, 15), {
							Size = UDim2.new(1, -12, 1, 0),
							Position = UDim2.new(0, 12, 0, 0),
							Font = Enum.Font.Ubuntu,
							Name = "Content"
						}), "Text"),
						ColorpickerBox,
						Click,
						AddThemeObject(SetProps(MakeElement("Frame"), {
							Size = UDim2.new(1, 0, 0, 1),
							Position = UDim2.new(0, 0, 1, -1),
							Name = "Line",
							Visible = false
						}), "Stroke"), 
					}), {
						Size = UDim2.new(1, 0, 0, 38),
						ClipsDescendants = true,
						Name = "F"
					}),
					ColorpickerContainer,
					AddThemeObject(MakeElement("Stroke"), "Stroke"),
				}), "Second")

				AddElementIcon(ColorpickerConfig, ColorpickerFrame)
				ApplyTooltip(ColorpickerConfig, ColorpickerFrame)

				AddConnection(Click.MouseButton1Click, function()
					PlayClickSound()
					Colorpicker.Toggled = not Colorpicker.Toggled
					TweenService:Create(ColorpickerFrame,TweenInfo.new(.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),{Size = Colorpicker.Toggled and UDim2.new(1, 0, 0, 148) or UDim2.new(1, 0, 0, 38)}):Play()
					Color.Visible = Colorpicker.Toggled
					Hue.Visible = Colorpicker.Toggled
					ColorpickerFrame.F.Line.Visible = Colorpicker.Toggled
				end)

				local function UpdateColorPicker()
					Colorpicker:Set(Color3.fromHSV(ColorH, ColorS, ColorV))
					SaveCfg(game.GameId)
				end

				AddConnection(Color.InputBegan, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						if ColorInput then
							ColorInput:Disconnect()
						end
						ColorInput = AddConnection(RunService.RenderStepped, function()
							local ColorX = (math.clamp(Mouse.X - Color.AbsolutePosition.X, 0, Color.AbsoluteSize.X) / Color.AbsoluteSize.X)
							local ColorY = (math.clamp(Mouse.Y - Color.AbsolutePosition.Y, 0, Color.AbsoluteSize.Y) / Color.AbsoluteSize.Y)
							ColorSelection.Position = UDim2.new(ColorX, 0, ColorY, 0)
							ColorS = ColorX
							ColorV = 1 - ColorY
							UpdateColorPicker()
						end)
					end
				end)

				AddConnection(Color.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						if ColorInput then
							ColorInput:Disconnect()
						end
					end
				end)

				AddConnection(Hue.InputBegan, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						if HueInput then
							HueInput:Disconnect()
						end;

						HueInput = AddConnection(RunService.RenderStepped, function()
							local HueY = (math.clamp(Mouse.Y - Hue.AbsolutePosition.Y, 0, Hue.AbsoluteSize.Y) / Hue.AbsoluteSize.Y)

							HueSelection.Position = UDim2.new(0.5, 0, HueY, 0)
							ColorH = 1 - HueY

							UpdateColorPicker()
						end)
					end
				end)

				AddConnection(Hue.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						if HueInput then
							HueInput:Disconnect()
						end
					end
				end)

				function Colorpicker:Set(Value)
					Colorpicker.Value = Value
					local H, S, V = Color3.toHSV(Value)
					ColorH, ColorS, ColorV = H, S, V
					ColorSelection.Position = UDim2.new(S, 0, 1 - V, 0)
					HueSelection.Position = UDim2.new(0.5, 0, 1 - H, 0)
					Color.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
					ColorpickerBox.BackgroundColor3 = Colorpicker.Value
					Colorpicker.Changed:Fire(Colorpicker.Value)
					RelicLib:Fire("ColorpickerChanged", ColorpickerConfig.Name, Colorpicker.Value)
					ColorpickerConfig.Callback(Colorpicker.Value)
				end

				Colorpicker:Set(Colorpicker.Value)
				if ColorpickerConfig.Flag then				
					RelicLib.Flags[ColorpickerConfig.Flag] = Colorpicker
				end
				AddLifecycle(Colorpicker, ColorpickerFrame, ColorpickerConfig)
				return Colorpicker
			end  
			return ElementFunction   
		end	

		local ElementFunction = EnableComponentLookup({})

		function ElementFunction:AddSection(SectionConfig)
			SectionConfig = SectionConfig or {}
			SectionConfig.Name = SectionConfig.Name or "Section"

			local SectionToggled = true

			local SectionFrame = SetChildren(SetProps(MakeElement("TFrame"), {
				Size = UDim2.new(1, 0, 0, 26),
				Parent = Container
			}), {
				AddThemeObject(SetProps(MakeElement("Label", SectionConfig.Name, 14), {
					Size = UDim2.new(1, -32, 0, 16),
					Position = UDim2.new(0, 0, 0, 3),
					Font = Enum.Font.Ubuntu,
					Name = "Content"
				}), "TextDark"),
				AddThemeObject(SetProps(MakeElement("Image", "rbxassetid://7072706796"), {
					Size = UDim2.new(0, 16, 0, 16),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0, 11),
					ImageColor3 = Color3.fromRGB(240, 240, 240),
					Name = "Chevron"
				}), "TextDark"),
				SetChildren(SetProps(MakeElement("TFrame"), {
					AnchorPoint = Vector2.new(0, 0),
					Size = UDim2.new(1, 0, 1, -24),
					Position = UDim2.new(0, 0, 0, 23),
					ClipsDescendants = true,
					Name = "Holder"
				}), {
					MakeElement("List", 0, 6),
					-- Inset section children from the section edges so they
					-- don't hug the window border (matches tab padding).
					Create("UIPadding", {
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10)
					})
				}),
				SetProps(MakeElement("Button"), {
					Size = UDim2.new(1, 0, 0, 23),
					Name = "HeaderButton"
				})
			})

			AddElementIcon(SectionConfig, SectionFrame)
			ApplyTooltip(SectionConfig, SectionFrame)

			local SectionExpanded = CreateSignal()
			local SectionCollapsed = CreateSignal()

			local function SetSectionToggled(State)
				State = State ~= false
				if State == SectionToggled then return end
				SectionToggled = State
				if SectionToggled then
					SectionExpanded:Fire()
					else
					SectionCollapsed:Fire()
					end
				local ContentSize = SectionFrame.Holder.UIListLayout.AbsoluteContentSize.Y
				TweenService:Create(SectionFrame.Chevron, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Rotation = SectionToggled and 0 or 180}):Play()
				if SectionToggled then
					TweenService:Create(SectionFrame.Holder, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, ContentSize)}):Play()
					TweenService:Create(SectionFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, ContentSize + 31)}):Play()
				else
					TweenService:Create(SectionFrame.Holder, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 0)}):Play()
					TweenService:Create(SectionFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 26)}):Play()
				end
			end

			AddConnection(SectionFrame.HeaderButton.MouseButton1Click, function()
				PlayClickSound()
				SetSectionToggled(not SectionToggled)
			end)

			AddConnection(SectionFrame.Holder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
				-- Skip while collapsed so the resize doesn't fight the
				-- collapse tween; expanding recomputes from fresh content.
				if not SectionToggled then return end
				SectionFrame.Size = UDim2.new(1, 0, 0, SectionFrame.Holder.UIListLayout.AbsoluteContentSize.Y + 31)
				SectionFrame.Holder.Size = UDim2.new(1, 0, 0, SectionFrame.Holder.UIListLayout.AbsoluteContentSize.Y)
			end)

			local SectionFunction = {}
			for i, v in next, GetElements(SectionFrame.Holder) do
				SectionFunction[i] = v 
			end
			SectionFunction.OnExpanded = SectionExpanded
			SectionFunction.OnCollapsed = SectionCollapsed

			-- Collapse (false) or expand (true) the section programmatically;
			-- calling Toggle() with no argument flips the current state
			function SectionFunction:Toggle(State)
				if State == nil then
					State = not SectionToggled
				end
				SetSectionToggled(State)
			end

			AddLifecycle(SectionFunction, SectionFrame, SectionConfig)
			return SectionFunction
		end	

		for i, v in next, GetElements(Container) do
			ElementFunction[i] = v 
		end

		if TabConfig.PremiumOnly then
			for i, v in next, ElementFunction do
				ElementFunction[i] = function() end
			end    
			Container:FindFirstChild("UIListLayout"):Destroy()
			Container:FindFirstChild("UIPadding"):Destroy()
			SetChildren(SetProps(MakeElement("TFrame"), {
				Size = UDim2.new(1, 0, 1, 0),
				Parent = Container
			}), {
				AddThemeObject(SetProps(MakeElement("Image", "rbxassetid://3610239960"), {
					Size = UDim2.new(0, 18, 0, 18),
					Position = UDim2.new(0, 15, 0, 15),
					ImageTransparency = 0.4
				}), "Text"),
				AddThemeObject(SetProps(MakeElement("Label", "Unauthorised Access", 14), {
					Size = UDim2.new(1, -38, 0, 14),
					Position = UDim2.new(0, 38, 0, 18),
					TextTransparency = 0.4
				}), "Text"),
				AddThemeObject(SetProps(MakeElement("Image", "rbxassetid://4483345875"), {
					Size = UDim2.new(0, 56, 0, 56),
					Position = UDim2.new(0, 84, 0, 110),
				}), "Text"),
				AddThemeObject(SetProps(MakeElement("Label", "Premium Features", 14), {
					Size = UDim2.new(1, -150, 0, 14),
					Position = UDim2.new(0, 150, 0, 112),
					Font = Enum.Font.Ubuntu
				}), "Text"),
				AddThemeObject(SetProps(MakeElement("Label", "This part of the script is locked to Sirius Premium users. Purchase Premium in the Discord server (sirius.menu/discord)", 12), {
					Size = UDim2.new(1, -200, 0, 14),
					Position = UDim2.new(0, 150, 0, 138),
					TextWrapped = true,
					TextTransparency = 0.4
				}), "Text")
			})
		end

		--// Tab controls //--
		ElementFunction.OnSelected = CreateSignal()
		ElementFunction.OnDeselected = CreateSignal()

		function ElementFunction:Select()
			for _, Tab in next, TabList do
				if Tab ~= self and Tab.Selected and Tab.OnDeselected then
					Tab.Selected = false
					Tab.OnDeselected:Fire()
				end
			end
			self.Selected = true
			for _, Tab in next, TabHolder:GetChildren() do
				if Tab:IsA("TextButton") then
					ApplyTabSelection(Tab, Tab == TabFrame)
				end
			end
			AnimateTabSwitch(Container)
			ElementFunction.OnSelected:Fire()
		end

		function ElementFunction:Hide()
			TabFrame.Visible = false
			Container.Visible = false
		end

		function ElementFunction:Show()
			TabFrame.Visible = true
		end

		function ElementFunction:Destroy()
			-- Remove the tab from the window's tab list so SelectTab/
			-- GetTabs no longer return it after destruction
			for Index, Tab in next, TabList do
				if Tab == self then
					table.remove(TabList, Index)
					break
				end
			end
			TabFrame.Parent = nil
			Container.Parent = nil
		end

		function ElementFunction:SetName(NewName)
			TabFrame.Title.Text = NewName
		end

		function ElementFunction:SetIcon(NewIcon)
			TabFrame.Ico.Image = NewIcon
		end

		-- Locked tabs: dimmed appearance and disabled interaction
		if TabConfig.Locked then
			TabFrame.Ico.ImageTransparency = 0.75
			TabFrame.Title.TextTransparency = 0.75
		end

		function ElementFunction:SetLocked(State)
			TabConfig.Locked = State ~= false
			if TabConfig.Locked then
				local Info = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				TweenService:Create(TabFrame.Ico, Info, {ImageTransparency = 0.75}):Play()
				TweenService:Create(TabFrame.Title, Info, {TextTransparency = 0.75}):Play()
			else
				ApplyTabSelection(TabFrame, TabFrame:GetAttribute("Selected") == true)
			end
			return ElementFunction
		end

		function ElementFunction:GetTitle()
			return TabFrame.Title.Text
		end

		function ElementFunction:Clear()
			for _, Child in next, Container:GetChildren() do
				if Child.Name ~= "UIListLayout" and Child.Name ~= "UIPadding" then
					Child:Destroy()
				end
			end
		end

		if InitialSelected then
			ElementFunction.Selected = true
		end
		table.insert(TabList, ElementFunction)

		return ElementFunction   
	end  

	--// Window controls //--
	-- Window state signals: Window.Resized:Connect(...) / Window.Minimized:Connect(...)
	TabFunction.Resized = CreateSignal()
	TabFunction.Minimized = CreateSignal()
	TabFunction.OnHide = CreateSignal()
	TabFunction.OnShow = CreateSignal()
	TabFunction.OnClose = CreateSignal()
	TabFunction.OnThemeChanged = CreateSignal()

	-- Bridge the library-wide events to the per-window signals so both APIs stay in sync
	RelicLib:On("WindowHidden", function() TabFunction.OnHide:Fire() end)
	RelicLib:On("WindowShown", function() TabFunction.OnShow:Fire() end)
	RelicLib:On("WindowDestroying", function() TabFunction.OnClose:Fire() end)
	RelicLib:On("ThemeChanged", function(...) TabFunction.OnThemeChanged:Fire(...) end)

	function TabFunction:Hide()
		if UIHidden then return end
		UIHidden = true
		SavedSize = MainWindow.Size
		MainWindow.ClipsDescendants = true
		local HideTween = Tween(MainWindow, 0.35, {Size = UDim2.new(0, SavedSize.X.Offset, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		HideTween.Completed:Connect(function()
			MainWindow.Visible = false
			MainWindow.Size = SavedSize
			MainWindow.ClipsDescendants = false
		end)
		RelicLib:Fire("WindowHidden")
	end

	function TabFunction:Show()
		if not UIHidden then return end
		UIHidden = false
		MainWindow.Visible = true
		MainWindow.ClipsDescendants = true
		MainWindow.Size = UDim2.new(0, SavedSize.X.Offset, 0, 0)
		local ShowTween = Tween(MainWindow, 0.45, {Size = SavedSize}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		ShowTween.Completed:Connect(function()
			MainWindow.ClipsDescendants = false
			if RelicLib.KeepWindowOnScreen then
				ClampFrameToParent(MainWindow)
			end
		end)
		RelicLib:Fire("WindowShown")
	end

	function TabFunction:ToggleVisible()
		if UIHidden then
			TabFunction:Show()
		else
			TabFunction:Hide()
		end
	end

	function TabFunction:Minimize()
		if Minimized then
			TweenService:Create(MainWindow, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = MinimizeSavedSize}):Play()
			MinimizeBtn.Ico.Image = "rbxassetid://7072719338"
			task.wait(0.02)
			MainWindow.ClipsDescendants = false
			WindowStuff.Visible = true
			ContentPanel.Visible = true
			WindowTopBarLine.Visible = true
			SearchBox.Visible = true
			ResizeHandle.Visible = true
			if RelicLib.KeepWindowOnScreen then
				ClampFrameToParent(MainWindow)
				task.delay(0.5, function()
					ClampFrameToParent(MainWindow)
				end)
			end
		else
			MinimizeSavedSize = MainWindow.Size
			MainWindow.ClipsDescendants = true
			WindowTopBarLine.Visible = false
			SearchBox.Visible = false
			MinimizeBtn.Ico.Image = "rbxassetid://7072720870"
			ResizeHandle.Visible = false
			TweenService:Create(MainWindow, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, WindowName.TextBounds.X + 210, 0, 50)}):Play()
			task.wait(0.1)
			WindowStuff.Visible = false
			ContentPanel.Visible = false
		end
		Minimized = not Minimized
		RelicLib:Fire("WindowMinimized", Minimized)
		TabFunction.Minimized:Fire(Minimized)
	end

	function TabFunction:Destroy()
		RelicLib:Fire("WindowDestroying")
		Relic:Destroy()
	end

	function TabFunction:GetSize()
		return MainWindow.AbsoluteSize
	end

	function TabFunction:SetSize(Width, Height)
		Tween(MainWindow, 0.25, {Size = UDim2.new(0, math.clamp(Width or 808, 480, 1000), 0, math.clamp(Height or 408, 220, 800))}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TabFunction.Resized:Fire(Width, Height)
	end

	function TabFunction:SetTitle(Title)
		if Title then
			WindowName.Text = Title
		end
	end

	function TabFunction:GetTitle()
		return WindowName.Text
	end

	function TabFunction:SetIcon(Icon)
		if not Icon then return end
		local TopBar = MainWindow:FindFirstChild("TopBar")
		if not TopBar then return end
		local IconLabel = TopBar:FindFirstChild("WindowIcon")
		if not IconLabel then
			IconLabel = AddThemeObject(SetProps(MakeElement("Image", Icon), {
				Size = UDim2.new(0, 22, 0, 22),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Name = "WindowIcon"
			}), "Text")
			IconLabel.Parent = TopBar
			WindowName.Position = UDim2.new(0, 44, 0.5, 0)
			WindowName.Size = UDim2.new(1, -(44 + 190), 0, 24)
		end
		IconLabel.Image = Icon
	end

	function TabFunction:SetPosition(X, Y)
		local Current = MainWindow.Position
		Tween(MainWindow, 0.25, {Position = UDim2.new(0, X or Current.X.Offset, 0, Y or Current.Y.Offset)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end

	function TabFunction:GetPosition()
		return MainWindow.Position
	end

	function TabFunction:GetTabs()
		return table.clone(TabList)
	end

	function TabFunction:GetTab(Name)
		for _, T in ipairs(TabList) do
			if T:GetTitle() == Name then
				return T
			end
		end
		return nil
	end

	function TabFunction:IsHidden()
		return UIHidden
	end

	function TabFunction:IsMinimized()
		return Minimized
	end

	function TabFunction:SelectTab(Tab)
		if type(Tab) == "string" then
			for _, T in ipairs(TabList) do
				if T:GetTitle() == Tab then
					T:Select()
					return T
				end
			end
		else
			for _, T in ipairs(TabList) do
				if T == Tab then
					T:Select()
					return T
				end
			end
		end
		return nil
	end

	-- Programmatic search: sets the search box text and filters elements
	function TabFunction:Search(Text)
		SearchBox.Box.Text = tostring(Text or "")
		return TabFunction
	end

	--// Built-in settings page, opened from the gear button in the control block //--
	local SettingsTab = nil
	local SettingsContainer = nil

	local function BuildSettingsTab()
		SettingsTab = TabFunction:MakeTab({
			Name = "Settings",
			Icon = "rbxassetid://7059346373"
		})

		-- The settings tab is reached through the gear button, so hide its
		-- entry from the tab list and keep it out of search results
		for _, Tab in next, TabHolder:GetChildren() do
			if Tab:IsA("TextButton") and Tab.Title.Text == "Settings" then
				Tab.Visible = false
				Tab:SetAttribute("HiddenTab", true)
				SettingsContainer = TabContainerMap[Tab]
			end
		end

		SettingsTab:AddSection({ Name = "Appearance" })

		-- Register any theme files found in the config folder first so
		-- they appear in the dropdown (executor environments only)
		RelicLib:LoadThemesFromFolder()

		local ThemeDropdown = SettingsTab:AddDropdown({
			Name = "Theme",
			Default = RelicLib:GetTheme(),
			Options = RelicLib:ListThemes(),
			Flag = "RelicTheme",
			Callback = function(Value)
				RelicLib:SetTheme(Value)
			end
		})

		SettingsTab:AddButton({
			Name = "Export Current Theme",
			Callback = function()
				local Success, Result = RelicLib:ExportTheme(RelicLib.SelectedTheme)
				if Success then
					RelicLib:Notify("Theme Exported", "Saved as " .. Result, 3)
				else
					RelicLib:Notify("Export Failed", Result, 4)
				end
			end
		})

		SettingsTab:AddButton({
			Name = "Load Themes From Folder",
			Callback = function()
				if not readfile then
					RelicLib:Notify("Unavailable", "Theme files are not available in this environment.", 4)
					return
				end
				local Loaded = RelicLib:LoadThemesFromFolder()
				ThemeDropdown:Refresh(RelicLib:ListThemes(), true)
				if #Loaded > 0 then
					RelicLib:Notify("Themes Loaded", #Loaded .. " theme(s) imported from files.", 3)
				else
					RelicLib:Notify("No Themes Found", "No .json theme files in the config folder.", 4)
				end
			end
		})

		SettingsTab:AddToggle({
			Name = "Keep window on screen",
			Default = RelicLib.KeepWindowOnScreen,
			Flag = "RelicKeepOnScreen",
			Callback = function(Value)
				RelicLib.KeepWindowOnScreen = Value
			end
		})

		SettingsTab:AddSection({ Name = "Window" })

		SettingsTab:AddButton({
			Name = "Reset Window Size & Position",
			Callback = function()
				Tween(MainWindow, 0.25, {Size = UDim2.new(0, 808, 0, 408), Position = UDim2.new(0.5, -404, 0.5, -204)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				RelicLib:Fire("WindowReset")
			end
		})

		SettingsTab:AddButton({
			Name = "Hide Interface (RightShift)",
			Callback = function()
				TabFunction:Hide()
			end
		})

		SettingsTab:AddSection({ Name = "Config" })

		SettingsTab:AddButton({
			Name = "Save Config",
			Callback = function()
				if writefile then
					SaveCfg(game.GameId)
					RelicLib:Notify("Config Saved", "Your configuration has been saved.", 3)
				else
					RelicLib:Notify("Config Unavailable", "Config saving is not available in this environment.", 4)
				end
			end
		})

		SettingsTab:AddButton({
			Name = "Destroy UI",
			Callback = function()
				RelicLib:Destroy()
			end
		})
	end

	AddConnection(SettingsBtn.MouseButton1Up, function()
		if Minimized or UIHidden then return end
		if not SettingsTab then
			BuildSettingsTab()
		end
		if SettingsContainer and SettingsContainer.Visible then
			-- Already viewing settings: jump back to the first regular tab
			for _, T in ipairs(TabList) do
				if T ~= SettingsTab then
					T:Select()
					break
				end
			end
		else
			SettingsTab:Select()
		end
	end)

	--// Popup: modal dialog with a blurred, darkened backdrop //--
	local ActivePopup = nil

	function TabFunction:SendPopup(PopupConfig)
		PopupConfig = PopupConfig or {}
		local Title = PopupConfig.Title or "Popup"
		local Content = PopupConfig.Content or ""
		local Icon = PopupConfig.Icon
		local WaitTime = math.max(tonumber(PopupConfig.WaitTime) or 0, 0)

		-- Buttons are capped at two; a lone default close button is
		-- added when none are supplied so the popup can always dismiss
		local Buttons = {}
		for Index, ButtonConfig in ipairs(PopupConfig.Buttons or {}) do
			if Index > 2 then break end
			table.insert(Buttons, {
				Name = tostring(ButtonConfig.Name or ("Button" .. Index)),
				Callback = type(ButtonConfig.Callback) == "function" and ButtonConfig.Callback or nil
			})
		end
		if #Buttons == 0 then
			Buttons = {{Name = "OK"}}
		end

		-- Only one popup at a time: dismiss the previous one
		if ActivePopup then
			ActivePopup.Close()
		end

		-- Backdrop: darkens the screen and absorbs clicks (modal)
		local Backdrop = SetProps(MakeElement("Button"), {
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 200,
			Name = "PopupBackdrop",
			Parent = Relic
		})
		Tween(Backdrop, 0.25, {BackgroundTransparency = 0.45})

		-- Screen blur (affects the 3D world only, never the popup itself)
		local Blur = Create("BlurEffect", {Size = 0})
		Blur.Parent = game:GetService("Lighting")
		Tween(Blur, 0.25, {Size = 14})

		-- Size the card to fit the content text
		local TextService = game:GetService("TextService")
		local ContentBounds = TextService:GetTextSize(Content, 14, Enum.Font.Ubuntu, Vector2.new(380, math.huge))
		local ContentHeight = math.clamp(ContentBounds.Y, 18, 150)
		local PopupHeight = 56 + ContentHeight + 10 + 36 + 20

		-- Popup card, themed like the main window
		local PopupFrame = AddThemeObject(SetProps(MakeElement("RoundFrame", Color3.fromRGB(255, 255, 255), 0, 21), {
			Size = UDim2.new(0, 420, 0, PopupHeight),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 201,
			Name = "PopupFrame",
			Parent = Backdrop
		}), "Main")
		AddThemeObject(SetProps(MakeElement("Stroke"), {Thickness = 1.2, Parent = PopupFrame}), "Stroke")

		-- Header: optional icon + title
		local TitleX = 20
		if Icon then
			AddThemeObject(SetProps(MakeElement("Image", Icon), {
				Size = UDim2.new(0, 26, 0, 26),
				Position = UDim2.new(0, 20, 0, 18),
				ZIndex = 202,
				Name = "PopupIcon",
				Parent = PopupFrame
			}), "Text")
			TitleX = 56
		end
		AddThemeObject(SetProps(MakeElement("Label", Title, 17), {
			Size = UDim2.new(1, -(TitleX + 20), 0, 26),
			Position = UDim2.new(0, TitleX, 0, 18),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 202,
			Name = "PopupTitle",
			Parent = PopupFrame
		}), "Text")

		AddThemeObject(SetProps(MakeElement("Label", Content, 14), {
			Size = UDim2.new(1, -40, 0, ContentHeight),
			Position = UDim2.new(0, 20, 0, 56),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 202,
			Name = "PopupContent",
			Parent = PopupFrame
		}), "TextDark")

		local Closed = false
		local function Close()
			if Closed then return end
			Closed = true
			ActivePopup = nil
			Tween(Blur, 0.25, {Size = 0})
			Tween(Backdrop, 0.25, {BackgroundTransparency = 1})
			PopupFrame.ClipsDescendants = true
			Tween(PopupFrame, 0.2, {Size = UDim2.new(0, PopupFrame.Size.X.Offset, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.delay(0.3, function()
				Blur:Destroy()
				Backdrop:Destroy()
			end)
			RelicLib:Fire("PopupClosed")
		end

		-- Buttons (max 2), laid out side by side along the bottom
		local ButtonObjects = {}
		local ButtonWidth, ButtonGap = 130, 10
		local TotalWidth = #Buttons * ButtonWidth + (#Buttons - 1) * ButtonGap
		for Index, ButtonConfig in ipairs(Buttons) do
			local ButtonFrame = AddThemeObject(SetProps(MakeElement("Button"), {
				Size = UDim2.new(0, ButtonWidth, 0, 36),
				Position = UDim2.new(0.5, -TotalWidth / 2 + (Index - 1) * (ButtonWidth + ButtonGap), 1, -56),
				BackgroundTransparency = 0,
				ZIndex = 202,
				Name = "PopupButton" .. Index,
				Parent = PopupFrame
			}), Index == 1 and "Accent" or "Second")
			SetProps(MakeElement("Corner", 0, 8), {Parent = ButtonFrame})
			AddThemeObject(SetProps(MakeElement("Stroke"), {Thickness = 1, Parent = ButtonFrame}), "Stroke")

			local ButtonObject = {
				Frame = ButtonFrame,
				Text = ButtonConfig.Name,
				Callback = ButtonConfig.Callback,
				Enabled = WaitTime <= 0
			}
			table.insert(ButtonObjects, ButtonObject)

			ButtonObject.Label = AddThemeObject(SetProps(MakeElement("Label", ButtonConfig.Name, 14), {
				Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 203,
				Name = "Label",
				Parent = ButtonFrame
			}), "Text")

			if WaitTime > 0 then
				ButtonObject.Label.TextTransparency = 0.5
			end

			AddConnection(ButtonFrame.MouseEnter, function()
				if ButtonObject.Enabled then
					Tween(ButtonFrame, 0.15, {BackgroundTransparency = 0.2})
				end
			end)
			AddConnection(ButtonFrame.MouseLeave, function()
				Tween(ButtonFrame, 0.15, {BackgroundTransparency = 0})
			end)
			AddConnection(ButtonFrame.MouseButton1Click, function()
				if not ButtonObject.Enabled or Closed then return end
				PlayClickSound()
				if ButtonObject.Callback then
					task.spawn(ButtonObject.Callback)
				end
				Close()
			end)
		end

		-- Countdown until the buttons become pressable
		if WaitTime > 0 then
			task.spawn(function()
				local Remaining = math.ceil(WaitTime)
				while Remaining > 0 and not Closed do
					for _, ButtonObject in ipairs(ButtonObjects) do
						ButtonObject.Label.Text = ButtonObject.Text .. " (" .. Remaining .. ")"
					end
					task.wait(1)
						Remaining -= 1
				end
				if not Closed then
					for _, ButtonObject in ipairs(ButtonObjects) do
						ButtonObject.Label.Text = ButtonObject.Text
						Tween(ButtonObject.Label, 0.2, {TextTransparency = 0})
						ButtonObject.Enabled = true
					end
				end
			end)
		end

		ActivePopup = {Close = Close}
		RelicLib:Fire("PopupOpened")
		return ActivePopup
	end

	RelicLib.Window = TabFunction

	return TabFunction
end   

--// Utility functions //--

-- Creates a new hookable signal, the same system used by every element event
function RelicLib:CreateSignal()
	return CreateSignal()
end

-- Smooth tween helper exposed for user code: RelicLib:Tween(Object, Time, Props, Style, Direction)
function RelicLib:Tween(Object, Time, Props, Style, Direction)
	return Tween(Object, Time, Props, Style, Direction)
end

-- Quick notification without building a config table
function RelicLib:Notify(Title, Content, Duration, Image)
	return RelicLib:MakeNotification({
		Name = Title or "Notification",
		Content = Content or "",
		Time = Duration or 5,
		Image = Image or "rbxassetid://4384403532"
	})
end

-- Variant shortcuts: tinted notifications for common outcomes
function RelicLib:Success(Content, Time)
	return RelicLib:MakeNotification({Name = "Success", Content = Content or "", Time = Time or 5, Variant = "Success"})
end

function RelicLib:Warning(Content, Time)
	return RelicLib:MakeNotification({Name = "Warning", Content = Content or "", Time = Time or 5, Variant = "Warning"})
end

function RelicLib:Error(Content, Time)
	return RelicLib:MakeNotification({Name = "Error", Content = Content or "", Time = Time or 5, Variant = "Error"})
end

function RelicLib:Info(Content, Time)
	return RelicLib:MakeNotification({Name = "Info", Content = Content or "", Time = Time or 5, Variant = "Info"})
end

function RelicLib:Color3ToHex(Color)
	return string.format("#%02X%02X%02X", math.floor(Color.R * 255 + 0.5), math.floor(Color.G * 255 + 0.5), math.floor(Color.B * 255 + 0.5))
end

function RelicLib:HexToColor3(Hex)
	Hex = string.gsub(tostring(Hex), "#", "")
	if #Hex == 3 then
		Hex = Hex:gsub("(.)", "%1%1")
	end
	if #Hex ~= 6 then
		return nil
	end
	return Color3.fromRGB(tonumber(Hex:sub(1, 2), 16) or 0, tonumber(Hex:sub(3, 4), 16) or 0, tonumber(Hex:sub(5, 6), 16) or 0)
end

function RelicLib:LerpColor(StartColor, EndColor, Alpha)
	return Color3.new(
		StartColor.R + (EndColor.R - StartColor.R) * Alpha,
		StartColor.G + (EndColor.G - StartColor.G) * Alpha,
		StartColor.B + (EndColor.B - StartColor.B) * Alpha
	)
end

function RelicLib:DeepCopy(Original)
	if type(Original) ~= "table" then
		return Original
	end
	local Copy = {}
	for Key, Value in pairs(Original) do
		if type(Value) == "table" then
			Copy[Key] = RelicLib:DeepCopy(Value)
		else
			Copy[Key] = Value
		end
	end
	return Copy
end

function RelicLib:Round(Number, Decimals)
	local Mult = 10 ^ (Decimals or 0)
	return math.floor(Number * Mult + 0.5) / Mult
end

function RelicLib:GetScreenGui()
	return Relic
end

function RelicLib:GetWindow()
	return RelicLib.Window
end

-- Theme management
function RelicLib:SetTheme(ThemeName)
	if RelicLib.Themes[ThemeName] then
		RelicLib.SelectedTheme = ThemeName
		SetTheme()
		RelicLib:Fire("ThemeChanged", ThemeName)
		return true
	end
	return false
end

function RelicLib:AddTheme(ThemeName, ThemeTable)
	RelicLib.Themes[ThemeName] = ThemeTable
end

function RelicLib:DestroyTheme(ThemeName)
	-- The base "Default" theme cannot be removed
	if ThemeName == "Default" then
		return false
	end
	if RelicLib.Themes[ThemeName] then
		RelicLib.Themes[ThemeName] = nil
		-- If the destroyed theme was active, fall back to Default
		if RelicLib.SelectedTheme == ThemeName then
			RelicLib:ResetTheme()
		end
		return true
	end
	return false
end

function RelicLib:ResetTheme()
	RelicLib.SelectedTheme = "Default"
	SetTheme()
	RelicLib:Fire("ThemeChanged", "Default")
end

function RelicLib:GetTheme()
	return RelicLib.SelectedTheme, RelicLib.Themes[RelicLib.SelectedTheme]
end

function RelicLib:ListThemes()
	local Names = {}
	for ThemeName in pairs(RelicLib.Themes) do
		table.insert(Names, ThemeName)
	end
	table.sort(Names)
	return Names
end

--// Theme file I/O (executor environments only: readfile/writefile/listfiles) //--

-- Every Enum.Font name mapped to its item, so serialized themes can be
-- restored by font name
local FontNameMap = {}
for _, FontValue in ipairs(Enum.Font:GetEnumItems()) do
	FontNameMap[FontValue.Name] = FontValue
end

local function SerializeThemeValue(Value)
	if typeof(Value) == "Color3" then
		return {R = math.floor(Value.R * 255 + 0.5), G = math.floor(Value.G * 255 + 0.5), B = math.floor(Value.B * 255 + 0.5)}
	elseif typeof(Value) == "EnumItem" then
		return Value.Name
	end
	return Value
end

local function DeserializeThemeValue(Value)
	if type(Value) == "table" and type(Value.R) == "number" and type(Value.G) == "number" and type(Value.B) == "number" then
		return Color3.fromRGB(Value.R, Value.G, Value.B)
	elseif type(Value) == "string" and FontNameMap[Value] then
		return FontNameMap[Value]
	end
	return Value
end

local function GetThemeFolderPath()
	local Folder = RelicLib.Folder or "Relic"
	if isfolder and makefolder and not isfolder(Folder) then
		makefolder(Folder)
	end
	return Folder
end

-- Writes a theme to <config folder>/<name>.json. Returns true and the
-- path on success, or false and an error message.
function RelicLib:ExportTheme(ThemeName, FileName)
	if not writefile then
		return false, "File writing is not available in this environment"
	end
	ThemeName = ThemeName or RelicLib.SelectedTheme
	local Theme = RelicLib.Themes[ThemeName]
	if not Theme then
		return false, "Theme not found"
	end
	local Data = {Name = ThemeName, Values = {}}
	for Key, Value in pairs(Theme) do
		Data.Values[Key] = SerializeThemeValue(Value)
	end
	local Path = GetThemeFolderPath() .. "/" .. (FileName or ThemeName) .. ".json"
	writefile(Path, HttpService:JSONEncode(Data))
	return true, Path
end

-- Reads a theme file from the config folder and registers it. Returns
-- the theme name on success, or nil and an error message.
function RelicLib:ImportTheme(FileName)
	if not readfile then
		return nil, "File reading is not available in this environment"
	end
	if type(FileName) ~= "string" or FileName == "" then
		return nil, "Invalid file name"
	end
	local Name = string.gsub(FileName, "\\", "/")
	Name = string.match(Name, "([^/]+)%.json$") or string.match(Name, "([^/]+)$") or FileName
	local Path = GetThemeFolderPath() .. "/" .. Name .. ".json"
	local Success, Result = pcall(function()
		return HttpService:JSONDecode(readfile(Path))
	end)
	if not Success or type(Result) ~= "table" or type(Result.Values) ~= "table" then
		return nil, "Invalid theme file"
	end
	local Theme = {}
	for Key, Value in pairs(Result.Values) do
		Theme[Key] = DeserializeThemeValue(Value)
	end
	local ThemeName = tostring(Result.Name or Name)
	RelicLib.Themes[ThemeName] = Theme
	RelicLib:Fire("ThemeImported", ThemeName)
	return ThemeName
end

-- Scans the config folder for .json theme files and imports every valid
-- one (executor environments with listfiles only). Returns the loaded names.
function RelicLib:LoadThemesFromFolder()
	if not listfiles or not readfile then
		return {}
	end
	local Folder = GetThemeFolderPath()
	local Success, Files = pcall(listfiles, Folder)
	if not Success or type(Files) ~= "table" then
		return {}
	end
	local Loaded = {}
	for _, Path in ipairs(Files) do
		if type(Path) == "string" and string.sub(Path, -5):lower() == ".json" then
			local ThemeName = RelicLib:ImportTheme(Path)
			if ThemeName then
				table.insert(Loaded, ThemeName)
			end
		end
	end
	return Loaded
end

function RelicLib:GetFlag(Flag)
	local FlagObject = RelicLib.Flags[Flag]
	if FlagObject then
		return FlagObject.Value
	end
	return nil
end

function RelicLib:SetFlag(Flag, Value)
	local FlagObject = RelicLib.Flags[Flag]
	if FlagObject and FlagObject.Set then
		FlagObject:Set(Value)
	end
end

function RelicLib:GetAllFlags()
	local Result = {}
	for Name, FlagObject in pairs(RelicLib.Flags) do
		Result[Name] = FlagObject.Value
	end
	return Result
end

-- Short aliases from the modernized API spec
function RelicLib:Get(Flag)
	return RelicLib:GetFlag(Flag)
end

function RelicLib:Set(Flag, Value)
	RelicLib:SetFlag(Flag, Value)
end

-- Element lookup by flag (elements with a Flag are registered in RelicLib.Flags)
function RelicLib:GetElement(Flag)
	return RelicLib.Flags[Flag]
end

-- Broader lookup: flag first, then element name (SetName keeps it current)
function RelicLib:Find(Name)
	local FlagObject = RelicLib.Flags[Name]
	if FlagObject then
		return FlagObject
	end
	for _, Object in ipairs(RelicLib.ElementRegistry) do
		if Object.Name == Name then
			return Object
		end
	end
	return nil
end

-- Window registry for future multi-window support
function RelicLib:GetWindows()
	local Windows = {}
	if RelicLib.Window then
		table.insert(Windows, RelicLib.Window)
	end
	return Windows
end

-- Theme registry aliases
function RelicLib:RegisterTheme(Name, ThemeTable)
	RelicLib:AddTheme(Name, ThemeTable)
end

function RelicLib:RemoveTheme(Name)
	RelicLib:DestroyTheme(Name)
end

-- Flag helpers
function RelicLib:HasFlag(Flag)
	return RelicLib.Flags[Flag] ~= nil
end

function RelicLib:GetFlags()
	return RelicLib:GetAllFlags()
end

-- Groups: batch Show/Hide/Enable/Disable/Destroy across elements and groups
function RelicLib:CreateGroup()
	local Group = {}
	local Members = {}

	local function Operate(Method)
		for _, Member in ipairs(Members) do
			if type(Member[Method]) == "function" then
				Member[Method](Member)
				end
		end
		return Group
	end

	function Group:Add(...)
		for _, Item in ipairs({...}) do
			if type(Item) == "table" and Item ~= Group then
				table.insert(Members, Item)
			end
		end
		return Group
	end

	function Group:Remove(Item)
		local Index = table.find(Members, Item)
		if Index then
			table.remove(Members, Index)
		end
		return Group
	end

	function Group:Clear()
		table.clear(Members)
		return Group
	end

	function Group:GetMembers()
		return table.clone(Members)
	end

	function Group:Count()
		return #Members
	end

	function Group:Hide()
		return Operate("Hide")
	end

	function Group:Show()
		return Operate("Show")
	end

	function Group:Enable()
		return Operate("Enable")
	end

	function Group:Disable()
		return Operate("Disable")
	end

	function Group:Destroy()
		return Operate("Destroy")
	end

	return Group
end

function RelicLib:Destroy()
	RelicLib:Fire("Destroying")
	Relic:Destroy()
end

--// ==================================================================== //--
--// Cross-library compatibility layer + drop-in script loader          //--
--// Drop any example script as a ModuleScript inside the "Scripts"    //--
--// folder next to this module and it runs automatically. Scripts      //--
--// written for other libraries (Orion, Rayfield, Kavo, Fluent,       //--
--// Linoria-style naming) are translated to the Relic API, and the    //--
--// usual library globals (OrionLib, Rayfield, ...) are provided.     //--
--// ==================================================================== //--

local CompatRunService = game:GetService("RunService")

--// Minimal environment shims so pasted exploit-style scripts that call
--// getgenv/writefile/readfile don't error outright in a normal Roblox
--// client. File writes are kept in memory for the session. //--
local ShimFiles = {}
local function ShimEnvironment()
	if rawget(_G, "getgenv") == nil then
		_G.getgenv = function() return _G end
		_G.setclipboard = function() end
		_G.writefile = function(File, Content) ShimFiles[tostring(File)] = tostring(Content) end
		_G.readfile = function(File) return ShimFiles[tostring(File)] or "" end
		_G.isfile = function(File) return ShimFiles[tostring(File)] ~= nil end
		_G.isfolder = function() return true end
		_G.makefolder = function() end
		_G.listfiles = function() return {} end
		_G.request = _G.request or function() return {StatusCode = 200, Body = ""} end
	end
end

--// Generic proxy: unknown members pass through to the wrapped object,
--// so native Relic methods still work on compat objects. //--
local function MakeProxy(Target, Extra)
	local Proxy = Extra or {}
	setmetatable(Proxy, {
		__index = function(_, Key)
			local Value = Target[Key]
			if type(Value) == "function" then
				local Bound = function(_, ...) return Value(Target, ...) end
				Proxy[Key] = Bound
				return Bound
			end
			return Value
		end
	})
	return Proxy
end

local function MapKeys(Config, Map)
	if type(Config) ~= "table" then return Config end
	local Out = {}
	for Key, Value in pairs(Config) do
		local Mapped = Map[Key]
		if Mapped then
			Out[Mapped] = Value
		else
			Out[Key] = Value
		end
	end
	return Out
end

--// Icon normalization: Rayfield passes lucide icon names ("home"),
--// numeric asset ids, or asset urls. Asset ids/urls are normalized and
--// lucide names pass through for Relic's own icon pack to resolve. //--
local function NormalizeIcon(Icon)
	if type(Icon) == "number" then
		return "rbxassetid://" .. Icon
	elseif type(Icon) == "string" then
		if Icon:match("^%d+$") then
			return "rbxassetid://" .. Icon
		end
		if Icon:sub(1, 12) == "rbxassetid://" or Icon:sub(1, 8) == "https://" then
			return Icon
		end
		-- Lucide/feather icon names ("home", "settings") resolve through
		-- Relic's own icon pack, so pass them through instead of dropping them.
		return Icon
	end
	return Icon
end

--// Translates another library's element config keys into Relic's. //--
local function TranslateElementConfig(Alias, Config)
	if type(Config) ~= "table" then return Config end
	-- Rayfield Gen2 uses lowercase keys (name/value/range/description/...);
	-- map them up front so classic (Title/CurrentValue) and Gen2 scripts
	-- both translate correctly.
	Config = MapKeys(Config, {
		name = "Name", value = "Default", range = "Range", description = "Tooltip",
		suffix = "ValueName", increment = "Increment", options = "Options",
		callback = "Callback", flag = "Flag", hold = "Hold", placeholder = "Placeholder",
		multiSelect = "Multiple", numeric = "Numeric",
	})
	if Alias == "CreateText" then
		Config = MapKeys(Config, {text = "Content", Name = "Text"})
	elseif Alias == "CreateDivider" then
		Config = MapKeys(Config, {text = "Text"})
	elseif Alias == "CreateConsole" then
		Config = MapKeys(Config, {text = "Default"})
	end
	if Alias == "CreateSlider" then
		Config = MapKeys(Config, {CurrentValue = "Default", Suffix = "ValueName", Title = "Name"})
		if type(Config.Range) == "table" then
			Config.Min = Config.Range[1] or Config.Range.min or Config.Min
			Config.Max = Config.Range[2] or Config.Range.max or Config.Max
			Config.Range = nil
		end
	elseif Alias == "CreateToggle" then
		Config = MapKeys(Config, {CurrentValue = "Default", Title = "Name", Info = "Tooltip"})
	elseif Alias == "CreateDropdown" then
		Config = MapKeys(Config, {OptionList = "Options", CurrentOption = "Default", MultipleOptions = "Multiple", MultiSelection = "Multiple", Title = "Name", Info = "Tooltip"})
	elseif Alias == "CreateInput" or Alias == "CreateTextbox" then
		Config = MapKeys(Config, {CurrentText = "Default", PlaceholderText = "Placeholder", RemoveTextAfterFocus = "TextDisappear", RemoveTextAfterFocusLost = "TextDisappear", Title = "Name", Info = "Tooltip"})
	elseif Alias == "CreateKeybind" or Alias == "CreateBind" then
		Config = MapKeys(Config, {CurrentKeybind = "Default", HoldToInteract = "Hold", Title = "Name", Info = "Tooltip"})
		-- Rayfield gen1 accepts key names as strings ("K"); Relic wants the enum
		if type(Config.Default) == "string" then
			local Key = Enum.KeyCode[string.upper(Config.Default)]
			if Key then Config.Default = Key end
		end
	elseif Alias == "CreateColorPicker" or Alias == "CreateColorpicker" then
		-- Rayfield gen1 names the starting color "Color"
		Config = MapKeys(Config, {CurrentColor = "Default", Color = "Default", color = "Default", Title = "Name", Info = "Tooltip"})
	elseif Alias == "CreateButton" then
		Config = MapKeys(Config, {Title = "Name", Info = "Tooltip"})
	elseif Alias == "CreateParagraph" then
		Config = MapKeys(Config, {Title = "Text", Name = "Text"})
	elseif Alias == "CreateSection" or Alias == "CreateLabel" or Alias == "CreateTab" then
		Config = MapKeys(Config, {Title = "Name"})
	elseif Alias == "CreateStat" then
		local StatNumber = Config.Default
		if StatNumber == nil then StatNumber = Config.Text end
		Config.Text = (Config.prefix or "") .. tostring(StatNumber or "")
		Config.Name = nil
	end
	return Config
end

--// Element wrapper: for buttons and paragraphs a string Set renames
--// the element (Rayfield's Button:Set("New Text")), while every other
--// element's Set changes its state. Gen2 conveniences (SetTitle, SetText,
--// Append, Clear, Copy, Lock/Unlock, lowercase .value reads) ride along
--// so pasted Gen2 scripts run unchanged. //--
local function WrapElement(Element, Alias, Config)
	local Proxy = {}
	local RenameOnString = (Alias == "CreateButton" or Alias == "CreateParagraph")
	local StatValue = nil
	if Alias == "CreateStat" and type(Config) == "table" then
		StatValue = Config.value or Config.Default or 0
	end
	local function DisplayStat()
		if Element.Set then
			Element:Set((Config and Config.prefix or "") .. tostring(StatValue))
		end
	end
	function Proxy:Set(Value, Arg2)
		if Alias == "CreateStat" and type(Value) == "number" then
			StatValue = Value
			DisplayStat()
		elseif RenameOnString and type(Value) == "string" then
			if Element.SetName then Element:SetName(Value) end
			if Alias == "CreateParagraph" and Element.Set and Arg2 ~= nil then
				Element:Set(Arg2)
			end
		elseif Value == nil then
			-- Button:Set(nil, "New Interaction") from Arrayfield-style
			-- scripts: nil means "keep the name"; the second argument only
			-- swaps the interact hint, which Relic buttons don't render.
		elseif Element.Set then
			Element:Set(Value)
		end
		return Proxy
	end
	function Proxy:SetTitle(Text)
		if Element.SetName then Element:SetName(Text) end
		return Proxy
	end
	function Proxy:SetText(Text)
		if Element.SetText then
			Element:SetText(Text)
		elseif Element.Set and (Alias == "CreateConsole" or Alias == "CreateText") then
			Element:Set(Text)
		end
		return Proxy
	end
	function Proxy:Append(Line)
		if Element.Set then
			Element:Set(tostring(Element.Value or "") .. "\n" .. tostring(Line))
		end
		return Proxy
	end
	function Proxy:Clear()
		if Element.Set then Element:Set("") end
		return Proxy
	end
	function Proxy:Copy()
		local Clipboard = rawget(_G, "setclipboard")
		if Clipboard and Element.Value ~= nil then
			pcall(Clipboard, tostring(Element.Value))
			return true
		end
		return false
	end
	function Proxy:Lock()
		if Element.Hide then Element:Hide() end
		return Proxy
	end
	function Proxy:Unlock()
		if Element.Show then Element:Show() end
		return Proxy
	end
	local Wrapped = MakeProxy(Element, Proxy)
	-- Gen2 scripts read element state through the lowercase `.value`;
	-- Rayfield gen1 scripts read CurrentValue/CurrentOption/CurrentKeybind/
	-- CurrentText/Color/Title on the element instead.
	local MT = getmetatable(Wrapped)
	local RawIndex = MT and MT.__index
	if RawIndex then
		MT.__index = function(P, Key)
			if Key == "value" then
				if StatValue ~= nil then return StatValue end
				return Element.Value
			end
			if Key == "CurrentValue" or Key == "CurrentOption"
				or Key == "CurrentKeybind" or Key == "CurrentText" then
				return Element.Value
			end
			if Key == "Color" or Key == "Title" then
				local Existing = RawIndex(P, Key)
				if Existing ~= nil then return Existing end
				if Key == "Title" and Element.Name ~= nil then return Element.Name end
				return Element.Value
			end
			return RawIndex(P, Key)
		end
	end
	return Wrapped
end

--// Tab/Section wrapper: Create*/AddTab/add_* aliases with translation. //--
local function WrapContainer(Container)
	local Proxy = {}

	local ElementAliases = {
		CreateButton = "AddButton", CreateToggle = "AddToggle", CreateSlider = "AddSlider",
		CreateDropdown = "AddDropdown", CreateSection = "AddSection", CreateLabel = "AddLabel",
		CreateParagraph = "AddParagraph", CreateKeybind = "AddBind", CreateBind = "AddBind",
		CreateTextbox = "AddTextbox", CreateInput = "AddTextbox",
		CreateColorPicker = "AddColorpicker", CreateColorpicker = "AddColorpicker",
		-- Rayfield Gen2 extras mapped to the closest Relic element
		CreateText = "AddParagraph", CreateDivider = "AddLabel", CreateStat = "AddLabel",
		CreateProgress = "AddSlider", CreateConsole = "AddTextbox",
	}
	for Alias, Real in pairs(ElementAliases) do
		Proxy[Alias] = function(_, Config, Arg2)
			-- Rayfield conventions: CreateTab/CreateSection accept plain
			-- strings, CreateSection("Name") / CreateParagraph takes Title+Content
			if Alias == "CreateSection" and type(Config) == "string" then
				Config = {Name = Config}
			elseif Alias == "CreateLabel" and type(Config) == "string" then
				-- Rayfield gen1: CreateLabel(Text, Icon, Color, IgnoreTheme)
				Config = {Text = Config, Icon = Arg2}
			elseif Alias == "CreateParagraph" and type(Config) == "string" then
				Config = {Name = Config, Content = Arg2}
			end
			if type(Config) == "table" and Config.Icon ~= nil then
				Config.Icon = NormalizeIcon(Config.Icon)
			end
			-- Rayfield gen1: elements may target a section through
			-- SectionParent; dispatch to that section so they land
			-- inside it instead of flat in the tab.
			local Target = Container
			if type(Config) == "table" and type(Config.SectionParent) == "table" then
				Target = Config.SectionParent
			end
			local Ok, Result = pcall(Target[Real], Target, TranslateElementConfig(Alias, Config))
			if Ok then return WrapElement(Result, Alias, Config) end
			warn("[RelicLib] " .. Alias .. " failed: " .. tostring(Result))
		end
	end

	-- Linoria-style lowercase aliases (add_button, add_toggle, ...)
	local LowercaseAliases = {
		add_button = "AddButton", add_toggle = "AddToggle", add_slider = "AddSlider",
		add_dropdown = "AddDropdown", add_bind = "AddBind", add_textbox = "AddTextbox",
		add_label = "AddLabel", add_paragraph = "AddParagraph", add_section = "AddSection",
		add_colorpicker = "AddColorpicker", add_keybind = "AddBind", add_header = "AddLabel",
	}
	local LowercaseKeyMap = {
		text = "Name", min = "Min", max = "Max", default = "Default", suffix = "ValueName",
		increment = "Increment", options = "Options", callback = "Callback", flag = "Flag",
		save = "Save", hold = "Hold", placeholder = "Placeholder", color = "Color",
	}
	for Alias, Real in pairs(LowercaseAliases) do
		Proxy[Alias] = function(_, Config)
			local Ok, Result = pcall(Container[Real], Container, MapKeys(Config, LowercaseKeyMap))
			if Ok then return WrapElement(Result, Alias, Config) end
			warn("[RelicLib] " .. Alias .. " failed: " .. tostring(Result))
		end
	end

	-- Gen2 groups: column layouts aren't supported, so a group is the
	-- container itself and its elements stack in the same tab.
	function Proxy:CreateGroup()
		return Proxy
	end

	-- Section elements in Relic live on the section itself; mirror the
	-- element aliases there too when the container exposes them.
	return MakeProxy(Container, Proxy)
end

local function WrapWindow(Window)
	local Proxy = {}
	local LastTab = nil
	local function NewTab(Config)
		local Tab = WrapContainer(Window:MakeTab(Config))
		LastTab = Tab
		return Tab
	end
	-- Rayfield: Window:CreateTab("Main", "home") — positional title + icon
	function Proxy:CreateTab(Config, Icon)
		if type(Config) == "string" then
			Config = {Name = Config, Icon = Icon}
		elseif type(Config) == "table" and Icon ~= nil then
			Config.Icon = Config.Icon or Icon
		end
		if type(Config) == "table" and Config.Icon ~= nil then
			Config.Icon = NormalizeIcon(Config.Icon)
		end
		return NewTab(TranslateElementConfig("CreateTab", Config))
	end
	function Proxy:AddTab(Config, Icon)
		if type(Config) == "string" then
			Config = {Name = Config, Icon = Icon}
		end
		return NewTab(Config)
	end
	-- Rayfield Gen2 window extras: rail sections have no sidebar equivalent
	-- in Relic, toasts/popups become notifications, Navigate selects a tab.
	function Proxy:CreateSection() end
	function Proxy:CreateGroup()
		if not LastTab then
			LastTab = NewTab({Name = "Group"})
		end
		return LastTab
	end
	function Proxy:Notify(Config)
		Config = Config or {}
		return RelicLib:MakeNotification({
			Name = Config.Title or Config.title or Config.Name or Config.name,
			Content = Config.Content or Config.content or "",
			Image = Config.Image or Config.image,
			Time = Config.Duration or Config.duration or 4,
		})
	end
	function Proxy:Navigate(Name)
		if Name ~= nil and Window.SelectTab then
			pcall(Window.SelectTab, Window, Name)
		end
	end
	function Proxy:Toast(Config)
		Config = Config or {}
		return RelicLib:MakeNotification({Name = Config.Title or Config.title or "Notice", Content = Config.Content or Config.content or "", Time = 3})
	end
	function Proxy:Popup(Config)
		Config = Config or {}
		return RelicLib:MakeNotification({Name = Config.Title or Config.title or "", Content = Config.Content or Config.content or "", Time = 6})
	end
	function Proxy:RegisterTranslations() end
	function Proxy:SetLocale() end
	return MakeProxy(Window, Proxy)
end

--// The compat library: looks like Rayfield/Fluent but is Relic. //--
local Compat = {}
function Compat:CreateWindow(Config)
	Config = MapKeys(Config or {}, {Title = "Name", LoadingTitle = "IntroText", LoadingSubtitle = "SubText", name = "Name", subtitle = "SubText"})
	-- Rayfield Gen2: configuration = {autoSave = ..., autoLoad = ..., fileName = ...}
	if type(Config.configuration) == "table" then
		Config.SaveConfig = Config.configuration.autoSave
		Config.ConfigFolder = Config.configuration.fileName or Config.ConfigFolder
		Config.configuration = nil
	end
	if type(Config.KeybindSettings) == "table" then
		Config.ToggleKeybind = Config.KeybindSettings.CurrentKeybind or Config.ToggleKeybind
		Config.KeybindSettings = nil
	end
	-- Rayfield: Keybinds = {ToggleUI = {Title = "...", Key = Enum.KeyCode.End}}
	if type(Config.Keybinds) == "table" and type(Config.Keybinds.ToggleUI) == "table" then
		Config.ToggleKeybind = Config.Keybinds.ToggleUI.Key or Config.ToggleKeybind
		Config.Keybinds = nil
	end
	if type(Config.ConfigurationSaving) == "table" then
		Config.SaveConfig = Config.ConfigurationSaving.Enabled
		Config.ConfigFolder = Config.ConfigurationSaving.FolderName
			or Config.ConfigurationSaving.FileName or Config.ConfigFolder
		Config.ConfigurationSaving = nil
	end
	-- Rayfield gen1: ToggleUIKeybind may be a key name string ("K")
	if type(Config.ToggleKeybind) == "string" then
		Config.ToggleKeybind = Enum.KeyCode[string.upper(Config.ToggleKeybind)] or Config.ToggleKeybind
	end
	-- Rayfield gen1: a window Icon implies the icon is shown
	if Config.Icon ~= nil and Config.ShowIcon == nil then
		Config.ShowIcon = true
		if type(Config.Icon) == "number" then
			Config.Icon = NormalizeIcon(Config.Icon)
		end
	end
	-- Rayfield gen1 themes map onto the closest Relic theme
	local ThemeName = Config.Theme
	Config.Theme = nil
	local Window = WrapWindow(RelicLib:MakeWindow(Config))
	if type(ThemeName) == "string" then
		local ThemeMap = {
			Default = "Default", Light = "Light", Ocean = "Midnight",
			Amethyst = "Midnight", DarkBlue = "Midnight", Green = "Emerald",
			AmberGlow = "Sand", Bloom = "Crimson", Serenity = "Light",
		}
		pcall(function()
			RelicLib:SetTheme(ThemeMap[ThemeName] or ThemeName)
		end)
	end
	return Window
end
function Compat:Notify(Config)
	if type(Config) == "table" then
		return RelicLib:MakeNotification({
			Name = Config.Title or Config.title or Config.Name or Config.name,
			Content = Config.Content or Config.content,
			Image = Config.Image or Config.image,
			Time = Config.Duration or Config.duration or 4,
		})
	elseif type(Config) == "string" then
		return RelicLib:MakeNotification({Name = Config, Content = "", Time = 4})
	end
end
function Compat:Destroy()
	RelicLib:Destroy()
end

--// Rayfield gen1 drives saved state through RayfieldLibrary.Flags:
-- Flags[name]:Set(value) plus CurrentValue/CurrentOption/CurrentKeybind/
-- Color reads. Wrap flag elements lazily so gen1-style state properties
-- and Relic's own element methods both work. //--
local CompatFlags = setmetatable({}, {
	__index = function(_, Key)
		local Flag = RelicLib.Flags[Key]
		if Flag == nil then return nil end
		local Wrapped = WrapElement(Flag, "CreateToggle", nil)
		rawset(CompatFlags, Key, Wrapped)
		return Wrapped
	end,
	__newindex = function(_, Key, Value)
		local Flag = RelicLib.Flags[Key]
		if Flag and Flag.Set and type(Value) ~= "table" then
			Flag:Set(Value)
		else
			rawset(CompatFlags, Key, Value)
		end
	end,
})
Compat.Flags = CompatFlags

MakeProxy(RelicLib, Compat)
RelicLib.Compat = Compat

--// Global aliases so pasted scripts referencing a library global by
--// name resolve to Relic (Orion-style naming is native, Create*-style
--// naming goes through the compat wrapper). //--
local GlobalAliases = {
	OrionLib = RelicLib, Kavo = RelicLib, KavoUI = RelicLib, RelicLib = RelicLib,
	Rayfield = Compat, RayfieldLibrary = Compat, Fluent = Compat, Library = Compat,
}

--// Loads every ModuleScript inside the "Scripts" folder next to this
--// module. A script may either use the library globals directly or
--// `return function(Lib) ... end` to receive the library. //--
function RelicLib:LoadScripts()
	if not CompatRunService:IsClient() then return end
	ShimEnvironment()
	for Name, Lib in pairs(GlobalAliases) do
		if rawget(_G, Name) == nil then
			_G[Name] = Lib
		end
	end
	local ScriptsFolder = script.Parent and script.Parent:FindFirstChild("Scripts")
	if not ScriptsFolder then return end
	for _, Child in ipairs(ScriptsFolder:GetChildren()) do
		if Child:IsA("ModuleScript") then
			task.spawn(function()
				local Ok, Result = pcall(require, Child)
				if Ok then
					if type(Result) == "function" then
					pcall(Result, RelicLib)
				end
			else
				warn("[RelicLib] Script '" .. Child.Name .. "' failed: " .. tostring(Result))
			end
			end)
			end
	end
end

-- Drop-in scripts load as soon as the library is required on a client
if CompatRunService:IsClient() then
	task.defer(function()
		RelicLib:LoadScripts()
	end)
end

return RelicLib
