-- BubbleBoss Tracker v1.6.2
-- Coordinate Diagnostic

local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Coordinate Test",
    LoadingSubtitle = "v1.6.2",
    ConfigurationSaving = {Enabled = false}
})

local Main = Window:CreateTab("Main", 4483362458)

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")
    return boss and boss:FindFirstChild("Bubble", true)
end

local diagnostic = Main:CreateParagraph({
    Title = "Coordinate Comparison",
    Content = "Searching..."
})

local running = true
local connection

connection = RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if not bubble or not bubble:IsA("BasePart") then
        diagnostic:Set({
            Title = "Coordinate Comparison",
            Content = "Bubble not found"
        })
        return
    end

    local viewport, visible =
        Camera:WorldToViewportPoint(bubble.Position)

    local screen = Camera:WorldToScreenPoint(bubble.Position)
    local inset = game:GetService("GuiService"):GetGuiInset()

    diagnostic:Set({
        Title = "Coordinate Comparison",
        Content = string.format(
            "Visible: %s\nViewport X: %.2f\nViewport Y: %.2f\nScreen X: %.2f\nScreen Y: %.2f\nDifference X: %.2f\nDifference Y: %.2f\nTop Inset Y: %.2f",
            tostring(visible),
            viewport.X,
            viewport.Y,
            screen.X,
            screen.Y,
            screen.X - viewport.X,
            screen.Y - viewport.Y,
            inset.Y
        )
    })
end)

Main:CreateButton({
    Name = "Unload",
    Callback = function()
        running = false
        connection:Disconnect()
        Rayfield:Destroy()
    end
})

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = "v1.6.2 loaded!",
    Duration = 5
})
