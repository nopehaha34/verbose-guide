-- =====================================================================
--  "Advertisement" button (or press X) starts the cutscene
-- =====================================================================
local UIS = game:GetService("UserInputService")
do
	local P = game:GetService("Players").LocalPlayer
	local pgui = P:WaitForChild("PlayerGui")
	if pgui:FindFirstChild("AdvertisementBtn") then return end

	local play
	local playing = false
	local btnGui = Instance.new("ScreenGui")
	btnGui.Name, btnGui.ResetOnSpawn, btnGui.DisplayOrder = "AdvertisementBtn", false, 100
	btnGui.Parent = pgui
	local btn = Instance.new("TextButton")
	btn.Size, btn.Position = UDim2.fromOffset(170, 44), UDim2.new(0, 14, .5, -22)
	btn.BackgroundColor3, btn.TextColor3 = Color3.fromRGB(110, 40, 210), Color3.new(1, 1, 1)
	btn.Font, btn.TextSize, btn.Text = Enum.Font.GothamBold, 18, "Advertisement"
	btn.AutoButtonColor = true
	btn.Parent = btnGui
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local function trigger()
		if playing then return end
		playing = true
		btnGui.Enabled = false
		local ok, err = pcall(play)
		if not ok then warn(err) end
		playing = false
		btnGui.Enabled = true
	end
	btn.Activated:Connect(trigger)
	UIS.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.X then trigger() end
	end)

	play = function()
-- =====================================================================
--  CUTSCENE: "THE CRUCIBLE"  (client-side LocalScript, everything in English)
--  Black hole -> fall -> purple Crucible -> "???" -> fight -> black hole
--  -> "Script v2 + new skill / Coming soon"
-- =====================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local cam = workspace.CurrentCamera
if pg:FindFirstChild("CrucibleMovie") then return end
local myChar = me.Character or me.CharacterAdded:Wait()
local myRoot = myChar:WaitForChild("HumanoidRootPart")

local C = Color3.fromRGB
local PURPLE = C(150, 60, 255)
local LAND = CFrame.new(-90.9655685, 4.19200897, -323.529541, 1, 0, 0, 0, 1, 0, 0, 0, 1)
local startCF = myRoot.CFrame
local wasAnchored = myRoot.Anchored
local oldType = cam.CameraType
local stopped = false
local set = Instance.new("Folder")
set.Name = "CrucibleMovieSet"
set.Parent = workspace

-- =====================  GUI  =====================
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "CrucibleMovie", true, false, 999
gui.Parent = pg
local function ui(class, sx, sy, x, y, z)
	local o = Instance.new(class)
	o.Size, o.Position, o.ZIndex = UDim2.fromScale(sx, sy), UDim2.fromScale(x, y), z or 2
	o.BackgroundColor3, o.BorderSizePixel = Color3.new(), 0
	if class ~= "Frame" then
		o.TextColor3, o.Font, o.TextScaled, o.Text = Color3.new(1, 1, 1), Enum.Font.GothamBold, true, ""
		o.BackgroundTransparency = 1
		o.TextStrokeTransparency = 0
	end
	o.Parent = gui
	return o
end
local barTop = ui("Frame", 1, .1, 0, 0, 1)
local barBot = ui("Frame", 1, .15, 0, .85, 1)
local sub = ui("TextLabel", .9, .11, .05, .865, 3)
local fader = ui("Frame", 1, 1, 0, 0, 5) -- starts black
local title = ui("TextLabel", .85, .13, .075, .43, 6)
local skip = ui("TextButton", .14, .05, .84, .03, 7)
skip.Text = "Skip ✖"
skip.Activated:Connect(function() stopped = true end)

-- =====================  TIME / TWEEN  =====================
local function wait_(t)
	local e = os.clock() + t
	while os.clock() < e do
		if stopped then error("SKIP") end
		RunService.Heartbeat:Wait()
	end
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(math.max(t, .01), style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function spawnSafe(f) task.spawn(function() pcall(f) end) end
local function smooth(t) return t * t * (3 - 2 * t) end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local function fade(dark, t)
	tween(fader, t or 1, {BackgroundTransparency = dark and 0 or 1})
	wait_((t or 1) + .1)
end
local function card(text, t)
	title.Text = text
	wait_(t or 3)
	title.Text = ""
end
local function part(size, pos, color, mat)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CastShadow = true, false, false
	p.Size, p.Position, p.Color = size, pos, color
	p.Material = mat or Enum.Material.Neon
	p.Parent = set
	return p
end

-- =====================  CAMERA (own driver, so shake never fights tweens)  =====================
local camA, camB, camT0, camDur, camLook = nil, nil, 0, 1, nil
local shakeMag = 0
local function shot(from, at, to, t, atTo, lookPart)
	camA = CFrame.lookAt(from, at)
	camB = to and CFrame.lookAt(to, atTo or at) or camA
	camT0, camDur, camLook = os.clock(), t or 4, lookPart
end
local function shake(m) shakeMag = math.max(shakeMag, m) end

local conn = RunService.RenderStepped:Connect(function()
	if not camA then return end
	local k = smooth(math.clamp((os.clock() - camT0) / camDur, 0, 1))
	local cf = camA:Lerp(camB, k)
	if camLook and camLook.Parent then
		cf = CFrame.lookAt(cf.Position, camLook.Position)
	end
	if shakeMag > .01 then
		cf = cf * CFrame.new((math.random() - .5) * shakeMag, (math.random() - .5) * shakeMag, 0)
		shakeMag = shakeMag * .88
	end
	cam.CFrame = cf
end)

-- =====================  SUBTITLES  =====================
local function narrate(text, t)
	sub.Text = text
	wait_(t or 3)
	sub.Text = ""
end

-- =====================  EFFECTS  =====================
local function boom(pos, color, size)
	for i = 1, 3 do
		local b = part(Vector3.one, pos, i == 1 and Color3.new(1, 1, 1) or color)
		b.Shape = Enum.PartType.Ball
		tween(b, .35 + i * .2, {Size = Vector3.one * size * i / 2, Transparency = 1})
		Debris:AddItem(b, 2)
	end
	for _ = 1, 14 do
		local d = part(Vector3.one * math.random(3, 9) / 10, pos, color)
		local dir = Vector3.new(math.random(-10, 10), math.random(-3, 10), math.random(-10, 10))
		tween(d, .8, {Position = pos + dir * size / 10, Orientation = dir * 30, Transparency = 1})
		Debris:AddItem(d, 1.5)
	end
end

local function ring(pos, color, maxSize)
	local r = part(Vector3.new(.4, 2, 2), pos, color)
	r.Shape = Enum.PartType.Cylinder
	r.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	tween(r, .7, {Size = Vector3.new(.2, maxSize, maxSize), Transparency = 1})
	Debris:AddItem(r, 1.2)
end

local function slashFX(pos, dirFlat)
	local s = part(Vector3.new(1, .5, .5), pos, Color3.new(1, 1, 1))
	s.CFrame = CFrame.lookAt(pos, pos + dirFlat) * CFrame.Angles(0, 0, math.rad(35))
	tween(s, .3, {Size = Vector3.new(26, .1, .1), Transparency = 1})
	local s2 = part(Vector3.new(1, .8, .8), pos, PURPLE)
	s2.CFrame = s.CFrame
	tween(s2, .4, {Size = Vector3.new(30, .3, .3), Transparency = 1})
	Debris:AddItem(s, 1)
	Debris:AddItem(s2, 1)
end

local function bubble(pos, text, color, life)
	local anchor = part(Vector3.one * .2, pos, color)
	anchor.Transparency = 1
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop = UDim2.fromOffset(260, 60), true
	g.Parent = anchor
	local l = Instance.new("TextLabel", g)
	l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	l.TextColor3, l.TextStrokeTransparency = color, 0
	l.Font, l.TextScaled, l.Text = Enum.Font.GothamBold, true, text
	tween(anchor, life or 1.5, {Position = pos + Vector3.new(0, 6, 0)})
	Debris:AddItem(anchor, (life or 1.5) + .2)
end

-- =====================  BLACK HOLE  =====================
-- kind = "sky" (sphere floating in the air) or "floor" (flat disk on the ground)
local holes = {}
local function makeHole(pos, radius, kind)
	local h = {alive = true, pos = pos, radius = radius}
	holes[#holes + 1] = h
	local core = part(Vector3.zero, pos, Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
	if kind == "sky" then
		core.Shape = Enum.PartType.Ball
	else
		core.Shape = Enum.PartType.Cylinder
	end
	local rings = {}
	for i = 1, 3 do
		local r = part(Vector3.zero, pos, i == 2 and C(255, 80, 220) or PURPLE)
		r.Shape = Enum.PartType.Cylinder
		r.Transparency = .15 * i
		rings[i] = r
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = PURPLE, radius * 4, 4
	light.Parent = core

	local scale = 0
	local spin = 0
	local hb = RunService.Heartbeat:Connect(function(dt)
		spin = spin + dt * 4
		local d = radius * 2 * scale
		if kind == "sky" then
			core.Size = Vector3.one * d
		else
			core.Size = Vector3.new(.3, d, d)
			core.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
		end
		for i, r in ipairs(rings) do
			local rd = d * (1 + i * .35)
			r.Size = Vector3.new(.25, rd, rd)
			r.CFrame = CFrame.new(pos + Vector3.new(0, i * .05, 0)) * CFrame.Angles(0, spin * (i % 2 == 0 and 1 or -1) * (1 + i * .3), math.rad(90))
		end
	end)

	-- swirling debris sucked into the centre
	task.spawn(function()
		while h.alive and not stopped do
			if scale > .3 then
				local a = math.random() * math.pi * 2
				local far = radius * (2.5 + math.random() * 2)
				local start = pos + Vector3.new(math.cos(a) * far, (math.random() - .5) * radius, math.sin(a) * far)
				local b = part(Vector3.one * (.3 + math.random() * .6), start, math.random() > .5 and PURPLE or C(255, 120, 240))
				tween(b, .8, {Position = pos, Transparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				Debris:AddItem(b, 1)
			end
			task.wait(.04)
		end
	end)

	function h:open(t)
		local start = os.clock()
		while os.clock() - start < t do
			if stopped then error("SKIP") end
			scale = smooth((os.clock() - start) / t)
			RunService.Heartbeat:Wait()
		end
		scale = 1
	end
	function h:close(t)
		local start = os.clock()
		while os.clock() - start < t do
			if stopped then break end
			scale = 1 - smooth((os.clock() - start) / t)
			RunService.Heartbeat:Wait()
		end
		self:destroy()
	end
	function h:destroy()
		if self.dead then return end
		self.dead = true
		self.alive = false
		hb:Disconnect()
		core:Destroy()
		for _, r in ipairs(rings) do r:Destroy() end
	end
	return h
end

-- =====================  CRUCIBLE (workspace.Features.PickItem.Crucible)  =====================
-- The real Crucible is never modified: the movie CLONES it, paints the clone purple,
-- and hides the real one (client-side) until the movie ends.
local crucibleSrc
do
	local f = workspace:WaitForChild("Features", 5)
	local pick = f and f:WaitForChild("PickItem", 5)
	crucibleSrc = pick and pick:WaitForChild("Crucible", 5)
	if not crucibleSrc then
		warn("[Cutscene] workspace.Features.PickItem.Crucible not found - using a stand-in part")
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide = "Crucible", true, false
		p.Size, p.Color = Vector3.new(1, 5, 1), C(200, 200, 200)
		p.CFrame = LAND * CFrame.new(0, 0, -20)
		p.Parent = set
		crucibleSrc = p
	end
end
local function partsOf(inst)
	local t = {}
	if inst:IsA("BasePart") then t[1] = inst end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then t[#t + 1] = d end
	end
	return t
end

-- clone sitting exactly where the real one is
local crucible
do
	local old = crucibleSrc.Archivable
	crucibleSrc.Archivable = true
	crucible = crucibleSrc:Clone()
	crucibleSrc.Archivable = old
	for _, d in ipairs(crucible:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("ClickDetector") or d:IsA("ProximityPrompt") then d:Destroy() end
	end
	for _, p in ipairs(partsOf(crucible)) do p.Anchored, p.CanCollide = true, false end
	crucible.Parent = set
end

local srcTransp, cloneTransp = {}, {}
for _, p in ipairs(partsOf(crucibleSrc)) do srcTransp[p] = p.Transparency end
for _, p in ipairs(partsOf(crucible)) do cloneTransp[p] = p.Transparency end
local function setSrcVisible(v)
	for p, o in pairs(srcTransp) do
		if p.Parent then p.Transparency = v and o or 1 end
	end
end
local function setCrucibleVisible(v) -- the clone lying on the ground
	for p, o in pairs(cloneTransp) do
		if p.Parent then p.Transparency = v and o or 1 end
	end
end

local function paintCrucible()
	for _, p in ipairs(partsOf(crucible)) do
		for _, c in ipairs(p:GetChildren()) do
			if c:IsA("SurfaceAppearance") then c:Destroy() end
		end
		if p:IsA("MeshPart") then p.TextureID = "" end
		tween(p, .8, {Color = PURPLE})
	end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = PURPLE, 14, 3
	l.Parent = partsOf(crucible)[1]
end

-- =====================  ACTORS  =====================
local function actor(src, tag, tagColor, tint)
	local old = src.Archivable
	src.Archivable = true
	local m = src:Clone()
	src.Archivable = old
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("BillboardGui") then
			d:Destroy()
		elseif tint and (d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") or d:IsA("SurfaceAppearance")) then
			d:Destroy()
		end
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.LocalTransparencyModifier = false, false, 0
			if tint and d.Name ~= "HumanoidRootPart" then
				d.Color = tint
				if d:IsA("MeshPart") then d.TextureID = "" end
			end
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	local root = m:WaitForChild("HumanoidRootPart")
	root.Anchored, m.PrimaryPart = true, root
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Parent = set

	local a = {m = m, root = root, name = tag, joints = {}, orig = {}, held = nil}
	for _, d in ipairs(m:GetDescendants()) do
		local obj, prop
		if d:IsA("Motor6D") then
			obj, prop = d, "C0"
		elseif d:IsA("AnimationConstraint") and d.Attachment0 then
			obj, prop = d.Attachment0, "CFrame"
		end
		if obj then
			a.joints[(d.Name:gsub(" ", ""))] = {obj = obj, prop = prop, base = obj[prop]}
		end
		if d:IsA("BasePart") or d:IsA("Decal") then a.orig[d] = d.Transparency end
	end

	local function rot(j, x, z)
		return CFrame.new(j.base.Position) * CFrame.Angles(math.rad(x), 0, math.rad(z or 0)) * j.base.Rotation
	end
	function a:set(name, x, z)
		local j = self.joints[name]
		if j then j.obj[j.prop] = rot(j, x, z) end
	end
	function a:joint(name, x, z, t)
		local j = self.joints[name]
		if j then tween(j.obj, t or .25, {[j.prop] = rot(j, x, z)}) end
	end
	function a:pose(rs, ls, rh, lh, t)
		self:joint("RightShoulder", rs, 0, t)
		self:joint("LeftShoulder", ls, 0, t)
		self:joint("RightHip", rh, 0, t)
		self:joint("LeftHip", lh, 0, t)
	end
	function a:idle(t)
		self:pose(self.held and 40 or 0, 0, 0, 0, t or .25)
		self:joint("Waist", 0, 0, t or .25)
		self:joint("Neck", 0, 0, t or .25)
		self:joint("RightKnee", 0, 0, t or .25)
		self:joint("LeftKnee", 0, 0, t or .25)
	end
	function a:setVisible(v)
		for d, o in pairs(self.orig) do
			if d.Parent and d.Name ~= "HumanoidRootPart" then d.Transparency = v and o or 1 end
		end
	end
	function a:fadeOut(t)
		for d, _ in pairs(self.orig) do
			if d.Parent and d.Name ~= "HumanoidRootPart" then tween(d, t, {Transparency = 1}) end
		end
	end
	function a:face(pos, t)
		local p = self.root.Position
		tween(self.root, t or .35, {CFrame = CFrame.lookAt(p, Vector3.new(pos.X, p.Y, pos.Z))})
		wait_(t or .35)
	end

	-- walk / run / fly to a world position (per-frame animation)
	function a:go(x, y, z, t, mode)
		local from, to = self.root.Position, Vector3.new(x, y, z)
		local dir = flat(to - from)
		if dir.Magnitude < .05 then return end
		dir = dir.Unit
		local freq = mode == "run" and 18 or 9
		local amp = mode == "run" and 55 or 35
		local start = os.clock()
		while os.clock() - start < t do
			if stopped then error("SKIP") end
			local el = os.clock() - start
			local pos = from:Lerp(to, el / t)
			local sw = math.sin(el * freq) * amp
			local cf = CFrame.lookAt(pos, pos + dir)
			if mode == "fly" then
				cf = cf * CFrame.Angles(math.rad(-75), 0, 0)
				self:set("RightShoulder", 165); self:set("LeftShoulder", 165)
				self:set("RightHip", 8); self:set("LeftHip", -8)
			else
				if mode == "run" then cf = cf * CFrame.Angles(math.rad(-10), 0, 0) end
				pos = pos + Vector3.new(0, math.abs(math.sin(el * freq)) * .12, 0)
				cf = CFrame.lookAt(pos, pos + dir) * (mode == "run" and CFrame.Angles(math.rad(-10), 0, 0) or CFrame.new())
				if not (self.held and mode == "run") then
					self:set("RightShoulder", -sw)
				else
					self:set("RightShoulder", 150)
				end
				self:set("LeftShoulder", sw)
				self:set("RightHip", sw); self:set("LeftHip", -sw)
				self:set("RightKnee", -math.max(-sw, 0)); self:set("LeftKnee", -math.max(sw, 0))
			end
			self.root.CFrame = cf
			RunService.RenderStepped:Wait()
		end
		self.root.CFrame = CFrame.lookAt(to, to + dir)
		self:idle(.2)
	end

	-- side-step
	function a:dodge(side)
		self:joint("Waist", 0, 20, .1)
		tween(self.root, .2, {CFrame = self.root.CFrame + side})
		self:pose(40, -40, 30, -30, .1)
		bubble(self.root.Position + Vector3.new(0, 4, 0), "MISS!", C(255, 255, 255), 1)
		wait_(.35)
		self:idle(.2)
	end

	-- lie flat on the back / get up
	function a:lieDown(groundPos)
		self.root.CFrame = CFrame.new(groundPos.X, groundPos.Y - 1.8, groundPos.Z) * LAND.Rotation * CFrame.Angles(math.rad(90), 0, 0)
		self:pose(60, 30, 25, 5, .2)
	end
	function a:getUp(standPos, lookAtPos)
		tween(self.root, .8, {CFrame = CFrame.lookAt(standPos, Vector3.new(lookAtPos.X, standPos.Y, lookAtPos.Z))})
		self:idle(.8)
		wait_(1)
	end

	-- pick up the Crucible and hold it in the right hand
	function a:equip()
		local hand = self.m:FindFirstChild("RightHand") or self.m:FindFirstChild("Right Arm")
		if not hand then return end
		local old = crucible.Archivable
		crucible.Archivable = true
		local c = crucible:Clone()
		crucible.Archivable = old
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("BaseScript") or d:IsA("ClickDetector") or d:IsA("ProximityPrompt") then d:Destroy() end
		end
		c.Parent = set
		local ps = partsOf(c)
		local main = ps[1]
		local rel = {}
		for _, p in ipairs(ps) do rel[p] = main.CFrame:ToObjectSpace(p.CFrame) end
		-- GRIP: edit this CFrame if the blade points the wrong way
		local grip = CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(-90), 0, 0)
		local base = hand.CFrame * grip
		for _, p in ipairs(ps) do
			p.Anchored, p.CanCollide, p.Massless = false, false, true
			p.CFrame = base * rel[p]
			if p ~= main then
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1 = main, p
				w.Parent = p
			end
		end
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = hand, main
		w.Parent = main
		self.held = c
	end

	-- slash with the held weapon (right arm: overhead -> down)
	function a:slash()
		self:joint("RightShoulder", 175, 0, .18)
		self:joint("Waist", -15, 0, .18)
		wait_(.2)
		self:joint("RightShoulder", 25, 0, .1)
		self:joint("Waist", 20, 0, .1)
		wait_(.12)
	end

	-- sucked towards a point while spinning, then vanishes
	function a:suck(target, t, spin, fadeAfter)
		local from = self.root.Position
		local start = os.clock()
		local faded = false
		while os.clock() - start < t do
			if stopped then error("SKIP") end
			local el = os.clock() - start
			local k = (el / t) ^ 1.6
			local pos = from:Lerp(target, k)
			self.root.CFrame = CFrame.new(pos) * CFrame.Angles(k * spin, k * spin * 2.2, k * spin * .6)
			local fl = math.sin(el * 14) * 60
			self:set("RightShoulder", 150 + fl); self:set("LeftShoulder", 150 - fl)
			self:set("RightHip", fl * .5); self:set("LeftHip", -fl * .5)
			if not faded and el / t > (fadeAfter or .7) then
				faded = true
				self:fadeOut(t * (1 - (fadeAfter or .7)))
			end
			RunService.RenderStepped:Wait()
		end
	end

	-- name tag
	if tag then
		local g = Instance.new("BillboardGui")
		g.Size, g.StudsOffset, g.AlwaysOnTop = UDim2.fromOffset(200, 28), Vector3.new(0, 3, 0), true
		g.Parent = m:FindFirstChild("Head")
		local l = Instance.new("TextLabel", g)
		l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
		l.TextColor3, l.TextStrokeTransparency = tagColor or Color3.new(1, 1, 1), 0
		l.Font, l.TextSize, l.Text = Enum.Font.GothamBold, 16, tag
	end
	return a
end

-- dialogue: close-up on the speaker + subtitle
local lastSide = 2
local function talk(a, text)
	lastSide = -lastSide
	local head = a.m:FindFirstChild("Head")
	if head then
		local look, right = a.root.CFrame.LookVector, a.root.CFrame.RightVector
		local from = head.Position + look * 8 + right * lastSide + Vector3.new(0, .8, 0)
		shot(from, head.Position, from - look * 1.2, 4)
	end
	local t = math.clamp(utf8.len(text) / 11, 2.5, 6)
	a:joint("RightShoulder", a.held and 40 or 35, 0, .3)
	sub.Text = a.name .. ": " .. text
	wait_(t)
	sub.Text = ""
	a:joint("RightShoulder", a.held and 40 or 0, 0, .3)
end

-- =====================  THE MOVIE  =====================
local function hideReal(on)
	for _, d in ipairs(myChar:GetDescendants()) do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 1 or 0 end
	end
end
local keepHidden = true
local hideConn = RunService.RenderStepped:Connect(function()
	if keepHidden and myChar.Parent then hideReal(true) end
end)

local function movie()
	myRoot.Anchored = true
	setSrcVisible(false)
	local hero = actor(myChar, me.DisplayName, C(255, 220, 90))
	hero.root.CFrame = startCF
	local startPos = startCF.Position
	local gy = LAND.Y -- standing root height at the landing spot

	-- ---------- SCENE 1: a normal moment, then a black hole ----------
	local fwd = flat(startCF.LookVector)
	if fwd.Magnitude < .1 then fwd = Vector3.new(0, 0, -1) end
	fwd = fwd.Unit
	local camPos = startPos + fwd * 15 + Vector3.new(0, 2.5, 0)
	shot(camPos, startPos + Vector3.new(0, 1.5, 0), camPos - fwd * 3, 4)
	fade(false)
	wait_(2.5)

	local holePos = startPos + Vector3.new(0, 50, 0)
	local hole = makeHole(holePos, 10, "sky")
	shake(.5)
	shot(camPos, startPos + Vector3.new(0, 1.5, 0), camPos, 2.5, holePos)
	hero:joint("Neck", 30, 0, .6)
	hole:open(2.5)
	shake(.6)
	bubble(startPos + Vector3.new(0, 5, 0), "?!", C(255, 255, 255), 1.5)
	wait_(.6)
	sub.Text = me.DisplayName .. ": Wha— what is that?!"
	-- camera follows the hero while he is pulled up
	shot(camPos, holePos, camPos + Vector3.new(0, -1, 4), 3.4, nil, hero.root)
	hero:suck(holePos, 3.4, 9, .75)
	sub.Text = ""
	fade(true, .6)
	hole:close(.4)
	hero:idle(.1)

	-- ---------- SCENE 2: falling from the sky ----------
	local landPos = LAND.Position
	hero:setVisible(true)
	hero.root.CFrame = LAND.Rotation + landPos + Vector3.new(0, 90, 0)
	local low = landPos + Vector3.new(14, 2, 18)
	shot(low, landPos + Vector3.new(0, 60, 0), low, 2, nil, hero.root)
	fade(false, .6)
	do
		local T = 1.6
		local start = os.clock()
		while os.clock() - start < T do
			if stopped then error("SKIP") end
			local el = os.clock() - start
			local k = el / T
			local y = 90 * (1 - k * k)
			local fl = math.sin(el * 16) * 60
			hero.root.CFrame = CFrame.new(landPos + Vector3.new(0, y, 0)) * CFrame.Angles(k * 7, k * 5, 0)
			hero:set("RightShoulder", 160 + fl); hero:set("LeftShoulder", 160 - fl)
			hero:set("RightHip", fl * .4); hero:set("LeftHip", -fl * .4)
			RunService.RenderStepped:Wait()
		end
	end
	hero:lieDown(landPos)
	boom(landPos, C(210, 190, 160), 18)
	ring(landPos - Vector3.new(0, 2.5, 0), C(255, 255, 255), 30)
	shake(2.2)
	shot(landPos + Vector3.new(7, 5, 10), landPos, landPos + Vector3.new(5, 4, 8), 4)
	wait_(1.6)
	narrate(me.DisplayName .. ": Ugh... my back...", 2.4)
	hero:getUp(landPos, crucible:GetPivot().Position)

	-- ---------- SCENE 3: the Crucible turns purple ----------
	local P = crucible:GetPivot().Position
	local cFrom = P + Vector3.new(7, 3, 9)
	shot(cFrom, P, P + Vector3.new(-7, 3, 9), 5)
	wait_(1.2)
	paintCrucible()
	boom(P, PURPLE, 10)
	ring(P - Vector3.new(0, 1, 0), PURPLE, 18)
	shake(.4)
	wait_(2)

	-- hero walks up to it
	local toC = flat(P - landPos)
	local dist = toC.Magnitude
	local dirC = dist > .1 and toC.Unit or fwd
	local stopAt = landPos + dirC * math.max(dist - 7, 0)
	local walkT = math.clamp(math.max(dist - 7, 0) / 9, .6, 7)
	local midCam = (landPos + stopAt) / 2
	shot(midCam + Vector3.new(-dirC.Z, 0, dirC.X) * 16 + Vector3.new(0, 3, 0), midCam, stopAt + Vector3.new(-dirC.Z, 0, dirC.X) * 14 + Vector3.new(0, 3, 0), walkT + .5, P)
	hero:go(stopAt.X, gy, stopAt.Z, walkT, "walk")
	local heroPos = hero.root.Position

	-- ---------- SCENE 4: "???" arrives ----------
	local sideV = Vector3.new(-dirC.Z, 0, dirC.X)
	local E = heroPos + dirC * 3 + sideV * 10
	local foe = actor(myChar, "???", C(255, 70, 70), C(25, 20, 35))
	local spawnAt = E + Vector3.new(40, 55, 40)
	foe.root.CFrame = CFrame.lookAt(spawnAt, E)
	shot(heroPos + sideV * -14 + Vector3.new(0, 4, 0), E + Vector3.new(0, 10, 0), heroPos + sideV * -14 + Vector3.new(0, 2, 0), 2.4, heroPos + Vector3.new(0, 2, 0), foe.root)
	foe:go(E.X, gy + 1.2, E.Z, 1.8, "fly")
	foe.root.CFrame = CFrame.lookAt(E + Vector3.new(0, 1.2, 0), heroPos)
	foe:idle(.2)
	boom(E, C(120, 40, 160), 10)
	shake(.7)
	hero:face(E, .3)
	foe.root.CFrame = CFrame.lookAt(Vector3.new(E.X, gy, E.Z), Vector3.new(heroPos.X, gy, heroPos.Z))
	wait_(.4)

	talk(foe, "I'm very happy with my new work and new skills.")
	talk(foe, "And you know what? Those bastards are almost fixing all my functions")
	talk(hero, "What does that have to do with me?")
	talk(foe, "You're such an idiot.")

	-- ---------- SCENE 5: the punch is dodged ----------
	local toHero = flat(heroPos - E).Unit
	local over = heroPos + toHero * 9
	local cam5 = (E + heroPos) / 2 + sideV * 16 + Vector3.new(0, 3, 0)
	shot(cam5, (E + heroPos) / 2, cam5, 2, nil)
	foe:joint("RightShoulder", 100, 0, .15)
	wait_(.3)
	spawnSafe(function()
		wait_(.28)
		hero:dodge(-sideV * 5)
	end)
	foe:go(over.X, gy, over.Z, .5, "run")
	foe:pose(100, 20, 20, -20, .1)
	foe.root.CFrame = CFrame.lookAt(foe.root.Position, foe.root.Position + toHero)
	boom(foe.root.Position, C(120, 40, 160), 8)
	wait_(.6)
	foe:face(hero.root.Position, .3)

	-- ---------- SCENE 6: hero grabs the Crucible and slashes ----------
	local grabAt = P - flat(P - hero.root.Position).Unit * 2.5
	shot(P + sideV * 9 + Vector3.new(0, 3, 0), P, P + sideV * 6 + Vector3.new(0, 2.5, 0), 2.4, P + Vector3.new(0, 1, 0))
	hero:go(grabAt.X, gy, grabAt.Z, .7, "run")
	hero:face(P, .15)
	hero:joint("Waist", -55, 0, .2)
	hero:pose(75, 75, 20, 20, .2)
	wait_(.5)
	setCrucibleVisible(false)
	hero:equip()
	hero.held = hero.held
	hero:joint("Waist", 0, 0, .2)
	hero:pose(40, 0, 0, 0, .25)
	bubble(hero.root.Position + Vector3.new(0, 5, 0), "CRUCIBLE EQUIPPED", PURPLE, 1.8)
	ring(hero.root.Position - Vector3.new(0, 2.5, 0), PURPLE, 16)
	wait_(1.2)

	-- first slash
	local fp = foe.root.Position
	local atk = flat(fp - hero.root.Position).Unit
	local hitFrom = fp - atk * 5
	local cam6 = (hitFrom + fp) / 2 + Vector3.new(-atk.Z, 0, atk.X) * 14 + Vector3.new(0, 3, 0)
	shot(cam6, (hitFrom + fp) / 2, cam6 + atk * 3, 2.4)
	hero:go(hitFrom.X, gy, hitFrom.Z, .45, "run")
	hero:slash()
	slashFX(fp + Vector3.new(0, 1.5, 0), atk)
	boom(fp + Vector3.new(0, 1.5, 0), PURPLE, 18)
	shake(1.4)
	local knock = fp + atk * 20
	tween(foe.root, .6, {CFrame = CFrame.lookAt(Vector3.new(knock.X, gy - 1.5, knock.Z), Vector3.new(knock.X, gy - 1.5, knock.Z) - atk) * CFrame.Angles(math.rad(80), 0, 0)}, Enum.EasingStyle.Quad)
	foe:pose(120, 120, 30, -10, .2)
	wait_(.9)
	hero:idle(.25)
	hero:pose(40, 0, 0, 0, .2)

	-- ---------- SCENE 7: second charge -> stomp -> black hole ----------
	local fp2 = foe.root.Position
	local stopHero = hero.root.Position + atk * 12
	local cam7 = (hero.root.Position + fp2) / 2 + Vector3.new(-atk.Z, 0, atk.X) * 20 + Vector3.new(0, 4, 0)
	shot(cam7, (hero.root.Position + fp2) / 2, cam7 + atk * 4, 2.6)
	spawnSafe(function()
		wait_(.25)
		-- ??? stands up
		local fpos = Vector3.new(fp2.X, gy, fp2.Z)
		tween(foe.root, .35, {CFrame = CFrame.lookAt(fpos, fpos - atk)})
		foe:idle(.3)
	end)
	hero:go(stopHero.X, gy, stopHero.Z, 1.0, "run")
	hero:joint("RightShoulder", 175, 0, .15)
	wait_(.15)

	-- ??? stomps
	foe:joint("RightHip", 85, 0, .2)
	foe:joint("RightKnee", -60, 0, .2)
	wait_(.25)
	foe:joint("RightHip", 0, 0, .08)
	foe:joint("RightKnee", 0, 0, .08)
	wait_(.08)
	local fl = Vector3.new(foe.root.Position.X, gy - 2.8, foe.root.Position.Z)
	ring(fl, C(255, 255, 255), 40)
	ring(fl, PURPLE, 56)
	shake(2.4)

	local hp = Vector3.new(hero.root.Position.X, gy - 2.6, hero.root.Position.Z)
	local hole2 = makeHole(hp, 7, "floor")
	local camHole = hp + Vector3.new(-atk.Z, 0, atk.X) * 14 + Vector3.new(0, 7, 0)
	shot(camHole, hp + Vector3.new(0, 2, 0), camHole + Vector3.new(0, 2, 0), 3, nil)
	hole2:open(.7)
	hero:set("Neck", 0)
	bubble(hero.root.Position + Vector3.new(0, 5, 0), "!!", C(255, 80, 80), 1)
	hero:suck(hp - Vector3.new(0, 3, 0), 1.7, 8, .55)
	boom(hp, PURPLE, 12)
	hole2:close(.6)
	wait_(.3)
	bubble(hp + Vector3.new(0, 2, 0), "🐧", C(255, 255, 255), 2.2)
	wait_(2.2)
	fade(true, 1)
end

-- =====================  RUN  =====================
cam.CameraType = Enum.CameraType.Scriptable
local ok, err = pcall(movie)
if not ok and not tostring(err):find("SKIP") then warn(err) end

-- =====================  RESTORE THE NORMAL SCREEN  =====================
stopped = true
keepHidden = false
hideConn:Disconnect()
conn:Disconnect()
shakeMag, camA = 0, nil
for _, hh in ipairs(holes) do hh:destroy() end
set:Destroy()
setSrcVisible(true)
hideReal(false)
if myRoot.Parent then
	myRoot.CFrame = startCF
	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.Anchored = wasAnchored
end
cam.CameraType = oldType
local h = myChar:FindFirstChildOfClass("Humanoid")
if h then cam.CameraSubject = h end
barTop:Destroy(); barBot:Destroy(); sub:Destroy(); skip:Destroy()

-- closing text over the normal game screen
stopped = false
tween(fader, 1, {BackgroundTransparency = 1})
task.wait(1.3)
title.TextTransparency, title.TextStrokeTransparency = 1, 1
title.Text = "Script v2 + new skill"
tween(title, 1, {TextTransparency = 0, TextStrokeTransparency = 0})
task.wait(3.2)
tween(title, .6, {TextTransparency = 1, TextStrokeTransparency = 1})
task.wait(.8)
title.Text = "Coming soon"
tween(title, 1, {TextTransparency = 0, TextStrokeTransparency = 0})
task.wait(3.2)
tween(title, 1, {TextTransparency = 1, TextStrokeTransparency = 1})
task.wait(1.1)
gui:Destroy()

	end
end
