
local ID_ANH = 14103269909

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("ComboMenu") then return end

local gui = Instance.new("ScreenGui")
gui.Name = "ComboMenu"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function make(class, x, y, w, h, text)
	local b = Instance.new(class)
	b.Size = UDim2.fromOffset(w, h)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = Color3.fromRGB(0, 110, 255)
	if text then
		b.Text = text
		b.TextSize = 16
		b.TextColor3 = Color3.new(1, 1, 1)
	end
	b.Parent = gui
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	return b
end

local avatar = make("ImageButton", 10, 10, 55, 55)
avatar.Image = "rbxthumb://type=Asset&id=" .. ID_ANH .. "&w=150&h=150"
avatar:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
local lag = make("TextButton", 75, 10, 150, 55, "Giảm lag")
lag.Visible = false
local lock = make("TextButton", 10, 75, 140, 45, "Shift Lock: TẮT")

-- Giảm lag
local function optimize(v)
	if v:IsA("BasePart") then
		v.CastShadow = false
		v.Material = Enum.Material.SmoothPlastic
	elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
		or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("PostEffect") then
		v.Enabled = false
	end
end

local done = false
lag.Activated:Connect(function()
	if done then return end
	done = true
	lag.Text = "Đã giảm lag ✓"
	Lighting.GlobalShadows = false
	for _, v in ipairs(game:GetDescendants()) do
		pcall(optimize, v)
	end
	game.DescendantAdded:Connect(function(v) pcall(optimize, v) end)
end)

-- Shift lock
local on = false
lock.Activated:Connect(function()
	on = not on
	lock.Text = on and "Shift Lock: BẬT" or "Shift Lock: TẮT"
	if not on then
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.AutoRotate = true
			hum.CameraOffset = Vector3.new(0, 0, 0)
		end
	end
end)

RunService:BindToRenderStep("ShiftLock", Enum.RenderPriority.Camera.Value + 1, function()
	if not on then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or hum.Health <= 0 then return end
	hum.AutoRotate = false
	hum.CameraOffset = Vector3.new(1.75, 0, 0)
	UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.01 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end
end)

-- Kéo cục tròn, chạm nhẹ để mở menu
local drag, start, startPos
local moved = false

avatar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		drag, start, startPos = input, input.Position, avatar.Position
		moved = false
	end
end)
UIS.InputChanged:Connect(function(input)
	if not drag then return end
	if input == drag or input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - start
		if d.Magnitude > 8 then moved = true end
		if moved then
			avatar.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			lag.Position = avatar.Position + UDim2.fromOffset(65, 0)
			lock.Position = avatar.Position + UDim2.fromOffset(0, 65)
		end
	end
end)
UIS.InputEnded:Connect(function(input)
	if drag and input.UserInputType == drag.UserInputType then
		drag = nil
	end
  
end)

avatar.Activated:Connect(function()
	if not moved then lag.Visible = not lag.Visible end
end)
