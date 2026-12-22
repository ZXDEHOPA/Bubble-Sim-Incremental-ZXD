-- BubbleBoss Tracker v1.6.4
-- Hitbox Snapshot Diagnostic

local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "Snapshot Test",
    LoadingSubtitle = "v1.6.4",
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

local latest = nil
local snapshot = "No snapshot captured"

local diagnostic = Main:CreateParagraph({
    Title = "Live Measurements",
    Content = "Searching..."
})

local saved = Main:CreateParagraph({
    Title = "Captured Snapshot",
    Content = snapshot
})

Main:CreateButton({
    Name = "Capture Snapshot",
    Callback = function()
        if not latest then return end

        snapshot = string.format(
            "Distance: %.1f studs\nProjected Width: %.1f px\nProjected Height: %.1f px\nCenter X: %.1f\nCenter Y: %.1f\nPart Size: %.2f x %.2f x %.2f",
            latest.distance,
            latest.width,
            latest.height,
            latest.x,
            latest.y,
            latest.sx,
            latest.sy,
            latest.sz
        )

        saved:Set({
            Title = "Captured Snapshot",
            Content = snapshot
        })
    end
})

local running = true

local connection = RunService.RenderStepped:Connect(function()
    if not running then return end

    local bubble = getBubble()

    if not bubble then
        latest = nil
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

    local center = Camera:WorldToViewportPoint(bubble.Position)
    local distance = (Camera.CFrame.Position - bubble.Position).Magnitude

    latest = {
        distance = distance,
        width = count > 0 and maxX - minX or 0,
        height = count > 0 and maxY - minY or 0,
        x = center.X,
        y = center.Y,
        sx = bubble.Size.X,
        sy = bubble.Size.Y,
        sz = bubble.Size.Z
    }

    diagnostic:Set({
        Title = "Live Measurements",
        Content = string.format(
            "Distance: %.1f studs\nProjected Width: %.1f px\nProjected Height: %.1f px\nCenter: %.1f, %.1f\nVisible Corners: %d/8",
            latest.distance,
            latest.width,
            latest.height,
            latest.x,
            latest.y,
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
    Content = "v1.6.4 loaded!",
    Duration = 5
})
