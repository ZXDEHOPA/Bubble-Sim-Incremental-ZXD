
--[[
    BubbleBoss Tracker
    Version: 1.2.0
]]

local VERSION = "v1.2.0"

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")

-- Player
local Player = Players.LocalPlayer

-- Remotes
local Networker = ReplicatedStorage
    :WaitForChild("Packages")
    :WaitForChild("DataService")
    :WaitForChild("Networker")
    :WaitForChild("_remotes")

local QuestRemote = Networker
    :WaitForChild("SparkleQuestService")
    :WaitForChild("RemoteEvent")

local CardRemote = Networker
    :WaitForChild("CardSystem")
    :WaitForChild("RemoteEvent")

-- States
local running = true
local autoQuest = false
local autoShoot = false
local autoBuyCard = false

local touchId = 1
local tapBusy = false
local shootConnection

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

    Discord = {
        Enabled = false
    },

    KeySystem = false
})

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
                    -- Start quest
                    pcall(function()
                        QuestRemote:FireServer("StartQuest")
                    end)

                    task.wait(0.1)

                    -- Submit quest 15 times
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

local function getBubbleScreenPosition()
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
-- AUTO SHOOT
--------------------------------------------------

local function tapScreen(x, y)
    if tapBusy then
        return
    end

    tapBusy = true

    task.spawn(function()
        local success = pcall(function()
            VirtualInputManager:SendTouchEvent(
                touchId, 0, x, y
            )

            task.wait(0.04)

            VirtualInputManager:SendTouchEvent(
                touchId, 2, x, y
            )
        end)

        -- Attempt release if the input sequence failed
        if not success then
            pcall(function()
                VirtualInputManager:SendTouchEvent(
                    touchId, 2, x, y
                )
            end)
        end

        tapBusy = false
    end)
end

local function startAutoShoot()
    if shootConnection then
        shootConnection:Disconnect()
    end

    local lastTap = 0

    shootConnection = RunService.RenderStepped:Connect(function()
        if not running or not autoShoot then
            return
        end

        if os.clock() - lastTap < 0.05 then
            return
        end

        local x, y = getBubbleScreenPosition()

        if x and y then
            lastTap = os.clock()
            tapScreen(x, y)
        end
    end)
end

MainTab:CreateToggle({
    Name = "Auto Shoot",
    CurrentValue = false,
    Flag = "AutoShoot",

    Callback = function(Value)
        autoShoot = Value

        if Value then
            startAutoShoot()
        else
            if shootConnection then
                shootConnection:Disconnect()
                shootConnection = nil
            end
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

        if Value then
            task.spawn(function()
                while running and autoBuyCard do
                    pcall(function()
                        CardRemote:FireServer("PurchaseCard")
                    end)

                    task.wait(0.1)
                end
            end)
        end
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
        autoShoot = false
        autoBuyCard = false

        if shootConnection then
            shootConnection:Disconnect()
            shootConnection = nil
        end

        pcall(function()
            VirtualInputManager:SendTouchEvent(
                touchId, 2, 0, 0
            )
        end)

        Rayfield:Destroy()
    end
})

--------------------------------------------------
-- LOAD NOTIFICATION
--------------------------------------------------

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = "Loaded successfully! " .. VERSION,
    Duration = 5,
    Image = 4483362458
})
