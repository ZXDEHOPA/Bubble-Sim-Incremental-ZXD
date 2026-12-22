local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Target System",
    LoadingSubtitle = "Detection & Health Monitor",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Tab = Window:CreateTab("Main", 4483362458)

local Enabled = false

local Status = Tab:CreateParagraph({
    Title = "Target Status",
    Content = "Disabled"
})

local Health = Tab:CreateParagraph({
    Title = "Target Health",
    Content = "Unknown"
})

local function FindTarget()
    local Boss = Workspace:FindFirstChild("BubbleBoss")

    if not Boss then
        return nil, nil
    end

    local Bubble = Boss:FindFirstChild("Bubble", true)

    if not Bubble or not Bubble:IsA("BasePart") then
        return nil, nil
    end

    return Boss, Bubble
end

local function ReadHealth()
    local Gui = PlayerGui:FindFirstChild("BubbleBossGui")
    if not Gui then return nil end

    local Frame = Gui:FindFirstChild("HealthBarFrame", true)
    if not Frame then return nil end

    local Display = Frame:FindFirstChild("HealthDisplay", true)
    if not Display or not Display:IsA("TextLabel") then
        return nil
    end

    return Display.Text
end

Tab:CreateToggle({
    Name = "Enable Tracker",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value

        if not Value then
            Status:Set({Title = "Target Status", Content = "Disabled"})
            Health:Set({Title = "Target Health", Content = "Unknown"})
        end
    end
})

local Timer = 0

RunService.Heartbeat:Connect(function(Delta)
    if not Enabled then return end

    Timer += Delta
    if Timer < 0.1 then return end
    Timer = 0

    local Boss, Bubble = FindTarget()

    if not Boss then
        Status:Set({
            Title = "Target Status",
            Content = "BubbleBoss not found"
        })

        Health:Set({
            Title = "Target Health",
            Content = "Unknown"
        })

        return
    end

    Status:Set({
        Title = "Target Status",
        Content = "Target detected: " .. Bubble:GetFullName()
    })

    Health:Set({
        Title = "Target Health",
        Content = ReadHealth() or "Health GUI not found"
    })
end)
