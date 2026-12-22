-- BubbleBoss Tracker v1.6.5
-- Visual Center Diagnostic

local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local GuiService = game:GetService("GuiService")

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Visual Center Test",
    LoadingSubtitle = "v1.6.5",
    ConfigurationSaving = {Enabled = false}
})

local Main = Window:CreateTab("Main", 4483362458)

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")
    local bubble = boss and boss:FindFirstChild("Bubble", true)

    if bubble and bubble:IsA("BasePart") then
        return bubble
    end
end

local diagnostic = Main:CreateParagraph({
    Title = "Visual Center",
    Content = "Searching..."
})

local running = true

local connection = RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if not bubble then
        diagnostic:Set({
            Title = "Visual Center",
            Content = "Bubble not found"
        })
        return
    end

    local cf = bubble.CFrame
    local half = bubble.Size / 2

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local count = 0

    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local corner = cf:PointToWorldSpace(Vector3.new(
                    half.X * x,
                    half.Y * y,
                    half.Z * z
                ))

                local p = Camera:WorldToViewportPoint(corner)

                if p.Z > 0 then
                    count += 1
                    minX = math.min(minX, p.X)
                    maxX = math.max(maxX, p.X)
                    minY = math.min(minY, p.Y)
                    maxY = math.max(maxY, p.Y)
                end
            end
        end
    end

    if count == 0 then
        diagnostic:Set({
            Title = "Visual Center",
            Content = "Bubble behind camera"
        })
        return
    end

    local centerX = (minX + maxX) / 2
    local centerY = (minY + maxY) / 2

    local inset = GuiService:GetGuiInset()
    local tapX = centerX
    local tapY = centerY + inset.Y

    diagnostic:Set({
        Title = "Visual Center",
        Content = string.format(
            "Projected Bounds:\nLeft: %.1f\nRight: %.1f\nTop: %.1f\nBottom: %.1f\n\nVisual Center:\nX: %.1f\nY: %.1f\n\nCorrected Tap Position:\nX: %.1f\nY: %.1f\n\nViewport Inset: %.1f\nVisible Corners: %d/8",
            minX, maxX, minY, maxY,
            centerX, centerY,
            tapX, tapY,
            inset.Y,
            count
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
    Content = "v1.6.5 loaded!",
    Duration = 5
})
