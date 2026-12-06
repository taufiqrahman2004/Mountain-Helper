local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")

local player = Players.LocalPlayer

local state = {
    autoWalk = false,
    infiniteJump = false,
    noclip = false,
    fly = false,
    antiAfk = false
}

local speed = 24
local jump = 70

local connections = {}
local savedCollisions = {}

local character, humanoid, root
local flyVelocity, flyGyro

local function hook(signal, callback)
    table.insert(connections, signal:Connect(callback))
end

local function removeFly()
    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyGyro then
        flyGyro:Destroy()
        flyGyro = nil
    end
end

local function restoreNoclip()
    for part, old in pairs(savedCollisions) do
        if part and part.Parent then
            part.CanCollide = old
        end
    end

    savedCollisions = {}
end

local function createFly()
    removeFly()

    if not root then return end

    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root

    flyGyro = Instance.new("BodyGyro")
    flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    flyGyro.P = 10000
    flyGyro.CFrame = workspace.CurrentCamera.CFrame
    flyGyro.Parent = root
end

local function bindCharacter(char)
    removeFly()

    character = char
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")

    savedCollisions = {}

    humanoid.WalkSpeed = speed
    humanoid.UseJumpPower = true
    humanoid.JumpPower = jump

    if state.fly then
        createFly()
    end
end

bindCharacter(player.Character or player.CharacterAdded:Wait())

hook(player.CharacterAdded, function(char)
    task.wait(0.5)
    bindCharacter(char)
end)

-- GUI
local parent

pcall(function()
    if gethui then
        parent = gethui()
    end
end)

parent = parent or game:GetService("CoreGui")

local old = parent:FindFirstChild("MountainHelperXeno")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MountainHelperXeno"
gui.ResetOnSpawn = false
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(290, 390)
frame.Position = UDim2.new(0, 30, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 38)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "⛰ MOUNTAIN HELPER"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -35, 0, 4)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
close.Parent = frame

local buttons = {}

local function makeToggle(name, key, y, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromOffset(150, 32)
    label.Position = UDim2.fromOffset(12, y)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(95, 27)
    button.Position = UDim2.fromOffset(180, y + 2)
    button.BackgroundColor3 = Color3.fromRGB(70, 75, 90)
    button.TextColor3 = Color3.new(1,1,1)
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.Parent = frame

    local function refresh()
        button.Text = state[key] and "ON" or "OFF"
        button.BackgroundColor3 = state[key]
            and Color3.fromRGB(30, 150, 90)
            or Color3.fromRGB(70, 75, 90)
    end

    refresh()

    hook(button.MouseButton1Click, function()
        state[key] = not state[key]
        refresh()
        callback(state[key])
    end)

    buttons[key] = refresh
end

makeToggle("Auto Walk", "autoWalk", 45, function() end)

makeToggle("Infinite Jump", "infiniteJump", 83, function() end)

makeToggle("Noclip", "noclip", 121, function(enabled)
    if not enabled then
        restoreNoclip()
    end
end)

makeToggle("Fly Mode", "fly", 159, function(enabled)
    if enabled then
        createFly()
    else
        removeFly()
    end
end)

makeToggle("Anti AFK", "antiAfk", 197, function() end)

local function makeInput(labelText, default, y, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromOffset(130, 30)
    label.Position = UDim2.fromOffset(12, y)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local input = Instance.new("TextBox")
    input.Size = UDim2.fromOffset(75, 27)
    input.Position = UDim2.fromOffset(145, y)
    input.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    input.TextColor3 = Color3.new(1,1,1)
    input.Text = tostring(default)
    input.TextSize = 12
    input.ClearTextOnFocus = false
    input.Parent = frame

    local apply = Instance.new("TextButton")
    apply.Size = UDim2.fromOffset(55, 27)
    apply.Position = UDim2.fromOffset(225, y)
    apply.Text = "SET"
    apply.TextColor3 = Color3.new(1,1,1)
    apply.BackgroundColor3 = Color3.fromRGB(40, 110, 170)
    apply.Parent = frame

    hook(apply.MouseButton1Click, function()
        local value = tonumber(input.Text)
        if value then callback(value) end
    end)
end

makeInput("Walk Speed", speed, 239, function(value)
    speed = math.clamp(value, 1, 100)
    if humanoid then humanoid.WalkSpeed = speed end
end)

makeInput("Jump Power", jump, 277, function(value)
    jump = math.clamp(value, 1, 200)
    if humanoid then humanoid.JumpPower = jump end
end)

local stop = Instance.new("TextButton")
stop.Size = UDim2.new(1, -24, 0, 32)
stop.Position = UDim2.fromOffset(12, 320)
stop.Text = "STOP ALL FEATURES"
stop.TextColor3 = Color3.new(1,1,1)
stop.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
stop.Font = Enum.Font.GothamBold
stop.Parent = frame

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -20, 0, 25)
footer.Position = UDim2.fromOffset(10, 356)
footer.BackgroundTransparency = 1
footer.Text = "Mountain Helper | Xeno"
footer.TextColor3 = Color3.fromRGB(150,155,170)
footer.TextSize = 10
footer.Parent = frame

-- Main loop
hook(RunService.RenderStepped, function()
    if state.autoWalk and humanoid and humanoid.Health > 0 then
        humanoid:Move(Vector3.new(0,0,-1), true)
    end

    if state.noclip and character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                if savedCollisions[part] == nil then
                    savedCollisions[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    end

    if state.fly and flyVelocity and flyGyro then
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.yAxis
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            direction -= Vector3.yAxis
        end

        flyVelocity.Velocity =
            direction.Magnitude > 0
            and direction.Unit * 50
            or Vector3.zero

        flyGyro.CFrame = camera.CFrame
    end
end)

hook(UIS.JumpRequest, function()
    if state.infiniteJump and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

hook(player.Idled, function()
    if state.antiAfk then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end)

local function stopAll()
    for key in pairs(state) do
        state[key] = false
        if buttons[key] then buttons[key]() end
    end

    restoreNoclip()
    removeFly()

    if humanoid then
        humanoid:Move(Vector3.zero, true)
    end
end

hook(stop.MouseButton1Click, stopAll)

hook(close.MouseButton1Click, function()
    stopAll()

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    gui:Destroy()
end)

print("Mountain Helper Loaded!")
