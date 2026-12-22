local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "Auto Shooter",
    LoadingTitle = "Target System",
    LoadingSubtitle = "Target Tracker",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Tab = Window:CreateTab("Main", 4483362458)

local Enabled = false
local CurrentTarget = nil
local CurrentHealth = "Unknown"

local function FindTarget()
    local Model = Workspace:FindFirstChild("Model")
    if not Model then return nil end

    local Part = Model:FindFirstChild("MeshPart")
    if not Part then return nil end

    return Model, Part
end

local function ReadHealth()
    local Gui = PlayerGui:FindFirstChild("BubbleBossGui")
    if not Gui then return nil end

    local Frame = Gui:FindFirstChild("HealthBarFrame")
    if not Frame then return nil end

    local Display = Frame:FindFirstChild("HealthDisplay")
    if not Display then return nil end

    return Display.Text
end

Tab:CreateToggle({
    Name = "Enable Target Tracker",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value

        if not Value then
            CurrentTarget = nil
        end
    end
})

Tab:CreateParagraph({
    Title = "Target Status",
    Content = "Waiting for target..."
})

RunService.Heartbeat:Connect(function()
    if not Enabled then return end

    local Model, Part = FindTarget()

    if not Model or not Part then
        CurrentTarget = nil
        return
    end

    CurrentTarget = Model
    CurrentHealth = ReadHealth() or "Unknown"
end)