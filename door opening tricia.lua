-- language: Lua, file: auto_door.lua
-- *Door-Toggle (einmaliger Zyklus) + Teleport-Button*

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

local Window = Library:CreateWindow({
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

local CreditsTab = Window:CreateTab({
    Name = "Settings",
    Icon = "7734053495",
})

CreditsTab:CreateCopyLink({
    Name = "developed by erfan",
})

Window:Build()
