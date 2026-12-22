-- BubbleBoss Tracker v1.6.0
-- Screen Position + Rapid Tap Test

local VERSION = "v1.9.0"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")

local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "BubbleBoss Tracker",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = {Enabled = false}
})

local Main = Window:CreateTab("Main", 4483362458)
local Aim = Window:CreateTab("Auto-Aim", 4483362458)
local Settings = Window:CreateTab("Settings", 4483362458)

local running = true
local autoAim = false
local autoTap = false
local aimSpeed = 0.15
local tapInterval = 0.05
local inputMethod = "Touch"

local lastTap = 0
local touchId = 1

local screenPosition = Vector2.new(0, 0)
local bubbleVisible = false

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")
    if not boss then return nil end

    local bubble = boss:FindFirstChild("Bubble", true)

    if bubble and bubble:IsA("BasePart") then
        return bubble
    end

    return nil
end

local function tapScreen(x, y)
    local success, err = pcall(function()
        if inputMethod == "Touch" then
            VIM:SendTouchEvent(touchId, 0, x, y)
            VIM:SendTouchEvent(touchId, 2, x, y)
        else
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end
    end)

    if not success then
        warn("[BubbleBoss] Tap failed:", err)
    end
end

RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if not bubble then
        bubbleVisible = false
        return
    end

    local pos, visible =
        Camera:WorldToViewportPoint(bubble.Position)

    bubbleVisible = visible and pos.Z > 0

    if not bubbleVisible then return end

    screenPosition = Vector2.new(pos.X, pos.Y)

    if autoAim then
        local target = CFrame.lookAt(
            Camera.CFrame.Position,
            bubble.Position
        )

        Camera.CFrame = Camera.CFrame:Lerp(
            target,
            aimSpeed
        )
    end

    if autoTap and os.clock() - lastTap >= tapInterval then
        lastTap = os.clock()
        tapScreen(pos.X, pos.Y)
    end
end)

Main:CreateToggle({
    Name = "Auto-Tap",
    CurrentValue = false,
    Callback = function(value)
        autoTap = value
    end
})

Main:CreateParagraph({
    Title = "Target Position",
    Content = "Waiting for Bubble..."
})

Aim:CreateToggle({
    Name = "Auto-Aim",
    CurrentValue = false,
    Callback = function(value)
        autoAim = value
    end
})

Aim:CreateSlider({
    Name = "Aim Speed",
    Range = {1, 100},
    Increment = 1,
    CurrentValue = 15,
    Callback = function(value)
        aimSpeed = value / 100
    end
})

Settings:CreateDropdown({
    Name = "Input Method",
    Options = {"Touch", "Mouse"},
    CurrentOption = {"Touch"},
    Callback = function(option)
        inputMethod = option[1]
    end
})

Settings:CreateSlider({
    Name = "Tap Interval (ms)",
    Range = {10, 500},
    Increment = 10,
    CurrentValue = 50,
    Callback = function(value)
        tapInterval = value / 1000
    end
})

Settings:CreateParagraph({
    Title = "Version",
    Content = VERSION
})

Settings:CreateButton({
    Name = "Unload Script",
    Callback = function()
        running = false
        autoTap = false
        autoAim = false
        Rayfield:Destroy()
    end
})

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = VERSION .. " loaded successfully!",
    Duration = 5
})
