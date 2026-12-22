
-- BubbleBoss Tracker | v1.1.0

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local VERSION = "v1.1.0"
local Connections = {}
local Unloaded = false
local Enabled = false

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "BubbleBoss Tracker",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = {
        Enabled = false
    }
})

local Main = Window:CreateTab("Main", 4483362458)
local Settings = Window:CreateTab("Settings", 4483362458)

local Status = Main:CreateParagraph({
    Title = "Target Status",
    Content = "Disabled"
})

local Health = Main:CreateParagraph({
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
        return Boss, nil
    end

    return Boss, Bubble
end

local function ReadHealth()
    local Gui = PlayerGui:FindFirstChild("BubbleBossGui", true)
    if not Gui then return nil end

    local Frame = Gui:FindFirstChild("HealthBarFrame", true)
    if not Frame then return nil end

    local Display = Frame:FindFirstChild("HealthDisplay", true)

    if not Display or not Display:IsA("TextLabel") then
        return nil
    end

    return Display.Text
end

Main:CreateToggle({
    Name = "Enable Tracker",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value

        if not Value then
            Status:Set({
                Title = "Target Status",
                Content = "Disabled"
            })

            Health:Set({
                Title = "Target Health",
                Content = "Unknown"
            })
        end
    end
})

Settings:CreateParagraph({
    Title = "Version",
    Content = VERSION
})

Settings:CreateButton({
    Name = "Unload Script",
    Callback = function()
        if Unloaded then return end

        Unloaded = true
        Enabled = false

        for _, Connection in ipairs(Connections) do
            Connection:Disconnect()
        end

        table.clear(Connections)

        Rayfield:Destroy()
    end
})

local Timer = 0

table.insert(Connections,
    RunService.Heartbeat:Connect(function(Delta)
        if Unloaded or not Enabled then return end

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

        if not Bubble then
            Status:Set({
                Title = "Target Status",
                Content = "Bubble not found"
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
)

print("BubbleBoss Tracker " .. VERSION .. " loaded.")
