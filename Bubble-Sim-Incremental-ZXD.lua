
-- BubbleBoss Tracker | v1.2.2

local VERSION = "v1.2.2"

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- STATES
local running = true
local autoQuest = false
local autoTap = false
local autoBuyCard = false

local shootConnection
local tapBusy = false
local touchId = 1

--------------------------------------------------
-- RAYFIELD
--------------------------------------------------

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "BubbleBoss Tracker",
    LoadingSubtitle = VERSION,

    ConfigurationSaving = {
        Enabled = false
    },

    Discord = { Enabled = false },
    KeySystem = false
})

--------------------------------------------------
-- REMOTES
--------------------------------------------------

local Networker

pcall(function()
    Networker = ReplicatedStorage
        :WaitForChild("Packages", 10)
        :WaitForChild("DataService", 10)
        :WaitForChild("Networker", 10)
        :WaitForChild("_remotes", 10)
end)

local QuestRemote
local CardRemote

if Networker then
    pcall(function()
        QuestRemote = Networker
            :WaitForChild("SparkleQuestService", 10)
            :WaitForChild("RemoteEvent", 10)

        CardRemote = Networker
            :WaitForChild("CardSystem", 10)
            :WaitForChild("RemoteEvent", 10)
    end)
end

--------------------------------------------------
-- BUBBLE DETECTION
--------------------------------------------------

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")

    if not boss then
        return nil
    end

    local bubble = boss:FindFirstChild("Bubble", true)

    if bubble and bubble:IsA("BasePart") then
        return bubble
    end

    return nil
end

--------------------------------------------------
-- BUBBLE SCREEN POSITION
--------------------------------------------------

local function getBubblePosition()
    local camera = workspace.CurrentCamera
    local bubble = getBubble()

    if not camera or not bubble then
        return nil
    end

    local cf = bubble.CFrame
    local size = bubble.Size

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local visible = false

    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local corner = cf:PointToWorldSpace(
                    Vector3.new(
                        size.X * x / 2,
                        size.Y * y / 2,
                        size.Z * z / 2
                    )
                )

                local screen, onScreen =
                    camera:WorldToViewportPoint(corner)

                if onScreen then
                    visible = true

                    minX = math.min(minX, screen.X)
                    maxX = math.max(maxX, screen.X)

                    minY = math.min(minY, screen.Y)
                    maxY = math.max(maxY, screen.Y)
                end
            end
        end
    end

    if not visible then
        return nil
    end

    local inset = GuiService:GetGuiInset()

    return (minX + maxX) / 2,
        (minY + maxY) / 2 + inset.Y
end

--------------------------------------------------
-- AUTO TAP
--------------------------------------------------

local function tapScreen(x, y)
    if tapBusy then
        return
    end

    tapBusy = true

    task.spawn(function()
        local success = pcall(function()
            VIM:SendTouchEvent(touchId, 0, x, y)
            task.wait(0.04)
            VIM:SendTouchEvent(touchId, 2, x, y)
        end)

        if not success then
            pcall(function()
                VIM:SendTouchEvent(touchId, 2, x, y)
            end)
        end

        tapBusy = false
    end)
end

local function startAutoTap()
    if shootConnection then
        shootConnection:Disconnect()
    end

    local camera = workspace.CurrentCamera
    local viewport = camera.ViewportSize

    -- Top-right corner
    local x = viewport.X - 10
    local y = 10

    shootConnection = RunService.Heartbeat:Connect(function()
        if not running or not autoTap or tapBusy then
            return
        end

        tapBusy = true

        task.spawn(function()
            pcall(function()
                VIM:SendTouchEvent(touchId, 0, x, y)
                task.wait(1)
                VIM:SendTouchEvent(touchId, 2, x, y)
            end)

            tapBusy = false
        end)
    end)
end

--------------------------------------------------
-- MAIN REALM
--------------------------------------------------

local MainTab = Window:CreateTab("Main Realm", 4483362458)

MainTab:CreateSection("Quest / Sparkle")

MainTab:CreateToggle({
    Name = "Auto Start Quest",
    CurrentValue = false,
    Flag = "AutoStartQuest",

    Callback = function(Value)
        autoQuest = Value

        if Value then
            task.spawn(function()
                while running and autoQuest do
                    if not QuestRemote then
                        autoQuest = false
                        break
                    end

                    pcall(function()
                        QuestRemote:FireServer("StartQuest")
                    end)

                    task.wait(0.1)

                    for i = 1, 15 do
                        if not running or not autoQuest then
                            break
                        end

                        pcall(function()
                            QuestRemote:FireServer("SubmitQuest")
                        end)

                        task.wait(0.05)
                    end

                    task.wait(0.1)
                end
            end)
        end
    end
})

MainTab:CreateSection("Ancient Bubble")

MainTab:CreateToggle({
    Name = "Auto Tap",
    CurrentValue = false,
    Flag = "AutoTap",

    Callback = function(Value)
        autoTap = Value

        if Value then
            startAutoTap()
        elseif shootConnection then
            shootConnection:Disconnect()
            shootConnection = nil
        end
    end
})

--------------------------------------------------
-- SPACE REALM
--------------------------------------------------

local SpaceTab = Window:CreateTab("Space Realm", 4483362458)

SpaceTab:CreateSection("Card System")

SpaceTab:CreateToggle({
    Name = "Auto Buy Card",
    CurrentValue = false,
    Flag = "AutoBuyCard",

    Callback = function(Value)
        autoBuyCard = Value

        if not Value then
            return
        end

        task.spawn(function()
            while running and autoBuyCard do
                local success, err = pcall(function()
                    local Event = ReplicatedStorage
                        .Packages
                        .DataService
                        .Networker
                        ._remotes
                        .CardSystem
                        .RemoteEvent

                    Event:FireServer("PurchaseCard")
                end)

                if not success then
                    warn("[Auto Card Error]:", err)
                end

                task.wait(0.1)
            end
        end)
    end
})


--------------------------------------------------
-- SETTINGS
--------------------------------------------------

local SettingsTab = Window:CreateTab("Setting", 4483362458)

SettingsTab:CreateSection("Main Realm Settings")

SettingsTab:CreateParagraph({
    Title = "Version",
    Content = VERSION
})

SettingsTab:CreateButton({
    Name = "Unload",
    Callback = function()
        running = false

        autoQuest = false
        autoTap = false
        autoBuyCard = false

        if shootConnection then
            shootConnection:Disconnect()
            shootConnection = nil
        end

        pcall(function()
            VIM:SendTouchEvent(touchId, 2, 0, 0)
        end)

        Rayfield:Destroy()
    end
})

--------------------------------------------------
-- NOTIFICATION
--------------------------------------------------

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = "Loaded successfully! " .. VERSION,
    Duration = 5
})
