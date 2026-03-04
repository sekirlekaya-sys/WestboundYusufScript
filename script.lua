-- [[ YUSUF WESTBOUND OP SCRİPT | SUPPORT XENO OR IDK ]] --
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("🌵 Westbound Yusuf OP Script | ULTIMATE", "GrapeTheme")

-- [[ SETTINGS ]] --
local Settings = {
    Aimbot = false,
    SilentAim = false,
    NoRecoil = false, 
    FullBright = false,
    Smoothness = 0.2, 
    FOV = 150,
    ShowFOVCircle = false,
    PlayerName = false,
    PlayerHP = false,
    PlayerBox = false,
    AnimalESP = false,
    ChestESP = false,
    ShowDistance = false, -- Mesafe Toggle
    TextSize = 12,
    -- Ayrı Renk Ayarları
    PlayerColor = Color3.fromRGB(255, 0, 0),
    AnimalColor = Color3.fromRGB(255, 165, 0),
    ChestColor = Color3.fromRGB(0, 255, 0),
    InstantInteract = false,
    TPWalk = false,
    TPWalkSpeed = 2,
}

-- [[ SERVICES ]] --
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- [[ FOV CIRCLE ]] --
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false
FOVCircle.Transparency = 1

-- [[ TABS ]] --
local Main = Window:NewTab("Combat")
local Visuals = Window:NewTab("Visuals")
local World = Window:NewTab("World & Player")

local CombatSec = Main:NewSection("Aimbot & Silent")
local ESPSec = Visuals:NewSection("Player ESP")
local ChestSec = Visuals:NewSection("World ESP")
local VisualSettings = Visuals:NewSection("Global Visual Settings")
local WorldSec = World:NewSection("Utility")

-- [[ UI TOGGLES ]] --
CombatSec:NewToggle("Enable Aimbot", "Locks to head on Right Click", function(v) Settings.Aimbot = v end)
CombatSec:NewToggle("Silent Aim", "Hits target easily", function(v) Settings.SilentAim = v end)
CombatSec:NewSlider("FOV Radius", "Aim Range", 800, 0, function(v) Settings.FOV = v end)
CombatSec:NewToggle("Show FOV Circle", "Visualizes the range", function(v) Settings.ShowFOVCircle = v end)

ESPSec:NewToggle("Name ESP", "Show usernames", function(v) Settings.PlayerName = v end)
ESPSec:NewToggle("Health ESP", "Show HP", function(v) Settings.PlayerHP = v end)
ESPSec:NewToggle("Box ESP", "Show Highlights", function(v) Settings.PlayerBox = v end)

-- WORLD ESP (CHEST & ANIMAL)
ChestSec:NewToggle("Chest ESP", "Show All Chests & Safes", function(v) 
    Settings.ChestESP = v 
    if not v then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name == "OverlordChestESP" then obj:Destroy() end
        end
    end
end)
ChestSec:NewToggle("Enable Animal ESP", "Show Wildlife", function(v) 
    Settings.AnimalESP = v 
    if not v then
        for _, folderName in pairs({"Harvestables", "Animals", "NPCS"}) do
            local folder = workspace:FindFirstChild(folderName)
            if folder then
                for _, animal in pairs(folder:GetChildren()) do
                    if animal:FindFirstChild("OverlordESP") then animal.OverlordESP:Destroy() end
                end
            end
        end
    end
end)
ChestSec:NewToggle("Show Distance", "Display distance for all ESPs", function(v) Settings.ShowDistance = v end)

-- GLOBAL SETTINGS & COLORS
VisualSettings:NewSlider("Text Size", "Adjust font size", 20, 8, function(v) Settings.TextSize = v end)
VisualSettings:NewColorPicker("Player ESP Color", "Color for Players", Settings.PlayerColor, function(v) Settings.PlayerColor = v end)
VisualSettings:NewColorPicker("Animal ESP Color", "Color for Animals", Settings.AnimalColor, function(v) Settings.AnimalColor = v end)
VisualSettings:NewColorPicker("Chest ESP Color", "Color for Chests", Settings.ChestColor, function(v) Settings.ChestColor = v end)

WorldSec:NewToggle("Full Bright", "No darkness", function(v) Settings.FullBright = v end)
WorldSec:NewToggle("TP-Walk (No Kick)", "Safe Speed Hack", function(v) Settings.TPWalk = v end)
WorldSec:NewSlider("TP Speed", "Teleport speed factor", 15, 1, function(v) Settings.TPWalkSpeed = v end)
WorldSec:NewToggle("Instant Interact", "Rob instantly", function(v) Settings.InstantInteract = v end)

-- [[ LOGIC ]] --

-- CHEST ESP FONKSİYONU
local function HandleChestESP(obj)
    if not obj:FindFirstChild("OverlordChestESP") then
        local billboard = Instance.new("BillboardGui", obj)
        billboard.Name = "OverlordChestESP"
        billboard.AlwaysOnTop = true
        billboard.Size = UDim2.new(0, 100, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        
        local label = Instance.new("TextLabel", billboard)
        label.BackgroundTransparency = 1
        label.Size = UDim2.new(1, 0, 1, 0)
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.SourceSansBold
        
        task.spawn(function()
            while billboard.Parent do
                if Settings.ChestESP then
                    label.TextColor3 = Settings.ChestColor
                    label.TextSize = Settings.TextSize
                    local distText = ""
                    if Settings.ShowDistance then
                        local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and math.floor((obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) or 0
                        distText = " [" .. dist .. "m]"
                    end
                    label.Text = "Chest" .. distText
                    billboard.Enabled = true
                else
                    billboard.Enabled = false
                    billboard:Destroy()
                    break
                end
                task.wait(0.5)
            end
        end)
    end
end

local function CleanAnimalName(obj)
    local name = tostring(obj.Name):lower()
    if name:find("deer") then return "Deer" end
    if name:find("bear") then return "Bear" end
    if name:find("wolf") then return "Wolf" end
    if name:find("buffalo") then return "Buffalo" end
    if name:find("coyote") then return "Coyote" end
    if name:find("cow") or name:find("cattle") then return "Cow" end
    if name:find("pig") then return "Pig" end
    return "Animal"
end

local function GetClosest()
    local target, dist = nil, Settings.FOV
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local pos, vis = Camera:WorldToViewportPoint(v.Character.Head.Position)
            if vis then
                local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if mag < dist then target = v dist = mag end
            end
        end
    end
    return target
end

-- OYUNCU VE HAYVAN ESP
local function HandleESP(obj, text, isPlayer)
    if not obj or not obj.Parent then return end
    local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
    if not root then return end

    local billboard = obj:FindFirstChild("OverlordESP")
    local highlight = obj:FindFirstChild("OverlordHigh")
    local shouldShow = (isPlayer and (Settings.PlayerName or Settings.PlayerHP)) or (not isPlayer and Settings.AnimalESP)
    
    if shouldShow then
        if not billboard then
            billboard = Instance.new("BillboardGui", obj)
            billboard.Name = "OverlordESP"
            billboard.AlwaysOnTop = true
            billboard.Size = UDim2.new(0, 150, 0, 50)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            local label = Instance.new("TextLabel", billboard)
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(1, 0, 1, 0)
            label.TextStrokeTransparency = 0
            label.Font = Enum.Font.SourceSansBold
        end
        local label = billboard.TextLabel
        label.TextSize = Settings.TextSize
        label.TextColor3 = isPlayer and Settings.PlayerColor or Settings.AnimalColor
        
        local distText = ""
        if Settings.ShowDistance then
            local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude or 0
            distText = " [" .. math.floor(dist) .. "m]"
        end
        
        if isPlayer then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hp = hum and math.floor(hum.Health) or 0
            local dText = ""
            if Settings.PlayerName then dText = text end
            if Settings.PlayerHP then dText = dText .. (dText ~= "" and "\n" or "") .. "[HP: " .. hp .. "]" end
            label.Text = dText .. distText
        else
            label.Text = CleanAnimalName(obj) .. distText
        end

        if (isPlayer and Settings.PlayerBox) then
            if not highlight then
                highlight = Instance.new("Highlight", obj)
                highlight.Name = "OverlordHigh"
            end
            highlight.FillColor = Settings.PlayerColor
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = Color3.new(1, 1, 1)
        elseif highlight then highlight:Destroy() end
    else
        if billboard then billboard:Destroy() end
        if highlight then highlight:Destroy() end
    end
end

-- [[ UPDATER LOOPS ]] --

task.spawn(function()
    while task.wait(1) do
        if Settings.AnimalESP then
            for _, folderName in pairs({"Harvestables", "Animals", "NPCS"}) do
                local folder = workspace:FindFirstChild(folderName)
                if folder then
                    for _, v in pairs(folder:GetChildren()) do
                        if v:IsA("Model") then HandleESP(v, v.Name, false) end
                    end
                end
            end
        end
        if Settings.ChestESP then
            for _, v in pairs(workspace:GetDescendants()) do
                if v.Name:find("Chest") or v.Name:find("Safe") then
                    local target = v:IsA("Model") and (v:FindFirstChild("MainPart") or v:FindFirstChildOfClass("BasePart")) or v
                    if target then HandleChestESP(target) end
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    FOVCircle.Visible = Settings.ShowFOVCircle
    FOVCircle.Radius = Settings.FOV
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    local t = GetClosest()
    if t and t.Character and t.Character:FindFirstChild("Head") then
        if Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Character.Head.Position)
        end
        if Settings.SilentAim and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
             Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, t.Character.Head.Position), 0.1)
        end
    end

    if Settings.FullBright then
        Lighting.ClockTime = 14
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
    end

    if Settings.TPWalk and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local hum = LocalPlayer.Character.Humanoid
        if hum.MoveDirection.Magnitude > 0 then
            LocalPlayer.Character:TranslateBy(hum.MoveDirection * Settings.TPWalkSpeed / 10)
        end
    end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            HandleESP(p.Character, p.Name, true)
        end
    end
end)

-- Instant Interact
task.spawn(function()
    while task.wait(1) do
        if Settings.InstantInteract then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") then v.HoldDuration = 0 end
            end
        end
    end
end)

Library:Notify("MASTER V14 ULTIMATE", "Auto-Loot Kaldırıldı. Sistem Aktif!", 5)
