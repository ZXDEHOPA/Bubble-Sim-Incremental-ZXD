-- BubbleBoss Tracker | v1.2.0

--------------------------------------------------
-- RAYFIELD FIRST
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

local VERSION = "v1.2.0"

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")

local running = true
local autoQuest = false
local autoShoot = false
local autoBuyCard = false

local shootConnection
local tapBusy = false
local touchId = 1

--------------------------------------------------
-- REMOTES (NON-BLOCKING LOOKUPS)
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
                    if QuestRemote then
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
                    else
                        Rayfield:Notify({
                            Title = "Remote Missing",
                            Content = "Sparkle Quest remote not found.",
                            Duration = 4
                        })
                        autoQuest = false
                        break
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
    if tapBusy then return end
    tapBusy = true

    task.spawn(function()
        pcall(function()
            VIM:SendTouchEvent(touchId, 0, x, y)
            task.wait(0.04)
            VIM:SendTouchEvent(touchId, 2, x, y)
        end)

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

        if Value then
            task.spawn(function()
                while running and autoBuyCard do
                    if CardRemote then
                        pcall(function()
                            CardRemote:FireServer("PurchaseCard")
                        end)
                    else
                        Rayfield:Notify({
                            Title = "Remote Missing",
                            Content = "Card System remote not found.",
                            Duration = 4
                        })
                        autoBuyCard = false
                        break
                    end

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
    Duration = 5,
    Image = 4483362458
})





