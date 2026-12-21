local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local PathfindingService = cloneref(game:GetService("PathfindingService"))

local LocalPlayer = Players.LocalPlayer
local Flat = Vector3.new(1, 0, 1)
local Reach, Rise, Stray, Retarget, Climb, Slow, Ahead = 1.2, 3, 4, 6, 1, 0.5, 2

local Pathfinding = {}
Pathfinding.__index = Pathfinding

function Pathfinding.new(Character, Options)
	Options = Options or {}
	local Self = setmetatable({ Character = Character, Humanoid = Character:FindFirstChildOfClass("Humanoid"), Index = 1 }, Pathfinding)
	Self.Root = Self.Humanoid.RootPart
	Self.Leg = if Self.Humanoid.RigType == Enum.HumanoidRigType.R6 then Character["Left Leg"].Size.Y else nil
	Self.Spacing = Options.Spacing or 4
	Self.Params = RaycastParams.new()
	Self.Params.FilterDescendantsInstances = { Character }
	Self.Route = PathfindingService:CreatePath({
		AgentRadius = Options.Radius or 2.5,
		AgentHeight = Options.Height or 5,
		AgentCanJump = true,
		WaypointSpacing = Self.Spacing,
		Costs = Options.Costs,
	})
	Self.Connection = Self.Route.Blocked:Connect(function(Blocked)
		if Blocked >= Self.Index then
			Self.Dirty = true
		end
	end)
	return Self
end

function Pathfinding:Destroy()
	self.Destroyed = true
	self.Connection:Disconnect()
end

function Pathfinding:Clear()
	self.Waypoints, self.Goal, self.Reason, self.Result, self.Dirty, self.Index = nil, nil, nil, nil, nil, 1
end

function Pathfinding:GetFeet()
	local Root = self.Root
	return Root.Position - Vector3.yAxis * (Root.Size.Y / 2 + (self.Leg or self.Humanoid.HipHeight))
end

function Pathfinding:FindIndex(Waypoints)
	local Feet, Best, Near = self:GetFeet(), 1, math.huge
	for Index, Point in Waypoints do
		local Gap = (Point.Position - Feet).Magnitude
		if Gap < Near then
			Best, Near = Index, Gap
		end
	end
	local Next = Waypoints[Best + 1]
	if Next and (Next.Position - Feet).Magnitude < (Next.Position - Waypoints[Best].Position).Magnitude then
		Best += 1
	end
	return Best
end

function Pathfinding:IsOff(Feet)
	local From, To = self.Waypoints[math.max(self.Index - 1, 1)].Position, self.Waypoints[self.Index].Position
	local Line = To - From
	local Close = From + Line * math.clamp((Feet - From):Dot(Line) / math.max(Line:Dot(Line), 0.001), 0, 1)
	local Offset = Feet - Close
	return Vector2.new(Offset.X, Offset.Z).Magnitude > Stray or math.abs(Offset.Y) > Rise
end

function Pathfinding:Load(Goal)
	if self.Loading then
		return
	end
	self.Loading = true
	task.spawn(function()
		local Ok, Err = pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, Goal)
		self.Loading = false
		if not Ok then
			warn("Stream failed", Err)
		end
	end)
end

function Pathfinding:Request(Goal)
	self.Computing, self.Dirty = true, false
	local Start = self:GetFeet()
	task.spawn(function()
		local Ok, Err = pcall(self.Route.ComputeAsync, self.Route, Start, Goal)
		self.Computing = false
		if self.Destroyed then
			return
		elseif not Ok then
			self.Result = { Goal = Goal, Reason = tostring(Err) }
		elseif self.Route.Status == Enum.PathStatus.Success then
			self.Result = { Goal = Goal, Waypoints = self.Route:GetWaypoints() }
		else
			self.Result = { Goal = Goal, Reason = self.Route.Status.Name }
		end
	end)
end

function Pathfinding:Step(Goal)
	local Result = self.Result
	if Result then
		self.Result = nil
		if (Result.Goal - Goal).Magnitude <= Retarget then
			self.Waypoints, self.Goal, self.Reason = Result.Waypoints, Result.Goal, Result.Reason
			self.Index = if Result.Waypoints then math.max(self:FindIndex(Result.Waypoints), 2) else 1
		end
	end
	local Feet = self:GetFeet()
	local Grounded = self.Humanoid.FloorMaterial ~= Enum.Material.Air
	local Waypoints = self.Waypoints
	local Need = not self.Goal or (self.Goal - Goal).Magnitude > Retarget or self.Dirty or (Waypoints ~= nil and Grounded and self.Index <= #Waypoints and self:IsOff(Feet))
	if Need and Grounded and not self.Computing then
		if Workspace:Raycast(Goal + Vector3.yAxis * 3, Vector3.yAxis * -12, self.Params) then
			self:Request(Goal)
		else
			self:Load(Goal)
			local Toward = (Goal - Feet) * Flat
			return "Loading", if Toward.Magnitude > 0.01 then Toward.Unit else Vector3.zero, false
		end
	end
	if not Waypoints then
		return if self.Reason then "NoPath" else "Searching", Vector3.zero, false
	end
	local Index, Count = self.Index, #Waypoints
	while Index <= Count do
		local Offset = Waypoints[Index].Position - Feet
		if Vector2.new(Offset.X, Offset.Z).Magnitude < Reach and math.abs(Offset.Y) <= Rise then
			Index += 1
		else
			break
		end
	end
	self.Index = Index
	if Index > Count then
		return "End", Vector3.zero, false
	end
	local Point = Waypoints[Index]
	local Toward = (Point.Position - Feet) * Flat
	local From = Waypoints[math.max(Index - 1, 1)].Position
	local Line = (Point.Position - From) * Flat
	local Along = math.clamp(((Feet - From) * Flat):Dot(Line) / math.max(Line:Dot(Line), 0.001), 0, 1)
	local Aim = (From + (Point.Position - From) * math.min(Along + Ahead / math.max(Line.Magnitude, 0.001), 1) - Feet) * Flat
	local Jump = Grounded
		and (
			Point.Action == Enum.PathWaypointAction.Jump and Toward.Magnitude <= self.Spacing + Reach
			or Point.Position.Y - Feet.Y > Climb and (self.Root.AssemblyLinearVelocity * Flat).Magnitude < self.Humanoid.WalkSpeed * Slow
		)
	return "Moving", if Aim.Magnitude > 0.01 then Aim.Unit else Vector3.zero, Jump
end

return Pathfinding
