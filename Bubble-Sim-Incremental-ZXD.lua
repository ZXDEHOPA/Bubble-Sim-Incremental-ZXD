-- BubbleBoss Tracker v1.6.3
-- Hitbox Diagnostic

local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Hitbox Test",
    LoadingSubtitle = "v1.6.3",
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
    Title = "Hitbox Measurements",
    Content = "Searching..."
})

local running = true
local connection

connection = RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if not bubble then
        diagnostic:Set({
            Title = "Hitbox Measurements",
            Content = "Bubble not found"
        })
        return
    end

    local cf = bubble.CFrame
    local half = bubble.Size / 2
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge

    local visibleCorners = 0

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
                    visibleCorners += 1
                    minX = math.min(minX, p.X)
                    maxX = math.max(maxX, p.X)
                    minY = math.min(minY, p.Y)
                    maxY = math.max(maxY, p.Y)
                end
            end
        end
    end

    local center = Camera:WorldToViewportPoint(bubble.Position)
    local width, height = 0, 0

    if visibleCorners > 0 then
        width = maxX - minX
        height = maxY - minY
    end

    local distance = (Camera.CFrame.Position - bubble.Position).Magnitude

    diagnostic:Set({
        Title = "Hitbox Measurements",
        Content = string.format(
            "Distance: %.1f studs\nPart Size: %.2f x %.2f x %.2f\nScreen Center X: %.1f\nScreen Center Y: %.1f\nProjected Width: %.1f px\nProjected Height: %.1f px\nVisible Corners: %d/8",
            distance,
            bubble.Size.X,
            bubble.Size.Y,
            bubble.Size.Z,
            center.X,
            center.Y,
            width,
            height,
            visibleCorners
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
    Content = "v1.6.3 loaded!",
    Duration = 5
})
