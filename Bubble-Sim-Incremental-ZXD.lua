-- BubbleBoss Tracker v1.2.0

local VERSION = "v1.2.0"

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")

local Camera = workspace.CurrentCamera

-- Remotes
local Networker = ReplicatedStorage.Packages.DataService.Networker._remotes

local QuestRemote = Networker.SparkleQuestService.RemoteEvent
local CardRemote = Networker.CardSystem.RemoteEvent

-- Rayfield
local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BubbleBoss Tracker",
    LoadingTitle = "BubbleBoss Tracker",
    LoadingSubtitle = VERSION,
    ConfigurationSaving = {
        Enabled = false
    }
})

-- Tabs
local MainRealm = Window:CreateTab("Main Realm", 4483362458)
local SpaceRealm = Window:CreateTab("Space Realm", 4483362458)
local Setting = Window:CreateTab("Setting", 4483362458)

-- States
local running = true
local autoQuest = false
local autoShoot = false
local autoBuyCard = false

local tapInterval = 0.05
local lastTap = 0
local touchId = 1

-- =========================================
-- BUBBLE DETECTION
-- =========================================

local function getBubble()
    local boss = workspace:FindFirstChild("BubbleBoss")
    if not boss then return nil end

    local bubble = boss:FindFirstChild("Bubble", true)

    if bubble and bubble:IsA("BasePart") then
        return bubble
    end

    return nil
end

-- =========================================
-- AUTO SHOOT
-- =========================================

local function tapScreen(x, y)
    local ok, err = pcall(function()
        VIM:SendTouchEvent(touchId, 0, x, y)
        task.wait(0.05)
        VIM:SendTouchEvent(touchId, 2, x, y)
    end)

    if not ok then
        warn("[Auto Shoot] Input failed:", err)
    end
end

local function getVisualCenter(bubble)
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

                local pos = Camera:WorldToViewportPoint(corner)

                if pos.Z > 0 then
                    count += 1
                    minX = math.min(minX, pos.X)
                    maxX = math.max(maxX, pos.X)
                    minY = math.min(minY, pos.Y)
                    maxY = math.max(maxY, pos.Y)
                end
            end
        end
    end

    if count == 0 then return nil end

    local inset = GuiService:GetGuiInset()

    return (minX + maxX) / 2,
           (minY + maxY) / 2 + inset.Y
end

local shootConnection = RunService.RenderStepped:Connect(function()
    if not running or not autoShoot then return end

    local bubble = getBubble()
    if not bubble then return end

    if os.clock() - lastTap < tapInterval then return end

    local x, y = getVisualCenter(bubble)
    if not x then return end

    lastTap = os.clock()

    task.spawn(tapScreen, x, y)
end)

-- =========================================
-- AUTO QUEST
-- =========================================

local function startQuestLoop()
    task.spawn(function()
        while running and autoQuest do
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

-- =========================================
-- AUTO BUY CARD
-- =========================================

local function startCardLoop()
    task.spawn(function()
        while running and autoBuyCard do
            pcall(function()
                CardRemote:FireServer("PurchaseCard")
            end)

            task.wait(0.1)
        end
    end)
end

-- =========================================
-- MAIN REALM UI
-- =========================================

MainRealm:CreateSection("Quest / Sparkle")

MainRealm:CreateToggle({
    Name = "Auto Start Quest",
    CurrentValue = false,
    Callback = function(value)
        autoQuest = value

        if value then
            startQuestLoop()
        end
    end
})

MainRealm:CreateSection("Ancient Bubble")

MainRealm:CreateToggle({
    Name = "Auto Shoot",
    CurrentValue = false,
    Callback = function(value)
        autoShoot = value
    end
})

-- =========================================
-- SPACE REALM UI
-- =========================================

SpaceRealm:CreateSection("Card System")

SpaceRealm:CreateToggle({
    Name = "Auto Buy Card",
    CurrentValue = false,
    Callback = function(value)
        autoBuyCard = value

        if value then
            startCardLoop()
        end
    end
})

-- =========================================
-- SETTINGS UI
-- =========================================

Setting:CreateSection("Main Realm Settings")

Setting:CreateParagraph({
    Title = "Version",
    Content = VERSION
})

Setting:CreateButton({
    Name = "Unload",
    Callback = function()
        running = false
        autoQuest = false
        autoShoot = false
        autoBuyCard = false

        pcall(function()
            VIM:SendTouchEvent(touchId, 2, 0, 0)
        end)

        shootConnection:Disconnect()
        Rayfield:Destroy()
    end
})

-- =========================================
-- LOAD NOTIFICATION
-- =========================================

Rayfield:Notify({
    Title = "BubbleBoss Tracker",
    Content = VERSION .. " loaded successfully!",
    Duration = 5
})
