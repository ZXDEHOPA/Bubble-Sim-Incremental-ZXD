-- BubbleBoss Tracker v1.5.0
-- Auto-Aim + Auto-Fire Input Test

local VERSION = "v1.5.0"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "BubbleBoss Tracker",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = { Enabled = false }
})

local MainTab = Window:CreateTab("Main", 4483362458)
local AimTab = Window:CreateTab("Auto-Aim", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

local running = true
local autoAim = false
local autoFire = false
local holding = false
local inputMethod = "Touch"
local touchId = 1
local aimSpeed = 0.15
local holdX, holdY = 0.5, 0.4

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")
    if not boss then return nil end

    local bubble = boss:FindFirstChild("Bubble", true)
    if bubble and bubble:IsA("BasePart") then
        return bubble
    end

    return nil
end

local function setHold(state)
    if holding == state then return end

    local viewport = Camera.ViewportSize
    local x = viewport.X * holdX
    local y = viewport.Y * holdY

    local success, err = pcall(function()
        if inputMethod == "Touch" then
            VIM:SendTouchEvent(
                touchId,
                state and 0 or 2,
                x,
                y
            )
        else
            VIM:SendMouseButtonEvent(
                x,
                y,
                0,
                state,
                game,
                0
            )
        end
    end)

    if success then
        holding = state
        print("[BubbleBoss] " .. (state and "HOLD" or "RELEASE"))
    else
        warn("[BubbleBoss] Input failed:", err)
    end
end

local function releaseInput()
    if holding then
        setHold(false)
    end
end

MainTab:CreateToggle({
    Name = "Auto-Fire Input Test",
    CurrentValue = false,
    Callback = function(value)
        autoFire = value
        setHold(value)
    end
})

MainTab:CreateParagraph({
    Title = "Input Status",
    Content = "Waiting..."
})

AimTab:CreateToggle({
    Name = "Auto-Aim",
    CurrentValue = false,
    Callback = function(value)
        autoAim = value
    end
})

AimTab:CreateSlider({
    Name = "Aim Speed",
    Range = {1, 100},
    Increment = 1,
    CurrentValue = 15,
    Callback = function(value)
        aimSpeed = value / 100
    end
})

SettingsTab:CreateDropdown({
    Name = "Input Method",
    Options = {"Touch", "Mouse"},
    CurrentOption = {"Touch"},
    Callback = function(option)
        releaseInput()
        inputMethod = option[1]
    end
})

SettingsTab:CreateSlider({
    Name = "Screen X",
    Range = {0, 100},
    Increment = 1,
    CurrentValue = 50,
    Callback = function(value)
        holdX = value / 100
        releaseInput()
        if autoFire then setHold(true) end
    end
})

SettingsTab:CreateSlider({
    Name = "Screen Y",
    Range = {0, 100},
    Increment = 1,
    CurrentValue = 40,
    Callback = function(value)
        holdY = value / 100
        releaseInput()
        if autoFire then setHold(true) end
    end
})

SettingsTab:CreateParagraph({
    Title = "Version",
    Content = VERSION
})

local connection
connection = RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if autoAim and bubble then
        local target = CFrame.lookAt(
            Camera.CFrame.Position,
            bubble.Position
        )

        Camera.CFrame = Camera.CFrame:Lerp(target, aimSpeed)
    end
end)

SettingsTab:CreateButton({
    Name = "Unload Script",
    Callback = function()
        running = false
        autoAim = false
        autoFire = false
        releaseInput()

        if connection then
            connection:Disconnect()
        end

        Rayfield:Destroy()
    end
})

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = VERSION .. " loaded successfully!",
    Duration = 5
})
