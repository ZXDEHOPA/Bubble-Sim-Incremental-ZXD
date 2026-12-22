
-- BubbleBoss Tracker | v1.2.0
-- Target Position & Health Test

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

local VERSION = "v1.2.0"
local Connections = {}
local Unloaded = false
local Enabled = false
local PreviousHealth = nil

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Testing Build",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = {Enabled = false}
})

local Main = Window:CreateTab("Main", 4483362458)
local Settings = Window:CreateTab("Settings", 4483362458)

local Status = Main:CreateParagraph({
    Title = "Target",
    Content = "Disabled"
})

local Health = Main:CreateParagraph({
    Title = "Health",
    Content = "Unknown"
})

local Position = Main:CreateParagraph({
    Title = "Screen Position",
    Content = "Unknown"
})

local Changes = Main:CreateParagraph({
    Title = "Damage Detection",
    Content = "Waiting..."
})

local function FindTarget()
    local Boss = Workspace:FindFirstChild("BubbleBoss")
    if not Boss then return nil end

    local Bubble = Boss:FindFirstChild("Bubble", true)

    if Bubble and Bubble:IsA("BasePart") then
        return Bubble
    end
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

    local Current, Maximum = Display.Text:match(
        "(%d+)%s*/%s*(%d+)"
    )

    if Current and Maximum then
        return tonumber(Current), tonumber(Maximum)
    end
end

Main:CreateToggle({
    Name = "Enable Testing",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value
        PreviousHealth = nil

        if not Value then
            Status:Set({
                Title = "Target",
                Content = "Disabled"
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

        local Bubble = FindTarget()

        if not Bubble then
            Status:Set({
                Title = "Target",
                Content = "BubbleBoss not found"
            })
            return
        end

        Camera = Workspace.CurrentCamera

        local Screen, Visible = Camera:WorldToViewportPoint(
            Bubble.Position
        )

        Status:Set({
            Title = "Target",
            Content = "Detected"
        })

        Position:Set({
            Title = "Screen Position",
            Content = string.format(
                "X: %.0f | Y: %.0f | Visible: %s",
                Screen.X,
                Screen.Y,
                tostring(Visible)
            )
        })

        local Current, Maximum = ReadHealth()

        if Current then
            Health:Set({
                Title = "Health",
                Content = Current .. " / " .. Maximum
            })

            if PreviousHealth then
                local Difference = PreviousHealth - Current

                if Difference > 0 then
                    Changes:Set({
                        Title = "Damage Detection",
                        Content = "Damage detected: " .. Difference
                    })
                elseif Difference < 0 then
                    Changes:Set({
                        Title = "Damage Detection",
                        Content = "Health increased: " .. -Difference
                    })
                end
            end

            PreviousHealth = Current
        else
            Health:Set({
                Title = "Health",
                Content = "Could not read health"
            })
        end
    end)
)

print("BubbleBoss Tracker " .. VERSION .. " loaded")
