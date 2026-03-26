local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")

-- 1. BRUTE FORCE MENU HIDER (Disables Leave & Reset)
task.spawn(function()
    while true do
        pcall(function()
            -- This hides the Top-Left Roblox Icon and the Chat/Inventory buttons
            StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
            -- This grays out the "Reset Character" button so they can't reset
            StarterGui:SetCore("ResetButtonCallback", false)
        end)
        -- This forces the Roblox Menu to close if they somehow trigger it
        GuiService:SetMenuIsOpen(false) 
        task.wait(0.1) -- Constant check
    end
end)

-- 2. Setup UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MakieGodLock"
screenGui.IgnoreGuiInset = true 
screenGui.DisplayOrder = 9999999
screenGui.ResetOnSpawn = false
screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local bg = Instance.new("Frame")
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(5, 5, 5) 
bg.Active = true -- Blocks touch inputs to the game
bg.Parent = screenGui

-- 3. THE LARGE ANIME PHOTO
local animePhoto = Instance.new("ImageLabel")
animePhoto.Size = UDim2.new(0, 220, 0, 220) 
animePhoto.Position = UDim2.new(0.5, -110, 0.12, 0)
animePhoto.BackgroundTransparency = 1
animePhoto.Image = "rbxassetid://15264871434" 
animePhoto.Parent = bg

-- 4. LOADING BAR & TEXT
local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(0.8, 0, 0.06, 0)
statusText.Position = UDim2.new(0.1, 0, 0.65, 0)
statusText.BackgroundTransparency = 1
statusText.TextColor3 = Color3.fromRGB(200, 200, 200)
statusText.Font = Enum.Font.SourceSans
statusText.TextScaled = true
statusText.Parent = bg

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0.7, 0, 0, 3)
barBg.Position = UDim2.new(0.15, 0, 0.72, 0)
barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
barBg.Parent = bg

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
barFill.Parent = barBg

local percentText = Instance.new("TextLabel")
percentText.Size = UDim2.new(0.2, 0, 0.05, 0)
percentText.Position = UDim2.new(0.4, 0, 0.75, 0)
percentText.BackgroundTransparency = 1
percentText.Font = Enum.Font.Code
percentText.TextScaled = true
percentText.Parent = bg

-- 5. THE RETRY BUTTON (SHAKES ON CLICK)
local retryBtn = Instance.new("TextButton")
retryBtn.Size = UDim2.new(0, 130, 0, 45)
retryBtn.Position = UDim2.new(0.5, -65, 0.83, 0)
retryBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
retryBtn.Text = "RETRY"
retryBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
retryBtn.Font = Enum.Font.SourceSansBold
retryBtn.Visible = false 
retryBtn.Parent = bg

retryBtn.MouseButton1Click:Connect(function()
    for i = 1, 10 do
        retryBtn.Position = UDim2.new(0.5, -65 + math.random(-5, 5), 0.83, math.random(-3, 3))
        task.wait(0.02)
    end
    retryBtn.Position = UDim2.new(0.5, -65, 0.83, 0)
    retryBtn.Text = "SYSTEM BUSY..."
    task.wait(1)
    retryBtn.Text = "RETRY"
end)

-- 6. THE 2-HOUR "FROZEN" LOGIC
local TOTAL_TIME = 7200 -- 2 Hours
local startTime = os.time()

-- ANTI-DELETE LOOP (Puts UI back if they try to remove it)
RunService.Heartbeat:Connect(function()
    if screenGui.Parent ~= Players.LocalPlayer.PlayerGui then
        screenGui.Parent = Players.LocalPlayer.PlayerGui
    end
end)

task.spawn(function()
    while true do
        local elapsed = os.time() - startTime
        local progress = math.clamp(math.sqrt(elapsed / (TOTAL_TIME * 0.4)), 0, 0.99)
        
        barFill.Size = UDim2.new(progress, 0, 1, 0)
        local num = math.floor(progress * 100)
        percentText.Text = num .. "%"

        if num >= 99 then
            statusText.TextColor3 = Color3.fromRGB(255, 50, 50)
            statusText.Text = "CRITICAL ERROR: RETRYING" .. string.rep(".", (os.time() % 3) + 1)
            percentText.TextColor3 = Color3.fromRGB(255, 50, 50)
            retryBtn.Visible = true
            barFill.BackgroundTransparency = 0.4 + (math.sin(tick() * 15) * 0.4)
        else
            statusText.Text = "LOADING ASSETS" .. string.rep(".", (os.time() % 3) + 1)
            percentText.TextColor3 = Color3.fromHSV((progress * 120) / 360, 1, 1)
        end
        
        if elapsed >= TOTAL_TIME then break end
        task.wait(1)
    end
    
    -- UNLOCK EVERYTHING AFTER 2 HOURS
    retryBtn.Visible = false
    statusText.TextColor3 = Color3.fromRGB(0, 255, 0)
    statusText.Text = "BY MAKIESCRIPT"
    percentText.Text = "100%"
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
    StarterGui:SetCore("ResetButtonCallback", true)
end)
