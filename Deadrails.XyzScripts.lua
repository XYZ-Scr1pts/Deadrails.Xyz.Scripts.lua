local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "XYZ Scripts",
    Icon = "door-open", -- lucide icon. optional
    Author = "by .Aki and .Snipzy", -- optional
})

Window:SetTogglekey(Enum.KeyCode.G)

local MainTab = Window:Tab({
    Title = "Player",
    Icon = "bird", -- optional
    Locked = false,
})

local Slider = PlayerTab:Slider({
    Title = "Walkspeed",
    Desc = "Increase/Desincrease your walkspeed",
    Step = 1,
    Value = {
        Min = 16,
        Max = 250,
        Default = 16,
    },
    Callback = function(v)
	game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = v
        print(v)
    end
})

local Slider = PlayerTab:Slider({
    Title = "JumpPower",
    Desc = "Increase/Desincrease your JumpPower",
    Step = 1,
    Value = {
        Min = 50,
        Max = 500,
        Default = 50,
    },
    Callback = function(v)
	game.Players.LocalPlayer.Character.Humanoid.JumpPower = v
        print(v)
    end
})

local noclip = false
local running = false
local player = game.Players.LocalPlayer

local Toggle = PlayerTab:Toggle({
    Title = "Noclip",
    Desc = "Toggle Noclip On/Of",
    Icon = "bird",
    Type = "Checkbox",
    Value = false,

    Callback = function(state)
        noclip = state
        print("Toggle Activated " .. tostring(state))

        if not running then
            running = true

            game:GetService("RunService").Stepped:Connect(function()
                if not noclip then return end

                local char = player.Character
                if not char then return end

                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end)
        end
    end
})

local Toggle = PlayerTab:Toggle({
    Title = "Infite Jumps",
    Desc = "Turn on/of infinite jumps basically fly",
    Icon = "bird",
    Type = "Checkbox",
    Value = false, -- default value
    Callback = function(state) 
	local InfiniteJumpEnabled = true
       game:GetService("UserInputService").JumpRequest:connect(function()
	       if InfiniteJumpEnabled then
		      game:GetService"Players".LocalPlayer.Character:FindFirstChildOfClass'Humanoid':ChangeState("Jumping")
	       end
       end)
   end,
})
        print("Toggle Activated" .. tostring(state))
    end
})

local MainTab = Window:Tab({
    Title = "Combat",
    Icon = "bird", -- optional
    Locked = false,
})

local Toggle = CombatTab:Toggle({
    Title = "Godmode",
    Desc = "Toggle Godmode On/Of",
    Icon = "bird",
    Type = "Checkbox",
    Value = false, -- default value
    Callback = function(state) 
	local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- State Fitur
local _G = {
    GodModeActive = true
   end,
        print("Toggle Activated" .. tostring(state))
    end
})

local Toggle = Tab:Toggle({
    Title = "Aimbot",
    Desc = "360 N0 SCOPE AHH",
    Icon = "bird",
    Type = "Checkbox",
    Value = false, -- default value
    Callback = function(state) 
	local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Cam = workspace.CurrentCamera
local Player = game:GetService("Players").LocalPlayer

local FOVring = Drawing.new("Circle")
FOVring.Visible = false
FOVring.Thickness = 2
FOVring.Color = Color3.fromRGB(128, 0, 128)
FOVring.Filled = false
FOVring.Radius = fov
FOVring.Position = Cam.ViewportSize / 2

local isAiming = false
local validNPCs = {}
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 120, 0, 40)
ToggleButton.Position = UDim2.new(0, 10, 0, 10)
ToggleButton.Text = "AIMBOT: OFF"
ToggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 14
ToggleButton.Parent = ScreenGui

local function isNPC(obj)
    return obj:IsA("Model") 
        and obj:FindFirstChild("Humanoid")
        and obj.Humanoid.Health > 0
        and obj:FindFirstChild("Head")
        and obj:FindFirstChild("HumanoidRootPart")
        and not game:GetService("Players"):GetPlayerFromCharacter(obj)
end

local function updateNPCs()
    local tempTable = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if isNPC(obj) then
            tempTable[obj] = true
        end
    end
    for i = #validNPCs, 1, -1 do
        if not tempTable[validNPCs[i]] then
            table.remove(validNPCs, i)
        end
    end
    for obj in pairs(tempTable) do
        if not table.find(validNPCs, obj) then
            table.insert(validNPCs, obj)
        end
    end
end

local function handleDescendant(descendant)
    if isNPC(descendant) then
        table.insert(validNPCs, descendant)
        local humanoid = descendant:WaitForChild("Humanoid")
        humanoid.Destroying:Connect(function()
            for i = #validNPCs, 1, -1 do
                if validNPCs[i] == descendant then
                    table.remove(validNPCs, i)
                    break
                end
            end
        end)
    end
end

workspace.DescendantAdded:Connect(handleDescendant)

local function updateDrawings()
    FOVring.Position = Cam.ViewportSize / 2
    FOVring.Radius = fov * (Cam.ViewportSize.Y / 1080)
end

local function predictPos(target)
    local rootPart = target:FindFirstChild("HumanoidRootPart")
    local head = target:FindFirstChild("Head")
    if not rootPart or not head then
        return head and head.Position or rootPart and rootPart.Position
    end
    local velocity = rootPart.Velocity
    local predictionTime = 0.02
    local basePosition = rootPart.Position + velocity * predictionTime
    local headOffset = head.Position - rootPart.Position
    return basePosition + headOffset
end

local function getTarget()
    local nearest = nil
    local minDistance = math.huge
    local viewportCenter = Cam.ViewportSize / 2
    raycastParams.FilterDescendantsInstances = {Player.Character}
    for _, npc in ipairs(validNPCs) do
        local predictedPos = predictPos(npc)
        local screenPos, visible = Cam:WorldToViewportPoint(predictedPos)
        if visible and screenPos.Z > 0 then
            local ray = workspace:Raycast(
                Cam.CFrame.Position,
                (predictedPos - Cam.CFrame.Position).Unit * 1000,
                raycastParams
            )
            if ray and ray.Instance:IsDescendantOf(npc) then
                local distance = (Vector2.new(screenPos.X, screenPos.Y) - viewportCenter).Magnitude
                if distance < minDistance and distance < fov then
                    minDistance = distance
                    nearest = npc
                end
            end
        end
    end
    return nearest
end

local function aim(targetPosition)
    local currentCF = Cam.CFrame
    local targetDirection = (targetPosition - currentCF.Position).Unit
    local smoothFactor = 0.581
    local newLookVector = currentCF.LookVector:Lerp(targetDirection, smoothFactor)
    Cam.CFrame = CFrame.new(currentCF.Position, currentCF.Position + newLookVector)
end

local heartbeat = RunService.Heartbeat
local lastUpdate = 0
local UPDATE_INTERVAL = 0.4

heartbeat:Connect(function(dt)
    updateDrawings()
    lastUpdate = lastUpdate + dt
    if lastUpdate >= UPDATE_INTERVAL then
        updateNPCs()
        lastUpdate = 0
    end
    if isAiming then
        local target = getTarget()
        if target then
            local predictedPosition = predictPos(target)
            aim(predictedPosition)
        end
    end
end)

local function toggleAimbot()
    isAiming = not isAiming
    FOVring.Visible = isAiming
    ToggleButton.Text = "AIMBOT: " .. (isAiming and "ON" or "OFF")
    ToggleButton.TextColor3 = isAiming and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)
end

ToggleButton.MouseButton1Click:Connect(toggleAimbot)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.T then
        toggleAimbot()
    end
end)

local dragging, dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    ToggleButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

ToggleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = ToggleButton.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

ToggleButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

updateNPCs()
workspace.DescendantRemoved:Connect(function(descendant)
    if isNPC(descendant) then
        for i = #validNPCs, 1, -1 do
            if validNPCs[i] == descendant then
                table.remove(validNPCs, i)
                break
            end
        end
    end
end)

game:GetService("Players").PlayerRemoving:Connect(function()
    FOVring:Remove()
    ScreenGui:Destroy()
end)
        print("Toggle Activated" .. tostring(state))
    end
})

local Toggle = CombatTab:Toggle({
    Title = "Infinite ammo",
    Desc = "Infinite ammo simple bs",
    Icon = "bird",
    Type = "Checkbox",
    Value = false, -- default value
    Callback = function(state) 
	function Ammo() 
    for i, v in next, getgc(true) do 
        if type(v) == "table" and rawget(v, "LoadedAmmo") then 
            v.LoadedAmmo = math.huge
        end
    end
end

while wait(3) do
    Ammo()
end
        print("Toggle Activated" .. tostring(state))
    end
})

local Slider = Tab:Slider({
    Title = "Kill aura",
    Desc = "Kill aura basic shit",
    
    -- To make float number supported, 
    -- make the Step a float number.
    -- example: Step = 0.1
    Step = 1,
    Value = {
        Min = 50,
        Max = 150,
        Default = 50,
    },
    Callback = function(V)
	local player = game.Players.LocalPlayer
   local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local function GetUnanchoredParts()
    local parts = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v.Anchored then
            table.insert(parts, v)
        end
    end
    return parts
end

local function GetRandomPlayer()
    local list = {}

    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= LocalPlayer then
            table.insert(list, v)
        end
    end

    if #list == 0 then
        return nil
    end

    return list[math.random(1, #list)]
end

RunService.Heartbeat:Connect(function()
    local parts = GetUnanchoredParts()
    local targetPlayer = GetRandomPlayer()

    if not targetPlayer 
        or not targetPlayer.Character 
        or not targetPlayer.Character.PrimaryPart then
        return
    end

    local targetCFrame = targetPlayer.Character.PrimaryPart.CFrame

    for _, part in ipairs(parts) do
        -- simple downward force (safe demo)
        part.AssemblyLinearVelocity = Vector3.new(0, -5, 0) 
        if part:IsDescendantOf(workspace) then
            part.CFrame = targetCFrame
        end
    end
end)
   end,
})
        print(v)
    end
})

local MainTab = Window:Tab({
    Title = "Auto farm",
    Icon = "bird", -- optional
    Locked = false,
})

local Button = Tab:Button({
    Title = "AUTO BONDS",
    Desc = "Auto bonds BEST ONE YET",
    Locked = false,
    Callback = function()
	print("If you want auto bonds, you must boost the server, or become a content creator nihha")
        -- ...
    end
})
