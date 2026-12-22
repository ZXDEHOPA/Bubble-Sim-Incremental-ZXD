-- yes
-- BubbleBoss Tracker | v1.4.0

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local VERSION = "v1.4.0"
local Connections = {}
local Unloaded = false
local Enabled = false
local AimEnabled = false
local AimSpeed = 5
local PreviousHealth
local TotalDamage = 0
local LastDamageTime = 0

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Target System",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = {Enabled = false}
})

local Main = Window:CreateTab("Main", 4483362458)
local Aim = Window:CreateTab("Auto-Aim", 4483362458)
local Diagnostic = Window:CreateTab("Diagnostic", 4483362458)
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

local DamageStatus = Diagnostic:CreateParagraph({
    Title = "Damage Detection",
    Content = "Waiting..."
})

local DamageTotal = Diagnostic:CreateParagraph({
    Title = "Total Damage",
    Content = "0"
})

local LastDamage = Diagnostic:CreateParagraph({
    Title = "Last Damage",
    Content = "None"
})

local AimStatus = Aim:CreateParagraph({
    Title = "Aim Status",
    Content = "Disabled"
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
    Name = "Enable Tracker",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value
        PreviousHealth = nil
    end
})

Aim:CreateToggle({
    Name = "Enable Auto-Aim Test",
    CurrentValue = false,
    Callback = function(Value)
        AimEnabled = Value

        AimStatus:Set({
            Title = "Aim Status",
            Content = Value and "Enabled" or "Disabled"
        })
    end
})

Aim:CreateSlider({
    Name = "Tracking Speed",
    Range = {1, 20},
    Increment = 1,
    CurrentValue = 5,
    Callback = function(Value)
        AimSpeed = Value
    end
})

Diagnostic:CreateButton({
    Name = "Reset Damage Counter",
    Callback = function()
        TotalDamage = 0

        DamageTotal:Set({
            Title = "Total Damage",
            Content = "0"
        })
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
        AimEnabled = false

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
            PreviousHealth = nil
            return
        end

        local Camera = Workspace.CurrentCamera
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
                Screen.X, Screen.Y, tostring(Visible)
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
                    TotalDamage += Difference
                    LastDamageTime = os.clock()

                    DamageStatus:Set({
                        Title = "Damage Detection",
                        Content = "Damage detected: " .. Difference
                    })

                    DamageTotal:Set({
                        Title = "Total Damage",
                        Content = tostring(TotalDamage)
                    })

                    LastDamage:Set({
                        Title = "Last Damage",
                        Content = tostring(Difference)
                    })
                elseif Difference < 0 then
                    DamageStatus:Set({
                        Title = "Damage Detection",
                        Content = "Health increased: " .. -Difference
                    })
                end
            end

            PreviousHealth = Current
        end
    end)
)

table.insert(Connections,
    RunService.RenderStepped:Connect(function(Delta)
        if Unloaded or not AimEnabled then return end

        local Bubble = FindTarget()
        if not Bubble then return end

        local Camera = Workspace.CurrentCamera
        local Direction = CFrame.lookAt(
            Camera.CFrame.Position,
            Bubble.Position
        )

        local Alpha = 1 - math.exp(-AimSpeed * Delta)
        Camera.CFrame = Camera.CFrame:Lerp(Direction, Alpha)
    end)
)

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = VERSION .. " loaded successfully!",
    Duration = 5
})

print("BubbleBoss Tracker " .. VERSION .. " loaded")
