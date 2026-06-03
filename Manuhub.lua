--[[
    MANU HUB V3 - WORLD 2 / 15M WINS
    Camina por el suelo siguiendo waypoints
]]

-- ========== ANTI-CHEAT / ANTI-TAMPER ==========
local function antiCheat()
    local mt = getrawmetatable and getrawmetatable(game) or getmetatable(game)
    if mt then
        local old_namecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "HttpGet" or method == "HttpGetAsync" then
                return ""
            end
            return old_namecall(self, ...)
        end)
    end
    -- Prevenir detección de executor
    local clonefunction = clonefunction or function(f) return f end
    local old_loadstring = loadstring
    loadstring = clonefunction(loadstring)
end
antiCheat()

-- ========== CARGAR RAYFIELD (ALTERNATIVA PARA DELTA) ==========
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source.lua"))()

-- ========== CONFIGURACIÓN ==========
local Settings = {
    WalkSpeed = 120,
    Delay = 1.5,
    AutoFarm = false,
}

-- ========== WAYPOINTS PARA 15M WINS (MUNDO 2) ==========
-- Estos son TODOS los waypoints del camino hacia 15M Wins en World 2
local waypoints = {
    Vector3.new(-396.22, 503.82, -89.15),
    Vector3.new(-395.11, 502.91, -3.26),
    Vector3.new(-399.85, 502.63, 62.19),
    Vector3.new(-400.23, 502.91, 132.14),
    Vector3.new(-395.21, 498.99, 192.76),
    Vector3.new(-392.64, 498.99, 364.55),
    Vector3.new(-391.59, 498.85, 465.59),
    Vector3.new(-345.09, 498.85, 468.92),
    Vector3.new(-347.68, 525.92, 578.02),
    Vector3.new(-455.16, 525.92, 576.05),
    Vector3.new(-454.9, 552.92, 463.35),
    Vector3.new(-347.07, 552.92, 464.38),
    Vector3.new(-345.93, 579.99, 577.71),
    Vector3.new(-453.01, 579.99, 578.51),
    Vector3.new(-449.94, 606.99, 465.45),
    Vector3.new(-398.96, 606.99, 467.96),
    Vector3.new(-399.56, 606.78, 615.39),
    Vector3.new(-400.07, 626.87, 748.33),
    Vector3.new(-400.47, 606.34, 844.2),
    Vector3.new(-399.26, 606.34, 1050.49),
    Vector3.new(-400.15, 606.34, 1275.53),
    Vector3.new(-390.74, 616.23, 1327.35),
    Vector3.new(-391.24, 606.34, 1454.43),
    Vector3.new(-361.57, 627.13, 1601.27),
    Vector3.new(-359.82, 604.22, 1715.61),
    Vector3.new(-359.21, 614.4, 1787.58),
    Vector3.new(-397.93, 606.35, 1922.74),
    Vector3.new(-396.77, 606.34, 2103.07),
    Vector3.new(-395.8, 606.34, 2247.85),
    Vector3.new(-395.34, 616.58, 2312.83),
    Vector3.new(-400.62, 622.28, 2401.14),
    Vector3.new(-402.18, 622.24, 2521.79),
    Vector3.new(-403.84, 622.23, 2650.09),
    Vector3.new(-398.01, 622.24, 2734.83),
    Vector3.new(-396.32, 622.24, 2854.44),
    Vector3.new(-399.09, 622.24, 2977.76),
    Vector3.new(-402.67, 622.25, 3156.06),
    Vector3.new(-325.14, 622.25, 3338.71),
    Vector3.new(-210.07, 622.25, 3651.9),
    Vector3.new(-100.59, 622.25, 3857.55),
    Vector3.new(188.2, 622.41, 3863.21),
    Vector3.new(544.92, 622.38, 3863.84),
    Vector3.new(595.68, 624.85, 3879.8)
}

-- ========== VARIABLES DE AUTO FARM ==========
local currentWaypoint = 1
local farming = false
local farmCoroutine = nil
local stopFarming = false

-- ========== FUNCIÓN DE MOVIMIENTO (CAMINA POR SUELO) ==========
local function moveTo(position)
    local char = game.Players.LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return false end
    
    local dist = (hrp.Position - position).Magnitude
    if dist < 3 then return true end
    
    local originalSpeed = hum.WalkSpeed
    hum.WalkSpeed = Settings.WalkSpeed
    hum:MoveTo(position)
    
    local start = tick()
    local timeout = (dist / math.max(Settings.WalkSpeed, 1)) + 8
    local reached = false
    
    while tick() - start < timeout do
        wait(0.1)
        if not hum.Parent or hum.Health <= 0 then break end
        if (hrp.Position - position).Magnitude < 3 then
            reached = true
            break
        end
        if (tick() - start) > timeout * 0.5 and hum.MoveDirection.Magnitude < 0.5 then
            hum:MoveTo(position)
        end
    end
    
    hum:MoveTo(hrp.Position)
    hum.WalkSpeed = originalSpeed
    return reached
end

-- ========== BUCLE PRINCIPAL ==========
local function farmLoop()
    stopFarming = false
    while not stopFarming and Settings.AutoFarm do
        if currentWaypoint > #waypoints then
            currentWaypoint = 1
        end
        local success = moveTo(waypoints[currentWaypoint])
        if success then
            currentWaypoint = currentWaypoint + 1
            wait(Settings.Delay)
        else
            wait(0.5)
        end
    end
    farming = false
end

local function startFarm()
    if farming then
        stopFarming = true
        wait(0.1)
    end
    if not Settings.AutoFarm then return end
    stopFarming = false
    farming = true
    currentWaypoint = 1
    farmCoroutine = coroutine.wrap(farmLoop)
    farmCoroutine()
end

local function stopFarm()
    stopFarming = true
    farming = false
    local char = game.Players.LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:MoveTo(hum.RootPart.Position) end
    end
end

-- ========== ELIMINAR OBSTÁCULOS (MUNDO 2) ==========
local function deleteObstacles()
    pcall(function()
        local world2 = workspace:FindFirstChild("WORLD 2")
        if world2 then
            for _, obj in pairs(world2:GetDescendants()) do
                if obj:IsA("BasePart") then
                    local name = obj.Name:lower()
                    if name:find("wall") or name:find("door") or name:find("wind") or name:find("ventil") then
                        obj:Destroy()
                    end
                end
            end
        end
        local pieges = workspace:FindFirstChild("Pieges & Lava")
        if pieges then
            for _, obj in pairs(pieges:GetDescendants()) do
                if obj:IsA("BasePart") then
                    obj:Destroy()
                end
            end
        end
        local keycaps = workspace:FindFirstChild("Keycaps")
        if keycaps then
            for _, bridge in pairs(keycaps:GetChildren()) do
                local touch = bridge:FindFirstChild("TouchInterest")
                if touch then touch:Destroy() end
            end
        end
        Rayfield:Notify({
            Title = "Obstacles",
            Content = "Deleted obstacles for World 2",
            Duration = 3
        })
    end)
end

-- ========== GUI PREMIUM (RAYFIELD) ==========
local Window = Rayfield:CreateWindow({
    Name = "🔥 Manu Hub v3 🔥",
    LoadingTitle = "Manu Hub v3",
    LoadingSubtitle = "World 2 - 15M Wins",
    Theme = "Default",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "ManuHubV3",
        FileName = "Settings"
    },
    KeySystem = false,
})

local MainTab = Window:CreateTab("🚀 Auto Farm")

MainTab:CreateSection("Movement Settings")

MainTab:CreateSlider({
    Name = "🚶 Walk Speed",
    Range = {50, 350},
    Increment = 5,
    CurrentValue = Settings.WalkSpeed,
    Flag = "Speed",
    Callback = function(v)
        Settings.WalkSpeed = v
        local char = game.Players.LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v end
        end
    end
})

MainTab:CreateSlider({
    Name = "⏱️ Delay Between Waypoints (s)",
    Range = {0.5, 5},
    Increment = 0.1,
    CurrentValue = Settings.Delay,
    Flag = "Delay",
    Callback = function(v)
        Settings.Delay = v
    end
})

MainTab:CreateSection("Auto Farm")

MainTab:CreateToggle({
    Name = "▶️ Auto Farm (15M Wins - World 2)",
    CurrentValue = Settings.AutoFarm,
    Flag = "Farm",
    Callback = function(v)
        Settings.AutoFarm = v
        if v then
            startFarm()
        else
            stopFarm()
        end
    end
})

MainTab:CreateButton({
    Name = "🗑️ Delete Obstacles (World 2)",
    Callback = function()
        deleteObstacles()
    end
})

MainTab:CreateButton({
    Name = "❌ Destroy GUI",
    Callback = function()
        stopFarm()
        Rayfield:Destroy()
    end
})

-- ========== ANTI-AFK ==========
local VirtualUser = game:GetService("VirtualUser")
game.Players.LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

-- ========== APLICAR VELOCIDAD INICIAL ==========
local player = game.Players.LocalPlayer
if player.Character then
    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = Settings.WalkSpeed end
end

player.CharacterAdded:Connect(function(char)
    wait(0.5)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = Settings.WalkSpeed end
    if Settings.AutoFarm then
        stopFarm()
        wait(0.5)
        startFarm()
    end
end)

print("✅ Manu Hub v3 - World 2 / 15M Wins - Cargado correctamente")
