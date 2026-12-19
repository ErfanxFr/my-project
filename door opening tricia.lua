-- language: Lua, file: auto_door.lua
-- *Colors-Tab enthält nur den Color Picker, keine Presets*

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/maximchinazesov-beep/dusk_library/main/dist/lib.lua"))()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local API = ReplicatedStorage:WaitForChild("API")
local TOOL_ID = "aec6d1d5-7f62-4db3-bf8a-e316f4dfd2a9"
local TELEPORT_TOOL_ID = "2_7d59240e3e304402882f1df5a8ffc652"

local EquipEvent      = API:WaitForChild("ToolAPI/Equip")
local UseEvent        = API:WaitForChild("ToolAPI/ServerUseTool")
local CreatePlaceable = API:WaitForChild("PlaceableToolAPI/CreatePlaceable")
local PushFurniture   = API:WaitForChild("HousingAPI/PushFurnitureChanges")
local RequestTeleport = API:WaitForChild("ThemedServersAPI/RequestTeleport")

local currentColor = Color3.fromRGB(96, 205, 255)

local function groundCFrame()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local pos = hrp.Position + hrp.CFrame.LookVector * 2 - Vector3.new(0, 3, 0)
    return CFrame.new(pos, pos + hrp.CFrame.LookVector)
end

local function runCycle()
    EquipEvent:InvokeServer(TOOL_ID, {
        use_sound_delay = false,
        equip_as_last  = false,
    })
    task.wait(0.1)

    local cf = groundCFrame()
    if cf then
        CreatePlaceable:InvokeServer(cf)
    else
        warn("[AutoDoor] kein Character/HRP — Place übersprungen")
    end
    task.wait(0.1)

    UseEvent:InvokeServer(TOOL_ID, "START")
    task.wait(0.1)

    UseEvent:InvokeServer(TOOL_ID, "END", nil)
end

local function teleportToTrading()
    UseEvent:InvokeServer(TELEPORT_TOOL_ID, "START")
    task.wait(0.1)
    UseEvent:InvokeServer(TELEPORT_TOOL_ID, "END", nil)
    task.wait(0.1)
    PushFurniture:FireServer({})
    task.wait(0.1)
    RequestTeleport:FireServer("trading", false)
end

local Window

local function applyColor(color)
    currentColor = color

    if Library.SetAccent then
        pcall(function() Library:SetAccent(color) end)
    end
    if Library.SetHighlight then
        pcall(function() Library:SetHighlight(color) end)
    end
    if Library.UpdateAccent then
        pcall(function() Library:UpdateAccent(color) end)
    end

    local gui = Window and (Window.ScreenGui or Window.Gui or Window.UI)
    if not gui then
        local coreGui = game:GetService("CoreGui")
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        for _, container in ipairs({coreGui, playerGui}) do
            if container then
                for _, obj in ipairs(container:GetChildren()) do
                    if obj:IsA("ScreenGui") and (obj.Name:lower():find("dusk") or obj.Name:lower():find("library")) then
                        gui = obj
                        break
                    end
                end
            end
            if gui then break end
        end
    end

    if not gui then
        warn("[Colors] Library-ScreenGui nicht gefunden")
        return
    end

    for _, obj in ipairs(gui:GetDescendants()) do
        if not obj:IsA("GuiObject") then continue end
        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then continue end

        if obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox") then
            pcall(function() obj.TextColor3 = color end)
        end

        if obj:IsA("Frame") or obj:IsA("ScrollingFrame") then
            local bg = obj.BackgroundColor3
            local lum = bg.R * 0.3 + bg.G * 0.59 + bg.B * 0.11
            if lum < 0.25 then
                pcall(function()
                    obj.BackgroundColor3 = Color3.new(
                        math.clamp(color.R * 0.25 + bg.R * 0.75, 0, 1),
                        math.clamp(color.G * 0.25 + bg.G * 0.75, 0, 1),
                        math.clamp(color.B * 0.25 + bg.B * 0.75, 0, 1)
                    )
                end)
            end
        end

        if obj:IsA("UIStroke") then
            pcall(function() obj.Color = color end)
        end
    end
end

Window = Library:CreateWindow({
    Title         = "Tricia",
    AccentTitle   = "Adm",
    Version       = "v1.0",
    LoadingTitle  = "Hello Tricia Babe",
    Size          = UDim2.new(0, 680, 0, 450),
    EnableSearch  = true,
})

local MainTab = Window:CreateTab({
    Name = "Main",
    Icon = "7733960981",
})

MainTab:CreateSection({ Name = "Keep Using it like a Good Girl ahahaha" })

MainTab:CreateToggle({
    Name        = "Door placing in trading Hub",
    Description = "Equips, places and uses a door once per activation",
    Flag        = "AutoFarm",
    Default     = false,
    Callback    = function(state)
        if state then
            task.spawn(runCycle)
        end
        print("Auto Farm state:", state)
    end,
})

MainTab:CreateButton({
    Name        = "Teleport to Trading Hub",
    Description = "Requests a teleport to the trading hub server",
    Callback    = function()
        task.spawn(teleportToTrading)
        print("Teleport button clicked")
    end,
})

-- ============ COLOR TAB ============
local ColorTab = Window:CreateTab({
    Name = "Colors",
    Icon = "🤑",
})

ColorTab:CreateSection({ Name = "UI Color" })

local pickerGui = Instance.new("ScreenGui")
pickerGui.Name = "CustomColorPicker"
pickerGui.ResetOnSpawn = false
local parented = pcall(function()
    pickerGui.Parent = game:GetService("CoreGui")
end)
if not parented then
    pickerGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 280, 0, 160)
panel.Position = UDim2.new(0, 40, 0, 520)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Visible = false
panel.Parent = pickerGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundColor3 = currentColor
title.Text = "  Color Picker"
title.TextColor3 = Color3.fromRGB(0, 0, 0)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.BorderSizePixel = 0
title.Parent = panel

local preview = Instance.new("Frame")
preview.Size = UDim2.new(0, 40, 0, 40)
preview.Position = UDim2.new(0, 230, 0, 40)
preview.BackgroundColor3 = currentColor
preview.BorderSizePixel = 0
preview.Parent = panel

local function makeSlider(label, y, default, setter)
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(0, 40, 0, 20)
    text.Position = UDim2.new(0, 10, 0, y)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = Color3.fromRGB(220, 220, 220)
    text.Font = Enum.Font.Gotham
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.Parent = panel

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 180, 0, 12)
    bar.Position = UDim2.new(0, 55, 0, y + 4)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
    bar.BorderSizePixel = 0
    bar.Parent = panel

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(default / 255, 0, 1, 0)
    fill.BackgroundColor3 = currentColor
    fill.BorderSizePixel = 0
    fill.Parent = bar

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0, 30, 0, 20)
    value.Position = UDim2.new(0, 238, 0, y)
    value.BackgroundTransparency = 1
    value.Text = tostring(default)
    value.TextColor3 = Color3.fromRGB(220, 220, 220)
    value.Font = Enum.Font.Gotham
    value.TextSize = 12
    value.Parent = panel

    local dragging = false

    local function updateFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(rel * 255)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        value.Text = tostring(v)
        setter(v)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
        end
    end)

    bar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)

    return fill
end

local rFill = makeSlider("R", 40, 96, function(v)
    applyColor(Color3.fromRGB(v, currentColor.G * 255, currentColor.B * 255))
    preview.BackgroundColor3 = currentColor
    title.BackgroundColor3 = currentColor
end)

local gFill = makeSlider("G", 70, 205, function(v)
    applyColor(Color3.fromRGB(currentColor.R * 255, v, currentColor.B * 255))
    preview.BackgroundColor3 = currentColor
    title.BackgroundColor3 = currentColor
end)

local bFill = makeSlider("B", 100, 255, function(v)
    applyColor(Color3.fromRGB(currentColor.R * 255, currentColor.G * 255, v))
    preview.BackgroundColor3 = currentColor
    title.BackgroundColor3 = currentColor
end)

ColorTab:CreateButton({
    Name = "Open Color Picker",
    Description = "Öffnet das RGB-Picker-Panel",
    Callback = function()
        panel.Visible = not panel.Visible
    end,
})

-- ============ SETTINGS TAB ============
local CreditsTab = Window:CreateTab({
    Name = "Settings",
    Icon = "7734053495",
})

CreditsTab:CreateCopyLink({
    Name = "developed by erfan",
})

Window:Build()
