--!nocheck
--!nolint

local Players, UserInputService, RunService, HttpService, Support = (function()
	local Cloneref = cloneref or function(Service) return Service end
	local Support = {}
	Support.CoreGui = Cloneref(game:GetService("CoreGui"))
	Support.ContentProvider = Cloneref(game:GetService("ContentProvider"))
	Support.TextService = Cloneref(game:GetService("TextService"))
	Support.GetGenv = typeof(getgenv) == "function" and getgenv or nil
	Support.GetHui = typeof(gethui) == "function" and gethui or nil
	Support.LoadString = typeof(loadstring) == "function" and loadstring or nil
	Support.IsFile = typeof(isfile) == "function" and isfile or nil
	Support.ReadFile = typeof(readfile) == "function" and readfile or nil
	Support.WriteFile = typeof(writefile) == "function" and writefile or nil
	Support.DeleteFile = typeof(delfile) == "function" and delfile or nil
	Support.IsFolder = typeof(isfolder) == "function" and isfolder or nil
	Support.MakeFolder = typeof(makefolder) == "function" and makefolder or nil
	Support.ListFiles = typeof(listfiles) == "function" and listfiles or nil
	Support.GetCustomAsset = typeof(getcustomasset) == "function" and getcustomasset or nil
	Support.SetClipboard = typeof(setclipboard) == "function" and setclipboard or nil

	function Support.CreateFolder(Path: string)
		if not (Support.IsFolder and Support.MakeFolder) then return end
		local Ok, Exists = pcall(Support.IsFolder, Path)
		if Ok and not Exists then pcall(Support.MakeFolder, Path) end
	end

	function Support.ReadText(Path: string): string?
		if not (Support.ReadFile and Support.IsFile) then return nil end
		local Ok, Exists = pcall(Support.IsFile, Path)
		if not Ok or not Exists then return nil end
		local Read, Data = pcall(Support.ReadFile, Path)
		if not Read then return nil end
		return Data
	end

	function Support.WriteText(Path: string, Text: string): boolean
		if not Support.WriteFile then return false end
		Support.CreateFolder("Immortal Project")
		local Ok = pcall(Support.WriteFile, Path, Text)
		return Ok
	end

	function Support.DeletePath(Path: string)
		if not (Support.DeleteFile and Support.IsFile) then return end
		pcall(function()
			if Support.IsFile(Path) then Support.DeleteFile(Path) end
		end)
	end

	return Cloneref(game:GetService("Players")), Cloneref(game:GetService("UserInputService")), Cloneref(game:GetService("RunService")), Cloneref(game:GetService("HttpService")), Support
end)()

local IsMobile
if RunService:IsStudio() then
	IsMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
else
	local Ok, Platform = pcall(function() return UserInputService:GetPlatform() end)
	IsMobile = Ok and (Platform == Enum.Platform.Android or Platform == Enum.Platform.IOS)
end

local Vec2, Dim2 = Vector2.new, UDim2.new
local Offset = UDim2.fromOffset
local RGB = Color3.fromRGB
local Floor, Round = math.floor, math.round
local Full = 99
local Inter = "rbxassetid://12187365364"

local Metrics = {
	Pad = 10, Gap = 6, SectionGap = 10,
	Radius = 3, SmallRadius = 2, CardRadius = 4, PillRadius = 5, PopupRadius = 5, FloatRadius = 6, WindowRadius = 6,
	WindowW = 586, WindowH = 466, MinWindowW = 520, MinWindowH = 380, SidebarW = 136, WindowInset = 6, ContentX = 142, ColumnW = 207,
	TabW = 116, TabH = 28, TabPitch = 32, CategoryToTab = 25, TabToCategory = 25, FirstCategory = 68, SearchH = 28,
	Row = 16, HeaderH = 24, HeaderDescH = 40,
	DividerH = 9, SliderH = 33, DropdownH = 47, InputH = 26, ButtonH = 28, ListRowH = 24,
	ToggleW = 28, ToggleH = 16, ToggleKnob = 10, Knob = 11, PickerKnob = 8, TrackH = 9, TrackY = 24, TrackInset = 5,
	ChipH = 16, ValueChipH = 17, Swatch = 14, ChipGap = 2,
}

local Themes = {
	["Immortal Project"] = {
		Background = RGB(11, 11, 11), Tab = RGB(17, 17, 17), Outline = RGB(38, 38, 38), Inline = RGB(21, 21, 21),
		Text = RGB(255, 255, 255), InactiveText = RGB(160, 160, 160), Accent = RGB(255, 11, 98), Element = RGB(28, 28, 28),
		Gradient = RGB(61, 61, 61), Shadow = RGB(0, 0, 0), HoveredElement = RGB(42, 42, 42),
	},
	Afterglow = {
		Background = RGB(34, 28, 25), Tab = RGB(30, 23, 20), Outline = RGB(60, 46, 38), Inline = RGB(42, 33, 29),
		Text = RGB(240, 232, 226), InactiveText = RGB(140, 122, 110), Accent = RGB(255, 145, 60), Element = RGB(49, 34, 27),
		Gradient = RGB(172, 167, 163), Shadow = RGB(0, 0, 0), HoveredElement = RGB(70, 51, 42),
	},
	Frostbite = {
		Background = RGB(22, 30, 38), Tab = RGB(16, 25, 32), Outline = RGB(42, 58, 72), Inline = RGB(27, 38, 47),
		Text = RGB(228, 240, 248), InactiveText = RGB(114, 136, 152), Accent = RGB(86, 219, 255), Element = RGB(28, 39, 52),
		Gradient = RGB(164, 172, 178), Shadow = RGB(0, 0, 0), HoveredElement = RGB(44, 60, 74),
	},
	Volt = {
		Background = RGB(24, 24, 20), Tab = RGB(18, 18, 14), Outline = RGB(54, 54, 40), Inline = RGB(32, 32, 26),
		Text = RGB(242, 242, 226), InactiveText = RGB(134, 134, 112), Accent = RGB(255, 250, 76), Element = RGB(32, 32, 26),
		Gradient = RGB(170, 170, 158), Shadow = RGB(0, 0, 0), HoveredElement = RGB(58, 58, 44),
	},
	Obsidian = {
		Background = RGB(16, 16, 18), Tab = RGB(12, 11, 14), Outline = RGB(44, 42, 52), Inline = RGB(24, 24, 29),
		Text = RGB(234, 232, 244), InactiveText = RGB(118, 114, 134), Accent = RGB(159, 109, 255), Element = RGB(24, 23, 31),
		Gradient = RGB(166, 164, 175), Shadow = RGB(0, 0, 0), HoveredElement = RGB(236, 240, 248),
	},
	["Sakura Drift"] = {
		Background = RGB(38, 28, 34), Tab = RGB(32, 23, 29), Outline = RGB(70, 50, 62), Inline = RGB(48, 35, 43),
		Text = RGB(248, 234, 242), InactiveText = RGB(150, 122, 138), Accent = RGB(255, 155, 205), Element = RGB(44, 46, 48),
		Gradient = RGB(176, 166, 172), Shadow = RGB(0, 0, 0), HoveredElement = RGB(77, 53, 67),
	},
	["Neon Mirage"] = {
		Background = RGB(22, 16, 34), Tab = RGB(17, 12, 28), Outline = RGB(54, 40, 82), Inline = RGB(32, 23, 48),
		Text = RGB(238, 232, 252), InactiveText = RGB(128, 114, 160), Accent = RGB(255, 86, 255), Element = RGB(30, 21, 46),
		Gradient = RGB(144, 163, 182), Shadow = RGB(0, 0, 0), HoveredElement = RGB(56, 39, 84),
	},
	["Copper Dust"] = {
		Background = RGB(39, 30, 25), Tab = RGB(34, 25, 20), Outline = RGB(72, 54, 42), Inline = RGB(49, 36, 28),
		Text = RGB(244, 232, 220), InactiveText = RGB(148, 124, 104), Accent = RGB(243, 152, 86), Element = RGB(51, 34, 22),
		Gradient = RGB(173, 164, 155), Shadow = RGB(0, 0, 0), HoveredElement = RGB(77, 56, 42),
	},
	Abyss = {
		Background = RGB(12, 20, 28), Tab = RGB(8, 15, 22), Outline = RGB(30, 48, 62), Inline = RGB(18, 30, 40),
		Text = RGB(222, 236, 246), InactiveText = RGB(100, 128, 148), Accent = RGB(52, 176, 238), Element = RGB(16, 28, 38),
		Gradient = RGB(158, 169, 176), Shadow = RGB(0, 0, 0), HoveredElement = RGB(32, 51, 67),
	},
	Porcelain = {
		Background = RGB(250, 248, 244), Tab = RGB(236, 234, 230), Outline = RGB(214, 212, 208), Inline = RGB(255, 255, 255),
		Text = RGB(44, 46, 54), InactiveText = RGB(140, 142, 150), Accent = RGB(133, 176, 255), Element = RGB(255, 255, 255),
		Gradient = RGB(214, 218, 226), Shadow = RGB(120, 120, 120), HoveredElement = RGB(255, 255, 255),
	},
	Graphite = {
		Background = RGB(32, 30, 30), Tab = RGB(40, 40, 40), Outline = RGB(58, 60, 62), Inline = RGB(42, 45, 46),
		Text = RGB(236, 236, 250), InactiveText = RGB(128, 128, 134), Accent = RGB(105, 159, 237), Element = RGB(44, 46, 46),
		Gradient = RGB(190, 190, 190), Shadow = RGB(0, 0, 0), HoveredElement = RGB(67, 70, 72),
	},
	Evergreen = {
		Background = RGB(22, 32, 27), Tab = RGB(17, 26, 21), Outline = RGB(44, 64, 53), Inline = RGB(29, 42, 35),
		Text = RGB(228, 242, 234), InactiveText = RGB(112, 138, 124), Accent = RGB(92, 214, 142), Element = RGB(28, 41, 34),
		Gradient = RGB(162, 174, 167), Shadow = RGB(0, 0, 0), HoveredElement = RGB(46, 68, 56),
	},
	Crimson = {
		Background = RGB(30, 20, 22), Tab = RGB(24, 15, 17), Outline = RGB(64, 40, 44), Inline = RGB(40, 27, 30),
		Text = RGB(246, 232, 234), InactiveText = RGB(146, 116, 122), Accent = RGB(240, 74, 92), Element = RGB(40, 26, 29),
		Gradient = RGB(174, 162, 164), Shadow = RGB(0, 0, 0), HoveredElement = RGB(70, 44, 49),
	},
	["Lavender Haze"] = {
		Background = RGB(36, 33, 48), Tab = RGB(30, 27, 41), Outline = RGB(64, 58, 84), Inline = RGB(45, 41, 60),
		Text = RGB(240, 236, 252), InactiveText = RGB(138, 130, 164), Accent = RGB(180, 152, 255), Element = RGB(44, 40, 59),
		Gradient = RGB(170, 166, 182), Shadow = RGB(0, 0, 0), HoveredElement = RGB(68, 61, 90),
	},
	Lagoon = {
		Background = RGB(18, 32, 34), Tab = RGB(13, 26, 28), Outline = RGB(36, 64, 66), Inline = RGB(24, 42, 44),
		Text = RGB(224, 244, 242), InactiveText = RGB(104, 140, 140), Accent = RGB(46, 214, 190), Element = RGB(23, 41, 43),
		Gradient = RGB(160, 174, 172), Shadow = RGB(0, 0, 0), HoveredElement = RGB(38, 68, 70),
	},
	Twilight = {
		Background = RGB(24, 26, 44), Tab = RGB(19, 20, 36), Outline = RGB(48, 52, 86), Inline = RGB(32, 34, 58),
		Text = RGB(232, 234, 252), InactiveText = RGB(120, 124, 166), Accent = RGB(122, 140, 255), Element = RGB(31, 33, 56),
		Gradient = RGB(164, 166, 184), Shadow = RGB(0, 0, 0), HoveredElement = RGB(50, 54, 92),
	},
	Honey = {
		Background = RGB(28, 24, 18), Tab = RGB(22, 19, 13), Outline = RGB(60, 51, 36), Inline = RGB(37, 32, 24),
		Text = RGB(246, 240, 226), InactiveText = RGB(146, 134, 110), Accent = RGB(240, 182, 64), Element = RGB(36, 31, 23),
		Gradient = RGB(176, 170, 158), Shadow = RGB(0, 0, 0), HoveredElement = RGB(64, 54, 38),
	},
	Matcha = {
		Background = RGB(32, 34, 26), Tab = RGB(26, 28, 20), Outline = RGB(60, 64, 46), Inline = RGB(41, 44, 33),
		Text = RGB(238, 242, 226), InactiveText = RGB(134, 140, 112), Accent = RGB(172, 212, 98), Element = RGB(40, 43, 32),
		Gradient = RGB(170, 174, 160), Shadow = RGB(0, 0, 0), HoveredElement = RGB(64, 68, 49),
	},
	Slate = {
		Background = RGB(28, 29, 31), Tab = RGB(22, 23, 25), Outline = RGB(52, 54, 58), Inline = RGB(36, 37, 40),
		Text = RGB(236, 237, 240), InactiveText = RGB(128, 130, 136), Accent = RGB(132, 142, 160), Element = RGB(35, 36, 39),
		Gradient = RGB(180, 180, 184), Shadow = RGB(0, 0, 0), HoveredElement = RGB(58, 60, 64),
	},
	Glacier = {
		Background = RGB(240, 244, 248), Tab = RGB(226, 232, 239), Outline = RGB(204, 212, 222), Inline = RGB(250, 252, 255),
		Text = RGB(34, 42, 54), InactiveText = RGB(128, 138, 152), Accent = RGB(62, 138, 232), Element = RGB(250, 252, 255),
		Gradient = RGB(208, 216, 228), Shadow = RGB(110, 120, 135), HoveredElement = RGB(255, 255, 255),
	},
	Sandstone = {
		Background = RGB(246, 240, 230), Tab = RGB(234, 226, 213), Outline = RGB(214, 203, 186), Inline = RGB(252, 248, 241),
		Text = RGB(58, 46, 36), InactiveText = RGB(148, 132, 116), Accent = RGB(212, 120, 62), Element = RGB(252, 248, 241),
		Gradient = RGB(222, 212, 198), Shadow = RGB(130, 115, 100), HoveredElement = RGB(255, 252, 246),
	},
}
local ThemeOrder = {
	"Immortal Project", "Afterglow", "Frostbite", "Volt", "Obsidian", "Sakura Drift", "Neon Mirage", "Copper Dust", "Abyss", "Porcelain", "Graphite",
	"Evergreen", "Crimson", "Lavender Haze", "Lagoon", "Twilight", "Honey", "Matcha", "Slate", "Glacier", "Sandstone",
}
local ThemeKeys = {
	{ "Background", "Background" }, { "Tab", "Tab" }, { "Outline", "Outline" }, { "Inline", "Inline" },
	{ "Text", "Text" }, { "Inactive Text", "InactiveText" }, { "Accent", "Accent" }, { "Element", "Element" },
	{ "Gradient", "Gradient" }, { "Shadow", "Shadow" }, { "Hovered Element", "HoveredElement" },
}
local Casings = { "Normal", "Lower Case", "Upper Case", "Bold Case" }
local Fonts = {
	Inter = INTER,
	["Builder Sans"] = "rbxasset://fonts/families/BuilderSans.json",
	Roboto = "rbxasset://fonts/families/Roboto.json",
	Montserrat = "rbxasset://fonts/families/Montserrat.json",
	["Source Sans Pro"] = "rbxasset://fonts/families/SourceSansPro.json",
	Ubuntu = "rbxasset://fonts/families/Ubuntu.json",
	Nunito = "rbxasset://fonts/families/Nunito.json",
	Arimo = "rbxasset://fonts/families/Arimo.json",
}
local FontOrder = { "Builder Sans", "Inter", "Roboto", "Montserrat", "Source Sans Pro", "Ubuntu", "Nunito", "Arimo" }
local WeightOrder = { "Regular", "Medium", "SemiBold", "Bold" }

local Presets = {
	Fast = { W = 42, Z = 1 },
	Knob = { W = 44, Z = 0.86 },
	Follow = { W = 34, Z = 1 },
	Smooth = { W = 26, Z = 1 },
	Soft = { W = 19, Z = 1 },
	Settle = { W = 24, Z = 0.8 },
}

local Eps = { number = 0.0015, Color3 = 0.003, UDim2 = 0.4, Vector2 = 0.4 }

local Runtime = {
	Current = table.clone(Themes["Immortal Project"]),
	ThemeName = "Immortal Project",
	Scale = IsMobile and 0.8 or 1,
	Casing = "Normal",
	FontFamily = Fonts["Builder Sans"],
	BodyWeight = Enum.FontWeight.Bold,
	Tracks = setmetatable({}, { __mode = "k" }),
	Bound = setmetatable({}, { __mode = "k" }),
	Dynamic = setmetatable({}, { __mode = "k" }),
	Cased = setmetatable({}, { __mode = "k" }),
	NoFade = setmetatable({}, { __mode = "k" }),
	ShadowParents = setmetatable({}, { __mode = "k" }),
	HoverSet = setmetatable({}, { __mode = "k" }),
	ByKey = {},
	Active = {},
	Jobs = {},
	FrameConnection = nil,
	MouseDown = false,
	DragDepth = 0,
	Focus = nil,
	ScreenRef = nil,
	LastWindow = nil,
	LoopTime = 0,
	LoopFrames = 0,
	FrameSplit = { Idle = { 0, 0, 0 }, Held = { 0, 0, 0 }, Drag = { 0, 0, 0 } },
}

local function GetTextSize(Text: any): Vector2
	return Text.TextBounds / Runtime.Scale
end

local function Encode(Value: any): { number }
	local Kind = typeof(Value)
	if Kind == "number" then return { Value } end
	if Kind == "Color3" then return { Value.R, Value.G, Value.B } end
	if Kind == "UDim2" then return { Value.X.Scale, Value.X.Offset, Value.Y.Scale, Value.Y.Offset } end
	if Kind == "Vector2" then return { Value.X, Value.Y } end
	error("cannot animate " .. Kind)
end

local function Decode(Kind: string, Input: { number }): any
	if Kind == "number" then return Input[1] end
	if Kind == "Color3" then return Color3.new(math.clamp(Input[1], 0, 1), math.clamp(Input[2], 0, 1), math.clamp(Input[3], 0, 1)) end
	if Kind == "UDim2" then return Dim2(Input[1], Round(Input[2]), Input[3], Round(Input[4])) end
	return Vec2(Round(Input[1]), Round(Input[2]))
end

local function RemoveTrack(Entry)
	Entry.Dead = true
	local Map = Runtime.Tracks[Entry.Target]
	if Map and Map[Entry.Prop] == Entry then
		Map[Entry.Prop] = nil
		if next(Map) == nil then Runtime.Tracks[Entry.Target] = nil end
	end
end

local RenderLoop

local function Animate(Target: Instance, Prop: string, Goal: any, Preset: string?, Opts: { [string]: any }?)
	local Map = Runtime.Tracks[Target]
	if not Map then
		Map = {}
		Runtime.Tracks[Target] = Map
	end
	local Entry = Map[Prop]
	if not Entry then
		local From = Encode(Target[Prop])
		local Velocity = {}
		for Index = 1, #From do Velocity[Index] = 0 end
		Entry = { Target = Target, Prop = Prop, Kind = typeof(Goal), X = From, V = Velocity }
		Map[Prop] = Entry
		table.insert(Runtime.Active, Entry)
	end
	Entry.G, Entry.Goal = Encode(Goal), Goal
	Entry.P = Presets[Preset or "Smooth"]
	Entry.Done = Opts and Opts.Done or nil
	Entry.Step = Opts and Opts.Step or nil
	RenderLoop()
end

local function Snap(Target: Instance, Prop: string, Value: any)
	local Map = Runtime.Tracks[Target]
	local Entry = Map and Map[Prop]
	if Entry then RemoveTrack(Entry) end
	Target[Prop] = Value
end

local function Place(Target: Instance, Prop: string, Value: any, Animated: boolean?, Preset: string?)
	if Animated then Animate(Target, Prop, Value, Preset) else Snap(Target, Prop, Value) end
end

local function GetSpring(Preset: any, Delta: number): { number }
	local Cached = Preset.C
	if Cached and Preset.Dt == Delta then return Cached end
	if not Cached then
		Cached = {}
		Preset.C = Cached
	end
	Preset.Dt = Delta
	local W, Z = Preset.W, Preset.Z
	if Z >= 1 then
		local K = math.exp(-W * Delta)
		Cached[1], Cached[2], Cached[3], Cached[4] = K * (1 + W * Delta), K * Delta, -K * W * W * Delta, K * (1 - W * Delta)
	else
		local Wd = W * math.sqrt(1 - Z * Z)
		local K, Co, Si = math.exp(-Z * W * Delta), math.cos(Wd * Delta), math.sin(Wd * Delta)
		Cached[1], Cached[2], Cached[3], Cached[4] = K * (Co + Z * W * Si / Wd), K * Si / Wd, -K * W * W * Si / Wd, K * (Co - Z * W * Si / Wd)
	end
	return Cached
end

local function StepAnimation(Delta: number)
	Delta = math.min(Delta, 1 / 20)
	local Index = 1
	local Active = Runtime.Active
	while Index <= #Active do
		local Entry = Active[Index]
		if Entry.Dead then
			Active[Index] = Active[#Active]
			Active[#Active] = nil
		else
			local C = GetSpring(Entry.P, Delta)
			local X, V, G = Entry.X, Entry.V, Entry.G
			local Tolerance, Settled = Eps[Entry.Kind], true
			local VelocityTolerance = Tolerance * Entry.P.W
			for Channel = 1, #X do
				local Diff = X[Channel] - G[Channel]
				local NextV = C[3] * Diff + C[4] * V[Channel]
				local NextDiff = C[1] * Diff + C[2] * V[Channel]
				X[Channel], V[Channel] = G[Channel] + NextDiff, NextV
				local ChannelTolerance = (Entry.Kind == "UDim2" and Channel % 2 == 1) and 0.0005 or Tolerance
				if math.abs(NextDiff) > ChannelTolerance or math.abs(NextV) > VelocityTolerance then Settled = false end
			end
			if Settled then
				Entry.Target[Entry.Prop] = Entry.Goal
				if Entry.Step then Entry.Step(Entry.Goal) end
				local Done = Entry.Done
				RemoveTrack(Entry)
				Active[Index] = Active[#Active]
				Active[#Active] = nil
				if Done then task.spawn(Done) end
			else
				local Value = Decode(Entry.Kind, X)
				if Value ~= Entry.Last then
					Entry.Last = Value
					Entry.Target[Entry.Prop] = Value
					if Entry.Step then Entry.Step(Value) end
				end
				Index += 1
			end
		end
	end
end

local SweepHover

UserInputService.InputBegan:Connect(function(Input: InputObject)
	if Input.UserInputType == Enum.UserInputType.MouseButton1 then Runtime.MouseDown = true end
end)
UserInputService.InputEnded:Connect(function(Input: InputObject)
	if Input.UserInputType == Enum.UserInputType.MouseButton1 then Runtime.MouseDown = false end
end)

function RenderLoop()
	if Runtime.FrameConnection then return end
	Runtime.FrameConnection = RunService.RenderStepped:Connect(function(Delta: number)
		local Started = os.clock()
		if #Runtime.Active > 0 then StepAnimation(Delta) end
		for Job in Runtime.Jobs do Job(Delta) end
		if next(Runtime.HoverSet) ~= nil then SweepHover() end
		local Spent = os.clock() - Started
		Runtime.LoopTime += Spent
		Runtime.LoopFrames += 1
		local Bucket = Runtime.FrameSplit.Idle
		if Runtime.DragDepth > 0 then
			Bucket = Runtime.FrameSplit.Drag
		elseif Runtime.MouseDown then
			Bucket = Runtime.FrameSplit.Held
		end
		Bucket[1] += Delta
		Bucket[2] += Spent
		Bucket[3] += 1
		if #Runtime.Active == 0 and next(Runtime.Jobs) == nil and next(Runtime.HoverSet) == nil then
			Runtime.FrameConnection:Disconnect()
			Runtime.FrameConnection = nil
		end
	end)
end

local function GetValue(Source: any): any
	if type(Source) == "function" then return Source() end
	return Runtime.Current[Source]
end

local function Bind(Inst: Instance, Prop: string, Source: any)
	local Bindings = Runtime.Bound[Inst]
	if not Bindings then
		Bindings = {}
		Runtime.Bound[Inst] = Bindings
	end
	Bindings[Prop] = Source
	if type(Source) == "string" then
		local Set = Runtime.ByKey[Source]
		if not Set then
			Set = setmetatable({}, { __mode = "k" })
			Runtime.ByKey[Source] = Set
		end
		Set[Inst] = Prop
	else
		Runtime.Dynamic[Inst] = true
	end
	Inst[Prop] = GetValue(Source)
end

local function Refresh(Inst: Instance, Preset: string | false?)
	local Bindings = Runtime.Bound[Inst]
	if not Bindings then return end
	local Tracks = Runtime.Tracks[Inst]
	for Prop, Source in Bindings do
		local Value = GetValue(Source)
		if not (Tracks and Tracks[Prop]) and Inst[Prop] == Value then
			continue
		end
		if Preset == false or typeof(Value) == "ColorSequence" then
			Snap(Inst, Prop, Value)
		else
			Animate(Inst, Prop, Value, Preset or "Fast")
		end
	end
end

local function ChangeCase(Text: string): string
	if Runtime.Casing == "Lower Case" then return string.lower(Text) end
	if Runtime.Casing == "Upper Case" or Runtime.Casing == "Bold Case" then return string.upper(Text) end
	return Text
end

local FontCache = {}
local function GetFont(Weight: Enum.FontWeight?): Font
	if Runtime.Casing == "Bold Case" then Weight = Enum.FontWeight.Bold end
	local Family = Runtime.FontFamily
	local Cache = FontCache[Family]
	if not Cache then
		Cache = {}
		FontCache[Family] = Cache
	end
	local Chosen = Weight or Runtime.BodyWeight
	local Cached = Cache[Chosen]
	if not Cached then
		Cached = Font.new(Family, Chosen, Enum.FontStyle.Normal)
		Cache[Chosen] = Cached
	end
	return Cached
end

local function SetText(Inst: any, Text: string, Prop: string?)
	Prop = Prop or "Text"
	local Entry = Runtime.Cased[Inst]
	if not Entry then
		Entry = {}
		Runtime.Cased[Inst] = Entry
	end
	Entry[Prop] = Text
	Inst[Prop] = ChangeCase(Text)
end

local function UpdateText()
	for Inst, Entry in Runtime.Cased do
		for Prop, Raw in Entry do
			if Prop == "Text" or Prop == "PlaceholderText" then Inst[Prop] = ChangeCase(Raw) end
		end
		Inst.FontFace = GetFont(Entry.Weight)
	end
end

local TextClasses = { TextLabel = true, TextButton = true, TextBox = true }

local function Create(Class: string, Props: { [string]: any }?, Parent: Instance?): any
	local Inst = Instance.new(Class)
	if Inst:IsA("GuiObject") then
		Inst.BorderSizePixel = 0
		Inst.BackgroundTransparency = 1
	end
	if Class == "ScrollingFrame" then
		Inst.ScrollBarThickness = 0
		Inst.ScrollBarImageTransparency = 1
	end
	if Class == "TextButton" then
		Inst.AutoButtonColor = false
		Inst.Text = ""
	end
	if TextClasses[Class] then
		if Class ~= "TextButton" then
			Runtime.Cased[Inst] = {}
		end
		Inst.FontFace = GetFont(nil)
		Inst.TextSize = 13
		Inst.TextXAlignment = Enum.TextXAlignment.Left
		Inst.TextYAlignment = Enum.TextYAlignment.Top
	end
	local Background, Foreground, Radius, Border
	if Props then
		for Key, Value in Props do
			if Key == "Bg" then Background = Value
			elseif Key == "Fg" then Foreground = Value
			elseif Key == "Radius" then Radius = Value
			elseif Key == "Border" then Border = Value
			elseif Key == "Weight" then
				Runtime.Cased[Inst].Weight = Value
				Inst.FontFace = GetFont(Value)
			elseif (Key == "Text" and Class ~= "TextBox" or Key == "PlaceholderText") and TextClasses[Class] then
				SetText(Inst, Value, Key)
			else
				Inst[Key] = Value
			end
		end
	end
	if Background then
		if not (Props and Props.BackgroundTransparency) then Inst.BackgroundTransparency = 0 end
		Bind(Inst, "BackgroundColor3", Background)
	end
	if Foreground then Bind(Inst, "TextColor3", Foreground) end
	if Radius then
		local Corner = Instance.new("UICorner")
		Corner.CornerRadius = Radius >= Full and UDim.new(0.5, 0) or UDim.new(0, Radius)
		Corner.Parent = Inst
	end
	if Border then
		local Stroke = Instance.new("UIStroke")
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Thickness = 1
		Bind(Stroke, "Color", Border)
		Stroke.Parent = Inst
	end
	if Parent then Inst.Parent = Parent end
	return Inst
end

local function CreateLabel(Parent: Instance, Options: { [string]: any }): TextLabel
	local Size, RowHeight = Options.TextSize or 12, Options.RowH or Metrics.Row
	local X = Options.X or 0
	return Create("TextLabel", {
		Fg = Options.Fg or "Text", Text = Options.Text or "", TextSize = Size, Weight = Options.Weight, TextTruncate = Options.Truncate,
		TextTransparency = Options.TextTransparency, ZIndex = Options.ZIndex, TextYAlignment = Enum.TextYAlignment.Center,
		Position = Offset(X, Options.Y or 0),
		Size = Options.W and Offset(Options.W, RowHeight - 1) or Dim2(1, -X - (Options.Right or 0), 0, RowHeight - 1),
	}, Parent)
end

local function CreateCenteredLabel(Parent: Instance, Width: number, Options: { [string]: any }): (TextLabel, (number) -> ())
	Options.Truncate = Enum.TextTruncate.AtEnd
	local Text = CreateLabel(Parent, Options)
	local BaseY, RowHeight = Text.Position.Y.Offset, Options.RowH or Metrics.Row
	local function Fit()
		Text.Size = Offset(Width - 12, RowHeight - 1)
		Text.Position = Offset(Floor((Width - math.min(math.ceil(GetTextSize(Text).X), Width - 12)) / 2), BaseY)
	end
	Text:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
	Fit()
	return Text, function(NewWidth: number)
		Width = NewWidth
		Fit()
	end
end

local function CreateInput(Parent: Instance, Options: { [string]: any }): { [string]: any }
	local RowHeight = Options.RowH or Metrics.InputH
	local Frame = Create("Frame", {
		Bg = Options.Bg or "Element", Radius = Metrics.Radius, Border = "Outline",
		Position = Options.Position, Size = Options.Size or Dim2(1, -2, 0, RowHeight - 2),
	}, Parent)
	local Size = Options.TextSize or 13
	local Box = Create("TextBox", {
		Fg = "Text", TextSize = Size, ClearTextOnFocus = false, BackgroundTransparency = 1,
		Text = Options.Default or "", Position = Offset(7, 0), Size = Dim2(1, -14, 1, -1),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 3,
	}, Frame)
	local Placeholder = CreateLabel(Frame, {
		Fg = "InactiveText", Text = Options.Placeholder or "", TextSize = Size, X = 8, RowH = RowHeight, Right = 8,
	})
	local Stroke = Frame:FindFirstChildOfClass("UIStroke")
	local Focused = false
	Bind(Stroke, "Color", function()
		return Focused and Runtime.Current.Accent or Runtime.Current.Outline
	end)
	local function Sync()
		Placeholder.Visible = Box.Text == "" and not Focused
	end
	Box.Focused:Connect(function()
		Focused = true
		Sync()
		Refresh(Stroke)
	end)
	Box.FocusLost:Connect(function()
		if Runtime.Refocusing == Box or Box:IsFocused() then return end
		Focused = false
		Sync()
		Refresh(Stroke)
	end)
	Box:GetPropertyChangedSignal("Text"):Connect(Sync)
	Sync()
	return { Box = Box, Frame = Frame, Placeholder = Placeholder }
end

local function AddGradient(Inst: Instance): UIGradient
	local Gradient = Instance.new("UIGradient")
	Gradient.Rotation = 90
	Bind(Gradient, "Color", function()
		return ColorSequence.new(Color3.new(1, 1, 1), Runtime.Current.Gradient)
	end)
	Gradient.Parent = Inst
	return Gradient
end

local ShadowPresets = {
	Large = { Blur = 10, Spread = 0, Transparency = 0.3 },
	PickerKnob = { Blur = 6, Spread = 6, Transparency = 0.5 },
}

local ShadowsAvailable = pcall(function() Instance.new("UIShadow"):Destroy() end)

local function AddShadow(Inst: Instance, Style: string)
	if not ShadowsAvailable then return nil end
	local Preset = ShadowPresets[Style]
	local Shadow = Instance.new("UIShadow")
	Shadow.BlurRadius = UDim.new(0, Preset.Blur)
	Shadow.Spread = Offset(Preset.Spread, Preset.Spread)
	Shadow.Transparency = Preset.Transparency
	Bind(Shadow, "Color", "Shadow")
	Shadow.Parent = Inst
	Runtime.ShadowParents[Shadow] = Inst
	return Shadow
end

local function Fire(Callback: (() -> any)?, ...: any)
	if not Callback then return end
	task.spawn(pcall, Callback, ...)
end

local function GetArgs(Object: any): any
	if Object.Swatch then return Object.Value, Object.Alpha end
	if Object.Chip then return Object.Key, Object.Mode end
	return Object.Value
end

local function RemoveListener(Connection: any)
	if not Connection.Connected then return end
	Connection.Connected = false
	local List = Connection.List
	local At = List and table.find(List, Connection)
	if At then table.remove(List, At) end
end

local function CreateListener(List: { any }, Fn: (() -> any), FireNow: boolean?): any
	local Connection = { Fn = Fn, Connected = true, List = List, FireNow = FireNow == true, Disconnect = RemoveListener }
	table.insert(List, Connection)
	return Connection
end

local function BindListeners(Object: any)
	Object.Listeners = {}
	function Object:OnChanged(Fn: (() -> any), FireNow: boolean?)
		local Connection = CreateListener(Object.Listeners, Fn, FireNow)
		if FireNow then Fire(Fn, GetArgs(Object)) end
		return Connection
	end
end

local function Changed(Object: any, ...: any)
	Fire(Object.Callback, ...)
	if Object.Listeners then
		for _, Connection in table.clone(Object.Listeners) do Fire(Connection.Fn, ...) end
	end
end

local function TakeFlag(Win: any, Flag: string, Object: any)
	local Queued = Win.PendingFlags and Win.PendingFlags[Flag]
	if not Queued then return end
	Win.PendingFlags[Flag] = nil
	for _, Connection in Queued do
		if Connection.Connected then
			Connection.List = Object.Listeners
			table.insert(Object.Listeners, Connection)
			if Connection.FireNow then Fire(Connection.Fn, GetArgs(Object)) end
		end
	end
end

local function ToPixel(Value: number): number
	local Step = 1
	while math.abs(Step * Runtime.Scale - Round(Step * Runtime.Scale)) > 1e-4 do Step += 1 end
	return Round(Value / Step) * Step
end

local function Clamp01(Value: number): number
	return math.clamp(Value, 0, 1)
end

local function IsClick(Input: InputObject): boolean
	return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

local function GetMousePos(): Vector2
	local Location = UserInputService:GetMouseLocation()
	if Runtime.ScreenRef then return Location + Runtime.ScreenRef.AbsolutePosition end
	return Location
end

local function GetLayer(Point: Vector2): Vector2
	if Runtime.ScreenRef then return (Point - Runtime.ScreenRef.AbsolutePosition) / Runtime.Scale end
	return Point
end

local function PointInside(Frame: GuiObject, Point: Vector2, Margin: number?): boolean
	Margin = Margin or 0
	local Position, Size = Frame.AbsolutePosition, Frame.AbsoluteSize
	return Point.X >= Position.X - Margin and Point.X <= Position.X + Size.X + Margin and Point.Y >= Position.Y - Margin and Point.Y <= Position.Y + Size.Y + Margin
end

local function StartDrag(OnMove: ((Vector2) -> ())?, OnEnd: ((Vector2) -> ())?, OnFrame: ((Vector2, number) -> ())?)
	Runtime.DragDepth += 1
	local Last
	local function DragStep(Delta: number)
		local Point = GetMousePos()
		if not Last or Point ~= Last then
			Last = Point
			if OnMove then OnMove(Point) end
		end
		if OnFrame then OnFrame(Point, Delta) end
	end
	Runtime.Jobs[DragStep] = true
	RenderLoop()
	local Ended
	Ended = UserInputService.InputEnded:Connect(function(Input: InputObject)
		if IsClick(Input) then
			Ended:Disconnect()
			Runtime.Jobs[DragStep] = nil
			Runtime.DragDepth = math.max(0, Runtime.DragDepth - 1)
			local Point = GetMousePos()
			if OnMove and Point ~= Last then OnMove(Point) end
			if OnEnd then OnEnd(Point) end
		end
	end)
end

local function IsVisible(Inst: Instance): boolean
	local Node: Instance? = Inst
	while Node and Node:IsA("GuiObject") do
		if not Node.Visible then return false end
		Node = Node.Parent
	end
	return true
end

local function IsCovered(Inst: Instance, Point: Vector2): boolean
	local Win = Runtime.Focus
	if not Win then return false end
	local Dropdown = Win.OpenDropdown
	if Dropdown then
		if Inst:IsDescendantOf(Dropdown.Panel) then return false end
		if PointInside(Dropdown.Panel, Point) then return true end
	end
	local Popup = Win.ActivePopup
	if Popup and PointInside(Popup.Frame, Point) then
		if not Inst:IsDescendantOf(Popup.Frame) then return true end
	else
		local Shown = Win.ShownPanel
		if Shown and PointInside(Shown.Frame, Point) and not Inst:IsDescendantOf(Shown.Frame) then return true end
	end
	if Win.Search and Win.Search.Open and not Inst:IsDescendantOf(Win.Search.Overlay) then return true end
	return false
end

local function CanHover(Inst: GuiObject, OnEnter: () -> (), OnLeave: () -> ())
	local Entered = false
	local function Leave()
		if not Entered then return end
		Entered = false
		Runtime.HoverSet[Inst] = nil
		OnLeave()
	end
	Inst.MouseEnter:Connect(function()
		if Entered or IsCovered(Inst, GetMousePos()) then return end
		Entered = true
		Runtime.HoverSet[Inst] = Leave
		RenderLoop()
		OnEnter()
	end)
	Inst.MouseLeave:Connect(Leave)
	Inst.Destroying:Once(function() Runtime.HoverSet[Inst] = nil end)
end

SweepHover = function()
	if next(Runtime.HoverSet) == nil then return end
	local Point = GetMousePos()
	for Inst, Leave in Runtime.HoverSet do
		if not PointInside(Inst, Point) or not IsVisible(Inst) or IsCovered(Inst, Point) then Leave() end
	end
end

local Fader = {}
Fader.__index = Fader

local function CreateFader(Root: Instance): any
	return setmetatable({ Root = Root, Alpha = 1, Entries = nil }, Fader)
end

local function GetFade(Root: Instance): { any }
	local Entries = {}
	local function Add(Inst: any, Prop: string)
		if Runtime.NoFade[Inst] or (Runtime.Tracks[Inst] and Runtime.Tracks[Inst][Prop]) then return end
		local Base = Inst[Prop]
		if Base < 1 then table.insert(Entries, { Inst, Prop, Base }) end
	end
	local function Visit(Inst: Instance)
		if Inst:IsA("GuiObject") then
			if Inst ~= Root and not Inst.Visible then return end
			Add(Inst, "BackgroundTransparency")
			if TextClasses[Inst.ClassName] then Add(Inst, "TextTransparency") end
			if Inst:IsA("ImageLabel") then Add(Inst, "ImageTransparency") end
		elseif Inst:IsA("UIStroke") or Inst.ClassName == "UIShadow" then
			Add(Inst, "Transparency")
		end
		for _, Child in Inst:GetChildren() do Visit(Child) end
	end
	Visit(Root)
	return Entries
end

function Fader:SetFade(Alpha: number)
	local Entries = self.Entries
	if not Entries then return end
	for _, Entry in Entries do
		Entry[1][Entry[2]] = 1 - (1 - Entry[3]) * Alpha
	end
end

function Fader:Show(OnDone: (() -> ())?, Preset: string?)
	if not self.Entries then
		self.Entries = GetFade(self.Root)
		self.Alpha = 0
		self:SetFade(0)
	end
	self.Root.Visible = true
	Animate(self, "Alpha", 1, Preset or "Smooth", {
		Step = function(Value: number) self:SetFade(Value) end,
		Done = function()
			self.Entries = nil
			if OnDone then OnDone() end
		end,
	})
end

function Fader:Hide(OnDone: (() -> ())?, Preset: string?)
	if not self.Entries then
		self.Entries = GetFade(self.Root)
		self.Alpha = 1
	end
	Animate(self, "Alpha", 0, Preset or "Fast", {
		Step = function(Value: number) self:SetFade(Value) end,
		Done = function()
			self.Root.Visible = false
			self:SetFade(1)
			self.Entries = nil
			if OnDone then OnDone() end
		end,
	})
end

local function CreateGroupFader(Host: Instance, Content: Instance, Margin: number): any
	local Group = Create("CanvasGroup", {
		Name = "FadeGroup", BackgroundTransparency = 1, GroupTransparency = 1, Visible = false,
		Position = Offset(-Margin, -Margin), Size = Dim2(1, Margin * 2, 1, Margin * 2),
	}, Host)
	local GroupFader = { Group = Group, Content = Content, Host = Host }
	local RestPosition, RestSize = Content.Position, Content.Size

	local function Move(Parent: Instance)
		local Box = UserInputService:GetFocusedTextBox()
		if not (Box and Box:IsDescendantOf(Content)) then
			Content.Parent = Parent
			return
		end
		local Cursor, Selection = Box.CursorPosition, Box.SelectionStart
		Runtime.Refocusing = Box
		Content.Parent = Parent
		if not Box:IsFocused() then
			Box:CaptureFocus()
			Box.CursorPosition, Box.SelectionStart = Cursor, Selection
		end
		Runtime.Refocusing = nil
	end

	local function Enter()
		if Content.Parent ~= Group then
			Content.Position = Offset(Margin, Margin)
			Content.Size = Dim2(1, -Margin * 2, 1, -Margin * 2)
			Move(Group)
		end
		Group.Visible = true
	end

	local Fading = false

	local function Leave()
		if Fading then return end
		if Content.Parent ~= Host then Move(Host) end
		Content.Position, Content.Size = RestPosition, RestSize
		Group.Visible = false
	end

	function GroupFader:Show(OnDone: (() -> ())?, Preset: string?)
		Host.Visible = true
		Enter()
		Fading = true
		Animate(Group, "GroupTransparency", 0, Preset or "Smooth", {
			Done = function()
				Fading = false
				Leave()
				if OnDone then OnDone() end
			end,
		})
	end

	function GroupFader:Hide(OnDone: (() -> ())?, Preset: string?)
		Enter()
		Fading = true
		Animate(Group, "GroupTransparency", 1, Preset or "Fast", {
			Done = function()
				Fading = false
				Host.Visible = false
				Leave()
				if OnDone then OnDone() end
			end,
		})
	end

	return GroupFader
end

local IconAliases = {
	bullet = "circle", gear = "settings", robot = "bot", cube = "box", key = "key",
	grip = "grip", chevron = "chevron-down", layout = "layout-grid", reset = "rotate-ccw", logo = "orbit",
}
local IconFiles = { Provider = "Immortal Project/molto-lucide.lua", Sheet = "Immortal Project/molto-lucide-%d.png" }
local IconProviderUrl, IconSheetUrl = "https://molto.pages.dev/providers/lucide.lua", "https://molto.pages.dev/spritesheets/lucide/%d.png"
local IconMap, IconSheets, IconSheetTried = nil, {}, {}

local function LoadIcons(): { [string]: any }?
	if IconMap then return IconMap end
	if not (Support.LoadString and Support.ReadFile and Support.IsFile) then return nil end
	local Text = Support.ReadText(IconFiles.Provider)
	if not Text then
		local Ok, Data = pcall(game.HttpGet, game, IconProviderUrl)
		if not Ok or type(Data) ~= "string" then return nil end
		Text = Data
		Support.WriteText(IconFiles.Provider, Text)
	end
	local Ok, Chunk = pcall(Support.LoadString, Text)
	if not Ok or type(Chunk) ~= "function" then return nil end
	local Parsed, Data = pcall(Chunk)
	if not Parsed or type(Data) ~= "table" then return nil end
	local Map = {}
	for Index, Name in Data.Icons or {} do
		local Rect = Data.Rects and Data.Rects[Index]
		if Rect then Map[Name] = Rect end
	end
	for From, To in Data.Aliases or {} do
		local Rect = Map[To]
		if Rect and not Map[From] then Map[From] = Rect end
	end
	IconMap = Map
	return Map
end

local function GetIconSheet(Sheet: number): string?
	if IconSheets[Sheet] then return IconSheets[Sheet] end
	if IconSheetTried[Sheet] then return nil end
	IconSheetTried[Sheet] = true
	if not (Support.GetCustomAsset and Support.WriteFile and Support.IsFile) then return nil end
	Support.CreateFolder("Immortal Project")
	local Path = string.format(IconFiles.Sheet, Sheet)
	local Checked, Exists = pcall(Support.IsFile, Path)
	if not Checked then return nil end
	if not Exists then
		local Ok, Data = pcall(game.HttpGet, game, string.format(IconSheetUrl, Sheet))
		if not Ok or type(Data) ~= "string" then return nil end
		local Written = pcall(Support.WriteFile, Path, Data)
		if not Written then return nil end
	end
	local Ok, Asset = pcall(Support.GetCustomAsset, Path)
	if not Ok or type(Asset) ~= "string" then return nil end
	IconSheets[Sheet] = Asset
	return Asset
end

local function FindIcon(Name: string): (string?, Vector2?, Vector2?)
	local Map = LoadIcons()
	local Rect = Map and Map[IconAliases[Name] or Name]
	if not Rect then return nil end
	local Url = GetIconSheet(Rect[1])
	if not Url then return nil end
	return Url, Vector2.new(Rect[3][1], Rect[3][2]), Vector2.new(Rect[2][1], Rect[2][2])
end

local function HasIcon(Name: string): boolean
	if IconAliases[Name] then return true end
	local Map = LoadIcons()
	return Map ~= nil and Map[Name] ~= nil
end

local function CreateIcon(Parent: Instance, Name: any, Size: number, Color: any, Hole: any, Props: { [string]: any }?): any
	Props = Props or {}
	local Root = Create("Frame", { Name = "Icon", Size = Offset(Size, Size), Position = Props.Position, AnchorPoint = Props.AnchorPoint, ZIndex = Props.ZIndex }, Parent)
	local Icon = { Root = Root, Parts = {} }
	if type(Name) == "string" and string.match(Name, "^rbx%a+://") then
		local Image = Create("ImageLabel", { Size = Dim2(1, 0, 1, 0), Image = Name, ScaleType = Enum.ScaleType.Fit }, Root)
		Bind(Image, "ImageColor3", Color)
		Icon.Image = Image
		table.insert(Icon.Parts, Image)
	else
		local Url, RectOffset, RectSize
		if type(Name) == "string" then Url, RectOffset, RectSize = FindIcon(Name) end
		if not Url then Url, RectOffset, RectSize = FindIcon("box") end
		if Url then
			local Image = Create("ImageLabel", { Size = Dim2(1, 0, 1, 0), Image = Url, ImageRectOffset = RectOffset, ImageRectSize = RectSize, ScaleType = Enum.ScaleType.Fit }, Root)
			Bind(Image, "ImageColor3", Color)
			Icon.Image = Image
			table.insert(Icon.Parts, Image)
		end
	end
	function Icon.Update(Preset: string | false?)
		for _, Part in Icon.Parts do Refresh(Part, Preset) end
	end
	return Icon
end

local White = Color3.new(1, 1, 1)
local LogoFile, LogoUrl = "ImmortalLogo.png", "https://raw.githubusercontent.com/Dev-WangLin/Library/main/Logo.png"
local CachedLogo: string? = nil

local function GetDefaultLogo(): string
	if CachedLogo then return CachedLogo end
	if not (Support.GetCustomAsset and Support.IsFile and Support.WriteFile) then return "logo" end
	local Checked, Exists = pcall(Support.IsFile, LogoFile)
	if not Checked then return "logo" end
	if not Exists then
		local Sent, Image = pcall(game.HttpGet, game, LogoUrl)
		if not Sent then return "logo" end
		local Written = pcall(Support.WriteFile, LogoFile, Image)
		if not Written then return "logo" end
	end
	local Loaded, Asset = pcall(Support.GetCustomAsset, LogoFile)
	if not Loaded then return "logo" end
	CachedLogo = Asset
	return CachedLogo
end

local function GetLogo(Logo: any): string
	if type(Logo) == "number" or (type(Logo) == "string" and string.match(Logo, "^%d+$")) then
		return "rbxassetid://" .. Logo
	end
	return Logo or GetDefaultLogo()
end

local function CreateLogo(Win: any, Parent: Instance, Size: number, Position: UDim2): any
	local Source = GetLogo(Win.Logo)
	local IsImage = string.match(Source, "^rbx%a+://") ~= nil
	if not IsImage and not HasIcon(Source) then Source = "logo" end
	local Color = (IsImage and not Win.TintLogo) and function() return White end or "Accent"
	return CreateIcon(Parent, Source, Size, Color, "Background", { Position = Position })
end

local function SetInteractive(Target: GuiObject, Base: string, Hover: string?, Press: string?, Handle: GuiObject?): any
	local State = { Hover = false, Press = false }
	local Source = Handle or Target
	Bind(Target, "BackgroundColor3", function()
		if State.Press and Press then return Runtime.Current[Press] end
		if State.Hover then return Runtime.Current[Hover or "HoveredElement"] end
		return Runtime.Current[Base]
	end)
	CanHover(Source, function()
		State.Hover = true
		Refresh(Target)
	end, function()
		State.Hover, State.Press = false, false
		Refresh(Target)
	end)
	if Source:IsA("GuiButton") then
		local Button = Source :: any
		Button.MouseButton1Down:Connect(function()
			State.Press = true
			Refresh(Target)
		end)
		Button.MouseButton1Up:Connect(function()
			State.Press = false
			Refresh(Target)
		end)
	end
	return State
end

local function FormatNumber(Value: number, Decimals: number?): string
	if Decimals and Decimals > 0 then return string.format("%." .. Decimals .. "f", Value) end
	return tostring(Floor(Value + 0.5))
end

local ShortKeyNames = {
	LeftShift = "LS", RightShift = "RS", LeftControl = "LC", RightControl = "RC", LeftAlt = "LA", RightAlt = "RA",
	MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3", Return = "Ent", Backspace = "Bk",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}

local function KeyName(Key: any): string
	if Key == nil then return "-" end
	return ShortKeyNames[Key.Name] or Key.Name
end

local function CreateChip(Parent: Instance, Text: string, AnchorRight: boolean?, OuterHeight: number?): (Frame, TextLabel)
	local Height = (OuterHeight or Metrics.ChipH) - 2
	local Chip = Create("Frame", {
		Bg = "Element", Radius = Metrics.Radius, Border = "Outline", Size = Offset(16, Height),
		AnchorPoint = AnchorRight and Vec2(1, 0) or nil,
	}, Parent)
	AddGradient(Chip)
	local Caption = CreateLabel(Chip, { Fg = "InactiveText", Text = Text, TextSize = 11, X = 4, RowH = Height })
	return Chip, Caption
end

local function FitChip(Chip: Frame, Text: TextLabel, Minimum: number?, OnFit: ((number) -> ())?): ((number) -> (), () -> ())
	local Height = Chip.Size.Y.Offset
	local function SetBounds(Bounds: number): number
		local Width = math.max((Minimum or 2) - 2, Bounds + 8)
		Chip.Size = Offset(Width, Height)
		Text.Position = Offset(Floor((Width - Bounds) / 2), Text.Position.Y.Offset)
		if OnFit then OnFit(Width + 2) end
		return Width
	end
	local function Fit()
		SetBounds(math.ceil(GetTextSize(Text).X))
	end
	Text:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
	Fit()
	return SetBounds, Fit
end

local function CreateEditor(Chip: Frame, Text: TextLabel, Read: () -> string, Write: (number) -> (), SetBounds: (number) -> number, Fit: () -> ())
	local Height = Chip.Size.Y.Offset
	local Hit = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 2 }, Chip)
	SetInteractive(Chip, "Element", nil, nil, Hit)
	local Editing = false
	local Stroke = Chip:FindFirstChildOfClass("UIStroke")
	Bind(Stroke, "Color", function()
		return Editing and Runtime.Current.Accent or Runtime.Current.Outline
	end)
	local Box = Create("TextBox", {
		Fg = "Text", TextSize = 11, Visible = false, ZIndex = 3, ClearTextOnFocus = false, TextYAlignment = Enum.TextYAlignment.Center,
		Position = Offset(4, 0), Size = Dim2(1, -8, 0, Height - 1),
	}, Chip)
	Box:GetPropertyChangedSignal("Text"):Connect(function()
		if Editing then SetBounds(math.ceil(GetTextSize(Box).X)) end
	end)
	Hit.MouseButton1Click:Connect(function()
		Editing = true
		Refresh(Stroke)
		Box.Text = Read()
		Text.Visible, Box.Visible = false, true
		Box:CaptureFocus()
		Box.CursorPosition = #Box.Text + 1
		Box.SelectionStart = 1
	end)
	Box.FocusLost:Connect(function()
		if not Editing or Runtime.Refocusing == Box or Box:IsFocused() then return end
		Editing = false
		Refresh(Stroke)
		local Number = tonumber(string.match(Box.Text, "%-?%d*%.?%d+") or "")
		Box.Visible, Text.Visible = false, true
		if Number then Write(Number) end
		Fit()
	end)
end

local function CreateMeter(Body: TextLabel): TextLabel
	local Meter = Create("TextLabel", {
		TextSize = Body.TextSize, TextWrapped = true, TextTransparency = 1, Text = "",
		Position = Body.Position, Size = Dim2(1, 0, 0, 2000),
	}, Body.Parent)
	Meter.FontFace = Body.FontFace
	Runtime.NoFade[Meter] = true
	local Entry = Runtime.Cased[Body]
	SetText(Meter, Entry and Entry.Text or Body.Text)
	if Entry and Entry.Weight then Runtime.Cased[Meter].Weight = Entry.Weight end
	return Meter
end

local function SetMeterText(Body: TextLabel, Meter: TextLabel, Text: string)
	SetText(Body, Text)
	SetText(Meter, Text)
end

local Window, Tab, Section, Column = {}, {}, {}, {}
Window.__index, Tab.__index, Section.__index, Column.__index = Window, Tab, Section, Column

local DescSize, DescGap = 11, 3
local PanelWidth = 220

function Column:Layout(Animated: boolean?)
	local Y = 0
	for _, Target in self.Sections do
		Target.Y = Y
		if not Target.Dragging and not Target.Dropping then
			Place(Target.Root, "Position", Offset(0, Y), Animated, "Settle")
		end
		Y += Target.TotalH + Metrics.SectionGap
	end
	self.ContentH = math.max(0, Y - Metrics.SectionGap)
	self.Scroll.CanvasSize = Offset(0, self.ContentH)
	self:ClampScroll()
	self:UpdateEdges()
end

function Column:UpdateEdges()
	local Scale = Runtime.Scale
	local Y = self.Scroll.CanvasPosition.Y / Scale
	local ShowTop = Y > 1
	local ShowBottom = Y < self.ContentH - self.Scroll.AbsoluteSize.Y / Scale - 1
	if ShowTop ~= self.ShowTop then
		self.ShowTop = ShowTop
		Animate(self.FadeTop, "BackgroundTransparency", ShowTop and 0 or 1, "Fast")
	end
	if ShowBottom ~= self.ShowBottom then
		self.ShowBottom = ShowBottom
		Animate(self.FadeBottom, "BackgroundTransparency", ShowBottom and 0 or 1, "Fast")
	end
end

function Column:ClampScroll()
	self.Target = math.clamp(self.Target, 0, math.max(0, self.ContentH - (self.Tab.Window.Height - Metrics.Pad * 2)))
end

function Column:ScrollTo(Y: number)
	self.Target = Y
	self:ClampScroll()
	Animate(self.Scroll, "CanvasPosition", Vec2(0, self.Target * Runtime.Scale), "Soft")
end

function Section:Layout(Animated: boolean?)
	local Y, Any = Metrics.Pad, false
	for _, Item in self.Items do
		if Item.Visible then
			Item.Y, Any = Y, true
			Place(Item.Frame, "Position", Offset(0, Y), Animated)
			Y += Item.Height + Metrics.Gap
		end
	end
	if Any then Y -= Metrics.Gap end
	self.CardH = Y + Metrics.Pad
	if self.Collapsed or (not Any and #self.Items > 0) then
		self.TotalH = self.HeaderH - 8
		local Card = self.Card
		if Animated then
			Animate(Card, "Size", Dim2(1, -2, 0, 0), "Smooth", { Done = function() if self.TotalH == self.HeaderH - 8 then Card.Visible = false end end })
		else
			Snap(Card, "Size", Dim2(1, -2, 0, 0))
			Card.Visible = false
		end
	else
		self.TotalH = self.HeaderH + self.CardH
		self.Card.Visible = true
		Place(self.Card, "Size", Dim2(1, -2, 0, self.CardH - 2), Animated)
	end
	if not self.Dragging then Place(self.Root, "Size", Dim2(1, 0, 0, self.TotalH), Animated) end
	if self.Column then self.Column:Layout(Animated) end
end

local function SetChevron(Icon: any, Degrees: number)
	if Icon.Image then
		Icon.Image.Rotation = Degrees
		return
	end
	local Angle = math.rad(Degrees)
	local Cos, Sin = math.cos(Angle), math.sin(Angle)
	for Index, Part in Icon.Parts do
		local Spec = Icons.chevron[Index]
		local W, H = Spec[4], Spec[5]
		local Dx, Dy = Spec[2] + W / 2 - 8, Spec[3] + H / 2 - 8
		local Cx, Cy = 8 + Dx * Cos - Dy * Sin, 8 + Dx * Sin + Dy * Cos
		Part.Position = UDim2.fromScale((Cx - W / 2) / 16, (Cy - H / 2) / 16)
		Part.Rotation = Spec[7] + Degrees
	end
end

function Section:SetCollapsed(Collapsed: boolean, Animated: boolean?)
	Collapsed = Collapsed == true
	if Collapsed == (self.Collapsed == true) then return end
	self.Collapsed = Collapsed
	if self.CollapseFlag then self.CollapseFlag.Value = Collapsed end
	if Collapsed then self.Window:ClosePopups() end
	local Chevron = self.Chevron
	if Chevron then
		self.ChevronAngle = self.ChevronAngle or 0
		local Goal = Collapsed and -90 or 0
		if Animated == false then
			Snap(self, "ChevronAngle", Goal)
			SetChevron(Chevron, Goal)
		else
			Animate(self, "ChevronAngle", Goal, "Smooth", { Step = function(Value: number) SetChevron(Chevron, Value) end })
		end
	end
	self:Layout(Animated ~= false)
end

function Section:CreateItem(Height: number, Kind: string, Name: string?, Indexed: boolean?): any
	local Frame = Create("Frame", { Size = Dim2(1, 0, 0, Height) }, self.Body)
	local Item = { Frame = Frame, Height = Height, Kind = Kind, Name = Name, Section = self, Slots = {}, Visible = true, Y = 0 }
	table.insert(self.Items, Item)
	if Name and Indexed ~= false then table.insert(self.Window.Index, Item) end
	self:Layout(false)
	return Item
end

local function PlaceSlots(Item: any)
	local X = 0
	for _, Slot in Item.Slots do
		X += Slot.Gap
		Slot.Frame.Position = Dim2(1, -X - 1, 0, Floor((Metrics.Row - Slot.Height) / 2) + 1)
		X += Slot.Width
	end
	if Item.Label then Item.Label.Size = Dim2(1, -(X + Metrics.Gap), 0, Metrics.Row - 1) end
end

local function AddSlot(Item: any, Frame: GuiObject, Width: number, Height: number, Gap: number): any
	local Slot = { Frame = Frame, Width = Width, Height = Height, Gap = #Item.Slots == 0 and 0 or Gap }
	Frame.AnchorPoint = Vec2(1, 0)
	table.insert(Item.Slots, Slot)
	PlaceSlots(Item)
	return Slot
end

local function AddKeybind(SectionRef: any, Item: any, Options: { [string]: any }): any
	local Win = SectionRef.Window
	local Object: any = {
		Owner = Item, Key = Options.Key, Mode = Options.Mode or "Toggle", Listening = false,
		OnPress = Options.OnPress, OnRelease = Options.OnRelease, Name = Options.Name,
	}
	BindListeners(Object)
	local Chip, Text = CreateChip(Item.Frame, KeyName(Object.Key))
	local Button = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 2 }, Chip)
	local Slot = AddSlot(Item, Chip, 18, Metrics.ChipH, Metrics.Gap)
	FitChip(Chip, Text, 18, function(Width: number)
		Slot.Width = Width
		PlaceSlots(Item)
	end)
	SetInteractive(Chip, "Element", nil, nil, Button)
	Bind(Text, "TextColor3", function()
		if Object.Listening then return Runtime.Current.Accent end
		return Runtime.Current.InactiveText
	end)
	function Object.Refresh()
		SetText(Text, Object.Listening and "..." or KeyName(Object.Key))
		Refresh(Text)
		if Object.OnKeyChanged then Object.OnKeyChanged() end
	end
	function Object:Set(Key: any, Silent: boolean?)
		Object.Key = Key
		Object.Refresh()
		if not Silent then Changed(Object, Object.Key, Object.Mode) end
	end
	Button.MouseButton1Click:Connect(function()
		Object.Listening = true
		Win.Listening = Object
		Object.Refresh()
	end)
	Button.MouseButton2Click:Connect(function() Win:OpenKeybindMenu(Chip, Object) end)
	Object.Chip, Object.Label = Chip, Text
	table.insert(Win.Binds, Object)
	return Object
end

local function AddColor(SectionRef: any, Item: any, Options: { [string]: any }): any
	local Win = SectionRef.Window
	local Color: any = {
		Value = Options.Default or Color3.new(1, 1, 1), Alpha = Options.Alpha or 0, Animation = "None",
		Callback = Options.Callback, Flag = Options.Flag,
	}
	BindListeners(Color)
	local Swatch = Create("TextButton", {
		Size = Offset(Metrics.Swatch - 2, Metrics.Swatch - 2), Radius = Metrics.Radius, BackgroundTransparency = 0,
		BackgroundColor3 = Color.Value, Border = "Outline",
	}, Item.Frame)
	AddSlot(Item, Swatch, Metrics.Swatch, Metrics.Swatch, Metrics.Gap)
	Color.Swatch = Swatch
	function Color:Set(Value: Color3, Alpha: number?, Silent: boolean?)
		Color.Value = Value
		if Alpha ~= nil then Color.Alpha = Alpha end
		Swatch.BackgroundColor3 = Value
		if Win.Picker.Target == Color and not Win.Picker.Dragging then Win.Picker.Sync() end
		if not Silent then Changed(Color, Value, Color.Alpha) end
	end
	Swatch.MouseButton1Click:Connect(function() Win:OpenPicker(Swatch, Color) end)
	table.insert(Win.Colors, Color)
	return Color
end

local function AddControls(SectionRef: any, Item: any, Options: { [string]: any }, Name: string?): (any, any)
	local Keybind, Color
	if Options.Color then
		Color = AddColor(SectionRef, Item, { Default = Options.Color, Alpha = Options.ColorAlpha, Callback = Options.ColorCallback })
	end
	if Options.Keybind ~= nil then
		Keybind = AddKeybind(SectionRef, Item, { Key = Options.Keybind, Mode = Options.KeybindMode, Name = Options.KeybindName or Name })
	end
	return Keybind, Color
end

local function Register(SectionRef: any, Object: any, Options: { [string]: any }, Item: any): string?
	local Win = SectionRef.Window
	Win.FlagOwners[Item] = Object
	if not Object.Listeners then BindListeners(Object) end
	if Options.NoSave then return nil end
	local Prefix = SectionRef.FlagPrefix or (SectionRef.Tab.Name .. "/" .. SectionRef.Name)
	local Base = Options.Flag or (Prefix .. "/" .. tostring(Options.Name or Item.Kind))
	local Flag, Count = Base, 1
	while Win.Flags[Flag] do
		Count += 1
		Flag = Base .. "#" .. Count
	end
	Win.Flags[Flag] = Object
	Object.Flag = Flag
	TakeFlag(Win, Flag, Object)
	return Flag
end

local function AddDesc(SectionRef: any, Item: any, Object: any, Text: string?)
	if Text == nil or Text == "" then return end
	local RowHeight = Item.Height
	local Body = Create("TextLabel", {
		Fg = "InactiveText", TextSize = DescSize, TextWrapped = true, Text = Text,
		Position = Offset(0, RowHeight + DescGap), Size = Dim2(1, 0, 0, DescSize + 2),
	}, Item.Frame)
	local Meter = CreateMeter(Body)
	local function Fit()
		local TextHeight = math.max(math.ceil(GetTextSize(Meter).Y), DescSize + 2)
		Body.Size = Dim2(1, 0, 0, TextHeight)
		local Height = RowHeight + DescGap + TextHeight
		if Height ~= Item.Height then
			Item.Height = Height
			Item.Frame.Size = Dim2(1, 0, 0, Height)
			SectionRef:Layout(false)
		end
	end
	Meter:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
	table.insert(SectionRef.Window.ResizeJobs, Fit)
	Fit()
	Object.Description = Body
	function Object:SetDescription(Value: string)
		SetMeterText(Body, Meter, Value)
		Fit()
	end
end

local function CreatePanel(SectionRef: any, Owner: any, Item: any, Name: string, Settings: any): any
	if Owner.Panel then return Owner.Panel end
	if SectionRef.IsPanel then error("Immortal Project: settings panels can't hold settings panels of their own", 3) end
	local Win = SectionRef.Window
	local Hovering = false
	local Panel
	local MaxWidth = type(Settings) == "table" and Settings.Width or PanelWidth
	local function GetWidth(): number
		return Floor(math.min(Win.ColumnW, MaxWidth))
	end
	local Cog = Create("TextButton", { Name = "Settings", Size = Offset(14, 14), ZIndex = 2 }, Item.Frame)
	local CogIcon = CreateIcon(Cog, "gear", 14, function()
		if Panel and Win.ShownPanel == Panel then return Runtime.Current.Accent end
		return Hovering and Runtime.Current.Text or Runtime.Current.InactiveText
	end, "Inline", { ZIndex = 2 })
	AddSlot(Item, Cog, 14, 14, Metrics.Gap - 2)

	local Wrapper = Create("Frame", { Name = "ElementSettings", Size = Offset(GetWidth(), 10), Visible = false, Active = true }, Win.Panels)
	local Content = Create("Frame", { Size = Dim2(1, 0, 1, 0) }, Wrapper)
	local Card = Create("TextButton", { Bg = "Background", Position = Offset(1, 1), Size = Dim2(1, -2, 0, 0), Radius = Metrics.PopupRadius, Border = "Outline" }, Content)
	AddShadow(Card, "Large")
	local Body = Create("Frame", { Position = Offset(Metrics.Pad - 1, -1), Size = Dim2(1, -(Metrics.Pad - 1) * 2, 1, 2) }, Card)
	local Spare = Create("Frame", { Name = "Spare", Visible = false }, Wrapper)

	Panel = setmetatable({
		Window = Win, Tab = SectionRef.Tab, Name = SectionRef.Name, Root = Spare, Card = Card, Body = Body,
		Items = {}, HeaderH = 0, TotalH = 0, CardH = 0, Y = 0, Dragging = false, Dropping = false,
		IsPanel = true, Owner = Owner, OwnerItem = Item, OwnerSection = SectionRef, Frame = Wrapper, Cog = Cog, Slide = 0,
		FlagPrefix = Owner.Flag or (SectionRef.Tab.Name .. "/" .. SectionRef.Name .. "/" .. tostring(Name)),
	}, Section)
	Panel.Column = { Layout = function() Wrapper.Size = Offset(GetWidth(), Panel.TotalH) end }
	Panel.Fader = CreateGroupFader(Wrapper, Content, 16)
	function Panel:CreateItem(...: any): any
		local Entry = Section.CreateItem(Panel, ...)
		Entry.Group = Name
		Entry.CellWidth = GetWidth() - Metrics.Pad * 2
		return Entry
	end

	function Panel.Follow()
		local P, S = GetLayer(Cog.AbsolutePosition), Cog.AbsoluteSize / Runtime.Scale
		local Viewport, Size = Win.Screen.AbsoluteSize / Runtime.Scale, Wrapper.AbsoluteSize / Runtime.Scale
		local Below = Vec2(P.X - 8, P.Y + S.Y + Metrics.Pad)
		local Y = Below.Y
		if Y + Size.Y > Viewport.Y - 8 then
			local Above = P.Y - Metrics.Pad - Size.Y
			if Above >= 8 then Y = Above end
		end
		local X = math.clamp(Floor(Below.X), 8, math.max(8, Viewport.X - Size.X - 8))
		Y = math.clamp(Floor(Y), 8, math.max(8, Viewport.Y - Size.Y - 8))
		local Goal = Offset(X, Y + Round(Panel.Slide))
		if Wrapper.Position ~= Goal then Wrapper.Position = Goal end
	end

	function Panel.IsInView(): boolean
		if not IsVisible(Cog) then return false end
		local ColumnRef = SectionRef.Column
		local Scroll = ColumnRef and ColumnRef.Scroll
		if not Scroll then return true end
		local Y, Top = Cog.AbsolutePosition.Y, Scroll.AbsolutePosition.Y
		return Y + Cog.AbsoluteSize.Y > Top and Y < Top + Scroll.AbsoluteSize.Y
	end

	function Panel.Draw()
		CogIcon.Update("Fast")
	end

	CanHover(Cog, function()
		Hovering = true
		Panel.Draw()
	end, function()
		Hovering = false
		Panel.Draw()
	end)
	Cog.MouseButton1Click:Connect(function()
		if Win.ShownPanel == Panel then Win:CloseSettings() else Win:OpenSettings(Panel) end
	end)
	table.insert(Win.ResizeJobs, function()
		Wrapper.Size = Offset(GetWidth(), Panel.TotalH)
		for _, Entry in Panel.Items do Entry.CellWidth = GetWidth() - Metrics.Pad * 2 end
	end)
	Panel:Layout(false)
	Owner.Panel = Panel
	return Panel
end

function Section:Toggle(Options: { [string]: any }): any
	local Win, Name, SectionRef = self.Window, Options.Name, self
	local Item = self:CreateItem(Metrics.Row, "Toggle", Name)
	local Toggle: any = { Value = Options.Default == true, Item = Item, Callback = Options.Callback }
	local Hit = Create("TextButton", { Position = Offset(0, -3), Size = Dim2(1, 0, 1, 6) }, Item.Frame)
	local Hovering = false
	local Text = CreateLabel(Item.Frame, {
		Text = Name, Truncate = Enum.TextTruncate.AtEnd,
		Fg = function()
			if Toggle.Value then return Runtime.Current.Text end
			return Hovering and Runtime.Current.InactiveText:Lerp(Runtime.Current.Text, 0.45) or Runtime.Current.InactiveText
		end,
	})
	Item.Label = Text
	local TrackW, TrackH = Metrics.ToggleW - 2, Metrics.ToggleH - 2
	local Inset = Floor((TrackH - Metrics.ToggleKnob) / 2)
	local Track = Create("Frame", {
		Bg = function() return Toggle.Value and Runtime.Current.Accent or Runtime.Current.Element end,
		Size = Offset(TrackW, TrackH), Radius = Full, Border = "Outline",
	}, Item.Frame)
	local Knob = Create("Frame", {
		Bg = function() return Toggle.Value and Runtime.Current.Text or Runtime.Current.InactiveText end,
		Size = Offset(Metrics.ToggleKnob, Metrics.ToggleKnob), Radius = Full,
	}, Track)
	AddSlot(Item, Track, Metrics.ToggleW, Metrics.ToggleH, 0)

	local function Render(Animated: boolean?)
		local X = Toggle.Value and TrackW - Metrics.ToggleKnob - Inset or Inset
		Place(Knob, "Position", Offset(X, Inset), Animated, "Knob")
		local Preset = Animated and "Fast" or false
		Refresh(Track, Preset)
		Refresh(Knob, Preset)
		Refresh(Text, Preset)
	end
	local function UpdateHotkey()
		if Toggle.Keybind then Win:SetHotkeyActive(Toggle.Keybind, Toggle.Value) end
	end

	function Toggle:Set(Value: boolean, Silent: boolean?)
		Value = Value == true
		if Value == Toggle.Value then return end
		Toggle.Value = Value
		Render(true)
		UpdateHotkey()
		if not Silent then Changed(Toggle, Value) end
	end

	CanHover(Hit, function()
		Hovering = true
		Refresh(Text)
	end, function()
		Hovering = false
		Refresh(Text)
	end)
	Hit.MouseButton1Click:Connect(function() Toggle:Set(not Toggle.Value) end)

	local HotkeyName = Options.KeybindName or (Name == "Enabled" and self.Name) or Name
	Options.KeybindName = HotkeyName
	Toggle.Keybind, Toggle.Color = AddControls(self, Item, Options, HotkeyName)
	if Toggle.Keybind then
		Toggle.Keybind.OnPress = function()
			if Toggle.Keybind.Mode == "Hold" then Toggle:Set(true) else Toggle:Set(not Toggle.Value) end
		end
		Toggle.Keybind.OnRelease = function()
			if Toggle.Keybind.Mode == "Hold" then Toggle:Set(false) end
		end
		Toggle.Keybind.OnKeyChanged = UpdateHotkey
	end
	Render(false)
	UpdateHotkey()
	AddDesc(self, Item, Toggle, Options.Description)
	local Flag = Register(self, Toggle, Options, Item)
	if Flag and Toggle.Keybind then
		Win.Flags[Flag .. "/Key"] = Toggle.Keybind
		TakeFlag(Win, Flag .. "/Key", Toggle.Keybind)
	end
	if Flag and Toggle.Color then
		Win.Flags[Flag .. "/Color"] = Toggle.Color
		TakeFlag(Win, Flag .. "/Color", Toggle.Color)
	end
	function Toggle:Settings(Settings: any)
		return CreatePanel(SectionRef, Toggle, Item, Name, Settings)
	end
	if type(Options.Settings) == "function" then Options.Settings(Toggle:Settings()) end
	return Toggle
end

function Section:Label(Options: { [string]: any }): any
	local Name = Options.Name or Options.Text
	local Item = self:CreateItem(Metrics.Row, "Label", Name, false)
	local Text = CreateLabel(Item.Frame, { Text = Name, Truncate = Enum.TextTruncate.AtEnd })
	Item.Label = Text
	local Object: any = { Item = Item, Instance = Text }
	function Object:Set(Value: string) SetText(Text, Value) end
	Object.Keybind, Object.Color = AddControls(self, Item, Options, Name)
	AddDesc(self, Item, Object, Options.Description)
	local SectionRef = self
	function Object:Settings(Settings: any)
		return CreatePanel(SectionRef, Object, Item, Name, Settings)
	end
	if type(Options.Settings) == "function" then Options.Settings(Object:Settings()) end
	return Object
end

function Section:Divider(Options: any): any
	if type(Options) == "string" then Options = { Text = Options } end
	local Caption = Options and (Options.Text or Options.Name)
	if Caption == "" then Caption = nil end
	local Height = Caption and Metrics.Row or Metrics.DividerH
	local Item = self:CreateItem(Height, "Divider", nil, false)
	local BarY = Floor((Height - Metrics.DividerH) / 2)
	local Bar = Create("Frame", { Bg = "Element", Position = Offset(1, BarY + 1), Size = Dim2(1, -2, 0, Metrics.DividerH - 2), Radius = Full, Border = "Outline" }, Item.Frame)
	local Object: any = { Item = Item, Bar = Bar }
	if Caption then
		local Text = CreateLabel(Item.Frame, { Text = Caption, Fg = "InactiveText", Weight = Enum.FontWeight.SemiBold })
		Object.Instance = Text
		local function Fit()
			local Left = math.ceil(GetTextSize(Text).X) + Metrics.Gap + 2
			Text.Size = Offset(Left, Metrics.Row - 1)
			Bar.Position = Offset(Left + 1, BarY + 1)
			Bar.Size = Dim2(1, -Left - 2, 0, Metrics.DividerH - 2)
		end
		Text:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
		Fit()
		function Object:Set(Value: string)
			SetText(Text, Value)
			Fit()
		end
	end
	return Object
end

function Section:Keybind(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.Row, "Keybind", Options.Name)
	Item.Label = CreateLabel(Item.Frame, { Text = Options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local Object = AddKeybind(self, Item, { Key = Options.Default, Mode = Options.Mode, Name = Options.Name, OnPress = Options.Callback })
	Object.Item = Item
	AddDesc(self, Item, Object, Options.Description)
	Register(self, Object, Options, Item)
	return Object
end

function Section:Colorpicker(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.Row, "Colorpicker", Options.Name, Options.Indexed)
	Item.Label = CreateLabel(Item.Frame, { Text = Options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local Object = AddColor(self, Item, Options)
	Object.Item = Item
	AddDesc(self, Item, Object, Options.Description)
	Register(self, Object, Options, Item)
	return Object
end

local function TrackWidth(Win: any, Item: any): number
	if Item and Item.CellWidth then return Item.CellWidth - 2 end
	return Win.ColumnW - Metrics.Pad * 2 - 2
end

local function CreateTrack(Parent: Instance): (Frame, Frame, TextButton)
	local Track = Create("Frame", {
		Bg = "Element", Position = Offset(1, Metrics.TrackY + 1), Size = Dim2(1, -2, 0, Metrics.TrackH - 2),
		Radius = Full, Border = "Outline",
	}, Parent)
	AddGradient(Track)
	local Fill = Create("Frame", { Name = "Fill", Bg = "Accent", Radius = Full, Size = Dim2(0, 0, 1, 0) }, Track)
	AddGradient(Fill)
	local Hit = Create("TextButton", { Position = Offset(-4, Metrics.Row), Size = Dim2(1, 8, 0, Metrics.Row + 1), ZIndex = 4 }, Parent)
	return Track, Fill, Hit
end

local function CreateKnob(Track: Frame): Frame
	return Create("Frame", { Name = "Knob", Bg = "Text", Size = Offset(Metrics.Knob, Metrics.Knob), Radius = Full, ZIndex = 3 }, Track)
end

local function ToPixels(Alpha: number, Width: number): number
	return Round(Metrics.TrackInset + Alpha * (Width - Metrics.TrackInset * 2))
end

local function MoveKnob(Knob: Frame, Pixels: number, Animated: boolean?)
	Place(Knob, "Position", Offset(Pixels - Floor(Metrics.Knob / 2), Floor((Metrics.TrackH - 2 - Metrics.Knob) / 2)), Animated, "Follow")
end

local function GetAlpha(Track: Frame, Point: Vector2): number
	local Inset = Metrics.TrackInset
	return Clamp01((Point.X - Track.AbsolutePosition.X - Inset) / (Track.AbsoluteSize.X - Inset * 2))
end

function Section:Slider(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.SliderH, "Slider", Options.Name)
	local Caption = CreateLabel(Item.Frame, { Text = Options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local Minimum, Maximum = Options.Min or 0, Options.Max or 100
	local Decimals, Suffix = Options.Decimals or 0, Options.Suffix or ""
	local Slider: any = { Value = Minimum, Item = Item, Callback = Options.Callback }
	function Slider.Display() return FormatNumber(Slider.Value, Decimals) .. Suffix end
	local Chip, ChipText = CreateChip(Item.Frame, "", true, Metrics.ValueChipH)
	Chip.Position = Dim2(1, -1, 0, 0)
	local SetBounds, Fit = FitChip(Chip, ChipText, 24, function(Width: number)
		Caption.Size = Dim2(1, -(Width + Metrics.Gap), 0, Metrics.Row - 1)
	end)
	local Track, Fill, Hit = CreateTrack(Item.Frame)
	local Knob = CreateKnob(Track)

	local function Render(Animated: boolean?)
		local Alpha = Maximum == Minimum and 0 or (Slider.Value - Minimum) / (Maximum - Minimum)
		local Pixels = ToPixels(Alpha, TrackWidth(self.Window, Item))
		MoveKnob(Knob, Pixels, Animated)
		Place(Fill, "Size", Dim2(0, Pixels, 1, 0), Animated, "Follow")
	end

	function Slider:Set(Value: number, Silent: boolean?, Animated: boolean?)
		local StepSize = 10 ^ -Decimals
		Value = math.clamp(Floor(Value / StepSize + 0.5) * StepSize, Minimum, Maximum)
		local Moved = Value ~= Slider.Value
		Slider.Value = Value
		SetText(ChipText, FormatNumber(Value, Decimals) .. Suffix)
		Render(Animated ~= false)
		if Moved and not Silent then Changed(Slider, Value) end
	end

	CreateEditor(Chip, ChipText, function() return FormatNumber(Slider.Value, Decimals) end, function(Number: number) Slider:Set(Number) end, SetBounds, Fit)

	local function MouseValue(Point: Vector2)
		Slider:Set(Minimum + (Maximum - Minimum) * GetAlpha(Track, Point))
	end
	Hit.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		MouseValue(GetMousePos())
		StartDrag(MouseValue)
	end)

	table.insert(self.Window.ResizeJobs, function() Render(false) end)
	Slider:Set(Options.Default or Minimum, true, false)
	Register(self, Slider, Options, Item)
	return Slider
end

function Section:RangeSlider(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.SliderH, "Range Slider", Options.Name)
	local Caption = CreateLabel(Item.Frame, { Text = Options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local Minimum, Maximum = Options.Min or 0, Options.Max or 100
	local Decimals, Suffix = Options.Decimals or 0, Options.Suffix or ""
	local Default = Options.Default or { Minimum, Maximum }
	local Range: any = { Value = { Default[1], Default[2] }, Item = Item, Callback = Options.Callback }
	function Range.Display()
		return FormatNumber(Range.Value[1], Decimals) .. " - " .. FormatNumber(Range.Value[2], Decimals) .. Suffix
	end
	local HighChip, HighText = CreateChip(Item.Frame, "", true, Metrics.ValueChipH)
	local LowChip, LowText = CreateChip(Item.Frame, "", true, Metrics.ValueChipH)
	HighChip.Position = Dim2(1, -1, 0, 0)
	local HighWidth, LowWidth = 24, 24
	local function PlaceChips()
		LowChip.Position = Dim2(1, -(HighWidth + Metrics.ChipGap + 1), 0, 0)
		Caption.Size = Dim2(1, -(HighWidth + LowWidth + Metrics.ChipGap + Metrics.Gap), 0, Metrics.Row - 1)
	end
	local SetHigh, FitHigh = FitChip(HighChip, HighText, 24, function(Width: number)
		HighWidth = Width
		PlaceChips()
	end)
	local SetLow, FitLow = FitChip(LowChip, LowText, 24, function(Width: number)
		LowWidth = Width
		PlaceChips()
	end)
	local Track, Fill, Hit = CreateTrack(Item.Frame)
	local LowKnob, HighKnob = CreateKnob(Track), CreateKnob(Track)

	local function GetRatio(Value: number): number
		if Maximum == Minimum then return 0 end
		return (Value - Minimum) / (Maximum - Minimum)
	end

	local function Render(Animated: boolean?)
		local Width = TrackWidth(self.Window, Item)
		local Low, High = ToPixels(GetRatio(Range.Value[1]), Width), ToPixels(GetRatio(Range.Value[2]), Width)
		MoveKnob(LowKnob, Low, Animated)
		MoveKnob(HighKnob, High, Animated)
		Place(Fill, "Position", Dim2(0, Low, 0, 0), Animated, "Follow")
		Place(Fill, "Size", Dim2(0, High - Low, 1, 0), Animated, "Follow")
	end

	function Range:Set(Value: { number }, Silent: boolean?, Animated: boolean?)
		Range.Value = { math.min(Value[1], Value[2]), math.max(Value[1], Value[2]) }
		SetText(LowText, FormatNumber(Range.Value[1], Decimals) .. Suffix)
		SetText(HighText, FormatNumber(Range.Value[2], Decimals) .. Suffix)
		Render(Animated ~= false)
		if not Silent then Changed(Range, Range.Value) end
	end

	local function SnapValue(Value: number): number
		local StepSize = 10 ^ -Decimals
		return math.clamp(Floor(Value / StepSize + 0.5) * StepSize, Minimum, Maximum)
	end

	CreateEditor(LowChip, LowText, function() return FormatNumber(Range.Value[1], Decimals) end, function(Number: number)
		Range:Set({ math.min(SnapValue(Number), Range.Value[2]), Range.Value[2] })
	end, SetLow, FitLow)
	CreateEditor(HighChip, HighText, function() return FormatNumber(Range.Value[2], Decimals) end, function(Number: number)
		Range:Set({ Range.Value[1], math.max(SnapValue(Number), Range.Value[1]) })
	end, SetHigh, FitHigh)

	local ActiveHandle = 1
	local function GetValueAt(Point: Vector2): number
		return SnapValue(Minimum + (Maximum - Minimum) * GetAlpha(Track, Point))
	end
	local function MouseValue(Point: Vector2)
		local Value, NextValue = GetValueAt(Point), { Range.Value[1], Range.Value[2] }
		if ActiveHandle == 1 then
			NextValue[1] = math.min(Value, NextValue[2])
		else
			NextValue[2] = math.max(Value, NextValue[1])
		end
		if NextValue[1] == Range.Value[1] and NextValue[2] == Range.Value[2] then return end
		Range:Set(NextValue)
	end
	Hit.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		local Point = GetMousePos()
		local Value = GetValueAt(Point)
		ActiveHandle = math.abs(Value - Range.Value[1]) <= math.abs(Value - Range.Value[2]) and 1 or 2
		MouseValue(Point)
		StartDrag(MouseValue)
	end)

	table.insert(self.Window.ResizeJobs, function() Render(false) end)
	Range:Set(Range.Value, true, false)
	Register(self, Range, Options, Item)
	return Range
end

local HoldDelay, HoldSlow, HoldFast, HoldRamp = 0.4, 0.12, 0.03, 1.6

local function CountDecimals(Step: number): number
	local Text = string.gsub(string.format("%.6f", Step), "0+$", "")
	local Dot = string.find(Text, ".", 1, true)
	return Dot and #Text - Dot or 0
end

function Section:Number(Options: { [string]: any }): any
	local Win = self.Window
	local Item = self:CreateItem(Metrics.Row, "Number", Options.Name)
	Item.Label = CreateLabel(Item.Frame, { Text = Options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local Minimum, Maximum = Options.Min or -math.huge, Options.Max or math.huge
	local StepSize = Options.Step or 1
	local Decimals, Suffix = Options.Decimals or CountDecimals(StepSize), Options.Suffix or ""
	local Number: any = { Value = 0, Item = Item, Callback = Options.Callback }
	function Number.Display() return FormatNumber(Number.Value, Decimals) .. Suffix end

	local ButtonSize = Metrics.ChipH - 2
	local Group = Create("Frame", { Size = Offset(60, ButtonSize) }, Item.Frame)
	local Slot = AddSlot(Item, Group, 60, Metrics.ChipH, Metrics.Gap)
	local MinusChip, MinusText = CreateChip(Group, "-")
	local ValueChip, ValueText = CreateChip(Group, "")
	local PlusChip, PlusText = CreateChip(Group, "+")

	local function Layout(ValueOuter: number)
		local ValueX = ButtonSize + 2 + Metrics.ChipGap
		local PlusX = ValueX + ValueOuter + Metrics.ChipGap
		MinusChip.Position = Offset(0, 0)
		ValueChip.Position = Offset(ValueX, 0)
		PlusChip.Position = Offset(PlusX, 0)
		Group.Size = Offset(PlusX + ButtonSize, ButtonSize)
		Slot.Width = PlusX + ButtonSize + 2
		PlaceSlots(Item)
	end

	local function StepButton(Chip: Frame, Text: TextLabel): TextButton
		Chip.Size = Offset(ButtonSize, ButtonSize)
		local function Center()
			Text.Position = Offset(Floor((ButtonSize - math.ceil(GetTextSize(Text).X)) / 2), Text.Position.Y.Offset)
		end
		Text:GetPropertyChangedSignal("TextBounds"):Connect(Center)
		Center()
		local Hit = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 2 }, Chip)
		SetInteractive(Chip, "Element", nil, nil, Hit)
		return Hit
	end
	local MinusHit, PlusHit = StepButton(MinusChip, MinusText), StepButton(PlusChip, PlusText)
	local SetBounds, Fit = FitChip(ValueChip, ValueText, 32, Layout)

	function Number:Set(Value: number, Silent: boolean?)
		Value = tonumber(Value)
		if not Value or Value ~= Value then return end
		local Scale = 10 ^ Decimals
		Value = math.clamp(Floor(Value * Scale + 0.5) / Scale, Minimum, Maximum)
		local Moved = Value ~= Number.Value
		Number.Value = Value
		SetText(ValueText, Number.Display())
		if Moved and not Silent then Changed(Number, Value) end
	end

	local function ChangeStep(Direction: number)
		Number:Set(Number.Value + Direction * StepSize)
	end

	CreateEditor(ValueChip, ValueText, function() return FormatNumber(Number.Value, Decimals) end, function(Typed: number) Number:Set(Typed) end, SetBounds, Fit)

	local function Press(Direction: number)
		ChangeStep(Direction)
		local Held, NextAt = 0, HoldDelay
		StartDrag(nil, nil, function(_: Vector2, Delta: number)
			Held += Delta
			while Held >= NextAt do
				ChangeStep(Direction)
				NextAt += HoldSlow + (HoldFast - HoldSlow) * Clamp01((Held - HoldDelay) / HoldRamp)
			end
		end)
	end
	MinusHit.InputBegan:Connect(function(Input: InputObject) if IsClick(Input) then Press(-1) end end)
	PlusHit.InputBegan:Connect(function(Input: InputObject) if IsClick(Input) then Press(1) end end)

	Win.WheelTargets = Win.WheelTargets or {}
	table.insert(Win.WheelTargets, function(Point: Vector2, Direction: number): boolean
		if not Item.Visible or self.Collapsed == true or self.Tab ~= Win.CurrentTab or not PointInside(Group, Point, 1) then return false end
		ChangeStep(Direction > 0 and 1 or -1)
		return true
	end)

	Number:Set(Options.Default or 0, true)
	Register(self, Number, Options, Item)
	return Number
end

local function ToOptionList(Value: any): { any }
	if Value == nil then return {} end
	if type(Value) ~= "table" then return { Value } end
	local List = {}
	for Key, Entry in Value do
		if type(Key) == "number" then
			table.insert(List, Entry)
		elseif Entry == true then
			table.insert(List, Key)
		end
	end
	return List
end

local function CreateDropdown(Win: any, Parent: Instance, Options: { [string]: any }): any
	local Dropdown: any = {
		Options = Options.Options or {}, Multi = Options.Multi == true, Open = false,
		Value = nil, Callback = Options.Callback,
	}
	if Dropdown.Multi then
		Dropdown.Value = {}
		for _, Value in ToOptionList(Options.Default) do Dropdown.Value[Value] = true end
	else
		Dropdown.Value = ToOptionList(Options.Default)[1]
	end

	local Input = Create("TextButton", {
		Position = Offset(1, (Options.Y or 0) + 1), Size = Dim2(1, -2, 0, Metrics.InputH - 2), Radius = Metrics.Radius, BackgroundTransparency = 0,
	}, Parent)
	SetInteractive(Input, "Element")
	AddGradient(Input)
	local Stroke = Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1 }, Input)
	Bind(Stroke, "Color", function()
		return Dropdown.Open and Runtime.Current.Accent or Runtime.Current.Outline
	end)
	local ValueLabel = CreateLabel(Input, { Fg = "InactiveText", TextSize = 13, X = 7, RowH = Metrics.InputH - 2, Right = 28, Truncate = Enum.TextTruncate.AtEnd })
	CreateIcon(Input, "layout", 14, "InactiveText", "Element", { AnchorPoint = Vec2(1, 0), Position = Dim2(1, -5, 0, 5) })

	local Panel = Create("TextButton", { Bg = "Background", BackgroundTransparency = 1, Radius = Metrics.Radius, Visible = false, Size = Offset(10, 0) }, Win.Dropdowns)
	local PanelStroke = Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 1 }, Panel)
	Bind(PanelStroke, "Color", "Outline")
	local List = Create("ScrollingFrame", { Size = Dim2(1, 0, 1, 0), ScrollBarThickness = 0, CanvasSize = Offset(0, 0) }, Panel)
	local Rows, PanelHeight, Flipped = {}, 0, false
	local EmptyText = CreateLabel(Panel, { Fg = "InactiveText", Text = Options.Empty or "No options", TextSize = 13, X = 9, RowH = Metrics.ListRowH, Right = 8, TextTransparency = 1 })
	Dropdown.Reveal = 0

	local function IsSelected(Option: any): boolean
		if Dropdown.Multi then return Dropdown.Value[Option] == true end
		return Dropdown.Value == Option
	end

	local function GetCaption(): string
		if not Dropdown.Multi then return Dropdown.Value ~= nil and tostring(Dropdown.Value) or "None" end
		local Names = {}
		for _, Option in Dropdown.Options do
			if Dropdown.Value[Option] then table.insert(Names, tostring(Option)) end
		end
		return #Names > 0 and table.concat(Names, ", ") or "None"
	end

	local function UpdateRow(Row: any)
		local Reveal = Dropdown.Reveal
		Row.Button.BackgroundTransparency = 1 - math.max(Row.Sel, Row.Hov) * Reveal
		Row.Bar.BackgroundTransparency = 1 - Row.Sel * Reveal
		Row.Text.TextTransparency = 1 - Reveal
	end

	local function UpdateReveal()
		local Reveal = Dropdown.Reveal
		Panel.BackgroundTransparency = 1 - Reveal
		PanelStroke.Transparency = 1 - Reveal
		EmptyText.TextTransparency = 1 - Reveal
		for _, Row in Rows do UpdateRow(Row) end
	end

	local function Draw(Animated: boolean?)
		local Preset = Animated and "Fast" or false
		for _, Row in Rows do
			local Selected = IsSelected(Row.Option)
			if Animated then
				Animate(Row, "Sel", Selected and 1 or 0, "Fast", { Step = function() UpdateRow(Row) end })
			else
				Snap(Row, "Sel", Selected and 1 or 0)
				UpdateRow(Row)
			end
			Place(Row.Text, "Position", Offset(Selected and 17 or 8, Row.TextY), Animated, "Smooth")
			Refresh(Row.Text, Preset)
			Refresh(Row.Button, Preset)
		end
		SetText(ValueLabel, GetCaption())
		if Dropdown.Redraw then Dropdown.Redraw() end
	end

	local function Rebuild()
		if Options.Custom then return Draw(false) end
		for _, Row in Rows do Row.Button:Destroy() end
		Rows = {}
		local Count = #Dropdown.Options
		for Index, Option in Dropdown.Options do
			local Row: any = { Option = Option, Sel = 0, Hov = 0, Hovering = false }
			Row.Button = Create("TextButton", {
				Bg = function() return Row.Hovering and Runtime.Current.Inline or Runtime.Current.Tab end,
				BackgroundTransparency = 1, Position = Offset(0, (Index - 1) * Metrics.ListRowH), Size = Dim2(1, 0, 0, Metrics.ListRowH),
				Radius = (Index == 1 or Index == Count) and Metrics.Radius or nil,
			}, List)
			Row.Bar = Create("Frame", { Bg = "Accent", BackgroundTransparency = 1, Position = Offset(7, 6), Size = Offset(2, 12) }, Row.Button)
			Row.Text = CreateLabel(Row.Button, {
				Text = tostring(Option), X = 8, TextSize = 13, RowH = Metrics.ListRowH, Right = 18, Truncate = Enum.TextTruncate.AtEnd, TextTransparency = 1,
				Fg = function() return IsSelected(Option) and Runtime.Current.Text or Runtime.Current.InactiveText end,
			})
			Row.TextY = Row.Text.Position.Y.Offset
			local function Step()
				UpdateRow(Row)
			end
			CanHover(Row.Button, function()
				Row.Hovering = true
				Refresh(Row.Button)
				Animate(Row, "Hov", 1, "Fast", { Step = Step })
			end, function()
				Row.Hovering = false
				Refresh(Row.Button)
				Animate(Row, "Hov", 0, "Fast", { Step = Step })
			end)
			Row.Button.MouseButton1Click:Connect(function()
				if Dropdown.Multi then
					Dropdown.Value[Option] = not Dropdown.Value[Option] or nil
					Draw(true)
					Changed(Dropdown, Dropdown.Value)
				else
					Dropdown:Set(Option)
					Dropdown:Toggle(false)
				end
			end)
			table.insert(Rows, Row)
		end
		List.CanvasSize = Offset(0, Count * Metrics.ListRowH)
		EmptyText.Visible = Count == 0
		Draw(false)
	end

	local function GetListHeight()
		PanelHeight = math.clamp(#Dropdown.Options, 1, Options.MaxRows or 10) * Metrics.ListRowH
	end

	local function Follow()
		local P, S = GetLayer(Input.AbsolutePosition), Input.AbsoluteSize / Runtime.Scale
		local Screen = Win.Screen.AbsoluteSize / Runtime.Scale
		Flipped = P.Y + S.Y + 6 + PanelHeight > Screen.Y - 8 and P.Y - 6 - PanelHeight > 8
		Panel.AnchorPoint = Flipped and Vec2(0, 1) or Vec2(0, 0)
		Panel.Position = Offset(P.X, Flipped and P.Y - 6 or P.Y + S.Y + 6)
	end
	Dropdown.Follow = Follow
	Dropdown.Display = GetCaption

	function Dropdown:Toggle(Open: boolean?)
		if Open == nil then Open = not Dropdown.Open end
		if Open == Dropdown.Open then return end
		Dropdown.Open = Open
		Refresh(Stroke)
		local Width = Input.AbsoluteSize.X / Runtime.Scale
		if Open then
			if Win.OpenDropdown and Win.OpenDropdown ~= Dropdown then Win.OpenDropdown:Toggle(false) end
			Win.OpenDropdown = Dropdown
			GetListHeight()
			Follow()
			Panel.Visible = true
			Panel.Size = Offset(Width, PanelHeight)
			Animate(Dropdown, "Reveal", 1, "Fast", { Step = UpdateReveal })
			local SelectedIndex = not Dropdown.Multi and table.find(Dropdown.Options, Dropdown.Value)
			local Furthest = math.max(0, #Dropdown.Options * Metrics.ListRowH - PanelHeight)
			List.CanvasPosition = Vec2(0, (SelectedIndex and math.clamp(Floor((SelectedIndex - 1) * Metrics.ListRowH - (PanelHeight - Metrics.ListRowH) / 2), 0, Furthest) or 0) * Runtime.Scale)
			for Index, Row in Rows do
				local Y = (Index - 1) * Metrics.ListRowH
				Row.Button.Position = Offset(0, Y + 6)
				task.delay(math.min(Index, 10) * 0.012, function()
					if Row.Button.Parent then Place(Row.Button, "Position", Offset(0, Y), Dropdown.Open, "Smooth") end
				end)
			end
		else
			if Win.OpenDropdown == Dropdown then Win.OpenDropdown = nil end
			Animate(Dropdown, "Reveal", 0, "Fast", {
				Step = UpdateReveal,
				Done = function() Panel.Visible = false end,
			})
		end
	end

	function Dropdown:Set(NewValue: any, Silent: boolean?)
		if Dropdown.Multi then
			Dropdown.Value = {}
			for _, Option in ToOptionList(NewValue) do Dropdown.Value[Option] = true end
		else
			Dropdown.Value = ToOptionList(NewValue)[1]
		end
		Draw(true)
		if not Silent then Changed(Dropdown, Dropdown.Value) end
	end

	function Dropdown:SetOptions(NewOptions: { any })
		Dropdown.Options = NewOptions
		Rebuild()
		if Dropdown.Open then
			GetListHeight()
			Panel.Size = Offset(Input.AbsoluteSize.X, PanelHeight)
		end
	end

	Dropdown.Input, Dropdown.Panel = Input, Panel
	Input.MouseButton1Click:Connect(function()
		if Win.DropdownClosedBy == Input and os.clock() - Win.DropdownClosedAt < 0.25 then return end
		if Dropdown.Popup then
			Win:OpenPopup(Dropdown.Popup, Input, Input.AbsolutePosition + Vec2(0, Input.AbsoluteSize.Y + Metrics.Gap * Runtime.Scale))
			return
		end
		Dropdown:Toggle()
	end)
	if Options.Custom then
		local Frame, Body, Controls = Win:CreatePopup(Options.Width, Options.Height)
		Dropdown.Popup = { Frame = Frame, Fader = CreateGroupFader(Frame, Body, 16) }
		Options.Custom(Body, Dropdown, Runtime.Current, Controls)
	end
	Rebuild()
	return Dropdown
end

function Section:Dropdown(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.DropdownH, "Dropdown", Options.Name)
	CreateLabel(Item.Frame, { Text = Options.Name, Truncate = Enum.TextTruncate.AtEnd })
	Options.Y = Metrics.DropdownH - Metrics.InputH
	local Dropdown = CreateDropdown(self.Window, Item.Frame, Options)
	Dropdown.Item = Item
	Register(self, Dropdown, Options, Item)
	return Dropdown
end

function Section:Chips(Options: { [string]: any }): any
	local Win, SectionRef, Name = self.Window, self, Options.Name
	local Item = self:CreateItem(Metrics.Row, "Chips", Name)
	local Multi = Options.Multi ~= false
	local Stretch = Options.Stretch ~= false
	local Object: any = { Item = Item, Multi = Multi, Options = Options.Options or {}, Callback = Options.Callback, Pills = {} }
	local Pad, PillHeight, Gap = 7, 22, 4
	local Top = Name and Pad + 16 + 5 or Pad
	local Box = Create("Frame", { Bg = "Inline", Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2), Radius = Metrics.Radius, Border = "Outline" }, Item.Frame)
	if Name then
		CreateLabel(Box, { Text = Name, X = Pad, Y = Pad - 1, RowH = 16, Right = Pad, Truncate = Enum.TextTruncate.AtEnd })
	end
	if Multi then
		Object.Value = {}
		for _, Option in ToOptionList(Options.Default) do Object.Value[Option] = true end
	else
		Object.Value = ToOptionList(Options.Default)[1]
	end

	function Object:IsSelected(Option: any): boolean
		if Multi then return Object.Value[Option] == true end
		return Object.Value == Option
	end

	function Object.Display(): string
		local Names = {}
		for _, Option in Object.Options do
			if Object:IsSelected(Option) then table.insert(Names, tostring(Option)) end
		end
		return #Names > 0 and table.concat(Names, ", ") or "None"
	end

	local function DrawPill(Pill: any, Preset: string | false?)
		Refresh(Pill.Button, Preset)
		Refresh(Pill.Stroke, Preset)
		Refresh(Pill.Text, Preset)
	end

	local function Draw(Animated: boolean?)
		for _, Pill in Object.Pills do DrawPill(Pill, Animated and "Fast" or false) end
	end

	local Layout
	local LayoutQueued = false
	local function UpdateChips()
		if LayoutQueued then return end
		LayoutQueued = true
		task.defer(function()
			LayoutQueued = false
			if Box.Parent then Layout(false) end
		end)
	end

	function Layout(Animated: boolean?)
		local Room = TrackWidth(Win, Item) - Pad * 2
		local Rows, Current, Used = {}, nil, 0
		for _, Pill in Object.Pills do
			local Natural = math.ceil(GetTextSize(Pill.Text).X) + 14
			Pill.Natural = Natural
			local Width = math.min(Natural, Room)
			if not Current or (Used > 0 and Used + Gap + Width > Room) then
				Current, Used = {}, 0
				table.insert(Rows, Current)
			end
			Used += (Used > 0 and Gap or 0) + Width
			table.insert(Current, Pill)
		end
		local Y = Top
		for RowIndex, Row in Rows do
			local Widths, Total = {}, 0
			for ColumnIndex, Pill in Row do
				Widths[ColumnIndex] = math.min(Pill.Natural, Room)
				Total += Widths[ColumnIndex]
			end
			local Spare = Stretch and math.max(0, Room - Total - Gap * (#Row - 1)) or 0
			local Each, Extra = Floor(Spare / #Row), Spare % #Row
			local X = 0
			for ColumnIndex, Pill in Row do
				local Width = Widths[ColumnIndex] + Each + ((ColumnIndex > #Row - Extra) and 1 or 0)
				Pill.Y = Y
				Pill.Button.ClipsDescendants = Pill.Natural > Room
				Pill.Button.Size = Offset(Width - 2, PillHeight - 2)
				local TextWidth = Pill.Natural - 14
				local TextX = Pill.Natural > Room and 6 or Floor((Width - 2 - TextWidth) / 2)
				Pill.Text.Position = Offset(TextX, Pill.Text.Position.Y.Offset)
				Place(Pill.Button, "Position", Offset(Pad + X + 1, Y + 1), Animated, "Smooth")
				X += Width + Gap
			end
			if RowIndex < #Rows then Y += PillHeight + Gap end
		end
		local Inner = #Object.Pills > 0 and Y + PillHeight or Top - (Name and 5 or 0)
		local Height = Inner + Pad + 2
		if Height ~= Item.Height then
			Item.Height = Height
			Item.Frame.Size = Dim2(1, 0, 0, Height)
			SectionRef:Layout(Animated)
		end
	end

	local function CreatePill(Option: any): any
		local Pill: any = { Option = Option, Hover = false, Y = 0 }
		Pill.Button = Create("TextButton", {
			Bg = function()
				local Base = Object:IsSelected(Option) and Runtime.Current.Element:Lerp(Runtime.Current.Accent, 0.14) or Runtime.Current.Element
				return Pill.Hover and Base:Lerp(Runtime.Current.HoveredElement, 0.5) or Base
			end,
			Border = function()
				if Object:IsSelected(Option) then return Runtime.Current.Accent end
				return Pill.Hover and Runtime.Current.Outline:Lerp(Runtime.Current.InactiveText, 0.35) or Runtime.Current.Outline
			end,
			BackgroundTransparency = 0, Radius = Metrics.Radius, Size = Offset(20, PillHeight - 2), Position = Offset(Pad + 1, Top + 1),
		}, Box)
		Pill.Stroke = Pill.Button:FindFirstChildOfClass("UIStroke")
		AddGradient(Pill.Button)
		Pill.Text = CreateLabel(Pill.Button, {
			Text = tostring(Option), TextSize = 12, X = 6, W = 1000, RowH = PillHeight - 2,
			Fg = function()
				if Object:IsSelected(Option) then return Runtime.Current.Text end
				return Pill.Hover and Runtime.Current.InactiveText:Lerp(Runtime.Current.Text, 0.45) or Runtime.Current.InactiveText
			end,
		})
		Pill.Text:GetPropertyChangedSignal("TextBounds"):Connect(UpdateChips)
		CanHover(Pill.Button, function()
			Pill.Hover = true
			DrawPill(Pill, "Fast")
		end, function()
			Pill.Hover = false
			DrawPill(Pill, "Fast")
		end)
		Pill.Button.MouseButton1Click:Connect(function()
			if Multi then
				Object.Value[Option] = not Object.Value[Option] or nil
			elseif Object.Value == Option then
				return
			else
				Object.Value = Option
			end
			Draw(true)
			Changed(Object, Object.Value)
		end)
		Pill.Entry = setmetatable({ Name = tostring(Option), Kind = "Option", Group = Name, Section = SectionRef, Frame = Pill.Button, Option = Option }, {
			__index = function(_, Key: string)
				if Key == "Y" then return Item.Y + 1 + Pill.Y end
				if Key == "Visible" then return Item.Visible end
				return nil
			end,
		})
		table.insert(Win.Index, Pill.Entry)
		Win.FlagOwners[Pill.Entry] = Object
		return Pill
	end

	local function RebuildChips()
		for _, Pill in Object.Pills do
			local At = table.find(Win.Index, Pill.Entry)
			if At then table.remove(Win.Index, At) end
			Win.FlagOwners[Pill.Entry] = nil
			Pill.Button:Destroy()
		end
		Object.Pills = {}
		for _, Option in Object.Options do table.insert(Object.Pills, CreatePill(Option)) end
		Draw(false)
	end

	function Object:Set(Value: any, Silent: boolean?)
		if Multi then
			Object.Value = {}
			for _, Option in ToOptionList(Value) do Object.Value[Option] = true end
		else
			Object.Value = ToOptionList(Value)[1]
		end
		Draw(true)
		if not Silent then Changed(Object, Object.Value) end
	end

	function Object:SetOptions(NewOptions: { any })
		Object.Options = NewOptions or {}
		RebuildChips()
		Layout(true)
	end

	RebuildChips()
	Layout(false)
	table.insert(Win.ResizeJobs, function() Layout(false) end)
	Register(self, Object, Options, Item)
	return Object
end

function Section:Button(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.ButtonH, "Button", Options.Name)
	local Win = self.Window
	local Button = Create("TextButton", { Position = Offset(1, 1), Size = Dim2(1, -2, 0, Metrics.ButtonH - 2), Radius = Metrics.Radius, Border = "Outline", BackgroundTransparency = 0 }, Item.Frame)
	SetInteractive(Button, "Element", "HoveredElement", "Inline")
	AddGradient(Button)
	local Object: any = { Item = Item, Instance = Button, Callback = Options.Callback, Armed = false }
	local Text, SetWidth = CreateCenteredLabel(Button, TrackWidth(Win, Item), {
		Text = Options.Name, TextSize = 13, RowH = Metrics.ButtonH - 2,
		Fg = function() return Object.Armed and Runtime.Current.Accent or Runtime.Current.Text end,
	})

	local Prompt = Options.Confirm == true and "Confirm?" or Options.Confirm
	local ConfirmTime = Options.ConfirmTime or 3
	local Stroke = Button:FindFirstChildOfClass("UIStroke")
	Bind(Stroke, "Color", function()
		return Object.Armed and Runtime.Current.Accent or Runtime.Current.Outline
	end)

	local Countdown, Meter
	local Width = TrackWidth(Win, Item)
	local function LayoutCountdown()
		if not Countdown then return end
		local Inner = Width - 12
		Countdown.Size = Offset(Inner, Metrics.ButtonH - 3)
		Meter.Size = Countdown.Size
		local Shown = math.min(math.ceil(GetTextSize(Meter).X), Inner)
		Countdown.Position = Offset(Floor((Width - Shown) / 2), Countdown.Position.Y.Offset)
	end
	local function ShowCountdown(Caption: string)
		if not Countdown then
			Countdown = CreateLabel(Button, { Text = "", TextSize = 13, RowH = Metrics.ButtonH - 2, Fg = "Accent" })
			Meter = CreateLabel(Button, { Text = "", TextSize = 13, RowH = Metrics.ButtonH - 2, TextTransparency = 1 })
			Runtime.NoFade[Meter] = true
			Meter:GetPropertyChangedSignal("TextBounds"):Connect(LayoutCountdown)
		end
		SetText(Countdown, Caption)
		SetText(Meter, string.gsub(Caption, "%d", "0"))
		LayoutCountdown()
	end

	table.insert(Win.ResizeJobs, function()
		Width = TrackWidth(Win, Item)
		SetWidth(Width)
		LayoutCountdown()
	end)

	local Tick
	local function Arm(Armed: boolean)
		if Object.Armed == Armed then return end
		Object.Armed = Armed
		if Tick then
			Runtime.Jobs[Tick] = nil
			Tick = nil
		end
		Text.Visible = not Armed
		if Countdown then Countdown.Visible = Armed end
		Refresh(Stroke, "Fast")
		Refresh(Text, "Fast")
		if not Armed then return end
		local Left, Caption = ConfirmTime, nil
		local function Update()
			local NextCaption = ("%s (%.1fs)"):format(Prompt, math.ceil(math.max(Left, 0) * 10 - 1e-6) / 10)
			if NextCaption ~= Caption then
				Caption = NextCaption
				ShowCountdown(Caption)
			end
		end
		Update()
		Tick = function(Delta: number)
			Left -= Delta
			if Left <= 0 then Arm(false) else Update() end
		end
		Runtime.Jobs[Tick] = true
		RenderLoop()
	end
	Object.Disarm = function() Arm(false) end
	Button.Destroying:Once(function()
		if Tick then
			Runtime.Jobs[Tick] = nil
			Tick = nil
		end
	end)

	Button.MouseButton1Click:Connect(function()
		if Prompt and not Object.Armed then
			Arm(true)
			return
		end
		Arm(false)
		Fire(Object.Callback)
	end)
	return Object
end

function Section:Textbox(Options: { [string]: any }): any
	local Item = self:CreateItem(Metrics.InputH, "Textbox", Options.Name or Options.Placeholder)
	local Field = CreateInput(Item.Frame, {
		Position = Offset(1, 1), Size = Dim2(1, -2, 0, Metrics.InputH - 2), RowH = Metrics.InputH - 2, TextSize = 13,
		Placeholder = Options.Placeholder or Options.Name or "", Default = Options.Default,
	})
	local Box = Field.Box
	local Object: any = { Item = Item, Instance = Box, Field = Field, Value = Box.Text, Callback = Options.Callback }
	function Object:Set(Text: string, Silent: boolean?)
		Box.Text = Text
		Object.Value = Text
		if not Silent then Changed(Object, Text) end
	end
	Box.FocusLost:Connect(function()
		if Runtime.Refocusing == Box or Box:IsFocused() then return end
		Object:Set(Box.Text)
	end)
	Register(self, Object, Options, Item)
	return Object
end

function Section:Listbox(Options: { [string]: any }): any
	local Height = Options.Height or 177
	local Item = self:CreateItem(Height, "Listbox", Options.Name, false)
	local Frame = Create("ScrollingFrame", {
		Bg = "Inline", Position = Offset(1, 1), Size = Dim2(1, -2, 0, Height - 2), Radius = Metrics.Radius, Border = "Outline",
		ScrollBarThickness = 0, CanvasSize = Offset(0, 0),
	}, Item.Frame)
	local Listbox: any = { Options = {}, Value = nil, Item = Item, Callback = Options.Callback }
	BindListeners(Listbox)
	local Rows = {}
	local EmptyText = CreateLabel(Frame, { Fg = "InactiveText", Text = Options.Empty or "Nothing here yet", TextSize = 13, X = 10, Y = 2, RowH = Metrics.ListRowH, Right = 8 })

	local function Draw(Animated: boolean?)
		local Preset = Animated and "Fast" or false
		for _, Row in Rows do
			local Selected = Listbox.Value == Row.Option
			Refresh(Row.Text, Preset)
			Place(Row.Text, "Position", Offset(Selected and 17 or 8, Row.TextY), Animated, "Smooth")
			Place(Row.Bar, "BackgroundTransparency", Selected and 0 or 1, Animated, "Fast")
		end
	end

	function Listbox:Set(Value: any, Silent: boolean?)
		Listbox.Value = Value
		Draw(true)
		if not Silent then Changed(Listbox, Value) end
	end

	function Listbox:SetOptions(OptionsList: { any })
		for _, Row in Rows do Row.Button:Destroy() end
		Rows, Listbox.Options = {}, OptionsList
		for Index, Option in OptionsList do
			local Row: any = { Option = Option }
			Row.Button = Create("TextButton", {
				Bg = "HoveredElement", BackgroundTransparency = 1, Position = Offset(2, 2 + (Index - 1) * Metrics.ListRowH),
				Size = Dim2(1, -4, 0, Metrics.ListRowH), Radius = Metrics.SmallRadius,
			}, Frame)
			Runtime.NoFade[Row.Button] = true
			Row.Bar = Create("Frame", { Bg = "Accent", BackgroundTransparency = 1, Position = Offset(6, 6), Size = Offset(2, 12) }, Row.Button)
			Row.Text = CreateLabel(Row.Button, {
				Text = tostring(Option), X = 8, TextSize = 13, RowH = Metrics.ListRowH, Right = 18, Truncate = Enum.TextTruncate.AtEnd,
				Fg = function() return Listbox.Value == Option and Runtime.Current.Text or Runtime.Current.InactiveText end,
			})
			Row.TextY = Row.Text.Position.Y.Offset
			CanHover(Row.Button, function() Animate(Row.Button, "BackgroundTransparency", 0, "Fast") end, function() Animate(Row.Button, "BackgroundTransparency", 1, "Fast") end)
			Row.Button.MouseButton1Click:Connect(function() Listbox:Set(Option) end)
			table.insert(Rows, Row)
		end
		Frame.CanvasSize = Offset(0, 4 + #OptionsList * Metrics.ListRowH)
		EmptyText.Visible = #OptionsList == 0
		Draw(false)
	end

	Listbox:SetOptions(Options.Options or {})
	Register(self, Listbox, Options, Item)
	return Listbox
end

function Section:Paragraph(Options: any): any
	if type(Options) == "string" then Options = { Text = Options } end
	local SectionRef, Title = self, Options.Title
	local Item = self:CreateItem(Metrics.Row, "Paragraph", Title, false)
	local Top = Title and Metrics.Row + 3 or 0
	if Title then CreateLabel(Item.Frame, { Text = Title, Truncate = Enum.TextTruncate.AtEnd }) end
	local Body = Create("TextLabel", {
		Fg = Options.Color and function() return Options.Color end or "InactiveText", TextSize = 12, TextWrapped = true,
		Text = Options.Text or "", Position = Offset(0, Top), Size = Dim2(1, 0, 0, 14),
	}, Item.Frame)
	local Meter = CreateMeter(Body)
	local Object: any = { Item = Item, Instance = Body }

	local function Fit()
		local TextHeight = math.ceil(GetTextSize(Meter).Y)
		local Height = math.max(Top + TextHeight, Metrics.Row)
		Body.Size = Dim2(1, 0, 0, math.max(TextHeight, 14))
		if Height ~= Item.Height then
			Item.Height = Height
			Item.Frame.Size = Dim2(1, 0, 0, Height)
			SectionRef:Layout(false)
		end
	end
	Meter:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
	table.insert(self.Window.ResizeJobs, Fit)
	Fit()

	function Object:Set(Text: string)
		SetMeterText(Body, Meter, Text)
		Fit()
	end
	return Object
end

function Section:Segmented(Options: { [string]: any }): any
	local Win, Name = self.Window, Options.Name
	local Height = Name and Metrics.DropdownH or Metrics.InputH
	local Item = self:CreateItem(Height, "Segmented", Name)
	if Name then Item.Label = CreateLabel(Item.Frame, { Text = Name, Truncate = Enum.TextTruncate.AtEnd }) end
	local BarY = Height - Metrics.InputH
	local BarHeight = Metrics.InputH - 2
	local Bar = Create("Frame", { Bg = "Element", Position = Offset(1, BarY + 1), Size = Dim2(1, -2, 0, BarHeight), Radius = Metrics.Radius, Border = "Outline" }, Item.Frame)
	AddGradient(Bar)
	local Highlight = Create("Frame", {
		Bg = function() return Runtime.Current.Element:Lerp(Runtime.Current.Accent, 0.22) end, Border = "Accent",
		Radius = Metrics.SmallRadius, Position = Offset(3, 3), Size = Offset(10, BarHeight - 6), Visible = false,
	}, Bar)
	local Object: any = { Item = Item, Options = Options.Options or {}, Value = ToOptionList(Options.Default)[1], Callback = Options.Callback, Segments = {} }

	local function GetShares(): { number }
		local Width, Count = TrackWidth(Win, Item), math.max(#Object.Options, 1)
		local Natural, Fixed = {}, {}
		for Index = 1, Count do
			local Segment = Object.Segments[Index]
			Natural[Index] = (Segment and math.ceil(GetTextSize(Segment.Meter).X) or 0) + 16
		end
		local Room, Left = Width, Count
		local ChangedLoop = true
		while ChangedLoop and Left > 0 do
			ChangedLoop = false
			local Share = Room / Left
			for Index = 1, Count do
				if not Fixed[Index] and Natural[Index] <= Share then
					Fixed[Index], Room, Left, ChangedLoop = Natural[Index], Room - Natural[Index], Left - 1, true
				end
			end
		end
		local List = {}
		for Index = 1, Count do List[Index] = Fixed[Index] or Room / math.max(Left, 1) end
		if Left == 0 then
			local Widest = 0
			for Index = 1, Count do Widest = math.max(Widest, Natural[Index]) end
			for Index = 1, Count do List[Index] = Widest * Count <= Width and Width / Count or Natural[Index] + Room / Count end
		end
		return List
	end
	local function GetEdges(Index: number): (number, number)
		local List, Before = GetShares(), 0
		for Position = 1, Index - 1 do Before += List[Position] end
		return Floor(Before), Floor(Before + List[Index])
	end

	local function Render(Animated: boolean?)
		for Index, Segment in Object.Segments do
			local Left, Right = GetEdges(Index)
			Segment.Button.Position = Offset(Left, 0)
			Segment.Button.Size = Offset(Right - Left, BarHeight)
			Segment.SetWidth(Right - Left)
			Refresh(Segment.Text, Animated and "Fast" or false)
		end
		local Selected = table.find(Object.Options, Object.Value)
		if Selected then
			local Left, Right = GetEdges(Selected)
			local WasHidden = not Highlight.Visible
			Highlight.Visible = true
			Place(Highlight, "Position", Offset(Left + 3, 3), Animated and not WasHidden, "Smooth")
			Place(Highlight, "Size", Offset(Right - Left - 6, BarHeight - 6), Animated and not WasHidden, "Smooth")
		else
			Highlight.Visible = false
		end
	end

	for Index, Option in Object.Options do
		local Segment: any = { Option = Option, Hover = false }
		Segment.Button = Create("TextButton", { Size = Offset(10, BarHeight), ZIndex = 2 }, Bar)
		Segment.Text, Segment.SetWidth = CreateCenteredLabel(Segment.Button, 10, {
			Text = tostring(Option), TextSize = 12, RowH = BarHeight, ZIndex = 2,
			Fg = function()
				if Object.Value == Option then return Runtime.Current.Text end
				return Segment.Hover and Runtime.Current.InactiveText:Lerp(Runtime.Current.Text, 0.45) or Runtime.Current.InactiveText
			end,
		})
		Segment.Meter = CreateLabel(Bar, { Text = tostring(Option), TextSize = 12, W = 1000, RowH = BarHeight, TextTransparency = 1 })
		Segment.Meter:GetPropertyChangedSignal("TextBounds"):Connect(function() Render(false) end)
		CanHover(Segment.Button, function()
			Segment.Hover = true
			Refresh(Segment.Text)
		end, function()
			Segment.Hover = false
			Refresh(Segment.Text)
		end)
		Segment.Button.MouseButton1Click:Connect(function()
			if Object.Value == Option then return end
			Object:Set(Option)
		end)
		Object.Segments[Index] = Segment
	end

	function Object:Set(Value: any, Silent: boolean?)
		Object.Value = ToOptionList(Value)[1]
		Render(true)
		if not Silent then Changed(Object, Object.Value) end
	end

	function Object.Display(): string
		return Object.Value ~= nil and tostring(Object.Value) or "None"
	end

	Render(false)
	table.insert(Win.ResizeJobs, function() Render(false) end)
	Register(self, Object, Options, Item)
	return Object
end

function Section:PlayerDropdown(Options: { [string]: any }): any
	local Win = self.Window
	local LocalPlayer = Players.LocalPlayer
	local function Names(Leaving: Player?): { string }
		local List = {}
		for _, Player in Players:GetPlayers() do
			if Player ~= Leaving and not (Options.ExcludeSelf and Player == LocalPlayer) then
				table.insert(List, Player.Name)
			end
		end
		table.sort(List, function(A: string, B: string) return string.lower(A) < string.lower(B) end)
		return List
	end

	local Settings = table.clone(Options)
	Settings.Options = Names()
	Settings.Empty = Options.Empty or "No players"
	Settings.DependsOn, Settings.Tooltip = nil, nil
	local Dropdown = self:Dropdown(Settings)

	local function Update(Leaving: Player?)
		local List = Names(Leaving)
		Dropdown:SetOptions(List)
		if Dropdown.Multi then
			local Kept, ChangedList = {}, false
			for Name in Dropdown.Value do
				if table.find(List, Name) then table.insert(Kept, Name) else ChangedList = true end
			end
			if ChangedList then Dropdown:Set(Kept) end
		elseif Dropdown.Value ~= nil and Leaving and Dropdown.Value == Leaving.Name then
			Dropdown:Set(nil)
		end
	end
	table.insert(Win.Connections, Players.PlayerAdded:Connect(function() Update() end))
	table.insert(Win.Connections, Players.PlayerRemoving:Connect(function(Player: Player) Update(Player) end))

	local function FindPlayer(Name: string): Player?
		for _, Player in Players:GetPlayers() do
			if Player.Name == Name then return Player end
		end
		return nil
	end

	function Dropdown:GetPlayer(): any
		if Dropdown.Multi then
			local Found = {}
			for Name in Dropdown.Value do
				local Player = FindPlayer(Name)
				if Player then table.insert(Found, Player) end
			end
			return Found
		end
		return Dropdown.Value and FindPlayer(Dropdown.Value) or nil
	end
	return Dropdown
end

local PlayerTagStyles = {
	Whitelist = { Text = "Whitelisted", Color = Color3.fromRGB(96, 200, 120) },
	Target = { Text = "Target", Color = Color3.fromRGB(230, 88, 88) },
}
local PlayerRowHeight, PlayerAvatar = 30, 20

function Section:PlayerList(Options: { [string]: any }): any
	local Win, LocalPlayer = self.Window, Players.LocalPlayer
	local Actions = Options.Actions or { "Whitelist", "Target", "Spectate" }
	local Momentary = {}
	for _, Name in Options.Momentary or { "Spectate" } do Momentary[Name] = true end
	local Searchable = Options.Search ~= false
	local RowHeight, Gap = PlayerRowHeight, 4
	local ListHeight = Options.Height or 6 * RowHeight + 4
	local SearchHeight = Searchable and Metrics.InputH + Gap or 0
	local ActionsTop = SearchHeight + ListHeight + Gap
	local ListView = ListHeight
	local Item = self:CreateItem(SearchHeight + ListHeight + (#Actions > 0 and Gap + Metrics.ButtonH or 0), "PlayerList", Options.Name, false)
	local Object: any = { Item = Item, Selected = nil, Tags = {}, Value = {}, Callback = Options.Callback }
	local Rows, Ordered, Buttons = {}, {}, {}
	local Query = ""
	local TextX = 8 + PlayerAvatar + 8

	local function GetTagColor(Tag: string): (string, Color3?)
		local Style = PlayerTagStyles[Tag] or {}
		local Colors = Options.TagColors
		return Style.Text or Tag, Colors and Colors[Tag] or Style.Color
	end

	if Searchable then
		local Bar = Create("Frame", { Bg = "Element", Position = Offset(1, 1), Size = Dim2(1, -2, 0, Metrics.InputH - 2), Radius = Metrics.Radius, Border = "Outline" }, Item.Frame)
		AddGradient(Bar)
		local Field = CreateInput(Bar, { Position = Offset(0, 0), Size = Dim2(1, 0, 1, 0), RowH = Metrics.InputH - 2, TextSize = 13, Placeholder = Options.Placeholder or "Search players", Bg = "Element" })
		Object.SearchBox = Field.Box
		Field.Box:GetPropertyChangedSignal("Text"):Connect(function()
			Query = string.lower(Field.Box.Text)
			Object:UpdateList()
		end)
	end

	local Frame = Create("ScrollingFrame", {
		Bg = "Inline", Position = Offset(1, SearchHeight + 1), Size = Dim2(1, -2, 0, ListHeight - 2), Radius = Metrics.Radius, Border = "Outline",
		ScrollBarThickness = 0, CanvasSize = Offset(0, 0),
	}, Item.Frame)
	local EmptyText = CreateLabel(Frame, { Fg = "InactiveText", Text = "No players", TextSize = 13, X = 10, Y = 2, RowH = Metrics.ListRowH, Right = 8 })

	local function GetTags(Player: Player): any
		return Object.Tags[Player.UserId]
	end

	local function IsOn(Tag: string): boolean
		local Player = Object.Selected
		local Tags = Player and GetTags(Player)
		return Tags ~= nil and Tags[Tag] == true
	end

	local function DrawActions()
		for _, Entry in Buttons do
			Refresh(Entry.Text, "Fast")
			Refresh(Entry.Stroke, "Fast")
		end
	end

	local function GetTextWidths(Line: { any }, Room: number): { number }?
		for _, Pad in { 16, 8 } do
			local Need = Gap * (#Line - 1)
			for _, Entry in Line do Need += Entry.Natural + Pad end
			if Need <= Room then
				local Spare = Room - Need
				local Each, Extra = Floor(Spare / #Line), Spare % #Line
				local Widths = {}
				for Index, Entry in Line do
					Widths[Index] = Entry.Natural + Pad + Each + ((Index > #Line - Extra) and 1 or 0)
				end
				return Widths
			end
		end
		return nil
	end

	local function PlaceActions()
		local Total, Count = TrackWidth(Win, Item), #Buttons
		if Count == 0 then return end
		for _, Entry in Buttons do Entry.Natural = math.ceil(GetTextSize(Entry.Meter).X) end
		local Lines, Line, Used = {}, {}, 0
		for _, Entry in Buttons do
			local Width = Entry.Natural + 8
			if #Line > 0 and Used + Gap + Width > Total then
				table.insert(Lines, Line)
				Line, Used = {}, 0
			end
			Used += (#Line > 0 and Gap or 0) + Width
			table.insert(Line, Entry)
		end
		table.insert(Lines, Line)
		local ExtraHeight = (#Lines - 1) * (Metrics.ButtonH + Gap)
		ListView = ListHeight - ExtraHeight
		Frame.Size = Dim2(1, -2, 0, ListView - 2)
		for LineIndex, CurrentLine in Lines do
			local Widths = GetTextWidths(CurrentLine, Total)
			local Y = ActionsTop - ExtraHeight + (LineIndex - 1) * (Metrics.ButtonH + Gap)
			local Left = 0
			for Index, Entry in CurrentLine do
				local Width = Widths and Widths[Index] or (Floor(Index * (Total + Gap) / #CurrentLine) - Gap - Floor((Index - 1) * (Total + Gap) / #CurrentLine))
				Entry.Button.Position = Offset(1 + Left, Y + 1)
				Entry.Button.Size = Offset(Width - 2, Metrics.ButtonH - 2)
				Entry.SetWidth(Width - 2)
				Left += Width + Gap
			end
		end
	end

	local function TagLabel(Player: Player): (string?, Color3?, string?)
		local Tags = GetTags(Player)
		if not Tags then return nil end
		local Names = {}
		for _, Name in Actions do
			if Tags[Name] then table.insert(Names, Name) end
		end
		for Name in Tags do
			if not table.find(Names, Name) then table.insert(Names, Name) end
		end
		if #Names == 0 then return nil end
		local Text, Color = GetTagColor(Names[1])
		return #Names > 1 and Text .. " +" .. (#Names - 1) or Text, Color or Runtime.Current.Accent, Names[1]
	end

	local function PlaceRow(Row: any)
		local Width = TrackWidth(Win, Item) - 4
		Row.Button.Size = Offset(Width, RowHeight)
		local TagWidth = Row.TagText and math.ceil(GetTextSize(Row.TagMeter).X) or 0
		local Reserve = TagWidth > 0 and TagWidth + 16 or 8
		Row.Tag.Position = Offset(Width - 8 - TagWidth, Row.TagY)
		Row.Tag.Size = Offset(TagWidth, RowHeight - 1)
		local NameWidth = math.min(math.ceil(GetTextSize(Row.NameMeter).X), math.max(Width - TextX - Reserve, 0))
		Row.Name.Size = Offset(NameWidth, RowHeight - 1)
		local HandleX = TextX + NameWidth + 6
		Row.Handle.Position = Offset(HandleX, Row.HandleY)
		Row.Handle.Size = Offset(math.max(Width - Reserve - HandleX, 0), RowHeight - 1)
	end

	local function DrawRow(Row: any, Animated: boolean?)
		local Selected = Object.Selected == Row.Player
		Refresh(Row.Button, Animated and "Fast" or false)
		Place(Row.Button, "BackgroundTransparency", (Selected or Row.Hover) and 0 or 1, Animated, "Fast")
		Place(Row.Bar, "BackgroundTransparency", Selected and 0 or 1, Animated, "Fast")
	end

	local function DrawTag(Row: any)
		local Text, Color = TagLabel(Row.Player)
		Row.TagText, Row.TagColor = Text, Color
		SetText(Row.Tag, Text or "")
		SetText(Row.TagMeter, Text or "")
		Refresh(Row.Tag)
		PlaceRow(Row)
	end

	local function MatchSearch(Player: Player): boolean
		if Query == "" then return true end
		return string.find(string.lower(Player.DisplayName), Query, 1, true) ~= nil or string.find(string.lower(Player.Name), Query, 1, true) ~= nil
	end

	function Object:UpdateList()
		local Y, Count = 2, 0
		for _, Row in Ordered do
			local Show = MatchSearch(Row.Player)
			Row.Button.Visible = Show
			if Show then
				Row.Button.Position = Offset(2, Y)
				Y += RowHeight
				Count += 1
			end
			PlaceRow(Row)
		end
		Frame.CanvasSize = Offset(0, Y + 2)
		EmptyText.Visible = Count == 0
		SetText(EmptyText, #Ordered > 0 and "No matches" or "No players")
	end

	local function CreateRow(Player: Player): any
		local Row: any = { Player = Player, Hover = false }
		Row.Button = Create("TextButton", {
			Bg = function()
				return Object.Selected == Player and Runtime.Current.HoveredElement:Lerp(Runtime.Current.Accent, 0.18) or Runtime.Current.HoveredElement
			end,
			BackgroundTransparency = 1, Size = Offset(10, RowHeight), Radius = Metrics.SmallRadius,
		}, Frame)
		Runtime.NoFade[Row.Button] = true
		Row.Bar = Create("Frame", { Bg = "Accent", BackgroundTransparency = 1, Position = Offset(2, Floor((RowHeight - 14) / 2)), Size = Offset(2, 14) }, Row.Button)
		Row.Avatar = Create("ImageLabel", {
			Bg = "Element", Position = Offset(8, Floor((RowHeight - PlayerAvatar) / 2)), Size = Offset(PlayerAvatar, PlayerAvatar), Radius = Full,
			Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(Player.UserId),
		}, Row.Button)
		Row.Name = CreateLabel(Row.Button, { Text = Player.DisplayName, X = TextX, TextSize = 13, RowH = RowHeight, Truncate = Enum.TextTruncate.AtEnd })
		Row.Handle = CreateLabel(Row.Button, { Text = "@" .. Player.Name, X = TextX, TextSize = 12, RowH = RowHeight, Fg = "InactiveText", Truncate = Enum.TextTruncate.AtEnd })
		Row.Tag = CreateLabel(Row.Button, { Text = "", X = 0, TextSize = 12, RowH = RowHeight, W = 10, Fg = function() return Row.TagColor or Runtime.Current.InactiveText end })
		Row.NameMeter = CreateLabel(Row.Button, { Text = Player.DisplayName, TextSize = 13, W = 1000, RowH = RowHeight, TextTransparency = 1 })
		Row.TagMeter = CreateLabel(Row.Button, { Text = "", TextSize = 12, W = 1000, RowH = RowHeight, TextTransparency = 1 })
		Runtime.NoFade[Row.NameMeter], Runtime.NoFade[Row.TagMeter] = true, true
		Row.HandleY, Row.TagY = Row.Handle.Position.Y.Offset, Row.Tag.Position.Y.Offset
		Row.NameMeter:GetPropertyChangedSignal("TextBounds"):Connect(function() PlaceRow(Row) end)
		Row.TagMeter:GetPropertyChangedSignal("TextBounds"):Connect(function() PlaceRow(Row) end)
		CanHover(Row.Button, function()
			Row.Hover = true
			DrawRow(Row, true)
		end, function()
			Row.Hover = false
			DrawRow(Row, true)
		end)
		Row.Button.MouseButton1Click:Connect(function()
			Object:Select(Object.Selected ~= Player and Player or nil)
		end)
		DrawTag(Row)
		DrawRow(Row, false)
		return Row
	end

	local function Sync(Leaving: Player?, Force: boolean?)
		local Present = {}
		for _, Player in Players:GetPlayers() do
			if Player ~= Leaving and not (Options.ExcludeLocal ~= false and Player == LocalPlayer) then Present[Player] = true end
		end
		for Player, Row in Rows do
			if Force or not Present[Player] then
				Row.Button:Destroy()
				Rows[Player] = nil
			end
		end
		for Player in Present do
			if not Rows[Player] then Rows[Player] = CreateRow(Player) end
		end
		table.clear(Ordered)
		for _, Row in Rows do table.insert(Ordered, Row) end
		table.sort(Ordered, function(A: any, B: any)
			local X, Y = string.lower(A.Player.DisplayName), string.lower(B.Player.DisplayName)
			if X ~= Y then return X < Y end
			return A.Player.UserId < B.Player.UserId
		end)
		if Object.Selected and not Rows[Object.Selected] then
			Object.Selected = nil
			DrawActions()
		end
		for _, Row in Ordered do DrawRow(Row, false) end
		Object:UpdateList()
	end

	local function GetPlayerFor(Id: number): Player?
		for _, Player in Players:GetPlayers() do
			if Player.UserId == Id then return Player end
		end
		return nil
	end

	local function UpdateValue()
		local Value = {}
		for Id, Tags in Object.Tags do Value[tostring(Id)] = table.clone(Tags) end
		Object.Value = Value
	end

	local function UpdateTag(Id: number, Tag: string, State: boolean): boolean
		local Tags = Object.Tags[Id]
		if State then
			if Tags and Tags[Tag] then return false end
			if not Tags then
				Tags = {}
				Object.Tags[Id] = Tags
			end
			Tags[Tag] = true
		else
			if not (Tags and Tags[Tag]) then return false end
			Tags[Tag] = nil
			if next(Tags) == nil then Object.Tags[Id] = nil end
		end
		UpdateValue()
		for _, Row in Ordered do
			if Row.Player.UserId == Id then DrawTag(Row) end
		end
		DrawActions()
		return true
	end

	function Object:SetTag(Player: any, Tag: string, State: boolean?, Silent: boolean?): boolean
		local Id = type(Player) == "number" and Player or Player.UserId
		if State == nil then State = true end
		State = State and true or false
		if not UpdateTag(Id, Tag, State) then return false end
		if not Silent then
			local Who = type(Player) == "table" and Player or GetPlayerFor(Id)
			if Who then Changed(Object, Who, Tag, State) end
		end
		return true
	end

	function Object:GetTagged(Tag: string): { Player }
		local List = {}
		for _, Row in Ordered do
			local Tags = GetTags(Row.Player)
			if Tags and Tags[Tag] then table.insert(List, Row.Player) end
		end
		return List
	end

	function Object:Select(Player: Player?)
		local Row = Player and Rows[Player]
		Object.Selected = Row and Player or nil
		for _, Other in Ordered do DrawRow(Other, true) end
		DrawActions()
		if Row and Row.Button.Visible then
			local Top, View = Row.Button.Position.Y.Offset, ListView - 2
			local At = Frame.CanvasPosition.Y / Runtime.Scale
			if Top < At then
				Frame.CanvasPosition = Vec2(0, math.max(Top - 2, 0) * Runtime.Scale)
			elseif Top + RowHeight > At + View then
				Frame.CanvasPosition = Vec2(0, (Top + RowHeight - View + 2) * Runtime.Scale)
			end
		end
		Fire(Options.OnSelect, Object.Selected)
	end

	function Object:Refresh()
		Sync(nil, true)
	end

	function Object:Set(Value: any, Silent: boolean?)
		local Wanted = {}
		if type(Value) == "table" then
			for Key, Tags in Value do
				local Id = tonumber(Key)
				if Id and type(Tags) == "table" then
					for Tag, On in Tags do
						if On == true then
							Wanted[Id] = Wanted[Id] or {}
							Wanted[Id][Tag] = true
						end
					end
				end
			end
		end
		local Changes = {}
		for Id, Tags in Object.Tags do
			for Tag in Tags do
				if not (Wanted[Id] and Wanted[Id][Tag]) then table.insert(Changes, { Id, Tag, false }) end
			end
		end
		for Id, Tags in Wanted do
			for Tag in Tags do
				if not (Object.Tags[Id] and Object.Tags[Id][Tag]) then table.insert(Changes, { Id, Tag, true }) end
			end
		end
		for _, Change in Changes do Object:SetTag(Change[1], Change[2], Change[3], Silent) end
	end

	function Object.Display(): string
		local Count = 0
		for _, Tags in Object.Tags do
			for _ in Tags do Count += 1 end
		end
		return Count .. " tagged"
	end

	for Index, Name in Actions do
		local Entry: any = { Name = Name }
		Entry.Button = Create("TextButton", { Radius = Metrics.Radius, Border = "Outline", BackgroundTransparency = 0 }, Item.Frame)
		SetInteractive(Entry.Button, "Element", "HoveredElement", "Inline")
		AddGradient(Entry.Button)
		Entry.Stroke = Entry.Button:FindFirstChildOfClass("UIStroke")
		Bind(Entry.Stroke, "Color", function()
			return not Momentary[Name] and IsOn(Name) and Runtime.Current.Accent or Runtime.Current.Outline
		end)
		Entry.Text, Entry.SetWidth = CreateCenteredLabel(Entry.Button, 10, {
			Text = Name, TextSize = 12, RowH = Metrics.ButtonH - 2,
			Fg = function()
				if not Object.Selected then return Runtime.Current.InactiveText end
				return not Momentary[Name] and IsOn(Name) and Runtime.Current.Accent or Runtime.Current.Text
			end,
		})
		Entry.Meter = CreateLabel(Entry.Button, { Text = Name, TextSize = 12, W = 1000, RowH = Metrics.ButtonH - 2, TextTransparency = 1 })
		Runtime.NoFade[Entry.Meter] = true
		Entry.Meter:GetPropertyChangedSignal("TextBounds"):Connect(function() PlaceActions() end)
		Entry.Button.MouseButton1Click:Connect(function()
			local Player = Object.Selected
			if not Player then return end
			if Momentary[Name] then
				Changed(Object, Player, Name, true)
			else
				Object:SetTag(Player, Name, not IsOn(Name))
			end
		end)
		Buttons[Index] = Entry
	end

	table.insert(Win.Connections, Players.PlayerAdded:Connect(function() Sync() end))
	table.insert(Win.Connections, Players.PlayerRemoving:Connect(function(Player: Player) Sync(Player) end))
	table.insert(Win.ResizeJobs, function()
		PlaceActions()
		for _, Row in Ordered do PlaceRow(Row) end
	end)
	PlaceActions()
	Sync()
	AddDesc(self, Item, Object, Options.Description)
	Register(self, Object, Options, Item)
	return Object
end

function Section:Row(Options: { [string]: any }?): any
	Options = Options or {}
	local SectionRef, Win = self, self.Window
	local Item = self:CreateItem(Metrics.Row, "Row", nil, false)
	local Row: any = { Item = Item, Cells = {}, Gap = Options.Gap or Metrics.Gap + 2 }

	local function UpdateRows(Animated: boolean?)
		local Shown = {}
		for _, Cell in Row.Cells do
			if Cell.Item and Cell.Item.Visible then table.insert(Shown, Cell) end
		end
		local Total, Gap = Item.CellWidth or Win.ColumnW - Metrics.Pad * 2, Row.Gap
		local Share = (Total - Gap * math.max(#Shown - 1, 0)) / math.max(#Shown, 1)
		local Height = 0
		for _, Cell in Shown do Height = math.max(Height, Cell.Item.Height) end
		for Index, Cell in Shown do
			local Left = Floor((Index - 1) * (Share + Gap))
			local Right = Index == #Shown and Total or Floor((Index - 1) * (Share + Gap) + Share)
			local Width = Right - Left
			local Resized = Cell.Item.CellWidth ~= Width
			Cell.Item.CellWidth = Width
			Cell.Holder.Size = Offset(Width, Cell.Item.Height)
			Place(Cell.Holder, "Position", Offset(Left, Height - Cell.Item.Height), Animated and not Resized)
			if Resized then
				for _, Job in Cell.Jobs do Job() end
			end
		end
		local Visible = #Shown > 0
		local ChangedRow = Visible ~= Item.Visible or (Visible and Height ~= Item.Height)
		Item.Visible = Visible
		if Visible then
			Item.Height = Height
			Item.Frame.Size = Dim2(1, 0, 0, Height)
		end
		return ChangedRow
	end

	function Row:Layout(Animated: boolean?)
		UpdateRows(Animated)
		SectionRef:Layout(Animated)
	end

	local function CreateCell(): any
		local Cell: any = { Jobs = {} }
		Cell.Holder = Create("Frame", { Size = Offset(0, 0) }, Item.Frame)
		Cell.Proxy = setmetatable({
			CreateItem = function(_, Height: number, Kind: string, Name: string?, Indexed: boolean?)
				local Frame = Create("Frame", { Size = Dim2(1, 0, 0, Height) }, Cell.Holder)
				local CellItem = setmetatable({
					Frame = Frame, Height = Height, Kind = Kind, Name = Name, Section = Cell.Proxy, Slots = {}, Visible = true, Row = Row,
				}, {
					__index = function(_, Key: string)
						if Key == "Y" then return Item.Y + Cell.Holder.Position.Y.Offset end
						return nil
					end,
				})
				Cell.Item = CellItem
				if Name and Indexed ~= false then table.insert(Win.Index, CellItem) end
				Row:Layout(false)
				return CellItem
			end,
			Layout = function(_, Animated: boolean?)
				Row:Layout(Animated)
			end,
		}, { __index = SectionRef, __newindex = SectionRef })
		table.insert(Row.Cells, Cell)
		return Cell
	end

	setmetatable(Row, {
		__index = function(_, Key: string)
			local Method = Section[Key]
			if type(Method) ~= "function" or string.sub(Key, 1, 1) == "_" then return nil end
			return function(_, ...: any)
				local Cell = CreateCell()
				local Before = #Win.ResizeJobs
				local Object = Method(Cell.Proxy, ...)
				for Index = Before + 1, #Win.ResizeJobs do table.insert(Cell.Jobs, Win.ResizeJobs[Index]) end
				if not Cell.Item then
					Cell.Holder:Destroy()
					table.remove(Row.Cells, table.find(Row.Cells, Cell))
				end
				Row:Layout(false)
				return Object
			end
		end,
	})

	table.insert(Win.ResizeJobs, function() UpdateRows(false) end)
	Item.Visible = false
	SectionRef:Layout(false)
	return Row
end

local function IsOnValue(Value: any): boolean
	if type(Value) == "table" then return next(Value) ~= nil end
	return Value ~= nil and Value ~= false
end

local function MakeCheck(Win: any, Source: any, Wanted: any, Missing: boolean): (() -> boolean)
	if type(Source) == "function" then return Source end
	return function(): boolean
		local Object = type(Source) == "string" and Win.Flags[Source] or Source
		if type(Object) ~= "table" then return Missing end
		local Value = Object.Value
		if Wanted == nil then return IsOnValue(Value) end
		for _, Option in ToOptionList(Wanted) do
			if type(Value) == "table" then
				if Value[Option] then return true end
			elseif Value == Option then
				return true
			end
		end
		return false
	end
end

local function ShowItem(Item: any, Shown: boolean, Animated: boolean?, SkipLayout: boolean?)
	if Item.Visible == Shown then return end
	Item.Visible = Shown
	Item.Fader = Item.Fader or CreateFader(Item.Frame)
	if Shown then
		Item.Frame.Visible = true
		if Animated then Item.Fader:Show(nil, "Fast") end
	elseif Animated then
		Item.Fader:Hide(function() if not Item.Visible then Item.Frame.Visible = false end end, "Fast")
	else
		Item.Frame.Visible = false
	end
	Item.Section.Window:ClosePopups(true)
	if not SkipLayout then Item.Section:Layout(Animated) end
end

local function AddDepends(SectionRef: any, Item: any, Options: { [string]: any })
	local Win = SectionRef.Window
	local Entry: any = { Item = Item, Check = MakeCheck(Win, Options.DependsOn, Options.DependsValue, true) }
	function Entry:Update(SkipLayout: boolean?)
		ShowItem(self.Item, self.Check() == true, true, SkipLayout)
	end
	table.insert(Win.Dependents, Entry)
	ShowItem(Item, Entry.Check() == true, false)
end

local function AddTooltip(Win: any, Item: any, Text: string)
	CanHover(Item.Frame, function()
		if not Item.Locked then Win:ShowTip(Item, Text) end
	end, function()
		Win:HideTip(Item)
	end)
end

local LockDim = 0.55

local function LockItem(Win: any, Item: any)
	local On = (Item.LockManual or Item.LockCond) and true or false
	local Overlay = Item.LockOverlay
	if On == (Item.Locked == true) and (Overlay or not On) then return end
	local First = not Item.LockReady
	Item.Locked = On
	if Item.Object then Item.Object.Locked = On end
	if On then
		Win:ClosePopups(true)
		Win:HideTip()
		if not Overlay then
			Overlay = Create("TextButton", { Name = "Locked", Bg = "Background", Size = Dim2(1, 0, 1, 0), ZIndex = 40, Active = true, BackgroundTransparency = 1 }, Item.Frame)
			Item.LockOverlay = Overlay
			CanHover(Overlay, function()
				if Item.LockedReason and Item.LockedReason ~= "" then Win:ShowTip(Item, Item.LockedReason) end
			end, function()
				Win:HideTip(Item)
			end)
		end
		Overlay.Visible = true
		Place(Overlay, "BackgroundTransparency", LockDim, not First)
	elseif Overlay then
		Win:HideTip(Item)
		Animate(Overlay, "BackgroundTransparency", 1, "Fast", {
			Done = function()
				if not Item.Locked then Overlay.Visible = false end
			end,
		})
	end
end

local function AddLocked(SectionRef: any, Item: any, Object: any, Options: { [string]: any })
	local Win = SectionRef.Window
	Item.Object = Object
	Item.LockedReason = Options.LockedReason
	Item.LockManual = Options.Locked == true
	function Object:SetLocked(Locked: boolean, Reason: string?)
		if Reason ~= nil then Item.LockedReason = Reason end
		Item.LockManual = Locked and true or false
		LockItem(Win, Item)
	end
	if Options.LockedWhen ~= nil then
		local Entry: any = { Item = Item, Check = MakeCheck(Win, Options.LockedWhen, Options.LockedValue, false) }
		Win.Lockers = Win.Lockers or {}
		table.insert(Win.Lockers, Entry)
		Item.LockCond = Entry.Check() == true
	end
	Object.Locked = false
	LockItem(Win, Item)
	Item.LockReady = true
end

local function FindImage(Source: any): (string, Vector2, Vector2)
	local Text = tostring(Source)
	if string.match(Text, "^%d+$") then return "rbxassetid://" .. Text, Vector2.zero, Vector2.zero end
	if string.match(Text, "^rbx%a+://") then return Text, Vector2.zero, Vector2.zero end
	if string.match(Text, "^https?://") then
		local Path = "Immortal Project/" .. string.sub((string.gsub(Text, "%W", "")), -80) .. ".png"
		if not Support.IsFile(Path) then
			local Sent, Data = pcall(game.HttpGet, game, Text)
			assert(Sent, "Image download failed: " .. Text)
			Support.CreateFolder("Immortal Project")
			Support.WriteFile(Path, Data)
		end
		return Support.GetCustomAsset(Path), Vector2.zero, Vector2.zero
	end
	local Url, RectOffset, RectSize = FindIcon(Text)
	assert(Url, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")
	return Url, RectOffset, RectSize
end

function Section:Image(Options: { [string]: any }): any
	local SectionRef = self
	local Height = Options.Height or 200
	local Item = self:CreateItem(Height, "Image", nil, false)
	local Box = Create("Frame", {
		Bg = "Element", BackgroundTransparency = Options.BackgroundTransparency or 0, Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2),
		Radius = Metrics.CardRadius, Border = "Outline", ClipsDescendants = true,
	}, Item.Frame)
	local Picture = Create("ImageLabel", {
		Position = Offset(8, 4), Size = Dim2(1, -16, 1, -8), ImageTransparency = Options.Transparency or 0,
		ImageColor3 = Options.Color or Color3.new(1, 1, 1), ScaleType = Options.ScaleType or Enum.ScaleType.Fit,
	}, Box)
	local Object: any = { Item = Item, Instance = Picture }

	function Object:SetImage(Source: any)
		Picture.Image, Picture.ImageRectOffset, Picture.ImageRectSize = FindImage(Source)
	end
	function Object:SetHeight(Value: number)
		assert(Value > 0, "Height must be greater than 0.")
		Item.Height = Value
		Item.Frame.Size = Dim2(1, 0, 0, Value)
		SectionRef:Layout(false)
	end
	function Object:SetColor(Value: Color3) Picture.ImageColor3 = Value end
	function Object:SetRectOffset(Value: Vector2) Picture.ImageRectOffset = Value end
	function Object:SetRectSize(Value: Vector2) Picture.ImageRectSize = Value end
	function Object:SetScaleType(Value: Enum.ScaleType) Picture.ScaleType = Value end
	function Object:SetTransparency(Value: number) Picture.ImageTransparency = Value end
	function Object:SetVisible(Value: boolean) ShowItem(Item, Value, false) end

	Object:SetImage(Options.Image)
	if Options.RectOffset then Object:SetRectOffset(Options.RectOffset) end
	if Options.RectSize then Object:SetRectSize(Options.RectSize) end
	if Options.Visible == false then Object:SetVisible(false) end
	return Object
end

function Window:EspTag(Parent: Instance): any
	local Corners = Create("Frame", { Size = Dim2(1, 0, 1, 0) }, Parent)
	local Lines, Sides = {}, {}
	local Tag: any = { Labels = {}, Bars = {}, Rows = {}, Data = {} }
	for _, X in { 0, 1 } do
		for _, Y in { 0, 1 } do
			for _, Size in { Dim2(0.25, 0, 0, 2), Dim2(0, 2, 0.2, 0) } do
				table.insert(Lines, Create("Frame", { BackgroundTransparency = 0, AnchorPoint = Vec2(X, Y), Position = Dim2(X, 0, Y, 0), Size = Size }, Corners))
			end
		end
	end
	for Name, Side in {
		Top = { X = 0, Y = -1, Anchor = Vec2(0.5, 1), Align = "Center" }, Bottom = { X = 0, Y = 1, Anchor = Vec2(0.5, 0), Align = "Center" },
		Left = { X = -1, Y = 0, Anchor = Vec2(1, 0), Align = "Right" }, Right = { X = 1, Y = 0, Anchor = Vec2(0, 0), Align = "Left" },
	} do
		Side.Frame = Create("Frame", { AnchorPoint = Side.Anchor, AutomaticSize = Enum.AutomaticSize.XY }, Parent)
		Create("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment[Side.Align], SortOrder = Enum.SortOrder.LayoutOrder }, Side.Frame)
		Sides[Name] = Side
	end
	for _, Key in { "Health", "Armor" } do
		local Bar = Create("Frame", { BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.5, Visible = false }, Parent)
		Tag.Bars[Key] = { Frame = Bar, Fill = Create("Frame", { AnchorPoint = Vec2(0, 1), Position = Dim2(0, 0, 1, 0) }, Bar) }
	end
	for _, Key in { "Name", "Team", "Id", "Streak", "Distance", "Weapon" } do
		Tag.Labels[Key] = Create("TextLabel", {
			TextStrokeTransparency = 0.5, TextSize = 12,
			AutomaticSize = Enum.AutomaticSize.X, Size = Offset(0, 14), TextYAlignment = Enum.TextYAlignment.Center,
		})
	end

	function Tag:Refresh()
		local Data = Tag.Data
		for Key, Label in Tag.Labels do Label.Visible = Data[Key] ~= nil end
		for _, Bar in Tag.Bars do Bar.Frame.Visible = false end
		for Name, Side in Sides do
			local Gap = 4
			for _, Key in Tag.Layout[Name].Bars do
				local Bar = Tag.Bars[Key]
				if Data[Key] then
					local Amount = math.clamp(Data[Key], 0, 1)
					Bar.Frame.Visible = true
					Bar.Frame.AnchorPoint = Vec2(Side.X < 0 and 1 or 0, Side.Y < 0 and 1 or 0)
					Bar.Frame.Position = Dim2(Side.X > 0 and 1 or 0, Side.X * (Gap + 1), Side.Y > 0 and 1 or 0, Side.Y * (Gap + 1))
					Bar.Frame.Size = Side.X ~= 0 and Dim2(0, 3, 1, 0) or Dim2(1, 0, 0, 3)
					Bar.Fill.Size = Side.X ~= 0 and Dim2(1, 0, Amount, 0) or Dim2(Amount, 0, 1, 0)
					Gap += 6
				end
			end
			Side.Frame.Position = Dim2(Side.X == 0 and 0.5 or math.max(Side.X, 0), Side.X * Gap, math.max(Side.Y, 0), Side.Y * Gap)
		end
	end
	function Tag:Set(Data: { [string]: any })
		Tag.Data = Data
		Corners.Visible = Data.Box == true
		for _, Line in Lines do Line.BackgroundColor3 = Data.Color end
		Tag.Labels.Team.TextColor3 = Data.Color
		for Key, Color in Data.Colors do
			local Label, Bar = Tag.Labels[Key], Tag.Bars[Key]
			if Label then
				Label.TextColor3, Label.TextTransparency, Label.TextStrokeTransparency = Color.Value, Color.Alpha, 0.5 + Color.Alpha / 2
			elseif Bar then
				Bar.Fill.BackgroundColor3, Bar.Fill.BackgroundTransparency, Bar.Frame.BackgroundTransparency = Color.Value, Color.Alpha, 0.5 + Color.Alpha / 2
			end
		end
		for Key, Label in Tag.Labels do
			if Data[Key] then SetText(Label, Data[Key]) end
		end
		Tag:Refresh()
	end
	function Tag:SetLayout(Layout: { [string]: any })
		Tag.Layout = Layout
		for _, Label in Tag.Labels do Label.Parent = nil end
		for Name, Side in Sides do
			for _, Row in Tag.Rows[Name] or {} do Row:Destroy() end
			Tag.Rows[Name] = {}
			for Index, Keys in Layout[Name].Rows do
				local Row = Create("Frame", { AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = Index }, Side.Frame)
				Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Row)
				Tag.Rows[Name][Index] = Row
				for Order, Key in Keys do
					Tag.Labels[Key].LayoutOrder = Order
					Tag.Labels[Key].Parent = Row
				end
			end
		end
		Tag:Refresh()
	end
	return Tag
end

function Section:EspPreview(Options: { [string]: any }): any
	local Win, LocalPlayer = self.Window, Players.LocalPlayer
	local Height = Options.Height or 300
	local BoxHeight = Height - 100
	local Item = self:CreateItem(Height, "EspPreview", nil, false)
	local Card = Create("Frame", {
		Bg = "Element", Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2), Radius = Metrics.CardRadius, Border = "Outline", ClipsDescendants = true,
	}, Item.Frame)
	local View = Create("ViewportFrame", { Size = Dim2(1, 0, 1, 0), Ambient = Color3.fromRGB(190, 190, 190), LightDirection = Vector3.new(0.4, -0.6, 1) }, Card)
	local Camera = Create("Camera", { FieldOfView = 10, CFrame = CFrame.lookAt(Vector3.new(0, 0, -3 * (Height - 2) / BoxHeight / math.tan(math.rad(5))), Vector3.zero) }, View)
	View.CurrentCamera = Camera
	local Box = Create("Frame", { AnchorPoint = Vec2(0.5, 0.5), Position = Dim2(0.5, 0, 0.5, 0), Size = Offset(Floor(BoxHeight * 2 / 3), BoxHeight) }, Card)
	local Skeleton = Create("Path2D", { Thickness = 1, Visible = false }, Box)
	local Tag = Win:EspTag(Box)
	local Marker = Create("Frame", { Bg = "Accent", Visible = false, ZIndex = 3 }, Card)
	local Grip = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 4 }, Card)
	local Object: any = { Item = Item, Instance = View, Callback = Options.Callback }
	local Model

	function Object:Set(Layout: { [string]: any }, Silent: boolean?)
		local Json = HttpService:JSONEncode(Layout)
		for Key in Tag.Labels do
			if not string.find(Json, `"{Key}"`, 1, true) then table.insert(Layout.Right.Rows, { Key }) end
		end
		Object.Value = Layout
		Tag:SetLayout(Layout)
		if not Silent then Changed(Object, Layout) end
	end
	function Object:Update(Data: { [string]: any })
		Tag:Set(Data)
		View.ImageColor3 = Color3.new(1, 1, 1):Lerp(Data.Color, Data.Highlight and 0.35 or 0)
		Skeleton.Visible = Data.Skeleton == true
		Skeleton.Color3, Skeleton.Transparency = Data.Colors.Skeleton.Value, Data.Colors.Skeleton.Alpha
	end
	function Object:SetModel(Character: Model)
		local Archivable = Character.Archivable
		Character.Archivable = true
		local Clone = Character:Clone()
		Character.Archivable = Archivable
		local Joints, Placed = {}, {}
		for _, Child in Clone:GetDescendants() do
			if Child:IsA("LuaSourceContainer") or Child:IsA("Sound") or Child:IsA("BillboardGui") then
				Child:Destroy()
			elseif Child:IsA("JointInstance") and Child.Part0 and Child.Part1 then
				table.insert(Joints, { Child.Part0, Child.Part1, Child.C0 * Child.C1:Inverse() })
			elseif (Child:IsA("AnimationConstraint") or Child:IsA("RigidConstraint")) and Child.Attachment0 and Child.Attachment1 then
				table.insert(Joints, { Child.Attachment0.Parent, Child.Attachment1.Parent, Child.Attachment0.CFrame * Child.Attachment1.CFrame:Inverse() })
			end
		end
		local function Place(Part: BasePart, Frame: CFrame)
			Placed[Part] = true
			Part.Anchored = true
			Part.CFrame = Frame
			for _, Joint in Joints do
				if Joint[1] == Part and not Placed[Joint[2]] then
					Place(Joint[2], Frame * Joint[3])
				elseif Joint[2] == Part and not Placed[Joint[1]] then
					Place(Joint[1], Frame * Joint[3]:Inverse())
				end
			end
		end
		Place(Clone:WaitForChild("HumanoidRootPart"), CFrame.Angles(0, math.rad(20), 0))
		if Model then Model:Destroy() end
		Model = Clone
		Clone.Parent = View

		local Points = {}
		for _, Name in {
			"LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftLowerLeg", "LeftUpperLeg", "LowerTorso", "RightUpperLeg", "RightLowerLeg", "RightFoot",
			"RightLowerLeg", "RightUpperLeg", "LowerTorso", "UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "LeftLowerArm", "LeftUpperArm", "UpperTorso",
			"RightUpperArm", "RightLowerArm", "RightHand", "RightLowerArm", "RightUpperArm", "UpperTorso", "Head",
		} do
			local Part = Clone:FindFirstChild(Name)
			if Part then
				table.insert(Points, Path2DControlPoint.new(Dim2(0.5 - Part.Position.X / 4, 0, 0.5 - Part.Position.Y / 6, 0)))
			end
		end
		Skeleton:SetControlPoints(Points)
	end

	local function GetSide(Point: Vector2): (string, number)
		local Away = Point - Box.AbsolutePosition - Box.AbsoluteSize / 2
		local X, Y = Away.X / Box.AbsoluteSize.X, Away.Y / Box.AbsoluteSize.Y
		if math.abs(X) > math.abs(Y) then
			return X < 0 and "Left" or "Right", (math.abs(X) - 0.5) * Box.AbsoluteSize.X / Runtime.Scale
		end
		return Y < 0 and "Top" or "Bottom", (math.abs(Y) - 0.5) * Box.AbsoluteSize.Y / Runtime.Scale
	end
	local function Mark(X: number, Y: number, Width: number, Height: number)
		local Position = (Vec2(X, Y) - Card.AbsolutePosition) / Runtime.Scale
		Marker.Position, Marker.Size, Marker.Visible = Offset(Position.X - 1, Position.Y - 1), Offset(math.max(Width / Runtime.Scale, 2), math.max(Height / Runtime.Scale, 2)), true
	end
	local function FindBarSpot(Layout: any, Point: Vector2): (() -> (), () -> ())
		local Name, Away = GetSide(Point)
		local Bars = Layout[Name].Bars
		local Index, Gap = #Bars + 1, 4
		for Order, Key in Bars do
			if Tag.Data[Key] then
				if Away < Gap + 2.5 then
					Index = Order
					break
				end
				Gap += 6
			end
		end
		return function(Key: string) table.insert(Bars, Index, Key) end, function()
			local Position, Size, Shift = Box.AbsolutePosition, Box.AbsoluteSize, (Gap - 1) * Runtime.Scale
			if Name == "Left" then Mark(Position.X - Shift, Position.Y, 0, Size.Y)
			elseif Name == "Right" then Mark(Position.X + Size.X + Shift, Position.Y, 0, Size.Y)
			elseif Name == "Top" then Mark(Position.X, Position.Y - Shift, Size.X, 0)
			else Mark(Position.X, Position.Y + Size.Y + Shift, Size.X, 0) end
		end
	end
	local function FindLabelSpot(Layout: any, Point: Vector2): ((string) -> (), () -> ())
		for Name, Rows in Tag.Rows do
			for Index, Row in Rows do
				local Start, Size = Row.AbsolutePosition, Row.AbsoluteSize
				if Size.X > 0 and Point.Y >= Start.Y and Point.Y < Start.Y + Size.Y and Point.X > Start.X - 40 * Runtime.Scale and Point.X < Start.X + Size.X + 40 * Runtime.Scale then
					local Keys = Layout[Name].Rows[Index]
					local Spot, X = #Keys + 1, Start.X + Size.X + 3
					for Order, Key in Keys do
						local Label = Tag.Labels[Key]
						local Along = (Point.X - Label.AbsolutePosition.X) / math.max(Label.AbsoluteSize.X, 1)
						if Label.Visible and Along > 0.25 and Along < 0.75 then
							local Below = Point.Y > Start.Y + Size.Y / 2
							return function(Held: string) table.insert(Layout[Name].Rows, Below and Index + 1 or Index, { Held }) end, function()
								Mark(Label.AbsolutePosition.X, Below and Start.Y + Size.Y or Start.Y, Label.AbsoluteSize.X, 0)
							end
						elseif Label.Visible and Along <= 0.25 then
							Spot, X = Order, Label.AbsolutePosition.X - 3
							break
						end
					end
					return function(Held: string) table.insert(Keys, Spot, Held) end, function() Mark(X, Start.Y, 0, Size.Y) end
				end
			end
		end
		local Name = GetSide(Point)
		local Frame = Tag.Rows[Name][1] and Tag.Rows[Name][1].Parent
		local Index, Y = #Layout[Name].Rows + 1, nil
		for Order, Row in Tag.Rows[Name] do
			if Row.AbsoluteSize.X > 0 then
				Y = Row.AbsolutePosition.Y + Row.AbsoluteSize.Y
				if Point.Y < Row.AbsolutePosition.Y then
					Index, Y = Order, Row.AbsolutePosition.Y
					break
				end
			end
		end
		return function(Held: string) table.insert(Layout[Name].Rows, Index, { Held }) end, function()
			local Position, Size, Width = Box.AbsolutePosition, Box.AbsoluteSize, 40 * Runtime.Scale
			local X = Name == "Left" and Position.X - Width - 6 or Name == "Right" and Position.X + Size.X + 6 or Position.X + (Size.X - Width) / 2
			Mark(X, Y or Frame and Frame.AbsolutePosition.Y or Name == "Bottom" and Position.Y + Size.Y + 6 or Name == "Top" and Position.Y - 6 or Position.Y, Width, 0)
		end
	end
	Grip.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		local Start, Held, Color = GetMousePos(), nil, nil
		for Key, Label in Tag.Labels do
			if Label.Parent and Label.Visible and PointInside(Label, Start) then Held, Color = Key, Label.TextColor3 end
		end
		for Key, Bar in Tag.Bars do
			if Bar.Frame.Visible and PointInside(Bar.Frame, Start, 3) then Held, Color = Key, Bar.Fill.BackgroundColor3 end
		end
		if not Held then return end
		local IsBar = Tag.Bars[Held] ~= nil
		local Layout, Ghost, Drop
		StartDrag(function(Point: Vector2)
			if not Ghost then
				if (Point - Start).Magnitude < 4 then return end
				Layout = HttpService:JSONDecode(HttpService:JSONEncode(Object.Value))
				for _, Side in Layout do
					local At = table.find(Side.Bars, Held)
					if At then table.remove(Side.Bars, At) end
					for Index = #Side.Rows, 1, -1 do
						At = table.find(Side.Rows[Index], Held)
						if At then table.remove(Side.Rows[Index], At) end
						if #Side.Rows[Index] == 0 then table.remove(Side.Rows, Index) end
					end
				end
				Tag:SetLayout(Layout)
				Ghost = Create("TextLabel", {
					Text = IsBar and Held or Tag.Data[Held], TextColor3 = Color, TextSize = 12, AnchorPoint = Vec2(0.5, 0.5), ZIndex = 5, Radius = Metrics.Radius,
					BackgroundColor3 = Color, BackgroundTransparency = 0.75, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
				}, Card)
				Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color }, Ghost)
				Ghost.Size = Offset(GetTextSize(Ghost).X + 12, 20)
				return
			end
			local Position = (Point - Card.AbsolutePosition) / Runtime.Scale
			Ghost.Position = Offset(Position.X, Position.Y)
			Drop, Marker.Visible = nil, false
			if PointInside(Card, Point) then
				local Show
				Drop, Show = (IsBar and FindBarSpot or FindLabelSpot)(Layout, Point)
				Show()
			end
		end, function()
			if not Ghost then return end
			Ghost:Destroy()
			Marker.Visible = false
			if Drop then
				Drop(Held)
				Object:Set(Layout)
			else
				Tag:SetLayout(Object.Value)
			end
		end)
	end)

	Object:Set(Options.Default or {
		Top = { Bars = {}, Rows = { { "Name" } } }, Bottom = { Bars = {}, Rows = { { "Distance" }, { "Weapon" } } },
		Left = { Bars = { "Armor" }, Rows = { { "Team" } } }, Right = { Bars = { "Health" }, Rows = { { "Id" }, { "Streak" } } },
	}, true)
	Register(self, Object, Options, Item)
	table.insert(Win.Connections, LocalPlayer.CharacterAppearanceLoaded:Connect(function(Character: Model) Object:SetModel(Character) end))
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then Object:SetModel(LocalPlayer.Character) end
	return Object
end

for _, MethodName in { "Toggle", "Label", "Keybind", "Colorpicker", "Slider", "RangeSlider", "Number", "Dropdown", "Chips", "Button", "Textbox", "Listbox", "Paragraph", "Segmented", "PlayerDropdown", "PlayerList", "Divider", "Image", "EspPreview" } do
	local CreateFn = Section[MethodName]
	Section[MethodName] = function(SectionRef: any, Options: any, ...: any)
		local Object = CreateFn(SectionRef, Options, ...)
		local Item = type(Options) == "table" and type(Object) == "table" and Object.Item
		if Item then
			if Options.Tooltip then AddTooltip(SectionRef.Window, Item, Options.Tooltip) end
			SectionRef.Window:RegisterElement(MethodName, SectionRef, Options, Object)
			if Options.DependsOn ~= nil then AddDepends(SectionRef, Item, Options) end
			AddLocked(SectionRef, Item, Object, Options)
		end
		return Object
	end
end

function Section:StartSectionDrag()
	if self.Dropping then return end
	local Win, Start = self.Window, GetMousePos()
	local Grab = Start - self.Root.AbsolutePosition
	local Stroke = self.Card:FindFirstChildOfClass("UIStroke")
	local Lifted, Ghost, GhostFader = false, nil, nil

	local function GetSlotPos(ColumnRef: any): Vector2
		return ColumnRef.Scroll.AbsolutePosition + Vec2(0, (self.Y - ColumnRef.Scroll.CanvasPosition.Y) * Runtime.Scale)
	end

	local function GetDropTarget(Point: Vector2): (any, number)
		local Page = self.Tab
		local Left, Right = Page.Columns[1], Page.Columns[2]
		local Boundary = (Left.Scroll.AbsolutePosition.X + Left.Scroll.AbsoluteSize.X + Right.Scroll.AbsolutePosition.X) / 2
		local ColumnRef = Point.X < Boundary and Left or Right
		local Current = table.find(ColumnRef.Sections, self)
		local Index = 1
		for Position, Other in ColumnRef.Sections do
			if Other ~= self then
				local Middle = ColumnRef.Scroll.AbsolutePosition.Y - ColumnRef.Scroll.CanvasPosition.Y * Runtime.Scale + (Other.Y + Other.TotalH / 2) * Runtime.Scale
				local Bias = ((Current and Position < Current) and -14 or 14) * Runtime.Scale
				if Point.Y > Middle + Bias then Index += 1 end
			end
		end
		return ColumnRef, Index
	end

	local function Lift()
		Lifted = true
		self.Dragging = true
		Win:ClosePopups()
		local Absolute, Size = self.Root.AbsolutePosition, self.Root.AbsoluteSize / Runtime.Scale
		local Layer = GetLayer(Absolute)
		self.Root.Parent = Win.DragLayer
		self.Root.Size = Offset(Size.X, self.TotalH)
		self.Root.Position = Offset(Layer.X, Layer.Y)
		Refresh(Stroke)
		Ghost = Create("Frame", {
			Bg = "Accent", BackgroundTransparency = 0.92, Radius = Metrics.CardRadius, Border = "Accent",
			Position = Offset(Layer.X, Layer.Y), Size = Offset(Size.X, self.TotalH), ZIndex = -1,
		}, Win.DragLayer)
		GhostFader = CreateFader(Ghost)
		Ghost.Visible = false
		GhostFader:Show(nil, "Fast")
	end

	local function Move(Point: Vector2)
		if not Lifted then
			if (Point - Start).Magnitude < 5 then return end
			Lift()
		end
		local Goal = GetLayer(Point - Grab)
		Animate(self.Root, "Position", Offset(Goal.X, Goal.Y), "Follow")
		local ColumnRef, Index = GetDropTarget(Point)
		local Current = table.find(ColumnRef.Sections, self)
		if ColumnRef ~= self.Column or Current ~= Index then
			local Previous = self.Column
			table.remove(Previous.Sections, table.find(Previous.Sections, self))
			table.insert(ColumnRef.Sections, math.min(Index, #ColumnRef.Sections + 1), self)
			self.Column = ColumnRef
			if Previous ~= ColumnRef then Previous:Layout(true) end
			ColumnRef:Layout(true)
		end
	end

	local function MoveFrame(Point: Vector2)
		if not Lifted then return end
		local ColumnRef = self.Column
		local Scroll = ColumnRef.Scroll
		local Top, Bottom = Scroll.AbsolutePosition.Y, Scroll.AbsolutePosition.Y + Scroll.AbsoluteSize.Y
		if Point.X >= Scroll.AbsolutePosition.X and Point.X <= Scroll.AbsolutePosition.X + Scroll.AbsoluteSize.X then
			if Point.Y < Top + 36 * Runtime.Scale then
				ColumnRef:ScrollTo(ColumnRef.Target - 8)
			elseif Point.Y > Bottom - 36 * Runtime.Scale then
				ColumnRef:ScrollTo(ColumnRef.Target + 8)
			end
		end
		local Slot = GetLayer(GetSlotPos(ColumnRef))
		Animate(Ghost, "Position", Offset(Slot.X, Slot.Y), "Smooth")
	end

	StartDrag(Move, function()
		if not Lifted then
			if self.Collapsible then self:SetCollapsed(not self.Collapsed) end
			return
		end
		local ColumnRef = self.Column
		ColumnRef:Layout(true)
		self.Dragging = false
		self.Dropping = true
		Refresh(Stroke)
		local Goal = GetLayer(GetSlotPos(ColumnRef))
		local Doomed = Ghost
		GhostFader:Hide(function() Doomed:Destroy() end)
		Animate(self.Root, "Position", Offset(Goal.X, Goal.Y), "Smooth", {
			Done = function()
				self.Dropping = false
				self.Root.Parent = ColumnRef.Scroll
				self.Root.Size = Dim2(1, 0, 0, self.TotalH)
				self.Root.Position = Offset(0, self.Y)
			end,
		})
	end, MoveFrame)
end

function Tab:Section(Options: { [string]: any }): any
	local Win = self.Window
	local ColumnRef = self.Columns[Options.Side or 1]
	local HeaderHeight = Options.Description and Metrics.HeaderDescH or Metrics.HeaderH
	local Root = Create("Frame", { Name = Options.Name, Size = Dim2(1, 0, 0, HeaderHeight) }, ColumnRef.Scroll)
	local Header = Create("TextButton", { Size = Dim2(1, 0, 0, HeaderHeight - 8) }, Root)
	local Hovering = false
	local TitleColor = function()
		return Hovering and Runtime.Current.Text or Runtime.Current.InactiveText
	end
	local Icon = CreateIcon(Header, Options.Icon or "cube", 16, TitleColor, "Tab")
	local Title = CreateLabel(Header, { Text = Options.Name, X = 27, Right = Options.Collapsible and 20 or 0, Fg = TitleColor, Truncate = Enum.TextTruncate.AtEnd })
	local Chevron = Options.Collapsible and CreateIcon(Header, "chevron", 12, TitleColor, "Tab", {
		AnchorPoint = Vec2(1, 0), Position = Dim2(1, -3, 0, 2),
	}) or nil
	if Options.Description then
		CreateLabel(Header, { Fg = "InactiveText", Text = Options.Description, TextSize = 11, RowH = 14, Y = 18, Truncate = Enum.TextTruncate.AtEnd })
	end
	local SectionRef
	local Card = Create("Frame", {
		Bg = "Inline", Active = true, Position = Offset(1, HeaderHeight + 1), Size = Dim2(1, -2, 0, 0),
		Radius = Metrics.CardRadius,
	}, Root)
	local Stroke = Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1 }, Card)
	Bind(Stroke, "Color", function()
		return SectionRef and SectionRef.Dragging and Runtime.Current.Accent or Runtime.Current.Outline
	end)
	local Body = Create("Frame", { Position = Offset(Metrics.Pad - 1, -1), Size = Dim2(1, -(Metrics.Pad - 1) * 2, 1, 2) }, Card)
	SectionRef = setmetatable({
		Window = Win, Tab = self, Column = ColumnRef, Name = Options.Name, Root = Root, Card = Card, Body = Body,
		Items = {}, HeaderH = HeaderHeight, TotalH = HeaderHeight, CardH = 0, Y = 0, Dragging = false, Dropping = false, Title = Title,
		Collapsible = Options.Collapsible == true, Collapsed = false, Chevron = Chevron,
	}, Section)
	table.insert(ColumnRef.Sections, SectionRef)
	table.insert(Win.Sections, SectionRef)
	local function DrawHeader()
		Icon.Update()
		Refresh(Title)
		if Chevron then Chevron.Update() end
	end
	CanHover(Header, function()
		Hovering = true
		DrawHeader()
	end, function()
		Hovering = false
		DrawHeader()
	end)
	Header.MouseButton1Down:Connect(function() SectionRef:StartSectionDrag() end)
	if SectionRef.Collapsible then
		Card.ClipsDescendants = true
		if Options.NoSave ~= true then
			local Flag = self.Name .. "/" .. tostring(Options.Name) .. "/Collapsed"
			SectionRef.CollapseFlag = { Value = false, Set = function(_, Value: any) SectionRef:SetCollapsed(Value == true) end }
			Win.Flags[Flag] = SectionRef.CollapseFlag
		end
	end
	SectionRef:Layout(false)
	if Options.Collapsed then SectionRef:SetCollapsed(true, false) end
	return SectionRef
end

local function GetGuiParent(Screen: ScreenGui)
	local Ok = false
	if Support.GetHui then Ok = pcall(function() Screen.Parent = Support.GetHui() end) end
	if not Ok then Ok = pcall(function() Screen.Parent = Support.CoreGui end) end
	if not Ok or not Screen.Parent then Screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
end

local function MoveY(Gui: GuiObject, DeltaY: number)
	if DeltaY ~= 0 then
		Gui.Position = Gui.Position + UDim2.fromOffset(0, DeltaY)
	end
end

local function SetLayout(Win: any)
	Win.SidebarStart = Win.SidebarStart or Win.SidebarY
	Win.RootTabs = Win.RootTabs or {}
	Win.CategoryList = Win.CategoryList or {}
end

function Window:RefreshLayout()
	SetLayout(self)
	local Y = self.SidebarStart
	local HasTabs, AfterCategory = false, false

	local function UpdateTab(TabRef: any)
		Y += AfterCategory and Metrics.CategoryToTab or Metrics.TabPitch
		AfterCategory, HasTabs = false, true
		local Top = Y - Metrics.TabH / 2
		MoveY(TabRef.Button, Top - TabRef.Y)
		TabRef.Y = Top
	end

	for _, TabRef in self.RootTabs do UpdateTab(TabRef) end

	for _, Category in self.CategoryList do
		local CategoryY = Y + (HasTabs and Metrics.TabToCategory or 0)
		MoveY(Category.Label, CategoryY - Category.Y)
		Category.Y = CategoryY
		Y = CategoryY
		AfterCategory = true
		for _, TabRef in Category.Tabs do UpdateTab(TabRef) end
	end

	self.SidebarY, self.SidebarHasTabs, self.SidebarAfterCategory = Y, HasTabs, AfterCategory

	if self.CurrentTab and self.Indicator then
		Place(self.Indicator, "Position", Offset(Metrics.Pad + 1, self.CurrentTab.Y + 1), false, "Soft")
	end

	if self.Holder and self.Height and self.Height < self:GetMinHeight() then
		if self.Moved[self.Holder] then
			self:SetSize(self.Width, self:GetMinHeight())
		else
			self:UpdateSize(self.Width, self:GetMinHeight())
		end
	end
end

function Window:Category(Name: string): any
	SetLayout(self)
	for _, Existing in self.CategoryList do
		if Existing.Name == Name then
			self.LastCategory = Existing
			return Existing
		end
	end
	local Category = {
		Name = Name,
		Y = 0,
		Tabs = {},
		Label = CreateLabel(self.Sidebar, { Fg = "InactiveText", Text = Name, TextSize = 11, Weight = Enum.FontWeight.Medium, X = Metrics.Pad + 1, RowH = 14, Y = -7, W = Metrics.TabW }),
	}
	table.insert(self.CategoryList, Category)
	self.LastCategory = Category
	self:RefreshLayout()
	return Category
end

function Window:Tab(Options: { [string]: any }): any
	SetLayout(self)
	local Category = Options.Category and self:Category(Options.Category) or self.LastCategory
	local TabRef = setmetatable({ Window = self, Name = Options.Name, Category = Category and Category.Name or nil, Y = 0 }, Tab)
	local Button = Create("TextButton", { Position = Offset(Metrics.Pad, TabRef.Y), Size = Offset(Metrics.TabW, Metrics.TabH), ZIndex = 2 }, self.Sidebar)
	TabRef.Button = Button
	local Hovering = false
	local IsActive = function() return self.CurrentTab == TabRef end
	local Color = function()
		return (IsActive() or Hovering) and Runtime.Current.Text or Runtime.Current.InactiveText
	end
	local Hole = function()
		return IsActive() and Runtime.Current.Inline or Runtime.Current.Background
	end
	TabRef.Icon = CreateIcon(Button, Options.Icon or "cube", 16, Color, Hole, { Position = Offset(6, 6) })
	TabRef.Label = CreateLabel(Button, { Text = Options.Name, X = 33, TextSize = 13, RowH = Metrics.TabH, Fg = Color, Right = 6, Truncate = Enum.TextTruncate.AtEnd })
	TabRef.LabelY = TabRef.Label.Position.Y.Offset

	TabRef.Page = Create("Frame", { Name = Options.Name, Size = Dim2(1, 0, 1, 0), Visible = false }, self.Pages)
	TabRef.Columns = {}
	for Index = 1, 2 do
		local Scroll = Create("ScrollingFrame", {
			Position = Offset(Metrics.Pad + (Index - 1) * (self.ColumnW + Metrics.Pad), 0),
			Size = Dim2(0, self.ColumnW, 1, 0), ScrollBarThickness = 0, CanvasSize = Offset(0, 0),
			ScrollingEnabled = not UserInputService.MouseEnabled, ClipsDescendants = true,
		}, TabRef.Page)
		local ColumnRef = setmetatable({ Scroll = Scroll, Sections = {}, Target = 0, ContentH = 0, Tab = TabRef, ShowTop = false, ShowBottom = false }, Column)
		local function Edge(Position: UDim2, Rotation: number): Frame
			local Frame = Create("Frame", { Bg = "Background", BackgroundTransparency = 1, Position = Position, Size = Offset(self.ColumnW, 14), ZIndex = 4 }, TabRef.Page)
			Create("UIGradient", { Rotation = Rotation, Transparency = NumberSequence.new(1, 0) }, Frame)
			return Frame
		end
		local EdgeX = Metrics.Pad + (Index - 1) * (self.ColumnW + Metrics.Pad)
		ColumnRef.FadeTop, ColumnRef.FadeBottom = Edge(Offset(EdgeX, 0), 270), Edge(Dim2(0, EdgeX, 1, -14), 90)
		local function UpdateEdges() ColumnRef:UpdateEdges() end
		Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(UpdateEdges)
		Scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateEdges)
		table.insert(self.Columns, ColumnRef)
		TabRef.Columns[Index] = ColumnRef
	end

	local function Draw()
		TabRef.Icon.Update()
		Refresh(TabRef.Label)
		Animate(TabRef.Label, "Position", Offset(Hovering and not IsActive() and 35 or 33, TabRef.LabelY), "Smooth")
	end
	TabRef.Draw = Draw
	CanHover(Button, function()
		Hovering = true
		Draw()
	end, function()
		Hovering = false
		Draw()
	end)
	Button.MouseButton1Click:Connect(function() self:SelectTab(TabRef) end)
	table.insert(self.Tabs, TabRef)
	table.insert(Category and Category.Tabs or self.RootTabs, TabRef)
	self:RefreshLayout()
	if not self.CurrentTab then self:SelectTab(TabRef, true) end
	return TabRef
end

function Window:SelectTab(TabRef: any, Instant: boolean?)
	if self.CurrentTab == TabRef then return end
	local Previous = self.CurrentTab
	self.CurrentTab = TabRef
	self:ClosePopups()
	if Previous then
		Previous.Page.Visible = false
		Previous.Draw()
	end
	TabRef.Page.Visible = true
	TabRef.Draw()
	self.Indicator.Visible = true
	Place(self.Indicator, "Position", Offset(Metrics.Pad + 1, TabRef.Y + 1), not Instant, "Soft")
	if not Instant then
		self.Veil.BackgroundTransparency = 0
		Animate(self.Veil, "BackgroundTransparency", 1, "Soft")
		TabRef.Page.Position = Offset(0, 10)
		Animate(TabRef.Page, "Position", Offset(0, 0), "Soft")
	end
end

function Window:SetHotkeyActive(Object: any, Active: boolean)
	local Entry = self.HotkeyEntries[Object]
	local ShouldShow = Active and Object.Key ~= nil
	if ShouldShow and not Entry then
		local Frame = Create("Frame", { Bg = "Background", Size = Offset(40, 24), Radius = Metrics.FloatRadius, Border = "Outline", Visible = false }, self.Hotkeys)
		Create("Frame", { Bg = "Accent", Position = Offset(1, 5), Size = Offset(2, 14), Radius = Metrics.SmallRadius }, Frame)
		local Text = CreateLabel(Frame, { TextSize = 12, X = Metrics.Pad, W = 1000, RowH = 24, Weight = Enum.FontWeight.SemiBold })
		Entry = { Frame = Frame, Label = Text, Fader = CreateFader(Frame) }
		self.HotkeyEntries[Object] = Entry
		table.insert(self.HotkeyOrder, Object)
		Text:GetPropertyChangedSignal("TextBounds"):Connect(function()
			Frame.Size = Offset(math.ceil(GetTextSize(Text).X) + Metrics.Pad * 2, 24)
		end)
		SetText(Text, (Object.Name or "Key") .. " - " .. KeyName(Object.Key))
		Frame.Size = Offset(math.ceil(GetTextSize(Text).X) + Metrics.Pad * 2, 24)
		Frame.Position = Offset(-14, 33 * #self.HotkeyOrder + 1)
		Entry.Fader:Show()
	elseif Entry and ShouldShow then
		SetText(Entry.Label, (Object.Name or "Key") .. " - " .. KeyName(Object.Key))
		return
	elseif Entry then
		self.HotkeyEntries[Object] = nil
		table.remove(self.HotkeyOrder, table.find(self.HotkeyOrder, Object))
		Animate(Entry.Frame, "Position", Offset(-14, Entry.Frame.Position.Y.Offset), "Smooth")
		Entry.Fader:Hide(function() Entry.Frame:Destroy() end)
	else
		return
	end
	for Index, Key in self.HotkeyOrder do
		Animate(self.HotkeyEntries[Key].Frame, "Position", Offset(1, 33 * Index + 1), "Settle")
	end
end

function Window:Notify(Options: any)
	if type(Options) == "string" then Options = { Text = Options } end
	local Frame = Create("Frame", { Bg = "Background", Size = Offset(60, 28), Radius = Metrics.FloatRadius, Border = "Outline", Visible = false }, self.Notifications)
	CreateIcon(Frame, Options.Icon or "check", 14, function() return RGB(112, 205, 132) end, "Background", { Position = Offset(8, 7) })
	local Text = CreateLabel(Frame, { Text = Options.Text, TextSize = 12, X = 28, RowH = 28, W = 340, Truncate = Enum.TextTruncate.AtEnd })
	local Entry: any = { Frame = Frame, Fader = CreateFader(Frame) }
	table.insert(self.NotifyStack, 1, Entry)
	local function Fit()
		Frame.Size = Offset(math.min(math.ceil(GetTextSize(Text).X), 340) + 38, 28)
		if Entry.Placed and not Entry.Gone then self:PlaceNotifications() end
	end
	Text:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
	Fit()
	function Entry.Dismiss()
		if Entry.Gone then return end
		Entry.Gone = true
		table.remove(self.NotifyStack, table.find(self.NotifyStack, Entry))
		local Position = Frame.Position
		Animate(Frame, "Position", Offset(Position.X.Offset, Position.Y.Offset + 12), "Smooth")
		Entry.Fader:Hide(function() Frame:Destroy() end)
		self:PlaceNotifications()
	end
	self:PlaceNotifications()
	Entry.Fader:Show()
	if #self.NotifyStack > 6 then self.NotifyStack[#self.NotifyStack].Dismiss() end
	task.delay(Options.Duration or 3, Entry.Dismiss)
end

function Window:PlaceNotifications()
	local Size = self.Screen.AbsoluteSize / Runtime.Scale
	if Size.X <= 0 then return end
	local Bottom = Size.Y - 44 - 8 - 28
	for Index, Item in self.NotifyStack do
		local Frame = Item.Frame
		local X = Floor((Size.X - Frame.Size.X.Offset) / 2)
		local Y = Bottom - (Index - 1) * 36
		if not Item.Placed then
			Item.Placed = true
			Frame.Position = Offset(X, Y + 12)
		end
		Animate(Frame, "Position", Offset(X, Y), "Settle")
	end
end

local TipWidth, TipDelay = 220, 0.45

function Window:CreateTip(): any
	if self.Tip then return self.Tip end
	local Frame = Create("Frame", { Name = "Tooltip", Bg = "Background", Radius = Metrics.Radius, Border = "Outline", Visible = false, Size = Offset(40, 24), ZIndex = 60 }, self.Host)
	local Text = Create("TextLabel", { Fg = "Text", TextSize = 12, TextWrapped = true, Position = Offset(8, 6), Size = Offset(TipWidth, 200), ZIndex = 61 }, Frame)
	local Tip = { Frame = Frame, Text = Text, Fader = CreateFader(Frame) }
	function Tip.Fit()
		local Bounds = GetTextSize(Text)
		Frame.Size = Offset(math.ceil(math.min(Bounds.X, TipWidth)) + 16, math.ceil(Bounds.Y) + 12)
	end
	Text:GetPropertyChangedSignal("TextBounds"):Connect(Tip.Fit)
	self.Tip = Tip
	return Tip
end

function Window:ShowTip(Item: any, Text: string)
	local Tip = self:CreateTip()
	local Token = {}
	Tip.Token, Tip.Owner = Token, Item
	task.delay(TipDelay, function()
		if Tip.Token ~= Token or not self.Visible or not Item.Frame.Visible then return end
		SetText(Tip.Text, Text)
		Tip.Fit()
		local P, S, Screen = GetLayer(Item.Frame.AbsolutePosition), Item.Frame.AbsoluteSize / Runtime.Scale, self.Screen.AbsoluteSize / Runtime.Scale
		local Size = Tip.Frame.Size
		local Below = Vec2(P.X, P.Y + S.Y + 6)
		local X = math.clamp(Below.X, 4, math.max(4, Screen.X - Size.X.Offset - 4))
		local Y = Below.Y
		if Y + Size.Y.Offset > Screen.Y - 4 then Y = P.Y - Size.Y.Offset - 6 end
		X, Y = Round(X), Round(Y)
		Tip.Frame.Position = Offset(X, Y + 4)
		Animate(Tip.Frame, "Position", Offset(X, Y), "Smooth")
		Tip.Fader:Show(nil, "Fast")
	end)
end

function Window:HideTip(Item: any?)
	local Tip = self.Tip
	if not Tip or (Item and Tip.Owner ~= Item) then return end
	Tip.Token, Tip.Owner = nil, nil
	if Tip.Frame.Visible then Tip.Fader:Hide(nil, "Fast") end
end

local function CreateDialogButtons(Options: { [string]: any }): { any }
	if Options.Buttons then return Options.Buttons end
	local Callback = Options.Callback
	local List = {}
	if Options.Cancel ~= false then
		table.insert(List, { Text = Options.Cancel or "Cancel", Cancel = true, Callback = function() Fire(Callback, false) end })
	end
	table.insert(List, { Text = Options.Confirm or "Confirm", Primary = true, Delay = Options.Delay, Callback = function() Fire(Callback, true) end })
	return List
end

function Window:Dialog(Options: { [string]: any }?): any
	Options = Options or {}
	local Handle: any = { Options = Options, Closed = false }
	function Handle.Close()
		if Handle.Closed then return end
		Handle.Closed = true
		local Queued = table.find(self.DialogQueue, Handle)
		if Queued then table.remove(self.DialogQueue, Queued) end
		if Handle.Shut then Handle.Shut() end
	end
	if self.ActiveDialog then
		table.insert(self.DialogQueue, Handle)
	else
		self:OpenDialog(Handle)
	end
	return Handle
end

function Window:OpenDialog(Handle: any)
	local Options, Pad = Handle.Options, Metrics.Pad
	local Width = Options.Width or 320
	self.ActiveDialog = Handle
	self:CloseSearch()
	self:ClosePopups()
	self:HideTip()

	local Host = Create("Frame", { Name = "DialogHost", Size = Dim2(1, 0, 1, 0), Visible = false, ZIndex = 25 }, self.Root)
	local Overlay = Create("TextButton", { BackgroundTransparency = 0.45, BackgroundColor3 = Color3.new(0, 0, 0), Size = Dim2(1, 0, 1, 0), Radius = Metrics.WindowRadius }, Host)
	local Modal = Create("TextButton", { Bg = "Background", Size = Offset(Width, 120), Radius = Metrics.WindowRadius, Border = "Outline" }, Overlay)
	CreateLabel(Modal, { Text = Options.Title or "", TextSize = 14, Weight = Enum.FontWeight.SemiBold, X = Pad * 2, Y = Pad + 2, RowH = 20, W = Width - Pad * 4, Truncate = Enum.TextTruncate.AtEnd })
	local Body = Create("TextLabel", {
		Fg = "InactiveText", TextSize = 13, TextWrapped = true, Text = Options.Text or "",
		Position = Offset(Pad * 2, 42), Size = Offset(Width - Pad * 4, 200),
	}, Modal)
	local Fader = CreateGroupFader(Host, Overlay, 0)
	local Content = Options.Content and Create("Frame", {}, Modal)
	local Buttons, Height, ContentHeight = {}, 120, 0

	local function GetDialogPos(OffsetY: number): UDim2
		return Offset(Floor((self.Width - Width) / 2), Floor((self.Height - Height) / 2) + OffsetY)
	end

	local function Layout()
		local TextHeight = (Options.Text and Options.Text ~= "") and math.ceil(GetTextSize(Body).Y) or 0
		local RowY = 42 + TextHeight + (TextHeight > 0 and 18 or 4)
		if Content then
			Content.Position, Content.Size = Offset(Pad * 2, RowY - 4), Offset(Width - Pad * 4, ContentHeight)
			RowY += ContentHeight - 4
		end
		Height = RowY + (#Buttons > 0 and 28 or 0) + Pad * 2
		Modal.Size = Offset(Width, Height)
		local X = Width - Pad * 2
		for Index = #Buttons, 1, -1 do
			local Button = Buttons[Index]
			Button.Width = math.max(Button.Width or 0, 76, math.ceil(GetTextSize(Button.Text).X) + 28)
			X -= Button.Width
			Button.Button.Position = Offset(X + 1, RowY + 1)
			Button.Button.Size = Offset(Button.Width - 2, 26)
			Button.Text.Position = Offset(Floor((Button.Width - 2 - math.ceil(GetTextSize(Button.Text).X)) / 2), Button.TextY)
			X -= 6
		end
		if Handle.Shown then Animate(Modal, "Position", GetDialogPos(0), "Smooth") end
	end
	Handle.Place = function() Modal.Position = GetDialogPos(0) end

	local function Press(Button: any)
		if not Button.Enabled or Handle.Closed then return end
		Handle.Close()
		Fire(Button.Spec.Callback)
	end
	Handle.Accept = function()
		local Chosen = nil
		for _, Button in Buttons do if Button.Spec.Primary then Chosen = Button end end
		Press(Chosen or Buttons[#Buttons])
	end
	Handle.Dismiss = function()
		if Options.Dismissable == false then return end
		for _, Button in Buttons do
			if Button.Spec.Cancel then
				Press(Button)
				return
			end
		end
		Handle.Close()
	end

	for Index, Spec in CreateDialogButtons(Options) do
		local Button: any = { Spec = Spec, Enabled = true, Hover = false }
		local Primary = Spec.Primary == true
		Button.Button = Create("TextButton", {
			Bg = function()
				local Base = (Primary and Button.Enabled) and Runtime.Current.Element:Lerp(Runtime.Current.Accent, 0.25) or Runtime.Current.Element
				return (Button.Hover and Button.Enabled) and Base:Lerp(Runtime.Current.HoveredElement, 0.5) or Base
			end,
			Border = function() return (Primary and Button.Enabled) and Runtime.Current.Accent or Runtime.Current.Outline end,
			BackgroundTransparency = 0, Radius = Metrics.Radius, Size = Offset(74, 26),
		}, Modal)
		AddGradient(Button.Button)
		Button.Stroke = Button.Button:FindFirstChildOfClass("UIStroke")
		Button.Fill = Create("Frame", { Bg = "Accent", BackgroundTransparency = 0.75, Size = Dim2(0, 0, 1, 0), Radius = Metrics.Radius, Visible = false }, Button.Button)
		Button.Text = CreateLabel(Button.Button, {
			Text = Spec.Text or "OK", TextSize = 13, RowH = 26,
			Fg = function() return Button.Enabled and Runtime.Current.Text or Runtime.Current.InactiveText end,
		})
		Button.TextY = Button.Text.Position.Y.Offset
		Button.Text:GetPropertyChangedSignal("TextBounds"):Connect(Layout)
		local function Draw()
			Refresh(Button.Button, "Fast")
			Refresh(Button.Stroke, "Fast")
			Refresh(Button.Text, "Fast")
		end
		CanHover(Button.Button, function()
			Button.Hover = true
			Draw()
		end, function()
			Button.Hover = false
			Draw()
		end)
		Button.Button.MouseButton1Click:Connect(function() Press(Button) end)

		local Delay = tonumber(Spec.Delay)
		if Delay and Delay > 0 then
			Button.Enabled, Button.Remaining = false, Delay
			Button.Fill.Visible = true
			SetText(Button.Text, ("%s (%d)"):format(Spec.Text or "OK", math.ceil(Delay)))
			local Shown = math.ceil(Delay)
			local function Tick(Delta: number)
				if Handle.Closed then
					Runtime.Jobs[Tick] = nil
					return
				end
				Button.Remaining -= Delta
				Button.Fill.Size = Dim2(math.clamp(1 - Button.Remaining / Delay, 0, 1), 0, 1, 0)
				if Button.Remaining <= 0 then
					Runtime.Jobs[Tick] = nil
					Button.Enabled = true
					SetText(Button.Text, Spec.Text or "OK")
					Animate(Button.Fill, "BackgroundTransparency", 1, "Fast")
					Draw()
				elseif math.ceil(Button.Remaining) ~= Shown then
					Shown = math.ceil(Button.Remaining)
					SetText(Button.Text, ("%s (%d)"):format(Spec.Text or "OK", Shown))
				end
			end
			Runtime.Jobs[Tick] = true
			RenderLoop()
		end
		Buttons[Index] = Button
	end
	Handle.Buttons = Buttons
	if Content then ContentHeight = Options.Content(Content, Width - Pad * 4, Handle) end
	Body:GetPropertyChangedSignal("TextBounds"):Connect(Layout)
	Layout()

	Overlay.MouseButton1Click:Connect(function() Handle.Dismiss() end)

	Handle.Shut = function()
		if self.ActiveDialog == Handle then self.ActiveDialog = nil end
		Animate(Modal, "Position", GetDialogPos(7), "Fast")
		Fader:Hide(function()
			Host:Destroy()
			local NextDialog = table.remove(self.DialogQueue, 1)
			if NextDialog and not self.ActiveDialog then self:OpenDialog(NextDialog) end
		end)
	end

	Handle.Shown = true
	Modal.Position = GetDialogPos(10)
	Animate(Modal, "Position", GetDialogPos(0), "Smooth")
	Fader:Show()
end

local function ShowChoice(Holder: Frame, Choice: any)
	Holder:ClearAllChildren()
	if Choice.Image then
		Create("ImageLabel", { Size = Dim2(1, 0, 1, 0), Image = Choice.Image, ScaleType = Enum.ScaleType.Fit }, Holder)
	elseif Choice.Model then
		local View = Create("ViewportFrame", { Size = Dim2(1, 0, 1, 0), Ambient = Color3.fromRGB(130, 130, 130), LightColor = Color3.fromRGB(120, 120, 120) }, Holder)
		local Model = Choice.Model:Clone()
		Model:PivotTo(CFrame.identity)
		for _, Part in Model:GetDescendants() do
			if Part:IsA("BasePart") and Part.Transparency == 1 then Part:Destroy() end
		end
		Model.Parent = View
		local Center, Size = Model:GetBoundingBox()
		local Long = math.max(Size.X, Size.Y, Size.Z)
		View.CurrentCamera = Create("Camera", {
			FieldOfView = 10,
			CFrame = CFrame.lookAt(Center.Position + Vector3.new(0, 0, Long * 0.4 / math.tan(math.rad(5))), Center.Position) * CFrame.Angles(0, 0, math.rad(Size.X == Long and -45 or 45)),
		}, View)
	else
		CreateIcon(Holder, "ban", 18, "InactiveText", nil, { AnchorPoint = Vec2(0.5, 0.5), Position = Dim2(0.5, 0, 0.5, 0) })
	end
end

function Tab:Items(Options: { [string]: any }): any
	local Win = self.Window
	local CardH, Gap, Top = 54, 8, Metrics.InputH + 36
	local Object: any = { Cards = {} }

	local function CreateSearchBar(Parent: Instance, Position: UDim2, Size: UDim2, Placeholder: string, OnChange: (string) -> ())
		local Field = CreateInput(Parent, { Position = Position, Size = Size, Placeholder = Placeholder, Bg = "Element" })
		CreateIcon(Field.Frame, "search", 14, "InactiveText", nil, { Position = Offset(7, 5) })
		Field.Box.Position, Field.Box.Size = Offset(27, 0), Dim2(1, -34, 1, -1)
		Field.Placeholder.Position, Field.Placeholder.Size = Offset(28, Field.Placeholder.Position.Y.Offset), Dim2(1, -36, 0, Metrics.InputH - 1)
		Field.Box:GetPropertyChangedSignal("Text"):Connect(function() OnChange(string.lower(Field.Box.Text)) end)
	end

	CreateIcon(self.Page, Options.Icon or "box", 16, "InactiveText", nil, { Position = Offset(Metrics.Pad + 1, Metrics.InputH + 11) })
	CreateLabel(self.Page, { Text = Options.Name, X = Metrics.Pad + 27, Y = Metrics.InputH + 11, Fg = "InactiveText" })
	local List = Create("ScrollingFrame", { Position = Offset(Metrics.Pad, Top), Size = Dim2(1, -Metrics.Pad * 2, 1, -Top), ClipsDescendants = true }, self.Page)
	local EmptyText = CreateLabel(List, { Fg = "InactiveText", Text = "No matches", TextSize = 13, X = 2, Visible = false })

	local function PlaceCards(Query: string)
		local Count = 0
		for _, Card in Object.Cards do
			Card.Button.Visible = string.find(string.lower(tostring(Card.Name or "") .. " " .. tostring(Card.Choice and Card.Choice.Name or "")), Query, 1, true) ~= nil
			if Card.Button.Visible then
				local Side = Count % 2
				Card.Button.Position = Dim2(Side / 2, Side * Gap / 2 + 1, 0, Count // 2 * (CardH + Gap) + 1)
				Count += 1
			end
		end
		EmptyText.Visible = Count == 0
		List.CanvasSize = Offset(0, math.ceil(Count / 2) * (CardH + Gap))
	end
	CreateSearchBar(self.Page, Offset(Metrics.Pad + 1, 1), Dim2(1, -Metrics.Pad * 2 - 2, 0, Metrics.InputH - 2), Options.Placeholder or "Search", PlaceCards)

	local function OpenChoices(Card: any)
		Win:Dialog({ Title = Options.Title, Text = Options.Text, Width = math.min(460, Win.Width - 40), Buttons = {}, Content = function(Body: Frame, Width: number, Handle: any): number
			local Columns, CellGap = 5, 6
			local Cell = Floor((Width - CellGap * (Columns - 1)) / Columns)
			local GridH = math.min(math.ceil(#Card.Choices / Columns) * (Cell + CellGap) - CellGap, Win.Height - 230)
			local Picked, Cells = Card.Choice, {}
			local Grid = Create("ScrollingFrame", { Position = Offset(0, Metrics.InputH + 10), Size = Offset(Width, GridH), ClipsDescendants = true }, Body)
			local NoneText = CreateLabel(Grid, { Fg = "InactiveText", Text = "No matches", TextSize = 13 })

			local Close = Create("TextButton", { Position = Offset(Width + 4, Metrics.Pad + 2), Size = Offset(20, 20) }, Body.Parent)
			local Closing = false
			local Cross = CreateIcon(Close, "x", 16, function() return Closing and Runtime.Current.Text or Runtime.Current.InactiveText end, nil, { Position = Offset(2, 2) })
			CanHover(Close, function()
				Closing = true
				Cross.Update()
			end, function()
				Closing = false
				Cross.Update()
			end)
			Close.MouseButton1Click:Connect(Handle.Close)

			local Confirm = Create("TextButton", {
				Bg = "Accent", Position = Offset(0, Metrics.InputH + GridH + 20), Size = Offset(Width, 34), Radius = Metrics.Radius,
			}, Body)
			CreateIcon(Confirm, "check", 16, "Text", nil, { Position = Offset(10, 9) })
			CreateLabel(Confirm, { Text = "Confirm selection", TextSize = 13, X = 34, RowH = 34 })
			local Chosen = CreateLabel(Confirm, { TextSize = 12, X = 140, RowH = 34, Right = 42, Truncate = Enum.TextTruncate.AtEnd })
			Chosen.TextXAlignment = Enum.TextXAlignment.Right
			local Small = Create("Frame", { Bg = "Background", BackgroundTransparency = 0.6, Position = Offset(Width - 34, 4), Size = Offset(26, 26), Radius = Metrics.Radius }, Confirm)
			local SmallIcon = Create("Frame", { Position = Offset(2, 2), Size = Dim2(1, -4, 1, -4) }, Small)

			local function Pick(Choice: any)
				Picked = Choice
				SetText(Chosen, Choice.Name)
				ShowChoice(SmallIcon, Choice)
				for _, Entry in Cells do Entry.Draw() end
			end
			local function PlaceCells(Query: string)
				local Count = 0
				for _, Entry in Cells do
					Entry.Button.Visible = string.find(string.lower(Entry.Choice.Name), Query, 1, true) ~= nil
					if Entry.Button.Visible then
						Entry.Button.Position = Offset(Count % Columns * (Cell + CellGap) + 1, Count // Columns * (Cell + CellGap) + 1)
						Count += 1
					end
				end
				NoneText.Visible = Count == 0
				Grid.CanvasSize = Offset(0, math.ceil(Count / Columns) * (Cell + CellGap) - CellGap)
			end
			for Index, Choice in Card.Choices do
				local Hover = false
				local Button = Create("TextButton", {
					Bg = function() return (Hover or Picked == Choice) and Runtime.Current.HoveredElement or Runtime.Current.Element end,
					Border = function() return Picked == Choice and Runtime.Current.Accent or Runtime.Current.Outline end,
					Size = Offset(Cell - 2, Cell - 2), Radius = Metrics.WindowRadius,
				}, Grid)
				ShowChoice(Create("Frame", { Position = Offset(7, 7), Size = Dim2(1, -14, 1, -14) }, Button), Choice)
				local Stroke = Button:FindFirstChildOfClass("UIStroke")
				local function Draw()
					Refresh(Button, "Fast")
					Refresh(Stroke, "Fast")
				end
				CanHover(Button, function()
					Hover = true
					Draw()
				end, function()
					Hover = false
					Draw()
				end)
				Button.MouseButton1Click:Connect(function() Pick(Choice) end)
				Cells[Index] = { Button = Button, Choice = Choice, Draw = Draw }
			end
			CreateSearchBar(Body, Offset(1, 1), Offset(Width - 2, Metrics.InputH - 2), "Search", PlaceCells)
			PlaceCells("")
			Pick(Picked)

			Handle.Accept = function()
				Handle.Close()
				Card:Set(Picked.Id)
			end
			Confirm.MouseButton1Click:Connect(Handle.Accept)
			return Metrics.InputH + GridH + 54
		end })
	end

	for Index, Spec in Options.Items do
		local Card: any = { Name = Spec.Name, Choices = Spec.Choices, Choice = Spec.Choices[1], Value = Spec.Choices[1].Id, Callback = Spec.Callback }
		Card.Button = Create("TextButton", { Size = Dim2(0.5, -Gap / 2 - 2, 0, CardH - 2), Radius = Metrics.CardRadius, Border = "Outline", BackgroundTransparency = 0 }, List)
		SetInteractive(Card.Button, "Inline", "Element")
		local Box = Create("Frame", { Bg = "Element", Position = Offset(7, 7), Size = Offset(38, 38), Radius = Metrics.CardRadius }, Card.Button)
		local Picture = Create("Frame", { Position = Offset(4, 4), Size = Dim2(1, -8, 1, -8) }, Box)
		local Title = CreateLabel(Card.Button, { TextSize = 13, X = 56, Y = 9, Right = 30, Truncate = Enum.TextTruncate.AtEnd })
		CreateLabel(Card.Button, { Text = Spec.Name, X = 56, Y = 26, Right = 30, Fg = "InactiveText", Truncate = Enum.TextTruncate.AtEnd })
		CreateIcon(Card.Button, "chevron-right", 16, "InactiveText", nil, { AnchorPoint = Vec2(1, 0.5), Position = Dim2(1, -10, 0.5, 0) })
		function Card:Set(Id: string, Silent: boolean?)
			for _, Choice in Card.Choices do
				if Choice.Id == Id then
					Card.Choice, Card.Value = Choice, Id
					SetText(Title, Choice.Name)
					ShowChoice(Picture, Choice == Card.Choices[1] and Spec or Choice)
					if not Silent then Changed(Card, Id) end
				end
			end
		end
		Card:Set(Card.Value, true)
		Card.Button.MouseButton1Click:Connect(function() OpenChoices(Card) end)
		Register({ Window = Win, Tab = self, Name = Options.Name }, Card, Spec, Card)
		Object.Cards[Index] = Card
	end
	PlaceCards("")
	return Object
end

function Window:LoadTheme(Name: string, Silent: boolean?)
	local Theme = Themes[Name]
	if not Theme then return end
	for Key, Value in Theme do Runtime.Current[Key] = Value end
	Runtime.ThemeName = Name
	self.ThemeName = Name
	local Hidden = {}
	for _, TabRef in self.Tabs do
		if TabRef ~= self.CurrentTab then
			for _, Inst in TabRef.Page:GetDescendants() do Hidden[Inst] = true end
		end
	end
	for Inst in Runtime.Bound do Refresh(Inst, not Hidden[Inst] and "Soft" or false) end
	for _, Row in self.ThemeRows do Row.Color:Set(Runtime.Current[Row.Key], nil, true) end
	if not Silent then self:Notify(('Applied "%s" theme.'):format(Name)) end
end

function Window:SetThemeColor(Key: string, Color: Color3)
	Runtime.Current[Key] = Color
	self.PendingThemeKeys[Key] = true
	if not self.Visible then self:RefreshColors(1) end
end

function Window:RefreshColors(Delta: number)
	self.ThemeClock += Delta
	if next(self.PendingThemeKeys) == nil or self.ThemeClock < 1 / 30 then return end
	self.ThemeClock = 0
	for Key in self.PendingThemeKeys do
		local Set = Runtime.ByKey[Key]
		if Set then
			for Inst, Prop in Set do Snap(Inst, Prop, Runtime.Current[Key]) end
		end
		self.PendingThemeKeys[Key] = nil
	end
	for Inst in Runtime.Dynamic do Refresh(Inst, false) end
end

local PreloadTimeout = 3
local function LoadFont(Family: string)
	local Probes = {}
	for _, Weight in { Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold } do
		local Probe = Instance.new("TextLabel")
		Probe.Text = "Immortal Project"
		Probe.FontFace = Font.new(Family, Weight, Enum.FontStyle.Normal)
		table.insert(Probes, Probe)
	end
	local Done = false
	task.spawn(function()
		pcall(function() Support.ContentProvider:PreloadAsync(Probes) end)
		pcall(function()
			local Params = Instance.new("GetTextBoundsParams")
			Params.Text, Params.Size, Params.Width = "Immortal Project", 13, 1000
			Params.Font = Font.new(Family, Runtime.BodyWeight, Enum.FontStyle.Normal)
			Support.TextService:GetTextBoundsAsync(Params)
		end)
		Done = true
	end)
	local Started = os.clock()
	while not Done and os.clock() - Started < PreloadTimeout do task.wait() end
	for _, Probe in Probes do Probe:Destroy() end
end

local NudgePasses = { 0.1, 0.5, 1.5, 3 }
function Window:RefreshSize()
	self.MeasureToken = {}
	local Token = self.MeasureToken
	task.spawn(function()
		local Started = os.clock()
		for _, At in NudgePasses do
			local Wait = At - (os.clock() - Started)
			if Wait > 0 then task.wait(Wait) end
			if self.MeasureToken ~= Token or not self.Screen or not self.Screen.Parent then return end
			if not self.Resizing then
				local Width, Height = self.Width, self.Height
				self:UpdateSize(Width + 1, Height)
				task.wait()
				if self.Width == Width + 1 and self.Height == Height then self:UpdateSize(Width, Height) end
			end
		end
	end)
end

function Window:SetCasing(Name: string, Silent: boolean?)
	Runtime.Casing = Name
	UpdateText()
	self:RefreshSize()
	if not Silent then self:Notify(('Set casing to "%s".'):format(Name)) end
end

function Window:SetFont(Name: string)
	Runtime.FontFamily = Fonts[Name] or Name
	UpdateText()
	self:RefreshSize()
end

function Window:SetTextWeight(Name: string)
	Runtime.BodyWeight = Enum.FontWeight[Name]
	UpdateText()
	self:RefreshSize()
end

function Window:ClosePopups(KeepSettings: boolean?)
	if self.OpenDropdown then self.OpenDropdown:Toggle(false) end
	self:ClosePopup()
	if not KeepSettings then self:CloseSettings() end
end

function Window:OpenSettings(Panel: any)
	if self.ShownPanel == Panel then return end
	self:ClosePopups()
	self.ShownPanel = Panel
	Panel.OpenedAt = os.clock()
	Panel.Slide = -6
	Panel.Follow()
	Panel.Fader:Show()
	Animate(Panel, "Slide", 0, "Settle", { Step = Panel.Follow })
	Panel.Draw()
end

function Window:CloseSettings()
	local Panel = self.ShownPanel
	if not Panel then return end
	self.ShownPanel = nil
	local Dropdown = self.OpenDropdown
	if Dropdown and Dropdown.Input:IsDescendantOf(Panel.Frame) then Dropdown:Toggle(false) end
	local Popup = self.ActivePopup
	if Popup and Popup.Anchor and Popup.Anchor:IsDescendantOf(Panel.Frame) then self:ClosePopup() end
	if self.Listening and self.Listening.Chip and self.Listening.Chip:IsDescendantOf(Panel.Frame) then
		local Listening = self.Listening
		self.Listening, Listening.Listening = nil, false
		Listening.Refresh()
	end
	Animate(Panel, "Slide", -4, "Fast", { Step = Panel.Follow })
	Panel.Fader:Hide()
	Panel.Draw()
end

function Window:ClosePopup()
	local Popup = self.ActivePopup
	if not Popup then return end
	self.ActivePopup = nil
	self.LastPopupAnchor, self.LastPopupTime = Popup.Anchor, os.clock()
	if Popup.OnClose then Popup.OnClose() end
	local Position = Popup.Frame.Position
	Animate(Popup.Frame, "Position", Offset(Position.X.Offset, Position.Y.Offset - 4), "Fast")
	Popup.Fader:Hide()
end

function Window:OpenPopup(Popup: any, Anchor: any, Absolute: Vector2): boolean
	if self.LastPopupAnchor == Anchor and os.clock() - self.LastPopupTime < 0.2 then return false end
	self:ClosePopup()
	local Point = GetLayer(Absolute)
	local Viewport, Size = self.Screen.AbsoluteSize / Runtime.Scale, Popup.Frame.Size
	local X = math.clamp(Floor(Point.X), 8, math.max(8, Viewport.X - Size.X.Offset - 8))
	local Y = math.clamp(Floor(Point.Y), 8, math.max(8, Viewport.Y - Size.Y.Offset - 8))
	X, Y = ToPixel(X), ToPixel(Y)
	Popup.Anchor = Anchor
	Popup.Frame.Position = Offset(X, Y - 6)
	Animate(Popup.Frame, "Position", Offset(X, Y), "Settle")
	Popup.Fader:Show()
	self.ActivePopup = Popup
	return true
end

function Window:OpenKeybindMenu(Chip: Frame, Object: any)
	local Menu = self.KeybindMenu
	Menu.Target = Object
	Menu.Draw(false)
	local P, S = Chip.AbsolutePosition, Chip.AbsoluteSize
	self:OpenPopup(Menu, Chip, Vec2(P.X, P.Y + S.Y + Metrics.Gap))
end

function Window:OpenPicker(Swatch: Frame, Color: any)
	local Picker = self.Picker
	if self.LastPopupAnchor == Swatch and os.clock() - self.LastPopupTime < 0.2 then return end
	local P, S = Swatch.AbsolutePosition, Swatch.AbsoluteSize
	Picker.Target = Color
	Picker.Sync()
	self:OpenPopup(Picker, Swatch, Vec2(P.X - 8, P.Y + S.Y + Metrics.Pad))
end

function Window:CreatePopup(Width: number, Height: number): (Frame, TextButton, { GuiObject })
	local Wrapper = Create("Frame", { Size = Offset(Width, Height), Visible = false, Active = true }, self.Popups)
	local Body = Create("TextButton", { Bg = "Background", Size = Dim2(1, 0, 1, 0), Radius = Metrics.PopupRadius, Border = "Outline" }, Wrapper)
	AddShadow(Body, "Large")
	local Controls = {}
	self:SetDraggable(Body, Wrapper, function(Point: Vector2): boolean
		for _, Control in Controls do
			if PointInside(Control, Point, 6) then return false end
		end
		return true
	end)
	return Wrapper, Body, Controls
end

function Window:CreateKeybindMenu()
	local Pad, Gap, RowHeight = Metrics.Pad, Metrics.Gap, Metrics.InputH
	local Width = 202
	local Inner = Width - Pad * 2
	local Half = (Inner - Gap) / 2
	local Frame, Body, Controls = self:CreatePopup(Width, Pad * 2 + RowHeight * 2 + Gap)
	local Menu: any = { Frame = Frame, Fader = CreateGroupFader(Frame, Body, 16), Target = nil }
	local Pill = Create("Frame", { Bg = "Accent", Size = Offset(Half - 2, RowHeight - 2), Position = Offset(Pad + Half + Gap + 1, Pad + 1), Radius = Metrics.Radius, Border = "Outline" }, Body)
	AddGradient(Pill)
	local OnToggle = Create("TextButton", { Position = Offset(Pad, Pad), Size = Offset(Half, RowHeight), ZIndex = 2 }, Body)
	CreateCenteredLabel(OnToggle, Half, { Text = "On Toggle", RowH = RowHeight })
	local OnHold = Create("TextButton", { Position = Offset(Pad + Half + Gap, Pad), Size = Offset(Half, RowHeight), ZIndex = 2 }, Body)
	CreateCenteredLabel(OnHold, Half, { Text = "On Hold", RowH = RowHeight })
	local Reset = Create("TextButton", { Position = Offset(Pad + 1, Pad + RowHeight + Gap + 1), Size = Offset(Inner - 2, RowHeight - 2), Radius = Metrics.Radius, Border = "Outline", BackgroundTransparency = 0 }, Body)
	SetInteractive(Reset, "Element")
	AddGradient(Reset)
	table.insert(Controls, OnToggle)
	table.insert(Controls, OnHold)
	table.insert(Controls, Reset)
	local Center = Floor(Inner / 2)
	CreateIcon(Reset, "reset", 14, "Text", "Element", { Position = Offset(Center - 32, 5) })
	CreateLabel(Reset, { Text = "Reset", X = Center - 12, RowH = RowHeight - 2, W = 50 })

	function Menu.Draw(Animated: boolean?)
		local Target = Menu.Target
		if not Target then return end
		local X = Target.Mode == "Hold" and Pad + Half + Gap or Pad
		Place(Pill, "Position", Offset(X + 1, Pad + 1), Animated, "Knob")
	end
	OnToggle.MouseButton1Click:Connect(function()
		if Menu.Target then
			Menu.Target.Mode = "Toggle"
			Menu.Draw(true)
			Changed(Menu.Target, Menu.Target.Key, Menu.Target.Mode)
		end
	end)
	OnHold.MouseButton1Click:Connect(function()
		if Menu.Target then
			Menu.Target.Mode = "Hold"
			Menu.Draw(true)
			Changed(Menu.Target, Menu.Target.Key, Menu.Target.Mode)
		end
	end)
	Reset.MouseButton1Click:Connect(function()
		if Menu.Target then Menu.Target:Set(nil) end
		self:ClosePopup()
	end)
	self.KeybindMenu = Menu
end

function Window:CreatePicker()
	local Pad, Gap = Metrics.Pad, Metrics.Gap
	local Width = 216
	local SvWidth, SvHeight, BarWidth = Width - Pad * 3 - 12, 168, 12
	local AlphaY = Pad + SvHeight + Pad
	local LabelY = AlphaY + BarWidth + Pad
	local InputY = LabelY + Metrics.Row + Gap
	local Frame, Body, Controls = self:CreatePopup(Width, InputY + Metrics.InputH + Pad)
	local Picker: any = { Frame = Frame, Fader = CreateGroupFader(Frame, Body, 16), Target = nil, H = 0, S = 0, V = 1, Alpha = 0, Dragging = false }

	local Sv = Create("Frame", { BackgroundTransparency = 0, Position = Offset(Pad + 1, Pad + 1), Size = Offset(SvWidth - 2, SvHeight - 2), Radius = Metrics.Radius, Border = "Outline" }, Body)
	local White = Create("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = Dim2(1, 0, 1, 0), Radius = Metrics.Radius }, Sv)
	Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }, White)
	local Black = Create("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = Dim2(1, 0, 1, 0), Radius = Metrics.Radius }, Sv)
	Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, Black)

	local function CreateRingKnob(Parent: Instance): Frame
		local Knob = Create("Frame", { Name = "Knob", BackgroundTransparency = 0, AnchorPoint = Vec2(0.5, 0.5), Size = Offset(Metrics.PickerKnob, Metrics.PickerKnob), Radius = Full, ZIndex = 3 }, Parent)
		local Ring = Create("UIStroke", { Thickness = 2 }, Knob)
		Bind(Ring, "Color", "Text")
		AddShadow(Knob, "PickerKnob")
		return Knob
	end
	local SvKnob = CreateRingKnob(Sv)
	local Hue = Create("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Position = Offset(Pad * 2 + SvWidth + 1, Pad + 1), Size = Offset(BarWidth - 2, SvHeight - 2), Radius = Metrics.Radius, Border = "Outline" }, Body)
	local Keys = {}
	for Index = 0, 6 do
		table.insert(Keys, ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV((Index / 6) % 1, 1, 1)))
	end
	Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Keys) }, Hue)
	local HueKnob = CreateRingKnob(Hue)

	local AlphaBar = Create("Frame", { Bg = "Background", Position = Offset(Pad + 1, AlphaY + 1), Size = Offset(Width - Pad * 2 - 2, BarWidth - 2), Radius = Metrics.Radius, Border = "Outline" }, Body)
	local AlphaClip = Create("CanvasGroup", { Name = "AlphaClip", BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = Dim2(1, 0, 1, 0), Radius = Metrics.Radius }, AlphaBar)
	for Column = 0, 48 do
		for Row = 0, 2 do
			if (Column + Row) % 2 == 1 then
				Create("Frame", { BackgroundTransparency = 0, BackgroundColor3 = RGB(190, 190, 190), Position = Offset(Column * 4, Row * 4), Size = Offset(4, 4) }, AlphaClip)
			end
		end
	end
	local AlphaFill = Create("Frame", { BackgroundTransparency = 0, Size = Dim2(1, 0, 1, 0) }, AlphaClip)
	Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }, AlphaFill)
	local AlphaKnob = CreateRingKnob(AlphaBar)

	CreateLabel(Body, { Text = "Animations", X = Pad, Y = LabelY })
	local Holder = Create("Frame", { Position = Offset(Pad, InputY), Size = Offset(Width - Pad * 2, Metrics.InputH) }, Body)
	for _, Control in { Sv, Hue, AlphaBar, Holder } do table.insert(Controls, Control) end

	local SvHit = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 4, BackgroundTransparency = 1 }, Sv)
	local HueHit = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 4, BackgroundTransparency = 1 }, Hue)
	local AlphaHit = Create("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 4, BackgroundTransparency = 1 }, AlphaBar)

	local Inset = (Metrics.PickerKnob + 4) / 2 - 1
	local function GetRingPos(Scale: number): number
		return Round(Inset - Inset * 2 * Scale)
	end
	local function GetPointerValue(Value: number, Origin: number, Length: number): number
		return Clamp01((Value - Origin - Inset) / (Length - Inset * 2))
	end

	local AnimDropdown = CreateDropdown(self, Holder, { Options = { "None", "Rainbow", "Pulse" }, Default = "None", Callback = function(Value: string)
		if Picker.Target then Picker.Target.Animation = Value or "None" end
	end })

	local function Draw()
		local Color = Color3.fromHSV(Picker.H, Picker.S, Picker.V)
		local Pure = Color3.fromHSV(Picker.H, 1, 1)
		Sv.BackgroundColor3 = Pure
		SvKnob.BackgroundColor3 = Color
		SvKnob.Position = Dim2(Picker.S, GetRingPos(Picker.S), 1 - Picker.V, GetRingPos(1 - Picker.V))
		HueKnob.Position = Dim2(0.5, 0, Picker.H, GetRingPos(Picker.H))
		HueKnob.BackgroundColor3 = Pure
		AlphaFill.BackgroundColor3 = Color
		AlphaKnob.Position = Dim2(Picker.Alpha, GetRingPos(Picker.Alpha), 0.5, 0)
		AlphaKnob.BackgroundColor3 = Color
	end

	local function SaveColor()
		Draw()
		if Picker.Target then Picker.Target:Set(Color3.fromHSV(Picker.H, Picker.S, Picker.V), Picker.Alpha) end
	end

	function Picker.Sync()
		local Target = Picker.Target
		if not Target then return end
		local H, S, V = Target.Value:ToHSV()
		Picker.H, Picker.S, Picker.V, Picker.Alpha = H, S, V, Target.Alpha or 0
		AnimDropdown:Set(Target.Animation or "None", true)
		Draw()
	end

	SvHit.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		Picker.Dragging = true
		local function Update(Point: Vector2)
			local P, S = Sv.AbsolutePosition, Sv.AbsoluteSize
			Picker.S = GetPointerValue(Point.X, P.X, S.X)
			Picker.V = 1 - GetPointerValue(Point.Y, P.Y, S.Y)
			SaveColor()
		end
		Update(GetMousePos())
		StartDrag(function(Point: Vector2) Update(Point) end, function() Picker.Dragging = false end)
	end)
	HueHit.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		Picker.Dragging = true
		local function Update(Point: Vector2)
			local P, S = Hue.AbsolutePosition, Hue.AbsoluteSize
			Picker.H = GetPointerValue(Point.Y, P.Y, S.Y)
			SaveColor()
		end
		Update(GetMousePos())
		StartDrag(function(Point: Vector2) Update(Point) end, function() Picker.Dragging = false end)
	end)
	AlphaHit.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		Picker.Dragging = true
		local function Update(Point: Vector2)
			local P, S = AlphaBar.AbsolutePosition, AlphaBar.AbsoluteSize
			Picker.Alpha = GetPointerValue(Point.X, P.X, S.X)
			SaveColor()
		end
		Update(GetMousePos())
		StartDrag(function(Point: Vector2) Update(Point) end, function() Picker.Dragging = false end)
	end)

	self.Picker = Picker
	Picker.Sync()
end

function Window:CreateElementMenu()
	local Pad, Gap, RowHeight = Metrics.Pad, Metrics.Gap, Metrics.InputH
	local Width = 150
	local Frame, Body, Controls = self:CreatePopup(Width, Pad * 2 + RowHeight * 3 + Gap * 2)
	local Menu: any = { Frame = Frame, Fader = CreateGroupFader(Frame, Body, 16), Target = nil, Rows = {}, Width = Width }

	local function AddRow(Id: string, Icon: string, Text: string, Run: (any) -> ())
		local Button = Create("TextButton", { Radius = Metrics.Radius, Size = Dim2(1, -Pad * 2, 0, RowHeight - 2), Position = Offset(Pad + 1, Pad + 1), BackgroundTransparency = 0 }, Body)
		SetInteractive(Button, "Element")
		AddGradient(Button)
		table.insert(Controls, Button)
		CreateIcon(Button, Icon, 14, "Text", "Element", { Position = Offset(8, 5) })
		local Caption = CreateLabel(Button, { Text = Text, X = 28, RowH = RowHeight - 2, Right = 6, Truncate = Enum.TextTruncate.AtEnd })
		Button.MouseButton1Click:Connect(function()
			local Target = Menu.Target
			Window.ClosePopup(self)
			if Target then Run(Target) end
		end)
		Menu.Rows[Id] = { Button = Button, Caption = Caption }
	end
	AddRow("Reset", "reset", "Reset", function(Target: any) Target:Reset() end)
	AddRow("Favourite", "check", "Favourite", function(Target: any) self:Favourite(Target) end)
	AddRow("Copy", "file", "Copy Flag", function(Target: any)
		local Owner = Target.MirrorOf or Target
		if Owner.Flag and Support.SetClipboard then pcall(Support.SetClipboard, Owner.Flag) end
	end)
	self.ContextMenu = Menu
end

function Window:OpenElementMenu(Object: any, Point: Vector2): boolean
	local Menu = self.ContextMenu
	local Owner = Object.MirrorOf or Object
	local Entries = {}
	if Object.Reset then table.insert(Entries, "Reset") end
	if self.FavouritesOn and Owner.Flag and Owner.MenuSpec and Owner.MenuSpec.Method ~= "PlayerList" then table.insert(Entries, "Favourite") end
	if Owner.Flag and Support.SetClipboard then table.insert(Entries, "Copy") end
	if #Entries == 0 then return false end
	local Pad, Gap, RowHeight = Metrics.Pad, Metrics.Gap, Metrics.InputH
	Menu.Target = Object
	for _, Row in Menu.Rows do Row.Button.Visible = false end
	for Index, Id in Entries do
		local Row = Menu.Rows[Id]
		Row.Button.Position = Offset(Pad + 1, Pad + 1 + (Index - 1) * (RowHeight + Gap))
		Row.Button.Visible = true
	end
	SetText(Menu.Rows.Favourite.Caption, self:IsFavourite(Owner) and "Unfavourite" or "Favourite")
	Menu.Frame.Size = Offset(Menu.Width, Pad * 2 + #Entries * RowHeight + (#Entries - 1) * Gap)
	return self:OpenPopup(Menu, Object.Item.Frame, Point + Vec2(2, 2))
end

function Window:ShowMenuAt(Point: Vector2): boolean
	if not self.Visible or self.ActiveDialog or self.Search.Open or self.Listening or not self.CurrentTab then return false end
	if self.ActivePopup and PointInside(self.ActivePopup.Frame, Point, 6) then return false end
	local Dropdown = self.OpenDropdown
	if Dropdown and PointInside(Dropdown.Panel, Point) then return false end
	local Panel = self.ShownPanel
	local InPanel = Panel and PointInside(Panel.Frame, Point)
	local Found, Areas = nil, math.huge
	for Item, Object in self.MenuOwners do
		local Frame = Item.Frame
		if Item.Visible and Frame.Parent and PointInside(Frame, Point) and IsVisible(Frame) then
			local Usable
			if InPanel then
				Usable = Frame:IsDescendantOf(Panel.Frame)
			else
				Usable = Frame:IsDescendantOf(self.CurrentTab.Page) and not (Panel and Frame:IsDescendantOf(Panel.Frame))
				local Node = Frame.Parent
				while Usable and Node and Node ~= self.CurrentTab.Page do
					if Node:IsA("ScrollingFrame") and not PointInside(Node, Point) then Usable = false end
					Node = Node.Parent
				end
			end
			if Usable then
				local Size = Frame.AbsoluteSize
				local Area = Size.X * Size.Y
				if Area < Areas then
					Found, Areas = Object, Area
				end
			end
		end
	end
	if not Found then return false end
	if Dropdown then Dropdown:Toggle(false) end
	self:HideTip()
	return self:OpenElementMenu(Found, Point)
end

function Window:CreateSearch()
	local Width, Height = 420, 340
	local Overlay = Create("Frame", { Name = "Search", Size = Dim2(1, 0, 1, 0), Visible = false, ZIndex = 46 }, self.Host)
	local Scrim = Create("TextButton", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Size = Dim2(1, 0, 1, 0) }, Overlay)
	local Modal = Create("TextButton", { Bg = "Background", Size = Offset(Width, Height), Radius = Metrics.WindowRadius, Border = "Outline" }, Overlay)
	local Search: any = { Open = false, Overlay = Overlay, Modal = Modal, Results = {}, Selected = 1, Entries = {} }

	local Bar = Create("Frame", { Bg = "Element", Position = Offset(Metrics.Pad, Metrics.Pad), Size = Dim2(1, -Metrics.Pad * 2, 0, Metrics.InputH - 2), Radius = Metrics.Radius, Border = "Outline" }, Modal)
	AddGradient(Bar)
	local Box = Create("TextBox", { Fg = "Text", TextSize = 13, ClearTextOnFocus = false, BackgroundTransparency = 1, PlaceholderText = "Search features...", Position = Offset(9, 0), Size = Dim2(1, -18, 1, -1), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 3 }, Bar)
	Search.Box = Box
	local List = Create("ScrollingFrame", { Position = Offset(Metrics.Pad, Metrics.Pad + Metrics.InputH + Metrics.Pad), Size = Dim2(1, -Metrics.Pad * 2, 1, -(Metrics.Pad * 2 + Metrics.InputH + Metrics.Pad)), ScrollBarThickness = 0, CanvasSize = Offset(0, 0) }, Modal)
	Search.List = List
	local Empty = CreateLabel(List, { Fg = "InactiveText", Text = "No matches", TextSize = 13, X = 10, Y = 4, RowH = Metrics.ListRowH, Right = 8 })
	Search.Empty = Empty

	local function GetItems(): { any }
		local ListEntries = {}
		for _, Item in self.Index do
			if Item.Name and Item.Name ~= "" and Item.Section then
				local TabRef = Item.Section.Tab
				local Path = (TabRef and TabRef.Name or "") .. " / " .. tostring(Item.Section.Name or "")
				table.insert(ListEntries, { Item = Item, Name = tostring(Item.Name), Path = Path })
			end
		end
		return ListEntries
	end

	local function IsMatch(Entry: any, Query: string): boolean
		if Query == "" then return true end
		local Haystack = string.lower(Entry.Name .. " " .. Entry.Path)
		for Word in string.gmatch(Query, "%S+") do
			if not string.find(Haystack, Word, 1, true) then return false end
		end
		return true
	end

	function Search:Select(Index: number, FromKeyboard: boolean?)
		if #self.Entries == 0 then return end
		Index = math.clamp(Index, 1, #self.Entries)
		self.Selected = Index
		for RowIndex, Row in self.Results do
			local Selected = RowIndex == Index
			Row.Line.BackgroundTransparency = Selected and 0 or 1
			Row.Title.TextColor3 = Selected and Runtime.Current.Text or Runtime.Current.InactiveText
			Place(Row.Title, "Position", Offset(Selected and 28 or 16, Row.TitleY), FromKeyboard)
		end
		local Row = self.Results[Index]
		if Row then
			local Top, View = Row.Line.Position.Y.Offset, List.AbsoluteSize.Y / Runtime.Scale
			local At = List.CanvasPosition.Y / Runtime.Scale
			if Top < At then
				List.CanvasPosition = Vec2(0, math.max(Top - 2, 0) * Runtime.Scale)
			elseif Top + Metrics.ListRowH > At + View then
				List.CanvasPosition = Vec2(0, (Top + Metrics.ListRowH - View + 2) * Runtime.Scale)
			end
		end
	end

	function Search:Sync()
		for _, Row in self.Results do Row.Line:Destroy() end
		self.Results = {}
		local Query = string.lower(Box.Text)
		local MatchSearch = {}
		for _, Entry in GetItems() do
			if IsMatch(Entry, Query) then table.insert(MatchSearch, Entry) end
		end
		table.sort(MatchSearch, function(A: any, B: any)
			local AX, BX = string.lower(A.Name), string.lower(B.Name)
			if AX ~= BX then return AX < BX end
			return A.Path < B.Path
		end)
		local Limit = math.min(#MatchSearch, 80)
		for Index = 1, Limit do
			local Entry = MatchSearch[Index]
			local Line = Create("TextButton", {
				Bg = "HoveredElement", BackgroundTransparency = 1, Position = Offset(0, (Index - 1) * Metrics.ListRowH + 2),
				Size = Dim2(1, -4, 0, Metrics.ListRowH), Radius = Metrics.SmallRadius,
			}, List)
			Runtime.NoFade[Line] = true
			local Title = CreateLabel(Line, { Text = Entry.Name, X = 16, TextSize = 13, RowH = Metrics.ListRowH, Right = 8, Truncate = Enum.TextTruncate.AtEnd })
			local Path = CreateLabel(Line, { Text = Entry.Path, X = 16, TextSize = 11, RowH = Metrics.ListRowH, Right = 8, Truncate = Enum.TextTruncate.AtEnd, Fg = "InactiveText", TextXAlignment = Enum.TextXAlignment.Right })
			Line.MouseButton1Click:Connect(function()
				self:PickSearch(Entry)
			end)
			table.insert(self.Results, { Line = Line, Title = Title, Path = Path, Entry = Entry, TitleY = Title.Position.Y.Offset })
		end
		List.CanvasSize = Offset(0, 4 + Limit * Metrics.ListRowH)
		Empty.Visible = Limit == 0
		Search.Entries = MatchSearch
		Search.Selected = 1
		if Limit > 0 then Search:Select(1, false) end
	end

	Box:GetPropertyChangedSignal("Text"):Connect(function() Search:Sync() end)
	Scrim.MouseButton1Click:Connect(function() self:CloseSearch() end)
	self.Search = Search
end

function Window:PickSearch(Entry: any)
	self:CloseSearch()
	local Item = Entry.Item
	local TabRef = Item.Section.Tab
	if TabRef and self.Tabs[table.find(self.Tabs, TabRef)] then self:SelectTab(TabRef) end
	if Item.Section.IsPanel then
		self:OpenSettings(Item.Section)
	else
		local ColumnRef = Item.Section.Column
		if ColumnRef then
			local Y = Item.Section.Y + (Item.Y or 0)
			ColumnRef:ScrollTo(math.max(0, Y - 40))
		end
	end
end

function Window:OpenSearch()
	if self.Search.Open then return end
	self.Search.Open = true
	self:ClosePopups()
	self:HideTip()
	self.Search.Overlay.Visible = true
	self.Search.Modal.Position = self:GetModalPos(10)
	self.Search.Box.Text = ""
	self.Search:Sync()
	Animate(self.Search.Modal, "Position", self:GetModalPos(0), "Settle")
	self.Search.Box:CaptureFocus()
end

function Window:CloseSearch()
	if not self.Search.Open then return end
	self.Search.Open = false
	self.Search.Box:ReleaseFocus()
	self.Search.Overlay.Visible = false
end

function Window:SetVisible(Visible: boolean)
	if self.Visible == Visible then return end
	self.Visible = Visible
	self:ClosePopups()
	self:HideTip()
	if not Visible then self:CloseSearch() end
	self.ModalButton.Visible = Visible
	if Visible then
		self.Fader:Show()
	else
		self.Fader:Hide()
	end
	local FrameLoop = self.FrameLoop
	if FrameLoop then
		if Visible then
			Runtime.Jobs[FrameLoop] = true
			RenderLoop()
		else
			local Animated = false
			for _, Color in self.Colors do
				if Color.Animation == "Rainbow" or Color.Animation == "Pulse" then Animated = true break end
			end
			if not Animated then Runtime.Jobs[FrameLoop] = nil end
		end
	end
end

function Window:SetLogo(Logo: any, Tint: boolean?)
	self.Logo, self.TintLogo = Logo, Tint == true
	for _, Spot in self.LogoSpots do
		local Old = Spot.Icon
		Spot.Icon = CreateLogo(self, Spot.Parent, Spot.Size, Spot.Position)
		Old.Root:Destroy()
	end
end

function Window:SetDPIScale(Percent: number): number
	local Previous = Runtime.Scale
	local Scale = math.clamp(Percent / 100, 0.5, 2)
	Runtime.Scale = Scale
	self.ScaleUI.Scale = Scale
	self.Host.Size = Dim2(1 / Scale, 0, 1 / Scale, 0)
	self:ClosePopups()
	for _, TabRef in self.Tabs do
		for _, ColumnRef in TabRef.Columns do
			local Y = ColumnRef.Scroll.CanvasPosition.Y / Previous
			ColumnRef.Target = math.clamp(Y, 0, math.max(0, ColumnRef.ContentH - (self.Height - Metrics.Pad * 2)))
			Snap(ColumnRef.Scroll, "CanvasPosition", Vec2(0, ColumnRef.Target * Scale))
		end
	end
	for _, Job in self.ResizeJobs do Job() end
	self:UpdateOverlays()
	if self.WatermarkLayout then self.WatermarkLayout() end
	return Scale * 100
end

function Window:GetDPIScale(): number
	return Runtime.Scale * 100
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:ClampPos(Target: GuiObject, X: number, Y: number): UDim2
	local Screen, Size, Anchor = self.Screen.AbsoluteSize / Runtime.Scale, Target.AbsoluteSize / Runtime.Scale, Target.AnchorPoint
	local Keep = math.min(60, Size.X)
	local Left = math.clamp(X - Anchor.X * Size.X, Keep - Size.X, math.max(Keep - Size.X, Screen.X - Keep))
	local Top = math.clamp(Y - Anchor.Y * Size.Y, 0, math.max(0, Screen.Y - 30))
	return Offset(ToPixel(Left + Anchor.X * Size.X), ToPixel(Top + Anchor.Y * Size.Y))
end

function Window:GetModalPos(OffsetY: number): UDim2
	return Offset(Floor((self.Width - 420) / 2), Floor((self.Height - 340) / 2) + OffsetY)
end

local function ClampEven(Value: number, Minimum: number, Maximum: number): number
	local ClampPos = math.clamp(Floor(Value), Minimum, math.max(Minimum, Maximum))
	return ClampPos - ClampPos % 2
end

function Window:GetMinHeight(): number
	local Needed = math.ceil(self.SidebarY + Metrics.TabH / 2 + Metrics.Gap + Metrics.SearchH + Metrics.Pad + Metrics.WindowInset * 2)
	return ClampEven(math.max(self.MinSize.Y, Needed + Needed % 2), 0, math.huge)
end

function Window:UpdateSize(Width: number, Height: number)
	self.Width, self.Height = Width, Height
	self.ColumnW = (Width - Metrics.ContentX - Metrics.Pad * 3) / 2
	self.Holder.Size = Offset(Width, Height)
	for _, TabRef in self.Tabs do
		for Index, ColumnRef in TabRef.Columns do
			local X = Metrics.Pad + (Index - 1) * (self.ColumnW + Metrics.Pad)
			ColumnRef.Scroll.Position = Offset(X, 0)
			ColumnRef.Scroll.Size = Dim2(0, self.ColumnW, 1, 0)
			ColumnRef.FadeTop.Position, ColumnRef.FadeTop.Size = Offset(X, 0), Offset(self.ColumnW, 14)
			ColumnRef.FadeBottom.Position, ColumnRef.FadeBottom.Size = Dim2(0, X, 1, -14), Offset(self.ColumnW, 14)
			ColumnRef:ClampScroll()
			if ColumnRef.Scroll.CanvasPosition.Y > ColumnRef.Target * Runtime.Scale then
				Snap(ColumnRef.Scroll, "CanvasPosition", Vec2(0, ColumnRef.Target * Runtime.Scale))
			end
		end
	end
	for _, Job in self.ResizeJobs do Job() end
	if self.Search and not self.Search.Open then self.Search.Modal.Position = self:GetModalPos(0) end
end

function Window:SetSize(Width: number, Height: number)
	Width = ClampEven(Width, self.MinSize.X, math.huge)
	Height = ClampEven(Height, self:GetMinHeight(), math.huge)
	local Position = self.Holder.Position
	Snap(self.Holder, "Position", Offset(Position.X.Offset + (Width - self.Width) / 2, Position.Y.Offset + (Height - self.Height) / 2))
	self.Moved[self.Holder] = true
	self:UpdateSize(Width, Height)
end

function Window:StartResize(AxisX: number, AxisY: number, OnEnd: (() -> ())?)
	if self.Search.Open then return end
	self:ClosePopups()
	local Start, StartWidth, StartHeight = GetMousePos(), self.Width, self.Height
	local GetMinHeight = self:GetMinHeight()
	local Position = self.Holder.Position
	local Left, Top = Position.X.Offset - StartWidth / 2, Position.Y.Offset - StartHeight / 2
	StartDrag(function(Point: Vector2)
		local Delta, Screen = (Point - Start) / Runtime.Scale, self.Screen.AbsoluteSize / Runtime.Scale
		local Width = AxisX == 1 and ClampEven(StartWidth + Delta.X, self.MinSize.X, Screen.X - Left - 4) or StartWidth
		local Height = AxisY == 1 and ClampEven(StartHeight + Delta.Y, GetMinHeight, Screen.Y - Top - 4) or StartHeight
		if Width == self.Width and Height == self.Height then return end
		self.Moved[self.Holder] = true
		Snap(self.Holder, "Position", Offset(Left + Width / 2, Top + Height / 2))
		self:UpdateSize(Width, Height)
	end, OnEnd)
end

function Window:CreateResizeHandles()
	local Hovering, Resizing = 0, false
	local Color = function()
		return (Hovering > 0 or Resizing) and Runtime.Current.InactiveText or Runtime.Current.Outline
	end
	local Grip = CreateIcon(self.Root, "rbxassetid://110003049542328", 12, Color, "Tab", { AnchorPoint = Vec2(1, 1), Position = Dim2(1, -2, 1, -2), ZIndex = 15 })
	Grip.Image.ImageRectOffset, Grip.Image.ImageRectSize, Grip.Image.Rotation = Vec2(350, 575), Vec2(24, 24), 180
	local function Handle(Name: string, Position: UDim2, Size: UDim2, Anchor: Vector2, AxisX: number, AxisY: number)
		local Button = Create("TextButton", { Name = Name, AnchorPoint = Anchor, Position = Position, Size = Size, ZIndex = 16 }, self.Root)
		CanHover(Button, function()
			Hovering += 1
			Grip.Update()
		end, function()
			Hovering -= 1
			Grip.Update()
		end)
		Button.MouseButton1Down:Connect(function()
			Resizing, self.Resizing = true, true
			Grip.Update()
			self:StartResize(AxisX, AxisY, function()
				Resizing, self.Resizing = false, false
				Grip.Update()
			end)
		end)
		table.insert(self.ResizeHandles, Button)
	end
	Handle("ResizeRight", Dim2(1, 3, 0, 12), Dim2(0, 6, 1, -30), Vec2(1, 0), 1, 0)
	Handle("ResizeBottom", Dim2(0, 12, 1, 3), Dim2(1, -30, 0, 6), Vec2(0, 1), 0, 1)
	Handle("ResizeCorner", Dim2(1, 3, 1, 3), Offset(18, 18), Vec2(1, 1), 1, 1)
end

function Window:IsDragging(): boolean
	return Runtime.DragDepth > 0
end

function Window:SetShadows(Enabled: boolean)
	self.ShadowsOff = not Enabled
	for Shadow, Parent in Runtime.ShadowParents do
		Shadow.Parent = Enabled and Parent or nil
	end
end

function Window:SetDraggable(Handle: GuiObject, Target: GuiObject, Allowed: ((Vector2) -> boolean)?)
	Handle.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		local Start, Origin = GetMousePos(), Target.Position
		if Allowed and not Allowed(Start) then return end
		StartDrag(function(Point: Vector2)
			local Delta = (Point - Start) / Runtime.Scale
			if Delta.Magnitude < 1 and not self.Moved[Target] then return end
			self.Moved[Target] = true
			Animate(Target, "Position", self:ClampPos(Target, Origin.X.Offset + Delta.X, Origin.Y.Offset + Delta.Y), "Follow")
		end)
	end)
end

function Window:IsOverControl(Point: Vector2): boolean
	if self.Search.Open then return true end
	if self.OpenDropdown and PointInside(self.OpenDropdown.Panel, Point) then return true end
	if self.ActivePopup and PointInside(self.ActivePopup.Frame, Point) then return true end
	if self.ShownPanel and PointInside(self.ShownPanel.Frame, Point) then return true end
	if PointInside(self.SearchButton, Point) then return true end
	for _, Handle in self.ResizeHandles do
		if PointInside(Handle, Point) then return true end
	end
	for _, TabRef in self.Tabs do
		if PointInside(TabRef.Button, Point) then return true end
	end
	if self.CurrentTab then
		for _, ColumnRef in self.CurrentTab.Columns do
			if PointInside(ColumnRef.Scroll, Point) then
				for _, SectionRef in ColumnRef.Sections do
					if PointInside(SectionRef.Root, Point) then return true end
				end
			end
		end
	end
	return false
end

local ConfigMemory = {}
local function GetConfigPath(Name: string): string
	return "Immortal Project/" .. Name .. ".json"
end

local function SaveValue(Object: any): any
	local Value = Object.Value
	if Object.Swatch then
		Value = { Color = Object.Value:ToHex(), Alpha = Object.Alpha }
	elseif Object.Chip then
		Value = { Key = Object.Key and Object.Key.Name or false, Mode = Object.Mode }
	elseif Object.Multi then
		local List = {}
		for Option, Enabled in Object.Value do
			if Enabled then table.insert(List, Option) end
		end
		Value = List
	end
	return Value
end

local function LoadValue(Object: any, Value: any)
	if Object.Swatch then
		Object:Set(Color3.fromHex(Value.Color), Value.Alpha)
	elseif Object.Chip then
		Object.Mode = Value.Mode or Object.Mode
		local Key = nil
		if Value.Key then
			Key = string.find(Value.Key, "MouseButton", 1, true) and Enum.UserInputType[Value.Key] or Enum.KeyCode[Value.Key]
		end
		Object:Set(Key)
	else
		Object:Set(Value)
	end
end

function Window:Serialize(): string
	local Data = {}
	for Flag, Value in self.UnclaimedValues do Data[Flag] = Value end
	for Flag, Object in self.Flags do
		local Value = SaveValue(Object)
		if Value ~= nil then Data[Flag] = Value end
	end
	return HttpService:JSONEncode(Data)
end

function Window:Deserialize(Json: string): boolean
	local Ok, Data = pcall(function() return HttpService:JSONDecode(Json) end)
	if not Ok or type(Data) ~= "table" then return false end
	for Flag, Value in Data do
		local Object = self.Flags[Flag]
		if Object then
			LoadValue(Object, Value)
		else
			self.UnclaimedValues[Flag] = Value
		end
	end
	return true
end

function Window:GetFlag(Flag: string): any
	return self.Flags[Flag]
end

function Window:OnFlag(Flag: string, Fn: (() -> any), FireNow: boolean?): any
	local Object = self.Flags[Flag]
	if Object and Object.OnChanged then return Object:OnChanged(Fn, FireNow) end
	self.PendingFlags = self.PendingFlags or {}
	local Queue = self.PendingFlags[Flag]
	if not Queue then
		Queue = {}
		self.PendingFlags[Flag] = Queue
	end
	return CreateListener(Queue, Fn, FireNow)
end

function Window:ListConfigs(): { string }
	local Names = {}
	local Files
	if Support.ListFiles and Support.IsFolder then
		local Ok, List = pcall(function()
			if Support.IsFolder("Immortal Project") then return Support.ListFiles("Immortal Project") end
		end)
		if Ok then Files = List end
	end
	if type(Files) == "table" then
		for _, Path in Files do
			local Name = string.match(Path, "([^/\\]+)%.json$")
			if Name and Name ~= "favourites" and Name ~= "plugins" then table.insert(Names, Name) end
		end
	else
		for Name in ConfigMemory do table.insert(Names, Name) end
	end
	table.sort(Names)
	return Names
end

function Window:SaveConfig(Name: string): boolean
	local Json = self:Serialize()
	if Support.WriteFile then return Support.WriteText(GetConfigPath(Name), Json) end
	ConfigMemory[Name] = Json
	return true
end

function Window:LoadConfig(Name: string): boolean
	local Json = Support.ReadText(GetConfigPath(Name)) or ConfigMemory[Name]
	if Json then return self:Deserialize(Json) end
	return false
end

function Window:DeleteConfig(Name: string)
	Support.DeletePath(GetConfigPath(Name))
	ConfigMemory[Name] = nil
end

local AutoloadPath = "Immortal Project/autoload.txt"
local AutoloadMemory: string? = nil

local function ReadAuto(): string?
	if Support.ReadFile and Support.IsFile then return Support.ReadText(AutoloadPath) end
	return AutoloadMemory
end

local function WriteAuto(Name: string?)
	if not Support.WriteFile then
		AutoloadMemory = Name
	elseif Name then
		Support.WriteText(AutoloadPath, Name)
	else
		Support.DeletePath(AutoloadPath)
	end
end

local FavouritesStore = { Path = "Immortal Project/favourites.json", Memory = {} }

function FavouritesStore.Read(): { string }
	if Support.ReadFile and Support.IsFile then
		local Text = Support.ReadText(FavouritesStore.Path)
		if not Text then return {} end
		local Ok, Data = pcall(function() return HttpService:JSONDecode(Text) end)
		local List = {}
		if Ok and type(Data) == "table" then
			for _, Flag in Data do
				if type(Flag) == "string" then table.insert(List, Flag) end
			end
		end
		return List
	end
	return table.clone(FavouritesStore.Memory)
end

function FavouritesStore.Write(List: { string })
	if not Support.WriteFile then
		FavouritesStore.Memory = table.clone(List)
		return
	end
	Support.WriteText(FavouritesStore.Path, HttpService:JSONEncode(List))
end

local function CloneValue(Value: any): any
	if type(Value) == "table" then return table.clone(Value) end
	return Value
end

local function GetState(Object: any): any
	if Object.Swatch then return { Value = Object.Value, Alpha = Object.Alpha } end
	if Object.Chip then return { Key = Object.Key, Mode = Object.Mode } end
	return { Value = CloneValue(Object.Value) }
end

local function SetState(Object: any, State: any, Silent: boolean?)
	if Object.Swatch then
		Object:Set(State.Value, State.Alpha, Silent)
	elseif Object.Chip then
		Object.Mode = State.Mode
		Object:Set(State.Key)
	else
		Object:Set(CloneValue(State.Value), Silent)
	end
end

local MenuKinds = {
	Toggle = true, Keybind = true, Colorpicker = true, Slider = true, RangeSlider = true, Dropdown = true,
	PlayerDropdown = true, Chips = true, Button = true, Textbox = true, Listbox = true, Segmented = true,
	Number = true, PlayerList = true,
}

function Section:RemoveItem(Item: any)
	local Win = self.Window
	local At = table.find(self.Items, Item)
	if At then table.remove(self.Items, At) end
	At = table.find(Win.Index, Item)
	if At then table.remove(Win.Index, At) end
	Win.FlagOwners[Item], Win.MenuOwners[Item] = nil, nil
	Item.Frame:Destroy()
	self:Layout(false)
end

function Section:DestroySection()
	local Win, ColumnRef = self.Window, self.Column
	local At = table.find(ColumnRef.Sections, self)
	if At then table.remove(ColumnRef.Sections, At) end
	At = table.find(Win.Sections, self)
	if At then table.remove(Win.Sections, At) end
	self.Root:Destroy()
	ColumnRef:Layout(true)
end

function Window:RegisterElement(MethodName: string, SectionRef: any, Options: any, Object: any)
	if not MenuKinds[MethodName] then return end
	local Item = Object.Item
	self.MenuOwners[Item] = Object
	Object.MenuSpec = { Method = MethodName, Section = SectionRef, Options = Options }
	if type(Object.Set) ~= "function" then return end
	Object.ResetTo = GetState(Object)
	if Object.Color then Object.Color.ResetTo = GetState(Object.Color) end
	if Object.Keybind then Object.Keybind.ResetTo = GetState(Object.Keybind) end
	function Object:Reset()
		SetState(Object, Object.ResetTo)
		if Object.Color then SetState(Object.Color, Object.Color.ResetTo) end
		if Object.Keybind then SetState(Object.Keybind, Object.Keybind.ResetTo) end
	end
	local Flag = Object.Flag
	if Flag and self.FavouritesOn and not self.FavMirrors[Flag] and table.find(self.Favourites, Flag) then
		table.insert(self.FavQueue, Object)
		if #self.FavQueue == 1 then
			task.defer(function()
				local Queue = self.FavQueue
				self.FavQueue = {}
				if self.Screen.Parent == nil then return end
				table.sort(Queue, function(A: any, B: any)
					return table.find(self.Favourites, A.Flag) < table.find(self.Favourites, B.Flag)
				end)
				for _, Queued in Queue do
					self:MirrorItem(Queued)
				end
			end)
		end
	end
end

function Window:MirrorItem(Object: any)
	local Spec, Flag = Object.MenuSpec, Object.Flag
	if not (Spec and Flag and self.FavouritesOn) or self.FavMirrors[Flag] then return end
	local Source = Spec.Section
	local Title = Source.Tab.Name .. " / " .. Source.Name
	local TabRef = self.FavTab
	if not TabRef then
		TabRef = self:Tab({ Name = "Favourites", Icon = "layout" })
		self.FavTab = TabRef
	end
	local Group = self.FavGroups[Title]
	if not Group then
		local Side = #TabRef.Columns[1].Sections <= #TabRef.Columns[2].Sections and 1 or 2
		Group = { Section = TabRef:Section({ Name = Title, Side = Side, NoSave = true }), Count = 0, Title = Title }
		self.FavGroups[Title] = Group
	end

	local Busy = false
	local Mirror
	local function Push()
		if Busy or not Mirror then return end
		Busy = true
		SetState(Mirror, GetState(Object), true)
		Busy = false
	end
	local function Pull()
		if Busy or not Mirror then return end
		Busy = true
		SetState(Object, GetState(Mirror))
		Busy = false
	end

	local Settings = table.clone(Spec.Options)
	Settings.NoSave, Settings.Flag, Settings.DependsOn, Settings.DependsValue = true, nil, nil, nil
	Settings.Settings, Settings.Color, Settings.ColorCallback, Settings.Keybind, Settings.Callback = nil, nil, nil, nil, Pull
	if type(Settings.Options) == "table" then Settings.Options = table.clone(Object.Options or Settings.Options) end
	if Spec.Method == "Keybind" then Settings.Callback = nil end
	local MethodName = Spec.Method == "PlayerDropdown" and "Dropdown" or Spec.Method
	local Before = #self.ResizeJobs
	Mirror = Group.Section[MethodName](Group.Section, Settings)
	local Jobs = {}
	for Index = Before + 1, #self.ResizeJobs do table.insert(Jobs, self.ResizeJobs[Index]) end
	for Index = #self.Index, 1, -1 do
		if self.Index[Index].Section == Group.Section then table.remove(self.Index, Index) end
	end
	Group.Count += 1
	Mirror.MirrorOf = Object
	function Mirror:Reset() Object:Reset() end
	if Mirror.Chip then Mirror.OnKeyChanged = Pull end

	local Previous = { Set = rawget(Object, "Set"), Callback = Object.Callback, OnKeyChanged = Object.OnKeyChanged, SetOptions = rawget(Object, "SetOptions") }
	Object.Set = function(Self: any, ...: any)
		local Result = Previous.Set(Self, ...)
		Push()
		return Result
	end
	Object.Callback = function(...: any)
		Push()
		if Previous.Callback then Previous.Callback(...) end
	end
	if Object.Chip then
		Object.OnKeyChanged = function()
			if Previous.OnKeyChanged then Previous.OnKeyChanged() end
			Push()
		end
	end
	if Previous.SetOptions and Mirror.SetOptions then
		Object.SetOptions = function(Self: any, List: any)
			Previous.SetOptions(Self, List)
			Mirror:SetOptions(table.clone(List or {}))
			Push()
		end
	end
	Object.Mirror = Mirror
	self.FavMirrors[Flag] = { Object = Object, Mirror = Mirror, Group = Group, Previous = Previous, Jobs = Jobs }
	Push()
end

function Window:UnmirrorItem(Flag: string)
	local Record = self.FavMirrors[Flag]
	if not Record then return end
	self.FavMirrors[Flag] = nil
	local Object, Mirror, Group, Previous = Record.Object, Record.Mirror, Record.Group, Record.Previous
	Object.Set, Object.Callback, Object.OnKeyChanged, Object.SetOptions = Previous.Set, Previous.Callback, Previous.OnKeyChanged, Previous.SetOptions
	Object.Mirror = nil
	local Item = Mirror.Item
	if self.OpenDropdown == Mirror then Mirror:Toggle(false) end
	local Popup = self.ActivePopup
	if Popup and Popup.Anchor and Popup.Anchor:IsDescendantOf(Item.Frame) then self:ClosePopup() end
	if self.Listening == Mirror then self.Listening = nil end
	for _, List in { self.Binds, self.Colors } do
		local At = table.find(List, Mirror)
		if At then table.remove(List, At) end
	end
	for _, Pill in Mirror.Pills or {} do self.FlagOwners[Pill.Entry] = nil end
	if typeof(Mirror.Panel) == "Instance" then Mirror.Panel:Destroy() end
	for _, Job in Record.Jobs do
		local At = table.find(self.ResizeJobs, Job)
		if At then table.remove(self.ResizeJobs, At) end
	end
	Group.Section:RemoveItem(Item)
	Group.Count -= 1
	if Group.Count <= 0 then
		Group.Section:DestroySection()
		self.FavGroups[Group.Title] = nil
	end
end

function Window:Favourite(Element: any, State: boolean?): boolean
	if type(Element) == "string" then Element = self.Flags[Element] end
	if type(Element) ~= "table" then return false end
	Element = Element.MirrorOf or Element
	local Flag = Element.Flag
	if not Flag or not self.FavouritesOn or not Element.MenuSpec or Element.MenuSpec.Method == "PlayerList" then return false end
	local AtFlag = table.find(self.Favourites, Flag)
	if State == nil then State = AtFlag == nil end
	if State and not AtFlag then
		table.insert(self.Favourites, Flag)
		self:MirrorItem(Element)
		FavouritesStore.Write(self.Favourites)
	elseif not State and AtFlag then
		table.remove(self.Favourites, AtFlag)
		self:UnmirrorItem(Flag)
		FavouritesStore.Write(self.Favourites)
	end
	return State == true
end

function Window:IsFavourite(Element: any): boolean
	if type(Element) == "string" then Element = self.Flags[Element] end
	Element = type(Element) == "table" and (Element.MirrorOf or Element) or nil
	return Element ~= nil and Element.Flag ~= nil and table.find(self.Favourites, Element.Flag) ~= nil
end

local PluginFolder = "Immortal Project/Plugins"
local PluginCategory = "Plugins"
local PluginStore = { Path = "Immortal Project/plugins.json", Memory = {} }

function PluginStore.Read(): { [string]: boolean }
	if Support.ReadFile and Support.IsFile then
		local Text = Support.ReadText(PluginStore.Path)
		if not Text then return {} end
		local Ok, Data = pcall(function() return HttpService:JSONDecode(Text) end)
		local Off = {}
		if Ok and type(Data) == "table" and type(Data.Disabled) == "table" then
			for _, Name in Data.Disabled do
				if type(Name) == "string" then Off[Name] = true end
			end
		end
		return Off
	end
	return table.clone(PluginStore.Memory)
end

function PluginStore.Write(Off: { [string]: boolean })
	if not Support.WriteFile then
		PluginStore.Memory = table.clone(Off)
		return
	end
	local List = {}
	for Name in Off do table.insert(List, Name) end
	table.sort(List)
	Support.WriteText(PluginStore.Path, HttpService:JSONEncode({ Disabled = List }))
end

local PluginWindowMethods = {
	Notify = true, Dialog = true, GetFlag = true, OnFlag = true, SelectTab = true, SetVisible = true,
	SaveConfig = true, LoadConfig = true, ListConfigs = true,
}

local function GetPluginName(Path: string): string?
	return string.match(Path, "([^/\\]+)%.luau?$")
end

function Window:ScanPlugins()
	local Found, Seen = {}, {}
	local function Add(Name: string, Fields: { [string]: any })
		if Seen[Name] then return end
		Seen[Name] = true
		local Plugin = self.PluginByName[Name] or { Name = Name, Loaded = false, Cleanup = {} }
		Plugin.Source, Plugin.Path = Fields.Source, Fields.Path
		self.PluginByName[Name] = Plugin
		table.insert(Found, Plugin)
	end
	for Name, Source in self.PluginSources do
		if type(Name) == "string" then Add(Name, { Source = Source }) end
	end
	if self.PluginFolderOn and Support.ListFiles and Support.IsFolder then
		Support.CreateFolder("Immortal Project")
		Support.CreateFolder(PluginFolder)
		local Ok, Paths = pcall(Support.ListFiles, PluginFolder)
		if Ok and type(Paths) == "table" then
			for _, Path in Paths do
				local Name = GetPluginName(Path)
				if Name then Add(Name, { Path = Path }) end
			end
		end
	end
	table.sort(Found, function(A: any, B: any) return string.lower(A.Name) < string.lower(B.Name) end)
	for Name, Plugin in self.PluginByName do
		if not Seen[Name] then
			self:UnloadPlugin(Name)
			self.PluginByName[Name] = nil
		end
	end
	self.Plugins = Found
end

local function Cleanup(Plugin: any)
	local Jobs = Plugin.Cleanup
	Plugin.Cleanup = {}
	for Index = #Jobs, 1, -1 do
		local Job = Jobs[Index]
		pcall(function()
			if type(Job) == "function" then
				Job()
			elseif type(Job) == "thread" then
				task.cancel(Job)
			else
				Job:Disconnect()
			end
		end)
	end
end

function Window:PluginContext(Plugin: any): any
	local Win = self
	local Context: any = { Name = Plugin.Name, Path = Plugin.Path }
	Context.Window = setmetatable({}, {
		__index = function(_, Key: string)
			if Key == "Flags" then return Win.Flags end
			if PluginWindowMethods[Key] then
				return function(_, ...: any) return Win[Key](Win, ...) end
			end
			return nil
		end,
		__newindex = function() error("Plugin.Window is read-only", 2) end,
	})
	function Context:Tab(Options: { [string]: any }?)
		if Plugin.Tab then return Plugin.Tab end
		Options = table.clone(Options or {})
		Options.Name = Options.Name or Plugin.Name
		Options.Category = PluginCategory
		local Last = Win.LastCategory
		local TabRef = Win:Tab(Options)
		Win.LastCategory = Last
		TabRef.Plugin = Plugin
		Plugin.Tab = TabRef
		return TabRef
	end
	function Context:Connect(Signal: RBXScriptSignal, Fn: (...any) -> ...any): RBXScriptConnection
		local Connection = Signal:Connect(Fn)
		table.insert(Plugin.Cleanup, Connection)
		return Connection
	end
	function Context:Spawn(Fn: (...any) -> ...any, ...: any): thread
		local Thread = task.spawn(Fn, ...)
		table.insert(Plugin.Cleanup, Thread)
		return Thread
	end
	function Context:OnUnload(Fn: () -> ())
		table.insert(Plugin.Cleanup, Fn)
	end
	function Context:IsLoaded(): boolean
		return Plugin.Loaded and Plugin.Context == Context
	end
	return Context
end

function Window:PluginStatus(Plugin: any)
	local Row = self.PluginRows and self.PluginRows[Plugin.Name]
	if not Row then return end
	local Text
	if Plugin.Error then
		Text = "Error: " .. Plugin.Error
	elseif Plugin.Loaded then
		Text = Plugin.Tab and ("Loaded, in the %s tab"):format(Plugin.Tab.Name) or "Loaded, no tab"
	else
		Text = "Off"
	end
	Row.Toggle:Set(Plugin.Loaded or (Plugin.Error ~= nil and not self.PluginsOff[Plugin.Name]), true)
	Row.Toggle:SetDescription(Text)
end

function Window:LoadPlugin(Name: string): (boolean, string?)
	local Plugin = self.PluginByName[Name]
	if not Plugin then return false, "no plugin named " .. tostring(Name) end
	if Plugin.Loaded then return true end
	local Chunk: any, Err: string? = nil, nil
	if type(Plugin.Source) == "function" then
		Chunk = Plugin.Source
	else
		local Text = Plugin.Source
		if Plugin.Path then
			if not Support.ReadFile then
				Err = "this executor has no readfile"
			else
				local Ok, Result = pcall(Support.ReadFile, Plugin.Path)
				if Ok then Text = Result else Err = tostring(Result) end
			end
		end
		if Text and not Err then
			if not Support.LoadString then
				Err = "this executor has no loadstring"
			else
				Chunk, Err = Support.LoadString(Text, "=" .. Name)
			end
		end
	end
	if Chunk then
		local Context = self:PluginContext(Plugin)
		Plugin.Loaded, Plugin.Context, Plugin.Error = true, Context, nil
		local ResizeMark, ConnectionMark = #self.ResizeJobs, #self.Connections
		local Ok, Result = pcall(Chunk, Context)
		if Ok and type(Result) == "function" then Ok, Result = pcall(Result, Context) end
		Plugin.ResizeJobs = table.move(self.ResizeJobs, ResizeMark + 1, #self.ResizeJobs, 1, {})
		Plugin.Connections = table.move(self.Connections, ConnectionMark + 1, #self.Connections, 1, {})
		if Ok then
			for Flag, Object in self.Flags do
				local Value = self.UnclaimedValues[Flag]
				if Value ~= nil and Plugin.Tab and self:IsOwnedByTab(Object, Plugin.Tab) then
					self.UnclaimedValues[Flag] = nil
					LoadValue(Object, Value)
				end
			end
			self:PluginStatus(Plugin)
			return true
		end
		Err = Result
		self:UnloadPlugin(Name)
	end
	Plugin.Error = tostring(Err)
	self:Notify({ Text = ('Plugin "%s" failed to load.'):format(Name), Icon = "cube" })
	self:PluginStatus(Plugin)
	return false, Plugin.Error
end

function Window:UnloadPlugin(Name: string)
	local Plugin = self.PluginByName[Name]
	if not Plugin or not Plugin.Loaded then return end
	Plugin.Loaded, Plugin.Context = false, nil
	Cleanup(Plugin)
	for _, Connection in Plugin.Connections or {} do
		Connection:Disconnect()
		local At = table.find(self.Connections, Connection)
		if At then table.remove(self.Connections, At) end
	end
	for _, Job in Plugin.ResizeJobs or {} do
		local At = table.find(self.ResizeJobs, Job)
		if At then table.remove(self.ResizeJobs, At) end
	end
	Plugin.Connections, Plugin.ResizeJobs = nil, nil
	if Plugin.Tab then
		self:RemoveTab(Plugin.Tab)
		Plugin.Tab = nil
	end
	self:PluginStatus(Plugin)
end

function Window:SetPluginEnabled(Name: string, Enabled: boolean): any
	if not self.PluginByName[Name] then return false end
	self.PluginsOff[Name] = (not Enabled) or nil
	PluginStore.Write(self.PluginsOff)
	if Enabled then return self:LoadPlugin(Name) end
	self.PluginByName[Name].Error = nil
	self:UnloadPlugin(Name)
	return true
end

function Window:ReloadPlugins()
	for _, Plugin in self.Plugins do self:UnloadPlugin(Plugin.Name) end
	self:ScanPlugins()
	self:UpdatePluginRows()
	for _, Plugin in self.Plugins do
		Plugin.Error = nil
		if not self.PluginsOff[Plugin.Name] then self:LoadPlugin(Plugin.Name) end
	end
	for _, Plugin in self.Plugins do self:PluginStatus(Plugin) end
end

function Window:IsOwnedByTab(Value: any, TabRef: any): boolean
	if type(Value) ~= "table" then return false end
	local Page = TabRef.Page
	for _, Key in { "Frame", "Swatch", "Chip", "Root", "Scroll" } do
		local Inst = rawget(Value, Key)
		if typeof(Inst) == "Instance" and Inst:IsDescendantOf(Page) then return true end
	end
	local Item = rawget(Value, "Item")
	return type(Item) == "table" and Item ~= Value and self:IsOwnedByTab(Item, TabRef)
end

function Window:RemoveTab(TabRef: any)
	local function Owned(Value: any): boolean
		return self:IsOwnedByTab(Value, TabRef)
	end
	local function ClearList(List: any)
		if not List then return end
		for Index = #List, 1, -1 do
			if Owned(List[Index]) then table.remove(List, Index) end
		end
	end
	self:ClosePopups()
	if self.Search and self.Search.Open then self:CloseSearch() end
	if self.Listening and Owned(self.Listening) then self.Listening = nil end

	for Flag, Record in self.FavMirrors do
		if Owned(Record.Object) then self:UnmirrorItem(Flag) end
	end
	ClearList(self.FavQueue)
	for Flag, Object in self.Flags do
		if Owned(Object) then
			local Value = SaveValue(Object)
			if Value ~= nil then self.UnclaimedValues[Flag] = Value end
			if Object.Listeners then
				for _, Connection in Object.Listeners do
					if Connection.Connected then
						self.PendingFlags = self.PendingFlags or {}
						self.PendingFlags[Flag] = self.PendingFlags[Flag] or {}
						Connection.List = self.PendingFlags[Flag]
						table.insert(Connection.List, Connection)
					end
				end
			end
			self.Flags[Flag] = nil
		end
	end
	for _, Bind in table.clone(self.Binds) do
		if Owned(Bind) and self.HotkeyEntries[Bind] then self:SetHotkeyActive(Bind, false) end
	end
	ClearList(self.Binds)
	ClearList(self.Colors)
	ClearList(self.Index)
	ClearList(self.Dependents)
	ClearList(self.Lockers)
	ClearList(self.Sections)
	ClearList(self.Columns)
	for _, Map in { self.FlagOwners, self.MenuOwners } do
		for Key in Map do
			if Owned(Key) then Map[Key] = nil end
		end
	end

	local At = table.find(self.Tabs, TabRef)
	if At then table.remove(self.Tabs, At) end
	for _, Category in self.CategoryList do
		local Index = table.find(Category.Tabs, TabRef)
		if Index then
			table.remove(Category.Tabs, Index)
			if #Category.Tabs == 0 then
				Category.Label:Destroy()
				table.remove(self.CategoryList, table.find(self.CategoryList, Category))
				if self.LastCategory == Category then self.LastCategory = self.CategoryList[#self.CategoryList] end
			end
			break
		end
	end
	At = table.find(self.RootTabs, TabRef)
	if At then table.remove(self.RootTabs, At) end

	if self.CurrentTab == TabRef then
		self.CurrentTab = nil
		local Fallback = self.Tabs[1]
		if Fallback then
			self:SelectTab(Fallback, true)
		else
			self.Indicator.Visible = false
		end
	end
	TabRef.Button:Destroy()
	TabRef.Page:Destroy()
	self:RefreshLayout()
end

function Window:UpdatePluginRows()
	local SectionRef = self.PluginSection
	if not SectionRef then return end
	self.PluginRows = self.PluginRows or {}
	for Name, Row in self.PluginRows do
		if not self.PluginByName[Name] then
			SectionRef:RemoveItem(Row.Toggle.Item)
			self.PluginRows[Name] = nil
		end
	end
	for _, Plugin in self.Plugins do
		if not self.PluginRows[Plugin.Name] then
			local Name = Plugin.Name
			local Toggle = SectionRef:Toggle({
				Name = Name, Default = not self.PluginsOff[Name], NoSave = true, Description = "Off",
				Callback = function(Value: boolean) self:SetPluginEnabled(Name, Value) end,
			})
			self.PluginRows[Name] = { Toggle = Toggle }
			self:PluginStatus(Plugin)
		end
	end
	local Empty = self.PluginEmpty and self.PluginEmpty.Item
	if Empty and Empty.Visible ~= (#self.Plugins == 0) then ShowItem(Empty, #self.Plugins == 0, true) end
end

function Window:CreatePluginSection(TabRef: any)
	local SectionRef = TabRef:Section({ Name = "Plugins", Icon = "cube", Side = 2 })
	self.PluginSection = SectionRef
	SectionRef:Button({ Name = "Reload Plugins", Callback = function() self:ReloadPlugins() end })
	self.PluginEmpty = SectionRef:Paragraph({ Text = "No plugins yet. Put .lua files in " .. PluginFolder .. " and press Reload." })
	self:UpdatePluginRows()
end

function Window:CreateSettings(TabRef: any)
	local Selected
	local Saved = ReadAuto()
	local AutoloadOn, AutoloadName = Saved ~= nil, Saved
	local AutoloadList
	local Profiles = TabRef:Section({ Name = "Profiles", Icon = "cube", Side = 1 })
	Profiles:Label({ Name = "Configs" })
	local Listbox = Profiles:Listbox({ Height = 177, Empty = "No configs yet", Options = self:ListConfigs(), Callback = function(Value: string) Selected = Value end })
	local NameBox = Profiles:Textbox({ Placeholder = "Config name", NoSave = true })
	local function RefreshList()
		local Names = self:ListConfigs()
		Listbox:SetOptions(Names)
		AutoloadList:SetOptions(Names)
	end
	Profiles:Button({ Name = "Create", Callback = function()
		local Name = NameBox.Instance.Text
		if Name == "" then
			self:Notify({ Text = "Enter a config name first." })
			return
		end
		self:SaveConfig(Name)
		RefreshList()
		self:Notify(('Created "%s".'):format(Name))
	end })
	Profiles:Button({ Name = "Load", Callback = function()
		if Selected and self:LoadConfig(Selected) then self:Notify(('Loaded "%s".'):format(Selected)) end
	end })
	Profiles:Button({ Name = "Delete", Callback = function()
		if Selected then
			self:DeleteConfig(Selected)
			self:Notify(('Deleted "%s".'):format(Selected))
			Selected = nil
			RefreshList()
		end
	end })
	Profiles:Button({ Name = "Overwrite", Callback = function()
		if Selected then
			self:SaveConfig(Selected)
			self:Notify(('Overwrote "%s".'):format(Selected))
		end
	end })

	local function SaveAuto()
		WriteAuto(AutoloadOn and AutoloadName or nil)
	end
	local Autoload = TabRef:Section({ Name = "Autoload", Icon = "cube", Side = 1 })
	Autoload:Toggle({ Name = "Load on start", Default = AutoloadOn, NoSave = true, Callback = function(Value: boolean)
		AutoloadOn = Value
		SaveAuto()
	end })
	AutoloadList = Autoload:Dropdown({ Name = "Config", Options = self:ListConfigs(), Default = Saved, Empty = "No configs yet", NoSave = true, Callback = function(Value: string?)
		AutoloadName = Value
		SaveAuto()
	end })

	local Display = TabRef:Section({ Name = "Display", Icon = "layout", Side = 2 })
	Display:Dropdown({ Name = "DPI Scale", Options = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" }, Default = Round(Runtime.Scale * 100) .. "%", NoSave = true, Callback = function(Value: string) self:SetDPIScale(tonumber(string.match(Value, "%d+")) or 100) end })

	local Theming = TabRef:Section({ Name = "Theming", Icon = "cube", Side = 2 })
	Theming:Dropdown({ Name = "Theme", Options = ThemeOrder, Default = self.ThemeName, MaxRows = 11, NoSave = true, Callback = function(Value: string) self:LoadTheme(Value) end })
	Theming:Dropdown({ Name = "Casing", Options = Casings, Default = "Normal", NoSave = true, Callback = function(Value: string) self:SetCasing(Value) end })
	Theming:Divider()
	for _, Pair in ThemeKeys do
		local Key = Pair[2]
		local Color = Theming:Colorpicker({ Name = Pair[1], Default = Runtime.Current[Key], NoSave = true, Callback = function(Value: Color3) self:SetThemeColor(Key, Value) end })
		table.insert(self.ThemeRows, { Key = Key, Color = Color })
	end

	local Menu = TabRef:Section({ Name = "Menu", Icon = "cube", Side = 2 })
	local MenuBind = Menu:Keybind({ Name = "Menu Key", Default = self.MenuKey, NoSave = true })
	MenuBind.OnKeyChanged = function() self.MenuKey = MenuBind.Key end
	Menu:Toggle({ Name = "Watermark", Default = true, NoSave = true, Callback = function(Value: boolean) self.Watermark.Visible = Value end })
	Menu:Toggle({ Name = "Hotkey List", Default = true, NoSave = true, Callback = function(Value: boolean) self.Hotkeys.Visible = Value end })
	Menu:Dropdown({ Name = "Font", Options = FontOrder, Default = "Builder Sans", NoSave = true, Callback = function(Value: string) self:SetFont(Value) end })
	Menu:Dropdown({ Name = "Text Weight", Options = WeightOrder, Default = Runtime.BodyWeight.Name, NoSave = true, Callback = function(Value: string) self:SetTextWeight(Value) end })

	if self.PluginsOn then self:CreatePluginSection(TabRef) end

	if Saved then
		task.defer(function()
			if self:LoadConfig(Saved) then self:Notify(('Autoloaded "%s".'):format(Saved)) end
		end)
	end
end

function Window:CreateWatermark(Options: { [string]: any })
	local Player = Players.LocalPlayer
	local Frame = Create("Frame", { Bg = "Background", Size = Offset(298, 28), Radius = Metrics.FloatRadius, Border = "Outline", Active = true }, self.Host)
	table.insert(self.LogoSpots, { Parent = Frame, Size = 20, Position = Offset(8, 4), Icon = CreateLogo(self, Frame, 20, Offset(8, 4)) })
	local function Text(Value: string, Size: number, Weight: Enum.FontWeight): TextLabel
		return CreateLabel(Frame, { Text = Value, TextSize = Size, Weight = Weight, RowH = 28, W = 1000 })
	end
	local function Sep(): Frame
		return Create("Frame", { Bg = "Outline", Position = Offset(0, 7), Size = Offset(1, 14) }, Frame)
	end
	local First, FirstSep = Text(Options.Script or "immortal.lua", 12, Enum.FontWeight.Medium), Sep()
	local Second, SecondSep = Text(Options.Build or "release", 12, Enum.FontWeight.SemiBold), Sep()
	local UserIcon = CreateIcon(Frame, "user", 14, "Text", "Background")
	local Third = Text(("%s (@%s)"):format(Player.DisplayName, Player.Name), 11, Enum.FontWeight.SemiBold)
	local function Layout()
		local X = 32
		for _, Entry in { { First, FirstSep }, { Second, SecondSep } } do
			local Width = math.ceil(GetTextSize(Entry[1]).X)
			Entry[1].Position = Offset(X, Entry[1].Position.Y.Offset)
			X += Width + 8
			Entry[2].Position = Offset(X, 7)
			X += 9
		end
		UserIcon.Root.Position = Offset(X, 7)
		X += 20
		local Width = math.ceil(GetTextSize(Third).X)
		Third.Position = Offset(X, Third.Position.Y.Offset)
		Frame.Size = Offset(X + Width + Metrics.Pad, 28)
		self:UpdateOverlays()
	end
	for _, Entry in { First, Second, Third } do
		Entry:GetPropertyChangedSignal("TextBounds"):Connect(Layout)
	end
	self.Watermark = Frame
	self.WatermarkLayout = Layout
	self:SetDraggable(Frame, Frame)
end

function Window:CreateHotkeys()
	local Holder = Create("Frame", { Size = Offset(200, 300) }, self.Host)
	local Head = Create("Frame", { Bg = "Background", Position = Offset(1, 1), Size = Offset(88, 24), Radius = Metrics.FloatRadius, Border = "Outline", Active = true }, Holder)
	CreateIcon(Head, "key", 14, "Accent", "Background", { Position = Offset(9, 5) })
	local Text = CreateLabel(Head, { Text = "Hotkeys", TextSize = 12, Weight = Enum.FontWeight.SemiBold, X = 31, W = 1000, RowH = 24 })
	local function Fit()
		Head.Size = Offset(math.ceil(GetTextSize(Text).X) + 41, 24)
	end
	Text:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
	Fit()
	self.Hotkeys = Holder
	self:SetDraggable(Head, Holder)
end

function Window:CreateHideButton()
	if not UserInputService.TouchEnabled then return end
	local Size = 32
	local Button = Create("Frame", { Bg = "Background", Size = Offset(Size, Size), Radius = Metrics.FloatRadius, Border = "Outline", Active = true, ZIndex = 20 }, self.Host)
	AddShadow(Button, "Large")
	local LogoSize = Size - 14
	table.insert(self.LogoSpots, { Parent = Button, Size = LogoSize, Position = Offset((Size - LogoSize) / 2, (Size - LogoSize) / 2), Icon = CreateLogo(self, Button, LogoSize, Offset((Size - LogoSize) / 2, (Size - LogoSize) / 2)) })
	self.HideButton = Button
	Button.InputBegan:Connect(function(Input: InputObject)
		if not IsClick(Input) then return end
		local Start, Origin, Moved = GetMousePos(), Button.Position, false
		StartDrag(function(Point: Vector2)
			local Delta = (Point - Start) / Runtime.Scale
			if not Moved and Delta.Magnitude < 6 then return end
			Moved = true
			self.Moved[Button] = true
			Button.Position = self:ClampPos(Button, Origin.X.Offset + Delta.X, Origin.Y.Offset + Delta.Y)
		end, function()
			if not Moved then self:Toggle() end
		end)
	end)
end

function Window:UpdateOverlays()
	local Size = self.Screen.AbsoluteSize / Runtime.Scale
	if Size.X <= 0 then return end
	if not self.Moved[self.Holder] then self.Holder.Position = Offset(Floor(Size.X / 2), Floor(Size.Y / 2)) end
	if self.Watermark and not self.Moved[self.Watermark] then
		self.Watermark.Position = Offset(Floor((Size.X - self.Watermark.Size.X.Offset) / 2), Size.Y - 44)
	end
	if self.Hotkeys and not self.Moved[self.Hotkeys] then self.Hotkeys.Position = Offset(14, Floor((Size.Y - 300) / 2)) end
	if self.HideButton and not self.Moved[self.HideButton] then self.HideButton.Position = Offset(14, Size.Y - 46) end
	if self.NotifyStack and #self.NotifyStack > 0 then self:PlaceNotifications() end
end

function Window:Destroy()
	Runtime.DragDepth = 0
	for _, Plugin in self.Plugins or {} do
		if Plugin.Loaded then
			Plugin.Loaded = false
			Cleanup(Plugin)
		end
	end
	for _, Connection in self.Connections do
		Connection:Disconnect()
	end
	table.clear(self.Connections)
	table.clear(Runtime.Jobs)
	table.clear(Runtime.HoverSet)
	for _, Entry in Runtime.Active do Entry.Dead = true end
	table.clear(Runtime.Active)
	table.clear(Runtime.Tracks)
	if Runtime.FrameConnection then
		Runtime.FrameConnection:Disconnect()
		Runtime.FrameConnection = nil
	end
	if Runtime.Focus == self then Runtime.Focus = nil end
	if Runtime.ScreenRef == self.Screen then Runtime.ScreenRef = nil end
	if Runtime.LastWindow == self then Runtime.LastWindow = nil end
	local GlobalEnv = Support.GetGenv and Support.GetGenv() or nil
	if GlobalEnv and GlobalEnv.__ImmortalProjectWindow == self then GlobalEnv.__ImmortalProjectWindow = nil end
	self.Screen:Destroy()
end

local Immortal = { Themes = Themes, ThemeOrder = ThemeOrder, Metrics = Metrics, Fonts = Fonts, IsMobile = IsMobile }

local function GetKeyCount(Map: any): number
	local Count = 0
	for _ in Map do Count += 1 end
	return Count
end

function Immortal.Stats(Win: any): { [string]: any }
	local Stats = {
		Animations = #Runtime.Active, Jobs = GetKeyCount(Runtime.Jobs), Tracked = GetKeyCount(Runtime.Tracks), Bound = GetKeyCount(Runtime.Bound),
		Dynamic = GetKeyCount(Runtime.Dynamic), Cased = GetKeyCount(Runtime.Cased), Hovered = GetKeyCount(Runtime.HoverSet),
		LoopMs = Runtime.LoopFrames > 0 and Runtime.LoopTime / Runtime.LoopFrames * 1000 or 0,
	}
	Runtime.LoopTime, Runtime.LoopFrames = 0, 0
	for Name, Bucket in Runtime.FrameSplit do
		if Bucket[3] > 0 then
			Stats[Name .. "Fps"] = Floor(Bucket[3] / Bucket[1] + 0.5)
			Stats[Name .. "ImmortalProjectMs"] = Bucket[2] / Bucket[3] * 1000
		end
		Bucket[1], Bucket[2], Bucket[3] = 0, 0, 0
	end
	if Win then
		Stats.ResizeJobs, Stats.Index, Stats.Dependents = #Win.ResizeJobs, #Win.Index, #Win.Dependents
		Stats.Connections = #Win.Connections
		local All = Win.Screen and Win.Screen:GetDescendants() or {}
		Stats.Instances, Stats.CanvasGroups = #All, 0
		for _, Inst in All do
			if Inst.ClassName == "CanvasGroup" then Stats.CanvasGroups += 1 end
		end
	end
	return Stats
end

function Immortal.IsDragging(): boolean
	return Runtime.DragDepth > 0
end

function Immortal.SetDPIScale(Percent: number)
	Runtime.Scale = math.clamp(Percent / 100, 0.5, 2)
	if Runtime.LastWindow then Runtime.LastWindow:SetDPIScale(Percent) end
end

function Immortal.GetDPIScale(): number
	return Runtime.Scale * 100
end

function Immortal.new(Options: { [string]: any }?): any
	Options = Options or {}
	local GlobalEnv = Support.GetGenv and Support.GetGenv() or nil
	local Previous = Runtime.LastWindow or (GlobalEnv and GlobalEnv.__ImmortalProjectWindow)
	if Previous then Previous:Destroy() end
	if Options.Theme and Themes[Options.Theme] then
		for Key, Value in Themes[Options.Theme] do Runtime.Current[Key] = Value end
	end
	Runtime.ThemeName = Options.Theme or "Immortal Project"
	if Options.Font then Runtime.FontFamily = Fonts[Options.Font] or Options.Font end
	LoadFont(Runtime.FontFamily)
	local MinSize = Options.MinSize or Vec2(Metrics.MinWindowW, Metrics.MinWindowH)
	MinSize = Vec2(MinSize.X - MinSize.X % 2, MinSize.Y - MinSize.Y % 2)
	local StartSize = Options.Size or Vec2(Metrics.WindowW, Metrics.WindowH)
	local StartWidth, StartHeight = ClampEven(StartSize.X, MinSize.X, math.huge), ClampEven(StartSize.Y, MinSize.Y, math.huge)
	local Win = setmetatable({
		Width = StartWidth, Height = StartHeight, MinSize = MinSize, ColumnW = (StartWidth - Metrics.ContentX - Metrics.Pad * 3) / 2,
		ResizeJobs = {}, ResizeHandles = {},
		Title = Options.Title or "Immortal Project", Logo = Options.Logo, TintLogo = Options.TintLogo == true,
		Tabs = {}, Sections = {}, Columns = {}, Index = {}, Binds = {}, Colors = {}, Flags = {},
		ThemeRows = {}, HotkeyEntries = {}, HotkeyOrder = {}, NotifyStack = {}, Connections = {}, Jobs = {}, Moved = {}, PendingThemeKeys = {}, FlagOwners = {},
		ThemeClock = 0, SidebarY = Metrics.FirstCategory, SidebarHasTabs = false, SidebarAfterCategory = false,
		Visible = true, ThemeName = Runtime.ThemeName, MenuKey = Options.MenuKey or Enum.KeyCode.RightShift,
		LastPopupTime = 0, DropdownClosedAt = 0, Dependents = {}, DialogQueue = {},
	}, Window)
	Win.FavouritesOn = Options.Favourites ~= false
	Win.Favourites, Win.FavMirrors, Win.FavGroups, Win.FavQueue, Win.MenuOwners = Win.FavouritesOn and FavouritesStore.Read() or {}, {}, {}, {}, {}
	Win.PluginsOn = Options.Plugins ~= false
	Win.PluginSources = type(Options.Plugins) == "table" and Options.Plugins or {}
	Win.PluginFolderOn = Win.PluginsOn
	Win.Plugins, Win.PluginByName, Win.PluginsOff, Win.UnclaimedValues = {}, {}, PluginStore.Read(), {}
	RenderLoop()
	Runtime.LastWindow, Runtime.Focus = Win, Win
	if GlobalEnv then GlobalEnv.__ImmortalProjectWindow = Win end

	local Screen = Create("ScreenGui", { Name = "Immortal Project", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100 })
	GetGuiParent(Screen)
	Win.Screen = Screen
	Runtime.ScreenRef = Screen

	local Host = Create("Frame", { Name = "Scale", Size = Dim2(1 / Runtime.Scale, 0, 1 / Runtime.Scale, 0) }, Screen)
	Win.Host = Host
	Win.ScaleUI = Create("UIScale", { Scale = Runtime.Scale }, Host)
	local Holder = Create("Frame", { Name = "Window", AnchorPoint = Vec2(0.5, 0.5), Size = Offset(Win.Width, Win.Height), ZIndex = 10 }, Host)
	Win.Holder = Holder
	local Root = Create("Frame", { Bg = "Background", Active = true, Size = Dim2(1, 0, 1, 0), Radius = Metrics.WindowRadius, Border = "Outline" }, Holder)
	AddShadow(Root, "Large")
	Win.Root = Root
	Win.Fader = CreateGroupFader(Holder, Root, 24)
	Win.ModalButton = Create("TextButton", { Modal = true, Size = Offset(1, 1) }, Holder)

	local Sidebar = Create("Frame", {
		Bg = "Tab", Position = Offset(Metrics.WindowInset, Metrics.WindowInset),
		Size = Dim2(0, Metrics.SidebarW, 1, -Metrics.WindowInset * 2), Radius = Metrics.WindowRadius, Border = "Outline",
	}, Root)
	Win.Sidebar = Sidebar
	Win.LogoSpots = {}
	table.insert(Win.LogoSpots, { Parent = Sidebar, Size = 46, Position = Offset(45, 11), Icon = CreateLogo(Win, Sidebar, 46, Offset(45, 11)) })
	Win.Indicator = Create("Frame", { Bg = "Inline", Size = Offset(Metrics.TabW - 2, Metrics.TabH - 2), Radius = Metrics.PillRadius, Border = "Outline", Visible = false }, Sidebar)
	local SearchButton = Create("TextButton", {
		Position = Dim2(0, Metrics.Pad + 1, 1, -(Metrics.Pad + Metrics.SearchH) + 1), Size = Offset(Metrics.TabW - 2, Metrics.SearchH - 2), Radius = Metrics.PillRadius, Border = "Outline", BackgroundTransparency = 0,
	}, Sidebar)
	SetInteractive(SearchButton, "Inline")
	Win.SearchButton = SearchButton
	CreateIcon(SearchButton, "search", 14, "InactiveText", "Inline", { Position = Offset(6, 6) })
	Win.SearchLabel = CreateLabel(SearchButton, { Fg = "InactiveText", Text = "Search...", X = 30, RowH = Metrics.SearchH - 2, Right = 6 })
	SearchButton.MouseButton1Click:Connect(function() Win:OpenSearch() end)
	local Content = Create("Frame", { Position = Offset(Metrics.ContentX, 0), Size = Dim2(1, -Metrics.ContentX, 1, 0) }, Root)
	Win.Pages = Create("Frame", {
		Name = "Pages", Position = Offset(0, Metrics.Pad), Size = Dim2(1, 0, 1, -Metrics.Pad * 2), ClipsDescendants = true,
	}, Content)
	Win.Veil = Create("Frame", { Bg = "Background", BackgroundTransparency = 1, Size = Dim2(1, 0, 1, 0), ZIndex = 5 }, Win.Pages)

	Win.DragLayer = Create("Frame", { Name = "Drag", Size = Dim2(1, 0, 1, 0), ZIndex = 30 }, Host)
	Win.Panels = Create("Frame", { Name = "Panels", Size = Dim2(1, 0, 1, 0), ZIndex = 38 }, Host)
	Win.Popups = Create("Frame", { Name = "Popups", Size = Dim2(1, 0, 1, 0), ZIndex = 40 }, Host)
	Win.Dropdowns = Create("Frame", { Name = "Dropdowns", Size = Dim2(1, 0, 1, 0), ZIndex = 45 }, Host)
	Win.Notifications = Create("Frame", { Name = "Notifications", Size = Dim2(1, 0, 1, 0), ZIndex = 50 }, Host)

	Win:CreateWatermark(Options)
	Win:CreateHotkeys()
	Win:CreateHideButton()
	Win:CreateKeybindMenu()
	Win:CreateElementMenu()
	Win:CreatePicker()
	Win:CreateSearch()
	table.insert(Win.ResizeJobs, function()
		if Win.ActiveDialog and Win.ActiveDialog.Place then Win.ActiveDialog.Place() end
	end)
	if Options.Resizable ~= false then Win:CreateResizeHandles() end
	Win:UpdateOverlays()
	Win.WatermarkLayout()
	table.insert(Win.Connections, Screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Win:UpdateOverlays() end))

	Win:SetDraggable(Root, Holder, function(Point: Vector2) return not Win:IsOverControl(Point) end)

	table.insert(Win.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
		if IsClick(Input) then
			local Point = GetMousePos()
			local Dropdown = Win.OpenDropdown
			local OverDropdown = Dropdown and PointInside(Dropdown.Panel, Point)
			if Dropdown and not OverDropdown then
				if PointInside(Dropdown.Input, Point) then
					Win.DropdownClosedBy, Win.DropdownClosedAt = Dropdown.Input, os.clock()
				end
				Dropdown:Toggle(false)
			end
			local OverPopup = Win.ActivePopup and PointInside(Win.ActivePopup.Frame, Point, 6)
			if Win.ActivePopup and not OverDropdown and not OverPopup then Win:ClosePopup() end
			local Panel = Win.ShownPanel
			if Panel and not OverDropdown and not OverPopup and not PointInside(Panel.Frame, Point, 6) and not PointInside(Panel.Cog, Point, 3) then
				Win:CloseSettings()
			end
			Win:HideTip()
		end
		local Dialog = Win.ActiveDialog
		if Dialog and Win.Visible and Input.UserInputType == Enum.UserInputType.Keyboard then
			if Input.KeyCode == Enum.KeyCode.Escape then
				Dialog.Dismiss()
				return
			elseif Input.KeyCode == Enum.KeyCode.Return or Input.KeyCode == Enum.KeyCode.KeypadEnter then
				Dialog.Accept()
				return
			end
		end
		local Search = Win.Search
		if Search.Open and Input.UserInputType == Enum.UserInputType.Keyboard then
			if Input.KeyCode == Enum.KeyCode.Down or Input.KeyCode == Enum.KeyCode.Up then
				Search:Select(Search.Selected + (Input.KeyCode == Enum.KeyCode.Down and 1 or -1), true)
				return
			elseif Input.KeyCode == Enum.KeyCode.Escape then
				Win:CloseSearch()
				return
			elseif Input.KeyCode == Enum.KeyCode.Return and not Search.Box:IsFocused() then
				local Row = Search.Results[Search.Selected]
				if Row then Win:PickSearch(Row.Entry) end
				return
			end
		end
		if Input.KeyCode == Enum.KeyCode.F and Win.Visible and not Search.Open
			and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			Win:OpenSearch()
			return
		end
		local Listening = Win.Listening
		if Listening then
			local IsKey = Input.UserInputType == Enum.UserInputType.Keyboard
			local IsMouse = Input.UserInputType == Enum.UserInputType.MouseButton2 or Input.UserInputType == Enum.UserInputType.MouseButton3
			if IsKey or IsMouse then
				Win.Listening = nil
				Listening.Listening = false
				if IsKey and Input.KeyCode == Enum.KeyCode.Escape then
					Listening.Key = nil
				else
					Listening.Key = IsKey and Input.KeyCode or Input.UserInputType
				end
				Listening.Refresh()
				Changed(Listening, Listening.Key, Listening.Mode)
			elseif IsClick(Input) then
				Win.Listening = nil
				Listening.Listening = false
				Listening.Refresh()
			end
			return
		end
		if Input.KeyCode == Enum.KeyCode.Escape and Win.ShownPanel then
			Win:CloseSettings()
			return
		end
		if Input.UserInputType == Enum.UserInputType.MouseButton2 and Win:ShowMenuAt(GetMousePos()) then return end
		if Processed then return end
		if Input.KeyCode == Win.MenuKey then Win:Toggle() end
		for _, Object in Win.Binds do
			if Object.Key and not Object.Owner.Locked and (Object.Key == Input.KeyCode or Object.Key == Input.UserInputType) then
				Fire(Object.OnPress)
			end
		end
	end))

	table.insert(Win.Connections, UserInputService.InputEnded:Connect(function(Input: InputObject)
		for _, Object in Win.Binds do
			if Object.Key and (Object.Key == Input.KeyCode or Object.Key == Input.UserInputType) then
				Fire(Object.OnRelease)
			end
		end
	end))

	table.insert(Win.Connections, UserInputService.InputChanged:Connect(function(Input: InputObject)
		if Input.UserInputType ~= Enum.UserInputType.MouseWheel or not Win.Visible or Win.Search.Open or not Win.CurrentTab then return end
		local Point = GetMousePos()
		local Dropdown = Win.OpenDropdown
		if Dropdown then
			if PointInside(Dropdown.Panel, Point) then return end
			Dropdown:Toggle(false)
		end
		for _, Target in Win.WheelTargets or {} do
			if Target(Point, Input.Position.Z) then return end
		end
		for _, ColumnRef in Win.CurrentTab.Columns do
			if PointInside(ColumnRef.Scroll, Point) then
				ColumnRef:ScrollTo(ColumnRef.Target - Input.Position.Z * 60)
			end
		end
	end))

	local Clock, ColorClock = 0, 0
	local function FrameLoop(Delta: number)
		Clock += Delta
		ColorClock += Delta
		Win:RefreshColors(Delta)
		if Win.OpenDropdown then Win.OpenDropdown.Follow() end
		local Panel = Win.ShownPanel
		if Panel then
			if os.clock() - Panel.OpenedAt > 0.6 and not Panel.IsInView() then
				Win:CloseSettings()
			else
				Panel.Follow()
			end
		end
		local Sections
		for _, Entry in Win.Dependents do
			if (Entry.Check() == true) ~= Entry.Item.Visible then
				Entry:Update(true)
				Sections = Sections or {}
				Sections[Entry.Item.Section] = true
			end
		end
		if Sections then
			for SectionRef in Sections do SectionRef:Layout(true) end
		end
		if Win.Lockers then
			for _, Entry in Win.Lockers do
				local Locked = Entry.Check() == true
				if Locked ~= Entry.Item.LockCond then
					Entry.Item.LockCond = Locked
					LockItem(Win, Entry.Item)
				end
			end
		end
		if ColorClock >= 1 / 30 then
			ColorClock = 0
			for _, Color in Win.Colors do
				if Color.Animation == "Rainbow" then
					local _, S, V = Color.Value:ToHSV()
					Color:Set(Color3.fromHSV((Clock * 0.25) % 1, math.max(S, 0.5), math.max(V, 0.6)))
				elseif Color.Animation == "Pulse" then
					local H, S = Color.Value:ToHSV()
					Color:Set(Color3.fromHSV(H, S, 0.65 + math.sin(Clock * 4) * 0.35))
				end
			end
		end
	end
	Runtime.Jobs[FrameLoop] = true
	Win.FrameLoop = FrameLoop
	table.insert(Win.Jobs, FrameLoop)

	Win:RefreshSize()
	Holder.Visible, Win.Visible = false, false
	Win.Watermark.Visible, Win.Hotkeys.Visible = false, false
	if Win.PluginsOn then Win:ScanPlugins() end
	task.defer(function()
		if Win.Screen.Parent == nil or not Win.PluginsOn then return end
		for _, Plugin in Win.Plugins do
			if not Win.PluginsOff[Plugin.Name] then Win:LoadPlugin(Plugin.Name) end
		end
	end)
	task.defer(function()
		if Win.Screen.Parent == nil then return end
		Win:SetVisible(true)
		CreateFader(Win.Watermark):Show()
		CreateFader(Win.Hotkeys):Show()
	end)

	return Win
end

return Immortal
