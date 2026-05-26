--// GUI PE Drag + Noclip + Save Pos + TP Step Full

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local plr = Players.LocalPlayer

--========================
-- GUI
--========================
local gui = Instance.new("ScreenGui")
gui.Parent = game.CoreGui
gui.ResetOnSpawn = false

-- MENU BUTTON
local menuBtn = Instance.new("TextButton")
menuBtn.Parent = gui
menuBtn.Size = UDim2.new(0,60,0,60)
menuBtn.Position = UDim2.new(0,20,0.5,-30)
menuBtn.Text = "MENU"
menuBtn.BackgroundColor3 = Color3.fromRGB(35,35,35)
menuBtn.TextColor3 = Color3.new(1,1,1)
menuBtn.TextScaled = true
menuBtn.Active = true
menuBtn.Draggable = true

-- FRAME
local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.new(0,230,0,300)
frame.Position = UDim2.new(0.5,-115,0.5,-150)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.Active = true
frame.Draggable = true

local layout = Instance.new("UIListLayout", frame)
layout.Padding = UDim.new(0,8)

local function Button(txt)
	local b = Instance.new("TextButton")
	b.Parent = frame
	b.Size = UDim2.new(1,-10,0,40)
	b.BackgroundColor3 = Color3.fromRGB(45,45,45)
	b.TextColor3 = Color3.new(1,1,1)
	b.TextScaled = true
	b.Text = txt
	return b
end

-- BUTTONS
local noclipBtn = Button("Noclip : OFF")
local saveBtn = Button("Lưu vị trí")
local tpBtn = Button("TP Step : OFF")
local returnBtn = Button("TP Quay Lại")
local loopBtn = Button("Loop TP : OFF")

--========================
-- VARIABLES
--========================
local noclip = false
local tpStep = false
local loopTp = false

local savedPos = nil
local oldPos = nil

local returning = false
local returnTarget = nil

--========================
-- MENU
--========================
menuBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

--========================
-- NOCLIP
--========================
noclipBtn.MouseButton1Click:Connect(function()
	noclip = not noclip
	noclipBtn.Text = noclip and "Noclip : ON" or "Noclip : OFF"
end)

RunService.Stepped:Connect(function()

	if noclip and plr.Character then

		for _,v in pairs(plr.Character:GetDescendants()) do
			if v:IsA("BasePart") then
				v.CanCollide = false
			end
		end

	end

end)

--========================
-- SAVE POSITION
--========================
saveBtn.MouseButton1Click:Connect(function()

	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if hrp then

		savedPos = hrp.Position

		saveBtn.Text = "Đã lưu!"

		task.wait(1)

		saveBtn.Text = "Lưu vị trí"

	end

end)

--========================
-- LOOP TP
--========================
loopBtn.MouseButton1Click:Connect(function()

	loopTp = not loopTp

	loopBtn.Text = loopTp and "Loop TP : ON" or "Loop TP : OFF"

end)

--========================
-- TP STEP
--========================
tpBtn.MouseButton1Click:Connect(function()

	if not savedPos then return end

	tpStep = true

	tpBtn.Text = "TP Step : ON"

	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if hrp then
		oldPos = hrp.Position
	end

end)

--========================
-- TP RETURN
--========================
returnBtn.MouseButton1Click:Connect(function()

	if not oldPos then return end

	returning = true
	returnTarget = oldPos

end)

--========================
-- SMOOTH TP
--========================
RunService.Heartbeat:Connect(function()

	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if not hrp then return end

	--====================
	-- TARGET
	--====================
	local targetPos = nil

	if tpStep and savedPos then

		targetPos = Vector3.new(
			savedPos.X,
			1.7,
			savedPos.Z
		)

	elseif returning and returnTarget then

		targetPos = Vector3.new(
			returnTarget.X,
			1.7,
			returnTarget.Z
		)

	else
		return
	end

	local current = hrp.Position

	local dir = targetPos - current
	local dist = dir.Magnitude

	--====================
	-- TỚI NƠI
	--====================
	if dist <= 3 then

		hrp.CFrame = CFrame.new(
			targetPos.X,
			4.7,
			targetPos.Z
		)

		-- đứng lại bình thường
		local hum = char:FindFirstChildOfClass("Humanoid")

		if hum then
			hum.PlatformStand = false
		end

		if tpStep then

			if not loopTp then
				tpStep = false
				tpBtn.Text = "TP Step : OFF"
			end

		end

		if returning then
			returning = false
		end

		task.wait(0.2)

		return
	end

	--====================
	-- STEP MOVE
	--====================
	local step = math.min(2, dist)

	local move = dir.Unit * step

	local newPos = current + Vector3.new(
		move.X,
		0,
		move.Z
	)

	-- humanoid
	local hum = char:FindFirstChildOfClass("Humanoid")

	if hum then
		hum.PlatformStand = true
	end

	-- hướng nhìn
	local lookPos = newPos + Vector3.new(
		move.X,
		0,
		move.Z
	)

	-- nằm ngang khi bay
	hrp.CFrame =
		CFrame.lookAt(
			Vector3.new(newPos.X,1.7,newPos.Z),
			Vector3.new(lookPos.X,1.7,lookPos.Z)
		)
		* CFrame.Angles(
			math.rad(90),
			0,
			0
		)

	-- chống văng
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

end)
