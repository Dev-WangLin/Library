local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local PathfindingService = cloneref(game:GetService("PathfindingService"))

local LocalPlayer = Players.LocalPlayer
local Flat, Up, Zero = Vector3.new(1, 0, 1), Vector3.yAxis, Vector3.zero
local Retarget, Arrive, Stray, Rise, FloorLift, FloorDrop = 6, 1.2, 6, 3, 3, 12
local StreamStep, StreamHeight, StreamWait = 16, 200, 3
local Turns = { 0, 30, -30, 60, -60, 90, -90, 120, -120, 150, -150 }
local WallBox, WallSize, WallLook = Vector3.new(1.6, 2, 0.8), Vector3.new(4, 12, 4), 10
local WallNear, WallClear, WallFar, WallTries = 8, 45, 120, 25
local BodyBox, HopBox, HopHeight = Vector3.new(1.8, 2.4, 0.2), Vector3.new(1.8, 4, 0.2), 5.4
local JumpAction = Enum.PathWaypointAction.Jump
local Pathfinding = {}
Pathfinding.__index = Pathfinding

function Pathfinding.new(Character, Options)
	Options = Options or {}
	local Self = setmetatable({ Character = Character, Humanoid = Character:FindFirstChildOfClass("Humanoid"), Index = 1, Side = 1 }, Pathfinding)
	Self.Root = Self.Humanoid.RootPart
	Self.World = Character:FindFirstAncestorWhichIsA("WorldRoot")
	Self.Leg = if Self.Humanoid.RigType == Enum.HumanoidRigType.R6 then Character["Left Leg"].Size.Y else 0
	Self.Walls = {}
	local Costs = table.clone(Options.Costs or {})
	Costs.Wall = math.huge
	Self.Params = RaycastParams.new()
	Self.Params.FilterDescendantsInstances = { Character, Options.Ignore }
	Self.Params.RespectCanCollide = true
	Self.Agent = {
		AgentRadius = Options.Radius or math.ceil((Self.Root.Size * Flat).Magnitude / 2),
		AgentHeight = Options.Height or 5,
		AgentCanJump = true,
		WaypointSpacing = Options.Spacing or 4,
		Costs = Costs,
	}
	return Self
end

function Pathfinding:Clear()
	if self.Connection then
		self.Connection:Disconnect()
	end
	if self.Route then
		self.Route:Destroy()
	end
	for _, Wall in self.Walls do
		Wall:Destroy()
	end
	table.clear(self.Walls)
	self.Connection, self.Route, self.Pending, self.Goal, self.Waypoints = nil, nil, nil, nil, nil
	self.Reason, self.Loading, self.Stale, self.Facing = nil, nil, nil, nil
	self.Index = 1
end

function Pathfinding:Destroy()
	self:Clear()
	self.Destroyed = true
end

function Pathfinding:GetFeet()
	local Root = self.Root
	return Root.Position - Up * (Root.Size.Y / 2 + self.Leg + self.Humanoid.HipHeight)
end

function Pathfinding:GetFloor(Position)
	local Hit = self.World:Raycast(Position + Up * FloorLift, -Up * FloorDrop, self.Params)
	return Hit and Hit.Position
end

function Pathfinding:GetStart()
	local Points, Feet = self.Waypoints, self:GetFeet()
	if self.Humanoid.FloorMaterial == Enum.Material.Air then
		return if Points and Points[self.Index] then Points[self.Index].Position else self:GetFloor(Feet) or Feet
	elseif not Points or self.Facing then
		return Feet
	end
	local Left, Last = math.min((self.Root.AssemblyLinearVelocity * Flat).Magnitude * 0.12, 6), Feet
	for Index = self.Index, #Points do
		local Point = Points[Index]
		local Line = Point.Position - Last
		if Point.Action == JumpAction then
			break
		elseif Line.Magnitude >= Left then
			return if Left > 0.1 then Last + Line.Unit * Left else Last
		end
		Left -= Line.Magnitude
		Last = Point.Position
	end
	return Last
end

function Pathfinding:Compute(From, Goal)
	local Route = PathfindingService:CreatePath(self.Agent)
	local Ok, Err = pcall(Route.ComputeAsync, Route, From, Goal)
	local Points = Ok and Route.Status == Enum.PathStatus.Success and Route:GetWaypoints()
	local Reason = if not Ok then tostring(Err) elseif not Points or #Points == 0 then Route.Status.Name elseif (Points[#Points].Position - Goal).Magnitude > self.Agent.WaypointSpacing then "UnreachableEnd" else nil
	if Reason then
		Route:Destroy()
		return nil, Reason
	end
	return Points, Route
end

function Pathfinding:ComputeNear(From, Goal)
	local Found, Left = {}, 0
	for Index = 0, 15 do
		local Spot = self:GetFloor(Goal + CFrame.Angles(0, Index * math.pi / 4, 0).LookVector * (if Index < 8 then 4 else 8))
		if Spot then
			Left += 1
			task.spawn(function()
				local Points, Route = self:Compute(From, Spot)
				if Points then
					Found[Index] = { Points = Points, Route = Route }
				end
				Left -= 1
			end)
		end
	end
	while Left > 0 do
		task.wait()
	end
	local Best
	for Index = 0, 15 do
		if Found[Index] and not Best then
			Best = Found[Index]
		elseif Found[Index] then
			Found[Index].Route:Destroy()
		end
	end
	if Best then
		return Best.Points, Best.Route
	end
	return nil, "NoPath"
end

function Pathfinding:Use(Points, Route, Stale)
	if self.Connection then
		self.Connection:Disconnect()
	end
	if self.Route then
		self.Route:Destroy()
	end
	self.Route, self.Waypoints, self.Index = Route, Points, math.min(2, #Points)
	self.Stale, self.Pending, self.Facing = Stale, nil, nil
	self.Connection = Route.Blocked:Connect(function(Index)
		if self.Route == Route and Index >= self.Index then
			self.Stale = true
		end
	end)
end

function Pathfinding:Request(Goal)
	local Job = {}
	self.Pending, self.Goal = Job, Goal
	for Index = #self.Walls, 1, -1 do
		if (self.Walls[Index].Position - self.Root.Position).Magnitude > 200 then
			self.Walls[Index]:Destroy()
			table.remove(self.Walls, Index)
		end
	end
	local function Fail(Reason)
		self.Reason, self.Pending = Reason, nil
	end
	local function Load()
		self.Loading = true
		local Missing = Workspace.StreamingEnabled and self:Stream(self:GetFeet(), Goal, Job)
		if self.Pending == Job then
			self.Loading = nil
		end
		return Missing
	end
	task.spawn(function()
		local Floor, Loaded = self:GetFloor(Goal), false
		if not Floor then
			Load()
			Floor, Loaded = self:GetFloor(Goal), true
		end
		if self.Pending ~= Job then
			return
		elseif not Floor then
			Fail("NoFloor")
			return
		end
		for _ = 1, WallTries do
			local From = self:GetStart()
			local Points, Route = self:Compute(From, Floor)
			if not Points and self.Loose and self.Pending == Job then
				Points, Route = self:ComputeNear(From, Floor)
			end
			if self.Pending ~= Job then
				if Points then
					Route:Destroy()
				end
				return
			elseif not Points then
				if Loaded or not Load() then
					if self.Pending == Job then
						Fail(Route)
					end
					return
				end
				Loaded = true
			else
				local Near, Marked = self:MarkWalls(Points, From)
				if not Near or Near > WallClear then
					self:Use(Points, Route, Marked or nil)
					return
				end
				Route:Destroy()
				if not Marked then
					task.wait(0.1)
				end
			end
			if self.Pending ~= Job then
				return
			end
		end
		Fail("Wall")
	end)
end

function Pathfinding:Stream(From, Goal, Job)
	local Offset = (Goal - From) * Flat
	local Distance, Until = Offset.Magnitude, os.clock() + StreamWait
	local Missing, Left, Last = {}, 0, nil
	for Step = 0, Distance + StreamStep, StreamStep do
		local Point = if Distance > 0 then From + Offset.Unit * math.min(Step, Distance) else Goal
		if not self:HasGround(Point) then
			table.insert(Missing, Point)
			if not Last or (Point - Last).Magnitude >= StreamStep * 4 or Step >= Distance then
				Last = Point
				Left += 1
				task.spawn(function()
					pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, Point, StreamWait)
					Left -= 1
				end)
			end
		end
	end
	while #Missing > 0 and Left > 0 and os.clock() < Until and self.Pending == Job do
		task.wait()
		for Index = #Missing, 1, -1 do
			if self:HasGround(Missing[Index]) then
				table.remove(Missing, Index)
			end
		end
	end
	return Last ~= nil
end

function Pathfinding:HasGround(Point)
	return self.World:Raycast(Point + Up * StreamHeight, -Up * StreamHeight * 2, self.Params) ~= nil
end

function Pathfinding:HasReached(Index, Grounded)
	local Points = self.Waypoints
	local Normal = (Points[math.max(Index - 1, 1)].Position - Points[Index].Position) * Flat
	if Normal.Magnitude < 0.001 then
		return true
	end
	Normal = Normal.Unit
	return Normal:Dot(self.Root.Position - Points[Index].Position) < (if Grounded then math.max(1, -Normal:Dot(self.Root.AssemblyLinearVelocity) / 16) else 0)
end

function Pathfinding:MustLand(Index)
	local Point, Next = self.Waypoints[Index], self.Waypoints[Index + 1]
	return not Next or Point.Action == JumpAction and Next.Action == JumpAction
end

function Pathfinding:IsOff(Feet)
	local Points = self.Waypoints
	local From, To = Points[math.max(self.Index - 1, 1)].Position, Points[self.Index].Position
	local Line = To - From
	local Offset = Feet - (From + Line * math.clamp((Feet - From):Dot(Line) / math.max(Line:Dot(Line), 0.001), 0, 1))
	return (Offset * Flat).Magnitude > Stray or math.abs(Offset.Y) > Rise
end

function Pathfinding:FindWall(Points, First, Last, From)
	for Index = First, Last do
		local Point = Points[Index]
		local Line = Point.Position - From
		if Point.Action ~= JumpAction and (Line * Flat).Magnitude > 0.05 then
			local Direction, Start = (Line * Flat).Unit, From + Up * 3
			local Hit = self.World:Blockcast(CFrame.lookAt(Start, Start + Direction), WallBox, Line, self.Params)
			if Hit and Hit.Normal:Dot(Direction) < -0.5 and math.abs(Hit.Normal.Y) < 0.5 then
				return Hit.Position, Direction, Index
			end
		end
		From = Point.Position
	end
end

function Pathfinding:MarkWalls(Points, From)
	local Index, Last, Start, Near, Marked = math.min(2, #Points), math.min(#Points, 35), From, nil, false
	while Index <= Last do
		local Position, Direction, At = self:FindWall(Points, Index, Last, From)
		local Away = Position and ((Position - Start) * Flat).Magnitude
		if not Position or Away > WallFar then
			break
		end
		Near = Near or Away
		Marked = self:AddWide(Position, Direction) or Marked
		Index, From = At + 1, Points[At].Position
	end
	return Near, Marked
end

function Pathfinding:AddWide(Position, Direction)
	local Added, Side = self:AddWall(Position, Direction), Direction:Cross(Up)
	for _, Sign in { 1, -1 } do
		for Step = 1, 6 do
			local Hit = self.World:Raycast(Position + Side * Sign * Step * 4 - Direction * 2.5, Direction * 4.5, self.Params)
			if not Hit or Hit.Normal:Dot(Direction) > -0.5 then
				break
			end
			Added = self:AddWall(Hit.Position, Direction) or Added
		end
	end
	return Added
end

function Pathfinding:GetOpen(Way, Length, From)
	local Last, Open = From or self:GetFeet(), 0
	while Open < Length do
		local Step = math.min(2, Length - Open)
		local Floor = self.World:Raycast(Last + Way * Step + Up * 3.5, -Up * 10.5, self.Params)
		if not Floor or Floor.Position.Y - Last.Y > 2.5 then
			break
		end
		local Start = Last + Up * 3.2
		local Hit = self.World:Blockcast(CFrame.lookAt(Start, Start + Way), BodyBox, Floor.Position - Last, self.Params)
		if Hit and Hit.Normal.Y < 0.5 then
			break
		end
		Last, Open = Floor.Position, Open + Step
	end
	return Open, Last
end

function Pathfinding:CanHop(Way)
	local Feet = self:GetFeet()
	local Start = Feet + Up * (HopHeight + 2.2)
	if self.Humanoid.FloorMaterial == Enum.Material.Air or self.World:Raycast(Feet + Up * 3, Up * (HopHeight + 1.5), self.Params) then
		return false
	elseif self.World:Blockcast(CFrame.lookAt(Start, Start + Way), HopBox, Way * 4.5, self.Params) then
		return false
	end
	local Floor = self.World:Raycast(Feet + Way * 4.5 + Up * HopHeight, -Up * (HopHeight + 2), self.Params)
	return Floor ~= nil and Floor.Position.Y - Feet.Y > 1 and Floor.Normal.Y > 0.5
end

function Pathfinding:GoAround(Way, Length)
	local Best, BestOpen = Zero, 1.5
	for _, Angle in Turns do
		local Turned = CFrame.Angles(0, math.rad(Angle * self.Side), 0) * Way
		local Open = self:GetOpen(Turned, Length)
		if Open >= Length * 0.9 then
			if Angle < 0 then
				self.Side = -self.Side
			end
			return Turned, false
		elseif Angle == 0 and Open <= 3 and self:CanHop(Way) then
			return Way, true
		elseif Open > BestOpen then
			Best, BestOpen = Turned, Open
		end
	end
	return Best, false
end

function Pathfinding:Steer(Goal)
	local Offset = (Goal - self.Root.Position) * Flat
	if Offset.Magnitude <= 1 then
		return Zero, false
	end
	return self:GoAround(Offset.Unit, math.min(6, Offset.Magnitude))
end

function Pathfinding:AddWall(Position, Direction)
	for _, Wall in self.Walls do
		local Offset = Wall.CFrame:PointToObjectSpace(Position)
		if math.max(math.abs(Offset.X), math.abs(Offset.Z)) <= WallSize.X / 2 + 0.1 and math.abs(Offset.Y) <= WallSize.Y / 2 then
			return false
		end
	end
	local Center = Position + Direction * WallSize.Z / 2
	local Wall = Instance.new("Part")
	Wall.Anchored, Wall.CanCollide, Wall.CanTouch, Wall.Transparency = true, false, false, 1
	Wall.Size, Wall.CFrame = WallSize, CFrame.lookAt(Center, Center + Direction)
	local Modifier = Instance.new("PathfindingModifier")
	Modifier.Label, Modifier.Parent = "Wall", Wall
	Wall.Parent = self.World
	table.insert(self.Walls, Wall)
	return true
end

function Pathfinding:CanDash(Direction, Distance)
	if not self.Waypoints or self.Reason or self.Stale or Distance <= 0 or Direction.Magnitude < 0.01 or self.Humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end
	local Feet = self:GetFeet()
	for Index = self.Index, #self.Waypoints do
		local Point = self.Waypoints[Index]
		local Offset = Point.Position - Feet
		local Along = (Offset * Flat):Dot(Direction)
		if Along <= 0 or Point.Action == JumpAction or math.abs(Offset.Y) > 1 or (Offset * Flat - Direction * Along).Magnitude > 1.5 then
			return false
		end
		if Along >= Distance then
			return true
		end
	end
	return false
end

function Pathfinding:Step(Goal, Direct)
	local Humanoid = self.Humanoid
	if self.Destroyed or Humanoid.Health <= 0 then
		return "Stopped", Zero, false
	end
	local Group = self.Root.CollisionGroup
	if self.Params.CollisionGroup ~= Group then
		self.Params.CollisionGroup = Group
	end
	local Feet = self:GetFeet()
	if Direct then
		local Offset = (Goal - Feet) * Flat
		if Offset.Magnitude <= 1 then
			return "End", Zero, false
		end
		local Ahead = self:GetFloor(Feet + Offset.Unit * math.min(2, Offset.Magnitude))
		if not Ahead or Ahead.Y < Feet.Y - Rise then
			return "NoPath", Zero, false
		end
		return "Moving", Offset.Unit, false
	end
	local Grounded = Humanoid.FloorMaterial ~= Enum.Material.Air
	if self.Reason and (Goal - self.Goal).Magnitude > Retarget then
		self:Clear()
	end
	if self.Reason then
		return "NoPath", Zero, false
	end
	local Points = self.Waypoints
	if Points then
		while self.Index <= #Points and self:HasReached(self.Index, Grounded) and (Grounded or not self:MustLand(self.Index)) do
			self.Index += 1
		end
		if Grounded and self.Index <= #Points then
			local Position, Direction = self:FindWall(Points, self.Index, math.min(self.Index + WallLook, #Points), Feet)
			self.Facing = Position ~= nil and ((Position - Feet) * Flat).Magnitude <= WallNear
			if Position and not self.Pending then
				self:AddWide(Position, Direction)
			end
			self.Stale = self.Stale or Position ~= nil or self:IsOff(Feet)
		end
	end
	if self.Goal and not self.Pending and (Goal - self.Goal).Magnitude > (if Points and self.Index > #Points then Arrive else Retarget) then
		self.Stale = true
	end
	if Grounded and not self.Pending and (self.Stale or not self.Goal) then
		self:Request(Goal)
	end
	if not Points or self.Index > #Points then
		if Points and not self.Pending then
			return "End", Zero, false
		end
		return if self.Loading then "Loading" else "Searching", self:Steer(Goal)
	elseif self.Facing then
		return "Searching", self:Steer(Points[math.min(self.Index + 2, #Points)].Position)
	elseif not Grounded and self:HasReached(self.Index, Grounded) then
		return "Moving", Zero, false
	end
	local Point = Points[self.Index]
	local Toward = (Point.Position - Feet) * Flat
	return "Moving", if Toward.Magnitude > 0.01 then Toward.Unit else Zero, Grounded and Point.Action == JumpAction
end

return Pathfinding
