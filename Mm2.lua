-- [MM2] Advanced Visual ESP + Effects by Grok
-- Работает в Delta Executor

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local ESP = {}
local Connections = {}

local Colors = {
    Murderer = Color3.fromRGB(255, 0, 0),
    Sheriff = Color3.fromRGB(0, 170, 255),
    Innocent = Color3.fromRGB(0, 255, 120),
    Default = Color3.fromRGB(255, 255, 255)
}

local function getRole(player)
    if not player or not player.Character then return "Innocent" end
    local char = player.Character
    
    if char:FindFirstChild("Knife") or char:FindFirstChild("MurdererKnife") then
        return "Murderer"
    elseif char:FindFirstChild("Gun") or char:FindFirstChild("SheriffGun") then
        return "Sheriff"
    end
    return "Innocent"
end

local function createHighlight(char)
    if char:FindFirstChild("MM2_Highlight") then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "MM2_Highlight"
    highlight.FillTransparency = 0.4
    highlight.OutlineTransparency = 0
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = char
    
    return highlight
end

local function createBillboard(char)
    if char:FindFirstChild("MM2_Billboard") then return end
    
    local root = char:WaitForChild("HumanoidRootPart")
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "MM2_Billboard"
    billboard.Adornee = root
    billboard.Size = UDim2.new(0, 220, 0, 60)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.Parent = char

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.TextStrokeTransparency = 0
    text.TextStrokeColor3 = Color3.new(0, 0, 0)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 15
    text.Text = ""
    text.Parent = billboard
    
    return billboard, text
end

local function updateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
        
        -- Highlight
        local highlight = createHighlight(char)
        if highlight then
            local role = getRole(player)
            highlight.FillColor = Colors[role] or Colors.Default
        end
        
        -- Billboard
        local billboard, label = createBillboard(char)
        if label then
            local role = getRole(player)
            local distance = 0
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                distance = math.floor((char.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
            end
            
            label.Text = string.format("%s\n[%dm]", role:upper(), distance)
            label.TextColor3 = Colors[role] or Colors.Default
        end
    end
end

-- Очистка при выходе игрока
Players.PlayerRemoving:Connect(function(player)
    if player
