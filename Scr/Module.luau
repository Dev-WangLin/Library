local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local PathfindingService = cloneref(game:GetService("PathfindingService"))

local LocalPlayer = Players.LocalPlayer
local Flat, Up = Vector3.new(1, 0, 1), Vector3.yAxis
local Reach, Rise, Stray, Retarget = 1.2, 3, 4, 6
local Steep = math.cos(math.rad(75)) + 0.001
local JumpAction = Enum.PathWaypointAction.Jump
local Pathfinding = {}
Pathfinding.__index = Pathfinding

function Pathfinding.new(Character, Options)
	Options = Options or {}
	local Self = setmetatable({ Character = Character, Humanoid = Character:FindFirstChildOfClass("Humanoid") }, Pathfinding)
	Self.Root = Self.Humanoid.RootPart
	Self.World = Character:FindFirstAncestorWhichIsA("WorldRoot")
	Self.Leg = if Self.Humanoid.RigType == Enum.HumanoidRigType.R6 then Character["Left Leg"].Size.Y else 0
	Self.Width = math.max(Self.Root.Size.X, Self.Root.Size.Z)
	Self.Height = Options.Height or 5
	Self.Spacing = Options.Spacing or 4
	Self.Body = Vector3.new(Self.Width, Self.Height - 0.2, 0.1)
	Self.Head = Vector3.new(Self.Width, 0.1, Self.Width)
	Self.Params = RaycastParams.new()
	Self.Params.FilterDescendantsInstances = { Character, Options.Ignore }
	Self.Params.RespectCanCollide = true
	Self.Agent = {
		AgentRadius = Options.Radius or math.ceil((Self.Root.Size * Flat).Magnitude / 2),
		AgentHeight = Self.Height,
		AgentCanJump = true,
		WaypointSpacing = Self.Spacing,
		Costs = Options.Costs,
	}
	return Self
end

function Pathfinding:Clear()
	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
	if self.Route then
		self.Route:Destroy()
		self.Route = nil
	end
	self.Goal, self.Waypoints, self.Reason, self.Loading, self.Dirty = nil, nil, nil, nil, nil
	self.Corner, self.Exit, self.LastBlock, self.Best, self.Short = nil, nil, nil, nil, nil
	self.Takeoff, self.Airborne, self.FailedJump, self.Jumped, self.AirHeading = nil, nil, nil, nil, nil
	self.Partial, self.JumpedFrom = nil, nil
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

function Pathfinding:GetFloor(Position, Range)
	local Lift = Range or Rise
	local Hit = self.World:Raycast(Position + Up * Lift, -Up * (2 * Lift + 2 * Rise), self.Params)
	return Hit and Hit.Position
end

function Pathfinding:CheckBody(Feet, Direction, Distance)
	local Center = Feet + Up * (self.Height - self.Body.Y / 2)
	return self.World:Blockcast(CFrame.lookAt(Center, Center + Direction), self.Body, Direction * Distance, self.Params)
end

function Pathfinding:CanDash(Direction, Distance)
	if not self.Waypoints or self.Reason or self.Dirty or self.Exit or self.Short or self.Takeoff then
		return false
	end
	if Distance <= 0 or Direction.Magnitude < 0.01 or self.Humanoid.FloorMaterial == Enum.Material.Air then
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
			return not self:CheckBody(Feet, Direction, Distance + self.Width / 2)
		end
	end
	return false
end

function Pathfinding:FindPassage(Feet, Direction, Distance)
	local Side = Direction:Cross(Up) * (self.Width + Reach)
	local Next = self.Waypoints and self.Waypoints[self.Index + 1]
	if Next and Side:Dot(Next.Position - Feet) < 0 then
		Side = -Side
	end
	local Forward = Direction * (Distance + self.Width + Reach)
	for Sign = 1, -1, -2 do
		local Across = Side * Sign
		local Corner = self:GetFloor(Feet + Across)
		local Mid = Corner and self:GetFloor(Corner + Forward / 2, Reach)
		local Exit = Mid and self:GetFloor(Corner + Forward)
		if Exit and math.abs(Corner.Y - Feet.Y) <= Reach and math.abs(Mid.Y - Corner.Y) <= Reach and math.abs(Exit.Y - Mid.Y) <= Reach
			and not self:CheckBody(Feet, Across.Unit, Across.Magnitude + self.Width / 2)
			and not self:CheckBody(Corner, Direction, Forward.Magnitude + self.Width / 2) then
			return Corner, Exit
		end
	end
	return nil, nil
end

function Pathfinding:GetJumpHeight()
	local Humanoid = self.Humanoid
	if not Humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
		return 0
	end
	return if Humanoid.UseJumpPower then Humanoid.JumpPower ^ 2 / (2 * Workspace.Gravity) else Humanoid.JumpHeight
end

function Pathfinding:CanJumpOver(Feet, Direction, Hit, Height)
	local Head = CFrame.new(Feet + Up * self.Height)
	if self.World:Blockcast(Head, self.Head, Up * Height, self.Params) then
		return false
	end
	if not Hit then
		return true
	end
	local Distance = Hit.Distance + self.Width
	local Top = Feet + Up * Height
	if Hit.Normal.Y > 0.001 and Hit.Normal:Dot(Direction) < 0 then
		return true
	end
	if self:CheckBody(Top, Direction, Distance) then
		return false
	end
	local Flight = 2 * math.sqrt(2 * Height / Workspace.Gravity)
	local Landing = Top + Direction * math.max(Distance, self.Humanoid.WalkSpeed * Flight)
	local Floor = self.World:Raycast(Landing, -Up * (Height + Rise), self.Params)
	return Floor and Floor.Normal.Y > Steep
end

function Pathfinding:Steer(Feet, Target, Jump, Grounded)
	local Humanoid = self.Humanoid
	local Offset = Target - Feet
	local Toward = Offset * Flat
	local Distance = Toward.Magnitude
	local Direction = if Distance > 0.01 then Toward.Unit else Vector3.zero
	if not Grounded then
		self.Best = nil
		return "Moving", Direction, false
	end
	if Humanoid.WalkSpeed <= 0 then
		self.Best = nil
		return "Waiting", Vector3.zero, false
	end
	local Now = os.clock()
	if not self.Best or Offset.Magnitude < self.Best - math.min(0.2, Humanoid.WalkSpeed * 0.1) then
		self.Best, self.ProgressAt = Offset.Magnitude, Now
	end
	local Stuck = Now - self.ProgressAt > math.max(0.45, self.Width / Humanoid.WalkSpeed)
	local Ahead = math.min(Distance + self.Width / 2, self.Width / 2 + Humanoid.WalkSpeed * 0.12)
	local Hit = Distance > 0.01 and self:CheckBody(Feet, Direction, Ahead)
	local Slope = Hit and Hit.Normal.Y > 0.001 and Hit.Normal:Dot(Direction) < 0
	local Blocked = Hit and (not Slope or Hit.Normal.Y <= Steep or Stuck)
	local NeedsJump = Jump and not self.Jumped or Stuck and Offset.Y > 0.5
	if not self.FailedJump and (NeedsJump or Blocked) then
		local Height = self:GetJumpHeight()
		if Height <= 0 and (NeedsJump or Slope) then
			self.Best = nil
			return "Waiting", Vector3.zero, false
		end
		if Height > 0 and not (Stuck and self.Takeoff) and self:CanJumpOver(Feet, Direction, Hit, Height) then
			self.Takeoff, self.JumpedFrom = Feet, self.Index
			return "Moving", Direction, true
		end
	end
	if Blocked or Stuck or NeedsJump then
		if not self.Exit and Distance > 0.01 and (not self.LastBlock or (Feet - self.LastBlock).Magnitude > self.Spacing) then
			self.Corner, self.Exit = self:FindPassage(Feet, Direction, if Hit then Hit.Distance else 0)
			if self.Corner then
				self.LastBlock, self.Best, self.Takeoff = Feet, nil, nil
				return "Moving", ((self.Corner - Feet) * Flat).Unit, false
			end
		end
		self.Reason = "Blocked"
		return "NoPath", Vector3.zero, false
	end
	return "Moving", Direction, false
end

function Pathfinding:Request(Feet, Goal)
	local Route = PathfindingService:CreatePath(self.Agent)
	self.Route, self.Goal, self.Index = Route, Goal, 1
	local Offset = Goal - Feet
	local Limit = if Workspace.StreamingEnabled then math.min(Workspace.StreamingTargetRadius / 2, 2000) else 2000
	self.Partial = Offset.Magnitude > Limit
	local Destination = if self.Partial then Feet + Offset.Unit * Limit else Goal
	task.spawn(function()
		local Range = if self.Partial then self.Height + math.abs(Destination.Y - Feet.Y) else Rise
		local Floor = self:GetFloor(Destination, Range)
		if not Floor and Workspace.StreamingEnabled then
			self.Loading = true
			local Ok, Err = pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, Destination, 5)
			if self.Route ~= Route then
				return
			end
			self.Loading = false
			if not Ok then
				self.Reason = tostring(Err)
				return
			end
			Floor = self:GetFloor(Destination, Range)
		end
		if not Floor then
			self.Reason = "NoFloor"
			return
		end
		local Ok, Err = pcall(Route.ComputeAsync, Route, Feet, Floor)
		if self.Route ~= Route then
			return
		end
		if not Ok then
			self.Reason = tostring(Err)
		elseif Route.Status == Enum.PathStatus.Success then
			local Points = Route:GetWaypoints()
			if #Points == 0 then
				self.Reason = "EmptyPath"
				return
			end
			local Gap = Floor - Points[#Points].Position
			if (Gap * Flat).Magnitude > self.Spacing or math.abs(Gap.Y) > Rise then
				self.Reason = "UnreachableEnd"
				return
			end
			if (Gap * Flat).Magnitude > Reach then
				table.insert(Points, { Position = Floor })
			end
			self.Waypoints, self.Index = Points, math.min(2, #Points)
			self.Connection = Route.Blocked:Connect(function(Index)
				if self.Route == Route and Index >= self.Index then
					self.Dirty = true
				end
			end)
		elseif Route.Status == Enum.PathStatus.NoPath then
			local Toward = (Floor - Feet) * Flat
			local Span = self.Spacing * 2
			if Toward.Magnitude > Span then
				local Near = self:GetFloor(Feet + Toward.Unit * Span, self:GetJumpHeight())
				if not Near or (Floor - Near).Magnitude >= (Floor - Feet).Magnitude then
					self.Reason = "NoPath"
					return
				end
				Floor, self.Partial = Near, true
			end
			if Floor.Y - Feet.Y > self:GetJumpHeight() + Reach or Feet.Y - Floor.Y > Rise then
				self.Reason = "NoPath"
				return
			end
			self.Short = true
			self.Waypoints, self.Index = { { Position = Floor } }, 1
		else
			self.Reason = Route.Status.Name
		end
	end)
end

function Pathfinding:WalkLocal(Feet, Target, Grounded)
	local Offset = (Target - Feet) * Flat
	if Grounded and Offset.Magnitude > 0.01 then
		local Probe = Feet + Offset.Unit * math.min(self.Width, Offset.Magnitude)
		local Floor = self:GetFloor(Probe, math.max(Rise, self:GetJumpHeight()))
		if not Floor or Floor.Y < Feet.Y - Rise then
			self.Reason = "Gap"
			return "NoPath", Vector3.zero, false
		end
	end
	return self:Steer(Feet, Target, false, Grounded)
end

function Pathfinding:IsOff(Feet)
	local From, To = self.Waypoints[math.max(self.Index - 1, 1)].Position, self.Waypoints[self.Index].Position
	local Line = To - From
	local Close = From + Line * math.clamp((Feet - From):Dot(Line) / math.max(Line:Dot(Line), 0.001), 0, 1)
	local Offset = Feet - Close
	return (Offset * Flat).Magnitude > Stray or math.abs(Offset.Y) > Rise
end

function Pathfinding:Step(Goal, Direct)
	if self.Destroyed or self.Humanoid.Health <= 0 then
		return "Stopped", Vector3.zero, false
	end
	local Feet = self:GetFeet()
	local Grounded = self.Humanoid.FloorMaterial ~= Enum.Material.Air
	local Group = self.Root.CollisionGroup
	if self.Params.CollisionGroup ~= Group then
		self.Params.CollisionGroup = Group
	end
	if Grounded and self.Goal and (Goal - self.Goal).Magnitude > (if self.Reason or self.Short then Reach else Retarget) then
		self:Clear()
	end
	if self.Takeoff and not Grounded then
		self.Airborne = true
	elseif self.Airborne then
		self.FailedJump = (Feet - self.Takeoff).Magnitude < Reach
		self.Jumped = self.Index == self.JumpedFrom
		self.Takeoff, self.Airborne = nil, nil
	end
	if self.Reason then
		return "NoPath", Vector3.zero, false
	end
	if self.Exit then
		local Ahead = (self.Exit - Feet) * Flat
		if Ahead.Magnitude > Reach / 2 then
			if self.Corner and ((self.Corner - Feet) * Flat).Magnitude <= Reach / 2 and not self:CheckBody(Feet, Ahead.Unit, Ahead.Magnitude) then
				self.Corner, self.Best = nil, nil
			end
			return self:Steer(Feet, self.Corner or self.Exit, false, Grounded)
		end
		self.Exit, self.Best, self.Dirty = nil, nil, not Direct
	end
	if Direct then
		self.Goal = self.Goal or Goal
		local Offset = (Goal - Feet) * Flat
		if Offset.Magnitude <= 1 then
			self.Best = nil
			return "End", Vector3.zero, false
		end
		return self:WalkLocal(Feet, Feet + Offset, Grounded)
	end
	local Points = self.Waypoints
	if Points and not self.Dirty then
		while self.Index <= #Points do
			local Point = Points[self.Index]
			local Offset = Point.Position - Feet
			local Toward = Offset * Flat
			local Line = (Point.Position - Points[math.max(self.Index - 1, 1)].Position) * Flat
			local Passed = self.Index < #Points and Line.Magnitude > 0.01 and Toward:Dot(Line) <= 0 and Toward.Magnitude <= Stray and math.abs(Toward:Cross(Line.Unit).Y) <= Reach
			if Grounded and not Passed and self.Index < #Points and Toward.Magnitude <= Reach and Toward.Magnitude > Reach / 2 and Points[self.Index + 1].Action ~= JumpAction then
				local Next = (Points[self.Index + 1].Position - Feet) * Flat
				if Next.Magnitude > Reach and self:CheckBody(Feet, Next.Unit, Next.Magnitude) then
					break
				end
			end
			local High = if self.Short then Reach else Rise
			local Above = not Grounded and self.Airborne and Offset.Y < 0
			if (not Passed and Toward.Magnitude > Reach) or (not Above and math.abs(Offset.Y) > High) or (not Above and Offset.Y > Reach and (Point.Action == JumpAction or self.Index == #Points)) then
				break
			end
			self.Index += 1
			self.Best, self.FailedJump, self.Jumped = nil, nil, nil
		end
		if self.Index > #Points then
			local Last = Points[#Points].Position - Feet
			if not Grounded then
				return "Moving", Vector3.zero, false
			end
			if not self.Partial and (Goal - self.Goal).Magnitude <= Reach and (Last * Flat).Magnitude <= Reach and Last.Y <= Reach and Last.Y >= -Rise then
				return "End", Vector3.zero, false
			end
			self.Dirty = true
		elseif Grounded and not self.Short and self:IsOff(Feet) and Points[self.Index].Action ~= JumpAction then
			self.Dirty = true
		end
	end
	if self.Dirty and not Grounded then
		return "Moving", self.AirHeading or Vector3.zero, false
	end
	if self.Dirty then
		local LastBlock = self.LastBlock
		self:Clear()
		self.LastBlock = LastBlock
	end
	if not self.Route and Grounded then
		self:Request(Feet, Goal)
	end
	if not self.Waypoints or self.Index > #self.Waypoints then
		return if self.Loading then "Loading" else "Searching", Vector3.zero, false
	end
	local Point = self.Waypoints[self.Index]
	if self.Short then
		return self:WalkLocal(Feet, Point.Position, Grounded)
	end
	local State, Heading, Jump = self:Steer(Feet, Point.Position, Point.Action == JumpAction, Grounded)
	self.AirHeading = Heading
	return State, Heading, Jump
end

return Pathfinding
