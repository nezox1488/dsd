-- Head Aimbot (with Team-ignore and Smoothing) — Toggle Z
-- ignoreTeam = true  -> не целит тиммейтов (если используется Players.Team)
-- smoothing in (0..1] -> 0 = мгновенно, >0 = плавность (больше = медленнее движения)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Настройки
local aimKey = Enum.KeyCode.Z
local ignoreTeam = true
local smoothing = 0.25 -- 0 = мгновенно, 0.25 = мягкая интерполяция (0.5 медленнее)
local aimRadius = math.huge -- по расстоянию в мире (оставлено бесконечным), можно ограничить

local aiming = false

local function isValidTarget(p)
    if not p then return false end
    if p == LocalPlayer then return false end
    if not p.Character then return false end
    local hum = p.Character:FindFirstChildWhichIsA("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local head = p.Character:FindFirstChild("Head")
    if not head then return false end
    if ignoreTeam and LocalPlayer.Team and p.Team and LocalPlayer.Team == p.Team then
        return false
    end
    return true
end

local function getClosestPlayer()
    local closest = nil
    local bestDist = math.huge
    local camPos = Camera.CFrame.Position
    for _, p in ipairs(Players:GetPlayers()) do
        if isValidTarget(p) then
            local head = p.Character:FindFirstChild("Head")
            if head then
                local d = (head.Position - camPos).Magnitude
                if d < bestDist and d <= aimRadius then
                    bestDist = d
                    closest = p
                end
            end
        end
    end
    return closest
end

local conn
conn = RunService.RenderStepped:Connect(function()
    if not aiming then return end
    local target = getClosestPlayer()
    if target and target.Character then
        local head = target.Character:FindFirstChild("Head")
        if head then
            local goal = CFrame.new(Camera.CFrame.Position, head.Position)
            if smoothing and smoothing > 0 then
                -- Lerp к цели: используем :Lerp с коэффициент (0..1)
                Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(smoothing, 0, 1))
            else
                Camera.CFrame = goal
            end
        end
    end
end)

UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == aimKey then
        aiming = not aiming
        print("Head Aimbot: " .. (aiming and "ON" or "OFF"))
    end
end)

-- Очистка при выгрузке
game:BindToClose(function()
    if conn then conn:Disconnect() end
end)
