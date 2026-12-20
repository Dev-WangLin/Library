--!nocheck
--!nolint

local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local RunService = cloneref(game:GetService("RunService"))

local Pathfinding = {}
Pathfinding.__index = Pathfinding

local Upright = CFrame.Angles(0, 0, math.pi / 2)
local Sideways = CFrame.Angles(0, math.pi / 2, 0)
local Corners = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local Directions = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local Colors = { Walk = Color3.fromRGB(255, 11, 98), Jump = Color3.new(1, 1, 1), Drop = Color3.fromRGB(255, 110, 165) }
local Layers = { { Width = 0.06, Transparency = 0, White = true }, { Width = 0.2, Transparency = 0.35 }, { Width = 0.6, Transparency = 0.8 } }
local Lift = Vector3.new(0, 0.4, 0)
local Pulse = { Width = 3, Speed = 40, Gap = 30 }

local function GetKey(Ix, Iz, Y)
	return ((Ix + 32768) * 65536 + Iz + 32768) * 65536 + math.round(Y * 2) + 32768
end

local function Push(Heap, Entry)
	local Index = #Heap + 1
	while Index > 1 and Heap[Index // 2].F > Entry.F do
		Heap[Index] = Heap[Index // 2]
		Index //= 2
	end
	Heap[Index] = Entry
end

local function Pop(Heap)
	local Top, Last = Heap[1], table.remove(Heap)
	local Count, Index = #Heap, 1
	if Count == 0 then
		return Top
	end
	while Index * 2 <= Count do
		local Child = Index * 2
		if Child < Count and Heap[Child + 1].F < Heap[Child].F then
			Child += 1
		end
		if Heap[Child].F >= Last.F then
			break
		end
		Heap[Index] = Heap[Child]
		Index = Child
	end
	Heap[Index] = Last
	return Top
end

local function GetPoint(From, Control, To, T)
	return From:Lerp(Control, T):Lerp(Control:Lerp(To, T), T)
end

local function GetLength(From, Control, To)
	if not Control then
		return (To - From).Magnitude
	end
	local Length, Last = 0, From
	for Index = 1, 8 do
		local Point = GetPoint(From, Control, To, Index / 8)
		Length += (Point - Last).Magnitude
		Last = Point
	end
	return Length
end

local function Face(Position, Direction)
	return CFrame.lookAt(Position, Position + Direction) * Sideways
end

function Pathfinding.new(Character, Options)
	local Self = setmetatable({ Character = Character, Options = Options or {} }, Pathfinding)
	Self.Humanoid = Character:FindFirstChildOfClass("Humanoid")
	Self.Root = Self.Humanoid.RootPart
	Self.Params = RaycastParams.new()
	Self.Params.RespectCanCollide = true
	Self.Overlap = OverlapParams.new()
	Self.Overlap.RespectCanCollide, Self.Overlap.MaxParts = true, 1
	Self.Probe = Instance.new("Part")
	Self.Probe.Shape, Self.Probe.Anchored, Self.Probe.CanCollide, Self.Probe.CanQuery, Self.Probe.CanTouch = Enum.PartType.Cylinder, true, false, false, false
	Self:Clear()
	local function OnPart(Part)
		if Self.Ignore and not Self.Dirty and Part:IsA("BasePart") and Part.CanCollide then
			for _, Item in Self.Ignore do
				if Part:IsDescendantOf(Item) then
					return
				end
			end
			Self.Dirty = true
		end
	end
	Self.Connections = { Workspace.DescendantAdded:Connect(OnPart), Workspace.DescendantRemoving:Connect(OnPart) }
	return Self
end

function Pathfinding:Clear()
	self.Lows, self.Highs, self.Lands, self.Stands, self.Grades, self.Open, self.Pockets, self.Dirty = {}, {}, {}, {}, {}, {}, {}, false
end

function Pathfinding:Destroy()
	for _, Connection in self.Connections do
		Connection:Disconnect()
	end
end

function Pathfinding:Update()
	local Character, Humanoid, Root, Options = self.Character, self.Humanoid, self.Root, self.Options
	local Ignore = { Character }
	for _, Player in Players:GetPlayers() do
		table.insert(Ignore, Player.Character)
	end
	for _, Item in Options.Exclude or {} do
		table.insert(Ignore, Item)
	end
	self.Ignore = Ignore
	self.Params.FilterDescendantsInstances, self.Overlap.FilterDescendantsInstances = Ignore, Ignore
	self.Params.CollisionGroup, self.Overlap.CollisionGroup = Root.CollisionGroup, Root.CollisionGroup
	local Floor = Workspace:Blockcast(Root.CFrame, Vector3.new(Root.Size.X, 0.1, Root.Size.Z), Vector3.yAxis * -50, self.Params)
	if not Floor then
		return
	end
	local Top = Root.Position.Y
	for _, Part in Character:GetDescendants() do
		if Part:IsA("BasePart") and Part.CanCollide then
			Top = math.max(Top, Part.Position.Y + Part.Size.Y / 2)
		end
	end
	self.Gravity, self.Speed = Workspace.Gravity, Humanoid.WalkSpeed
	self.Jump = if Humanoid.UseJumpPower then Humanoid.JumpPower else math.sqrt(2 * self.Gravity * Humanoid.JumpHeight)
	self.Apex = self.Jump ^ 2 / (2 * self.Gravity)
	self.JumpHeight = Options.JumpHeight or self.Apex
	local Leg = if Humanoid.RigType == Enum.HumanoidRigType.R15 then Humanoid.HipHeight else Character["Left Leg"].Size.Y
	local Height = Options.Height or Top - Root.Position.Y + Root.Size.Y / 2 + Leg
	if self.Dirty or not self.Height or Humanoid.FloorMaterial ~= Enum.Material.Air and math.abs(Height - self.Height) > 0.1 then
		self.Height = Height
		self:Clear()
	end
	self.Radius = Options.Radius or Vector2.new(Root.Size.X, Root.Size.Z).Magnitude / 2
	self.Wide = self.Radius + (Options.Margin or 0.25)
	self.Step = Options.Step or 2
	self.MaxDrop = Options.MaxDrop or 16
	self.Cell = Options.Cell or 1
	self.Slope = math.cos(math.rad(Humanoid.MaxSlopeAngle))
	return Vector3.new(Root.Position.X, Floor.Position.Y, Root.Position.Z)
end

function Pathfinding:GetFloor(X, Z, Top, Bottom)
	local Hit = Workspace:Raycast(Vector3.new(X, Top, Z), Vector3.new(0, Bottom - Top, 0), self.Params)
	if Hit and Hit.Normal.Y >= self.Slope and Hit.Material ~= Enum.Material.Water then
		return Hit.Position.Y, math.sqrt(math.max(1 - Hit.Normal.Y ^ 2, 0)) / Hit.Normal.Y
	end
end

function Pathfinding:GetCellFloor(Cache, Ix, Iz, Top, Bottom)
	local Key = GetKey(Ix, Iz, Top)
	if Cache[Key] == nil then
		local Y, Grade = self:GetFloor(Ix * self.Cell, Iz * self.Cell, Top, Bottom)
		Cache[Key] = Y or false
		if Y then
			self.Grades[GetKey(Ix, Iz, Y)] = Grade
		end
	end
	return Cache[Key] or nil
end

function Pathfinding:IsClear(X, Z, Bottom, Top, Radius)
	if Top <= Bottom then
		return false
	end
	local Probe = self.Probe
	Probe.Size = Vector3.new(Top - Bottom, Radius * 2, Radius * 2)
	Probe.CFrame = CFrame.new(X, (Bottom + Top) / 2, Z) * Upright
	return #Workspace:GetPartsInPart(Probe, self.Overlap) == 0
end

function Pathfinding:HasFooting(X, Z, Y)
	local Half = self.Cell / 2
	for _, Corner in Corners do
		if not self:GetFloor(X + Corner[1] * Half, Z + Corner[2] * Half, Y + self.Step, Y - self.Step) then
			return false
		end
	end
	return true
end

function Pathfinding:CanStand(Ix, Iz, Y)
	local Key = GetKey(Ix, Iz, Y)
	if self.Stands[Key] == nil then
		local X, Z, Bottom, Top, Grade = Ix * self.Cell, Iz * self.Cell, Y + self.Step, Y + self.Height, self.Grades[Key] or 0
		self.Stands[Key] = if not self:HasFooting(X, Z, Y) then false elseif self:IsClear(X, Z, Bottom + self.Wide * Grade, Top + self.Wide * Grade, self.Wide) then 1 elseif self:IsClear(X, Z, Bottom + self.Radius * Grade, Top + self.Radius * Grade, self.Radius) then self.Options.Tight or 3 else false
	end
	return self.Stands[Key]
end

function Pathfinding:Pause()
	if self.Thread == coroutine.running() and os.clock() - self.Clock > (self.Options.Budget or 0.002) then
		task.wait()
		self.Clock = os.clock()
	end
end

function Pathfinding:GetAirTime(Rise)
	return (self.Jump + math.sqrt(math.max(self.Jump ^ 2 - 2 * self.Gravity * Rise, 0))) / self.Gravity
end

function Pathfinding:CanLeap(From, X, Z, Time, Up)
	local Run = Vector3.new(X - From.X, 0, Z - From.Z)
	local Count = math.max(math.ceil(Run.Magnitude / (self.Cell * 0.5)), 4)
	for Index = 1, Count - 1 do
		local Air = Time * Index / Count
		local Y = From.Y + Up * Air - self.Gravity * Air * Air / 2
		local Point = Run * (Index / Count)
		if not self:IsClear(From.X + Point.X, From.Z + Point.Z, Y + self.Step, Y + self.Height, self.Wide) then
			return false
		end
	end
	return true
end

function Pathfinding:AddLeap(Node, Dx, Dz, Visit)
	local Cell = self.Cell
	local Reach = self.Speed * 2 * self.Jump / self.Gravity
	for Distance = 2, math.floor(Reach / (Cell * math.sqrt(Dx * Dx + Dz * Dz))) do
		local Ix, Iz = Node.Ix + Dx * Distance, Node.Iz + Dz * Distance
		local Land = self:GetCellFloor(self.Lands, Ix, Iz, Node.Y + self.Apex, Node.Y - self.MaxDrop)
		if Land and self:CanStand(Ix, Iz, Land) then
			local Time = self:GetAirTime(Land - Node.Y)
			local Fall = if Land < Node.Y then math.sqrt(2 * (Node.Y - Land) / self.Gravity) else 0
			local Run = Vector2.new(Ix * Cell - Node.X, Iz * Cell - Node.Z).Magnitude
			if Run <= self.Speed * Fall and self:CanLeap(Node, Ix * Cell, Iz * Cell, Fall, 0) then
				Visit(Node, Ix, Iz, Land, "Drop", Run / self.Speed + Fall)
			elseif Run <= self.Speed * Time and self:CanLeap(Node, Ix * Cell, Iz * Cell, Time, self.Jump) then
				Visit(Node, Ix, Iz, Land, "Jump", Time)
			end
			return
		end
	end
end

function Pathfinding:Expand(Node, Visit)
	local Cell, Step = self.Cell, self.Step
	for _, Direction in Directions do
		local Dx, Dz = Direction[1], Direction[2]
		local Ix, Iz = Node.Ix + Dx, Node.Iz + Dz
		local Run = Vector2.new(Ix * Cell - Node.X, Iz * Cell - Node.Z).Magnitude
		local Low = self:GetCellFloor(self.Lows, Ix, Iz, Node.Y + Step + 0.05, Node.Y - self.MaxDrop)
		local Stand = Low and self:CanStand(Ix, Iz, Low)
		if Stand and Low >= Node.Y - Step - Run * (self.Grades[GetKey(Ix, Iz, Low)] or 0) then
			Visit(Node, Ix, Iz, Low, "Walk", Run / self.Speed * Stand)
		else
			if Stand and self:IsClear(Ix * Cell, Iz * Cell, Low + Step, Node.Y + self.Height, self.Radius) then
				Visit(Node, Ix, Iz, Low, "Drop", (Run / self.Speed + math.sqrt(2 * (Node.Y - Low) / self.Gravity)) * Stand)
			end
			local High = self:GetCellFloor(self.Highs, Ix, Iz, Node.Y + self.JumpHeight, Node.Y + Step)
			local Land = High and self:CanStand(Ix, Iz, High)
			if Land and High - Node.Y <= Step + Run * (self.Grades[GetKey(Ix, Iz, High)] or 0) then
				Visit(Node, Ix, Iz, High, "Walk", Run / self.Speed * Land)
			elseif Land and self:IsClear(Node.X, Node.Z, Node.Y + Step, High + self.Height, self.Radius) then
				Visit(Node, Ix, Iz, High, "Jump", math.max(self:GetAirTime(High - Node.Y), Run / self.Speed) * Land)
			end
			self:AddLeap(Node, Dx, Dz, Visit)
		end
	end
end

function Pathfinding:CanWalk(From, To, Radius, Hug)
	local Run = (To - From) * Vector3.new(1, 0, 1)
	local Count = math.ceil(Run.Magnitude / (self.Cell * 0.5))
	local Y = From.Y
	for Index = 1, Count do
		self:Pause()
		local X, Z = From.X + Run.X * Index / Count, From.Z + Run.Z * Index / Count
		local Floor, Grade = self:GetFloor(X, Z, Y + self.Step + 0.05, Y - self.Step)
		if not Floor or Hug and math.abs(Floor - From.Y - (To.Y - From.Y) * Index / Count) > self.Step or not self:IsClear(X, Z, Floor + self.Step + Radius * Grade, Floor + self.Height + Radius * Grade, Radius) then
			return false
		end
		Y = Floor
	end
	return math.abs(Y - To.Y) <= self.Step
end

function Pathfinding:CanCurve(From, Control, To)
	local Last = From
	for Index = 1, 8 do
		local Point = GetPoint(From, Control, To, Index / 8)
		if not self:CanWalk(Last, Point, self.Radius, true) then
			return false
		end
		Last = Point
	end
	return true
end

function Pathfinding:Smooth(Run)
	local Points, Index = { Run[1] }, 1
	while Index < #Run do
		local Good, Jump = Index + 1, 1
		while Good + Jump <= #Run and self:CanWalk(Run[Index], Run[Good + Jump], self.Wide, true) do
			Good += Jump
			Jump *= 2
		end
		local Bad = math.min(Good + Jump, #Run + 1)
		while Bad - Good > 1 do
			local Middle = (Good + Bad) // 2
			if self:CanWalk(Run[Index], Run[Middle], self.Wide, true) then
				Good = Middle
			else
				Bad = Middle
			end
		end
		table.insert(Points, Run[Good])
		Index = Good
	end
	return Points
end

function Pathfinding:AddSegment(Segments, Kind, From, Control, To, Time)
	if (To - From).Magnitude > 0.01 then
		table.insert(Segments, { Kind = Kind, From = From, Control = Control, To = To, Time = Time or GetLength(From, Control, To) / self.Speed })
	end
end

function Pathfinding:AddWalk(Segments, Run)
	local Points = self:Smooth(Run)
	local From = Points[1]
	for Index = 2, #Points - 1 do
		local Corner = Points[Index]
		local In, Out = Corner - Points[Index - 1], Points[Index + 1] - Corner
		local Cut = math.min(In.Magnitude, Out.Magnitude) / 2
		while Cut > 0.25 and not self:CanCurve(Corner - In.Unit * Cut, Corner, Corner + Out.Unit * Cut) do
			Cut /= 2
		end
		if Cut > 0.25 then
			self:AddSegment(Segments, "Walk", From, nil, Corner - In.Unit * Cut)
			self:AddSegment(Segments, "Walk", Corner - In.Unit * Cut, Corner, Corner + Out.Unit * Cut)
			From = Corner + Out.Unit * Cut
		else
			self:AddSegment(Segments, "Walk", From, nil, Corner)
			From = Corner
		end
	end
	self:AddSegment(Segments, "Walk", From, nil, Points[#Points])
end

function Pathfinding:AddAir(Segments, Kind, From, To)
	local Run = (To - From) * Vector3.new(1, 0, 1)
	if Kind == "Jump" then
		local Time = math.max(self:GetAirTime(To.Y - From.Y), Run.Magnitude / self.Speed)
		self:AddSegment(Segments, Kind, From, From + Run / 2 + Vector3.yAxis * self.Jump * Time / 2, To, Time)
	else
		self:AddSegment(Segments, Kind, From, Vector3.new(To.X, From.Y, To.Z), To, Run.Magnitude / self.Speed + math.sqrt(2 * (From.Y - To.Y) / self.Gravity))
	end
end

function Pathfinding:Build(Last)
	local Chain = {}
	while Last do
		table.insert(Chain, 1, Last)
		Last = Last.Parent
	end
	local Segments, Run = {}, { Vector3.new(Chain[1].X, Chain[1].Y, Chain[1].Z) }
	for Index = 2, #Chain do
		local Node = Chain[Index]
		local Point = Vector3.new(Node.X, Node.Y, Node.Z)
		if Node.Kind == "Walk" then
			table.insert(Run, Point)
		else
			self:AddWalk(Segments, Run)
			self:AddAir(Segments, Node.Kind, Run[#Run], Point)
			Run = { Point }
		end
	end
	self:AddWalk(Segments, Run)
	local Time = 0
	for _, Segment in Segments do
		Time += Segment.Time
	end
	return { Segments = Segments, Time = Time, Nodes = #Chain }
end

function Pathfinding:GetPocket(Spot, Limit)
	local Cell = self.Cell
	local Ix, Iz = math.round(Spot.X / Cell), math.round(Spot.Z / Cell)
	local Start = GetKey(Ix, Iz, Spot.Y)
	local Seen, Queue, Index, Open = {}, { { X = Spot.X, Y = Spot.Y, Z = Spot.Z, Ix = Ix, Iz = Iz } }, 0, self.Open[Start]
	local function Visit(_, Ix, Iz, Y)
		local Key = GetKey(Ix, Iz, Y)
		if not Seen[Key] then
			Seen[Key] = true
			Open = Open or self.Open[Key]
			table.insert(Queue, { X = Ix * Cell, Y = Y, Z = Iz * Cell, Ix = Ix, Iz = Iz })
		end
	end
	while not Open and Index < #Queue do
		self:Pause()
		Index += 1
		Open = Index > Limit
		self:Expand(Queue[Index], Visit)
	end
	if Open then
		self.Open[Start] = true
		return false
	end
	for Key in Seen do
		self.Pockets[Key] = true
	end
	return true
end

function Pathfinding:FindSpot(Goal)
	local Cell, Reach, Cells = self.Cell, self.Options.Reach or 16, {}
	for Ix = math.round((Goal.X - Reach) / Cell), math.round((Goal.X + Reach) / Cell) do
		for Iz = math.round((Goal.Z - Reach) / Cell), math.round((Goal.Z + Reach) / Cell) do
			local Distance = Vector2.new(Ix * Cell - Goal.X, Iz * Cell - Goal.Z).Magnitude
			if Distance <= Reach then
				table.insert(Cells, { Ix, Iz, Distance })
			end
		end
	end
	table.sort(Cells, function(A, B)
		return A[3] < B[3]
	end)
	for _, Item in Cells do
		self:Pause()
		local Ix, Iz = Item[1], Item[2]
		local Y = self:GetCellFloor(self.Lows, Ix, Iz, Goal.Y + self.Step + 0.05, Goal.Y - self.MaxDrop)
		local Spot = Y and Vector3.new(Ix * Cell, Y, Iz * Cell)
		if Spot and (Spot - Goal).Magnitude <= Reach and self:CanStand(Ix, Iz, Y) and not self.Pockets[GetKey(Ix, Iz, Y)] and not self:GetPocket(Spot, self.Options.Pocket or 2000) then
			return Spot
		end
	end
end

function Pathfinding:Find(Goal, From)
	local Feet = self:Update()
	local Start = From or Feet
	if not Start then
		return nil, "Not on floor"
	end
	if Workspace.StreamingEnabled and not self.Streaming then
		self.Streaming = true
		task.spawn(function()
			local Ok, Err = pcall(Players.LocalPlayer.RequestStreamAroundAsync, Players.LocalPlayer, Goal)
			self.Streaming = false
			if not Ok then
				warn("Stream failed", Err)
			end
		end)
	end
	local GoalFloor = Workspace:Raycast(Goal, Vector3.yAxis * -50, self.Params)
	self.Clock, self.Thread = os.clock(), coroutine.running()
	local Spot = if GoalFloor then self:FindSpot(GoalFloor.Position) else Goal
	if not Spot then
		return nil, "Nowhere to stand near goal"
	end
	local Cell, Speed, Options = self.Cell, self.Speed, self.Options
	local Ix, Iz = math.round(Spot.X / Cell), math.round(Spot.Z / Cell)
	local First = { X = Start.X, Y = Start.Y, Z = Start.Z, Ix = math.round(Start.X / Cell), Iz = math.round(Start.Z / Cell), G = 0 }
	local Nodes, Heap = { [GetKey(First.Ix, First.Iz, First.Y)] = First }, { { F = 0, Node = First } }
	local function Visit(From, Ix, Iz, Y, Kind, Cost)
		local Key = GetKey(Ix, Iz, Y)
		local Node, G = Nodes[Key], From.G + Cost
		if not Node then
			Node = { X = Ix * Cell, Y = Y, Z = Iz * Cell, Ix = Ix, Iz = Iz }
			Nodes[Key] = Node
		elseif Node.Closed or G >= Node.G then
			return
		end
		Node.G, Node.Parent, Node.Kind = G, From, Kind
		Push(Heap, { F = G + Vector2.new(Spot.X - Node.X, Spot.Z - Node.Z).Magnitude * (Options.Weight or 1.3) / Speed, Node = Node })
	end
	local Count, Best, BestLeft = 0, First, math.huge
	local function Finish(Node, Partial)
		local Path = self:Build(Node)
		Path.Searched, Path.Spot, Path.Partial = Count, Spot, Partial
		return Path
	end
	while #Heap > 0 do
		local Node = Pop(Heap).Node
		if not Node.Closed then
			Node.Closed = true
			if Node.Ix == Ix and Node.Iz == Iz and math.abs(Spot.Y - Node.Y) <= self.Step then
				return Finish(Node, false)
			end
			local Left = Vector2.new(Spot.X - Node.X, Spot.Z - Node.Z).Magnitude
			if Left < BestLeft then
				Best, BestLeft = Node, Left
			end
			Count += 1
			if Count > (Options.MaxNodes or 12000) then
				if Best ~= First then
					return Finish(Best, true)
				end
				return nil, "Searched " .. Count .. " nodes"
			end
			self:Expand(Node, Visit)
			self:Pause()
		end
	end
	if Best ~= First then
		return Finish(Best, true)
	end
	return nil, "No path"
end

function Pulse.GetBand(Length, Center, Base)
	local Keys = { NumberSequenceKeypoint.new(0, Base * math.clamp(math.abs(Center) / Pulse.Width, 0, 1)) }
	for _, At in { Center - Pulse.Width, Center, Center + Pulse.Width } do
		if At > 0 and At < Length then
			table.insert(Keys, NumberSequenceKeypoint.new(At / Length, Base * math.abs(At - Center) / Pulse.Width))
		end
	end
	table.insert(Keys, NumberSequenceKeypoint.new(1, Base * math.clamp(math.abs(Length - Center) / Pulse.Width, 0, 1)))
	return NumberSequence.new(Keys)
end

function Pathfinding.Draw(Path, Parent)
	local Folder = Instance.new("Folder")
	Folder.Name = "Path"
	local Anchor = Instance.new("Part")
	Anchor.Anchored, Anchor.CanCollide, Anchor.CanQuery, Anchor.CanTouch, Anchor.Transparency, Anchor.CFrame = true, false, false, false, 1, CFrame.new()
	Anchor.Parent = Folder
	local Beams, Total = {}, 0
	for _, Segment in Path.Segments do
		local From, To = Segment.From + Lift, Segment.To + Lift
		local Control = if Segment.Control then Segment.Control + Lift else From:Lerp(To, 0.5)
		local Start, Finish = Instance.new("Attachment"), Instance.new("Attachment")
		Start.CFrame, Finish.CFrame = Face(From, Control - From), Face(To, To - Control)
		Start.Parent, Finish.Parent = Anchor, Anchor
		local Length = GetLength(From, Segment.Control and Control, To)
		for _, Layer in Layers do
			local Beam = Instance.new("Beam")
			Beam.Attachment0, Beam.Attachment1 = Start, Finish
			Beam.CurveSize0, Beam.CurveSize1 = (Control - From).Magnitude * 2 / 3, (To - Control).Magnitude * 2 / 3
			Beam.Width0, Beam.Width1, Beam.FaceCamera, Beam.LightEmission, Beam.LightInfluence = Layer.Width, Layer.Width, true, 1, 0
			Beam.Segments = if Segment.Control then 40 else 1
			Beam.Color = ColorSequence.new(if Layer.White then Color3.new(1, 1, 1) else Colors[Segment.Kind])
			Beam.Transparency = NumberSequence.new(Layer.Transparency)
			Beam.Parent = Folder
			if Layer.Transparency > 0 then
				table.insert(Beams, { Beam = Beam, Start = Total, Length = Length, Base = Layer.Transparency })
			end
		end
		Total += Length
	end
	local Connection = RunService.RenderStepped:Connect(function()
		local Center = os.clock() * Pulse.Speed % (Total + Pulse.Gap)
		for _, Item in Beams do
			local At = Center - Item.Start
			local Lit = At > -Pulse.Width and At < Item.Length + Pulse.Width
			if Lit or Item.Lit then
				Item.Lit = Lit
				Item.Beam.Transparency = if Lit then Pulse.GetBand(Item.Length, At, Item.Base) else NumberSequence.new(Item.Base)
			end
		end
	end)
	Folder.Destroying:Connect(function()
		Connection:Disconnect()
	end)
	Folder.Parent = Parent or Workspace
	return Folder
end

return Pathfinding
