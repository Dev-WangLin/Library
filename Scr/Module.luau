local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local PathfindingService = cloneref(game:GetService("PathfindingService"))

local LocalPlayer = Players.LocalPlayer
local Flat, Up, Zero = Vector3.new(1, 0, 1), Vector3.yAxis, Vector3.zero
local Retarget, Arrive, Stray, Rise, FloorLift, FloorDrop = 6, 1.2, 6, 3, 3, 12
local StreamStep, StreamHeight, StreamWait = 16, 200, 3
local WallBox, WallSize, WallLook = Vector3.new(1.6, 2, 0.8), Vector3.new(4, 12, 4), 10
local WallNear, WallFar, WallTries = 8, 120, 25
local JumpAction = Enum.PathWaypointAction.Jump
local Pathfinding = {}
Pathfinding.__index = Pathfinding

function Pathfinding.new(Character, Options)
	Options = Options or {}
	local Self = setmetatable({ Character = Character, Humanoid = Character:FindFirstChildOfClass("Humanoid"), Index = 1 }, Pathfinding)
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
	for _, Route in { self.Route or false, self.Pending or false } do
		if Route then
			Route:Destroy()
		end
	end
	for _, Wall in self.Walls do
		Wall:Destroy()
	end
	table.clear(self.Walls)
	self.Connection, self.Route, self.Pending, self.Goal, self.Waypoints, self.Reason, self.Loading, self.Stale = nil, nil, nil, nil, nil, nil, nil, nil
	self.Facing = nil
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

function Pathfinding:Request(Feet, Goal)
	local Route = PathfindingService:CreatePath(self.Agent)
	self.Pending, self.Goal = Route, Goal
	local function Fail(Reason)
		Route:Destroy()
		self.Reason, self.Pending = Reason, nil
	end
	task.spawn(function()
		if Workspace.StreamingEnabled then
			self.Loading = true
			self:Stream(Feet, Goal, Route)
			if self.Pending ~= Route then
				return
			end
			self.Loading = nil
		end
		local Floor = self:GetFloor(Goal)
		if not Floor then
			Fail("NoFloor")
			return
		end
		local Points
		for Try = 1, WallTries do
			local Ok, Err = pcall(Route.ComputeAsync, Route, Feet, Floor)
			if self.Pending ~= Route then
				return
			end
			Points = Ok and Route.Status == Enum.PathStatus.Success and Route:GetWaypoints()
			if not Points or #Points == 0 then
				Fail(if Ok then Route.Status.Name else tostring(Err))
				return
			end
			local Position, Direction = self:FindWall(Points, math.min(2, #Points), #Points, Feet)
			if not Position or ((Position - Feet) * Flat).Magnitude > WallFar then
				break
			elseif Try == WallTries then
				Fail("Wall")
				return
			end
			if not self:AddWall(Position, Direction) then
				task.wait(0.1)
				if self.Pending ~= Route then
					return
				end
			end
			if self.Humanoid.FloorMaterial ~= Enum.Material.Air then
				Feet = self:GetFeet()
			end
		end
		if (Points[#Points].Position - Floor).Magnitude > self.Agent.WaypointSpacing then
			Fail("UnreachableEnd")
			return
		end
		if self.Connection then
			self.Connection:Disconnect()
		end
		if self.Route then
			self.Route:Destroy()
		end
		self.Route, self.Waypoints, self.Index, self.Stale, self.Pending = Route, Points, math.min(2, #Points), nil, nil
		self.Facing = nil
		self.Connection = Route.Blocked:Connect(function(Index)
			if self.Route == Route and Index >= self.Index then
				self.Stale = true
			end
		end)
	end)
end

function Pathfinding:Stream(From, Goal, Route)
	local Offset = (Goal - From) * Flat
	local Distance, Until = Offset.Magnitude, os.clock() + StreamWait
	for Step = 0, Distance + StreamStep, StreamStep do
		local Point = if Distance > 0 then From + Offset.Unit * math.min(Step, Distance) else Goal
		if not self:HasGround(Point) then
			local Done = false
			task.spawn(function()
				pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, Point, StreamWait)
				Done = true
			end)
			while not Done and not self:HasGround(Point) do
				if self.Pending ~= Route or os.clock() >= Until then
					return
				end
				task.wait(0.1)
			end
		end
	end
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
				return Hit.Position, Direction
			end
		end
		From = Point.Position
	end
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
		if Grounded and self.Index <= #Points and self:IsOff(Feet) then
			self.Stale = true
		end
		if Grounded and self.Index <= #Points then
			local Position = self:FindWall(Points, self.Index, math.min(self.Index + WallLook, #Points), Feet)
			self.Facing = Position ~= nil and ((Position - Feet) * Flat).Magnitude <= WallNear
			self.Stale = self.Stale or Position ~= nil
		end
	end
	if self.Goal and not self.Pending and (Goal - self.Goal).Magnitude > (if Points and self.Index > #Points then Arrive else Retarget) then
		self.Stale = true
	end
	if Grounded and not self.Pending and (self.Stale or not self.Goal) then
		self:Request(Feet, Goal)
	end
	if not Points or self.Index > #Points then
		return if self.Loading then "Loading" elseif Points and not self.Pending then "End" else "Searching", Zero, false
	end
	if self.Facing and self.Pending then
		return "Searching", Zero, false
	end
	if not Grounded and self:HasReached(self.Index, Grounded) then
		return "Moving", Zero, false
	end
	local Point = Points[self.Index]
	local Toward = (Point.Position - Feet) * Flat
	return "Moving", if Toward.Magnitude > 0.01 then Toward.Unit else Zero, Grounded and Point.Action == JumpAction
end

return Pathfinding
