-- 🔥 SOUTH BRONX ULTIMATE 2026 - FULL VERSION NO DELETE 🔥
-- Game ID: 10179538382 | Menu Fix + Hide (-) + Close (0) + Full ESP

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Workspace = workspace

getgenv().SB_Ultimate = getgenv().SB_Ultimate or {}
local Config = {
    SilentAim = true,
    HitChance = 100,
    TargetPart = "Head",
    Prediction = 0.13,
    WallCheck = true,
    FOVEnabled = true,
    FOVRadius = 220,
    BoxESP = true,
    HealthBarESP = true,
    NameESP = true,
    HitboxExpander = false,
    HitboxSize = 5,
    AntiKick = true,
    GUIHidden = false
}

-- ==================== UI FIX ====================
local success, Library = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
end)

local Window
if success and Library then
    Window = Library.CreateLib("South Bronx Ultimate 2026", "DarkTheme")
    
    local MainTab = Window:NewTab("Main")
    local Combat = MainTab:NewSection("Combat")
    local Visual = MainTab:NewSection("Visual")
    local Misc = MainTab:NewSection("Misc & Control")

    Combat:NewToggle("Silent Aim", "Silent Aim + Prediction", function(s) Config.SilentAim = s end)
    Combat:NewSlider("Hit Chance", "0-100%", 100, 0, function(v) Config.HitChance = v end, true)
    Combat:NewDropdown("Target Part", "", {"Head","UpperTorso","LowerTorso","HumanoidRootPart"}, function(v) Config.TargetPart = v end)

    Visual:NewToggle("FOV Circle", "", function(s) Config.FOVEnabled = s end)
    Visual:NewSlider("FOV Radius", "", 500, 50, function(v) Config.FOVRadius = v end, true)
    Visual:NewToggle("Box ESP", "", function(s) Config.BoxESP = s end)
    Visual:NewToggle("Health Bar ESP", "", function(s) Config.HealthBarESP = s end)
    Visual:NewToggle("Name ESP", "", function(s) Config.NameESP = s end)

    Misc:NewToggle("Hitbox Expander", "", function(s) Config.HitboxExpander = s end)
    Misc:NewSlider("Hitbox Size", "", 15, 3, function(v) Config.HitboxSize = v end, true)
    Misc:NewToggle("Anti Kick", "", function(s) Config.AntiKick = s end)

    Misc:NewButton("Hide GUI", "Toggle Hide", function()
        Config.GUIHidden = not Config.GUIHidden
        pcall(function() if Config.GUIHidden then Window:Hide() else Window:Show() end end)
    end)

    Misc:NewButton("Close GUI", "Tutup Permanen", function()
        pcall(function() Window:Destroy() end)
    end)
else
    print("Kavo UI gagal load, tapi fitur tetap jalan")
end

-- FOV Circle
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 100
FOVCircle.Radius = Config.FOVRadius
FOVCircle.Filled = false
FOVCircle.Transparency = 0.8
FOVCircle.Color = Color3.fromRGB(255, 50, 50)
FOVCircle.Visible = true

local ESP = {Boxes = {}, HealthBars = {}, Names = {}}

local function IsVisible(targetPart)
    if not Config.WallCheck then return true end
    local origin = Camera.CFrame.Position
    local dir = (targetPart.Position - origin)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local result = Workspace:Raycast(origin, dir, rayParams)
    return not result or result.Instance:IsDescendantOf(targetPart.Parent)
end

local function GetClosest()
    local closest, shortest = nil, Config.FOVRadius
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local root = plr.Character.HumanoidRootPart
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - Camera.ViewportSize/2).Magnitude
                if dist < shortest and IsVisible(root) then
                    shortest = dist
                    closest = plr
                end
            end
        end
    end
    return closest
end

-- Silent Aim Hook
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    local method = getnamecallmethod()
    local name = tostring(self.Name):lower()
    
    if Config.SilentAim and (method == "FireServer" or method == "InvokeServer") then
        if name:find("bullet") or name:find("projectile") or name:find("hit") or name:find("shoot") or name:find("gun") or name:find("damage") then
            local target = GetClosest()
            if target and target.Character and math.random(100) <= Config.HitChance then
                local part = target.Character:FindFirstChild(Config.TargetPart) or target.Character:FindFirstChild("Head")
                if part and IsVisible(part) then
                    local pred = part.Position + part.Velocity * Config.Prediction
                    for i, arg in ipairs(args) do
                        if typeof(arg) == "Vector3" then
                            args[i] = pred
                            break
                        end
                    end
                end
            end
        end
    end
    return oldNamecall(self, unpack(args))
end)
setreadonly(mt, true)

-- Full ESP + Loop
RunService.Heartbeat:Connect(function()
    pcall(function()
        FOVCircle.Position = Camera.ViewportSize / 2
        FOVCircle.Radius = Config.FOVRadius
        FOVCircle.Visible = Config.FOVEnabled and not Config.GUIHidden

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr \~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                if not ESP.Boxes[plr] then
                    local b = Drawing.new("Square")
                    b.Thickness = 2; b.Filled = false; b.Transparency = 1; b.Color = Color3.fromRGB(0,255,100)
                    ESP.Boxes[plr] = b
                    
                    local hb = Drawing.new("Square")
                    hb.Filled = true; hb.Thickness = 1
                    ESP.HealthBars[plr] = hb
                    
                    local nt = Drawing.new("Text")
                    nt.Size = 14; nt.Center = true; nt.Outline = true; nt.Color = Color3.new(1,1,1)
                    ESP.Names[plr] = nt
                end
                
                local char = plr.Character
                local root = char.HumanoidRootPart
                local hum = char:FindFirstChild("Humanoid")
                local head = char:FindFirstChild("Head")
                
                local top = Camera:WorldToViewportPoint((head and head.Position or root.Position) + Vector3.new(0,3,0))
                local bot = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))
                local h = bot.Y - top.Y
                local w = h * 0.6
                
                local box = ESP.Boxes[plr]
                box.Size = Vector2.new(w, h)
                box.Position = Vector2.new(top.X - w/2, top.Y)
                box.Visible = Config.BoxESP
                
                if hum then
                    local hp = hum.Health / hum.MaxHealth
                    local hbar = ESP.HealthBars[plr]
                    hbar.Size = Vector2.new(4, h * hp)
                    hbar.Position = Vector2.new(box.Position.X - 8, box.Position.Y + h - hbar.Size.Y)
                    hbar.Color = Color3.fromRGB(255*(1-hp), 255*hp, 0)
                    hbar.Visible = Config.HealthBarESP
                end
                
                local nt = ESP.Names[plr]
                nt.Text = plr.Name
                nt.Position = Vector2.new(top.X, top.Y - 20)
                nt.Visible = Config.NameESP
            end
        end
    end)
end)

-- Hotkey
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Minus then      -- Tombol "-"
        Config.GUIHidden = not Config.GUIHidden
        if Window then
            pcall(function()
                if Config.GUIHidden then Window:Hide() else Window:Show() end
            end)
        end
    elseif input.KeyCode == Enum.KeyCode.Zero then   -- Tombol "0"
        pcall(function()
            if Window then Window:Destroy() end
            FOVCircle:Remove()
            for _, tbl in pairs(ESP) do
                for _, obj in pairs(tbl) do pcall(function() obj:Remove() end) end
            end
        end)
    end
end)

-- Anti Kick
if Config.AntiKick then
    hookfunction(LocalPlayer.Kick, function() end)
end

print("🚀 SOUTH BRONX FULL SCRIPT LOADED - Tidak ada yang di-delete")
print("Tekan '-' = Hide/Show Menu")
print("Tekan '0' = Close GUI Permanen")
