-- BubbleBoss Tracker v1.6.1
-- Screen Position Diagnostics

local VERSION = "v1.6.1"

local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Diagnostics",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = {Enabled = false}
})

local Main = Window:CreateTab("Main", 4483362458)
local Settings = Window:CreateTab("Settings", 4483362458)

local running = true
local autoTap = false
local inputMethod = "Touch"
local tapInterval = 0.2

local tapCount = 0
local lastTap = "None"
local lastError = "None"
local screenX, screenY = 0, 0
local visible = false
local status = "Searching..."

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")
    if not boss then return nil end

    local bubble = boss:FindFirstChild("Bubble", true)

    if bubble and bubble:IsA("BasePart") then
        return bubble
    end

    return nil
end

local function sendTap(x, y)
    local ok, err = pcall(function()
        if inputMethod == "Touch" then
            VIM:SendTouchEvent(1, 0, x, y)
            task.wait(0.05)
            VIM:SendTouchEvent(1, 2, x, y)
        else
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            task.wait(0.05)
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end
    end)

    if ok then
        tapCount += 1
        lastTap = string.format("%.0f, %.0f", x, y)
    else
        lastError = tostring(err)
    end
end

local diagnostic = Main:CreateParagraph({
    Title = "Live Diagnostics",
    Content = "Starting..."
})

Main:CreateToggle({
    Name = "Auto-Tap Test",
    CurrentValue = false,
    Callback = function(value)
        autoTap = value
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
    Range = {50, 500},
    Increment = 10,
    CurrentValue = 200,
    Callback = function(value)
        tapInterval = value / 1000
    end
})

local lastTapTime = 0
local lastUpdate = 0

local connection = RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if not bubble then
        visible = false
        status = "Bubble not found"
    else
        local pos, onScreen =
            Camera:WorldToViewportPoint(bubble.Position)

        screenX = pos.X
        screenY = pos.Y
        visible = onScreen and pos.Z > 0
        status = visible and "Visible" or "Off-screen"

        if autoTap and visible
        and os.clock() - lastTapTime >= tapInterval then
            lastTapTime = os.clock()
            task.spawn(sendTap, screenX, screenY)
        end
    end

    if os.clock() - lastUpdate >= 0.2 then
        lastUpdate = os.clock()

        diagnostic:Set({
            Title = "Live Diagnostics",
            Content = string.format(
                "Status: %s\nScreen X: %.0f\nScreen Y: %.0f\nVisible: %s\nInput: %s\nTap Count: %d\nLast Tap: %s\nLast Error: %s",
                status,
                screenX,
                screenY,
                tostring(visible),
                inputMethod,
                tapCount,
                lastTap,
                lastError
            )
        })
    end
end)

Settings:CreateButton({
    Name = "Unload Script",
    Callback = function()
        running = false
        autoTap = false
        connection:Disconnect()
        Rayfield:Destroy()
    end
})

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = VERSION .. " loaded successfully!",
    Duration = 5
})
