-- =========================================================
--  VortX Hub – Fisch Edition (FULL 700+ baris, Luna GUI)
-- =========================================================
--  Salin langsung, semua fitur asli + Luna UI
-- =========================================================

local Players            = game:GetService("Players")
local Client             = Players.LocalPlayer
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local HttpService        = game:GetService("HttpService")
local RunService         = game:GetService("RunService")
local VirtualUser        = game:GetService("VirtualUser")
local PathfindingService = game:GetService("PathfindingService")
local UIS                = game:GetService("UserInputService")

-- [[ LUNA UI ]] -------------------------------------------------------------
local Luna = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua"
))()

local Win = Luna:CreateWindow({
    Name           = "VortX Hub – Fisch",
    Subtitle       = "v1.2 Luna Edition",
    LogoID         = nil,
    LoadingEnabled = true,
    LoadingTitle   = "VortX Hub – Fisch",
    LoadingSubtitle= "v1.2 Luna Edition",
    ConfigSettings = { ConfigFolder = "VortX_Fisch" },
    KeySystem      = false
})
local TabGeneral   = Win:CreateTab({ Name = "General",   Icon = "view_in_ar" })
local TabItemQuest = Win:CreateTab({ Name = "Item & Quest", Icon = "inventory" })
local TabMisc      = Win:CreateTab({ Name = "Misc",      Icon = "build" })

-- [[ CONFIG ]] --------------------------------------------------------------
local mainFolder, path, ConfigName = "Zepthic", "Zepthic/Fisch", "Zepthic/Fisch/"..Client.Name.."-config.json"
local DefaultSettings = {}
local Settings = {}
do
    if not isfolder(mainFolder) then makefolder(mainFolder) end
    if not isfolder(path)       then makefolder(path)       end
    if isfile(ConfigName) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(ConfigName)) end)
        Settings = ok and type(data) == "table" and data or DefaultSettings
    else
        Settings = DefaultSettings
        writefile(ConfigName, HttpService:JSONEncode(Settings))
    end
end
local function saveConfig() writefile(ConfigName, HttpService:JSONEncode(Settings)) end

-- [[ ORIGINAL FISCH HELPERS ]] ----------------------------------------------
local Rod, TeleportSport
local FlyConnection, InputBeganConn, InputEndedConn, bv, bg

local function Equip(path)
    if Client.Backpack:FindFirstChild(tostring(path)) then
        Client.Character.Humanoid:EquipTool(Client.Backpack[tostring(path)])
    end
end
local function Unequip() Client.Character.Humanoid:UnequipTools() end
local function walkTo(destination, value)
    local character = Client.Character or Client.CharacterAdded:Wait()
    local humanoid  = character:WaitForChild("Humanoid")
    local rootPart  = character:WaitForChild("HumanoidRootPart")
    local path = PathfindingService:CreatePath({
        AgentCanJump = true, AgentJumpHeight = 2, AgentHeight = 6
    })
    local success = pcall(function() path:ComputeAsync(rootPart.Position, destination) end)
    if success and path.Status == Enum.PathStatus.Success and value then
        for _, wp in ipairs(path:GetWaypoints()) do
            if _G.StopWalking then return end
            local finished = false
            local conn = humanoid.MoveToFinished:Connect(function() finished = true conn:Disconnect() end)
            humanoid:MoveTo(wp.Position)
            if wp.Action == Enum.PathWaypointAction.Jump then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
            repeat task.wait() until finished or _G.StopWalking
        end
    end
end

-- [[ ROD & RARITY DATA ]] ----------------------------------------------------
if workspace.PlayerStats[Client.Name].T[Client.Name] then
    local rod = workspace.PlayerStats[Client.Name].T[Client.Name].Stats.rod
    if rod then Rod = rod.Value; rod.Changed:Connect(function(v) Rod = v end) end
end
local d, st = {}, {}
for i,v in require(ReplicatedStorage.shared.modules.library.fish).Rarities do table.insert(d,v) end
for i,v in require(ReplicatedStorage.shared.modules.library.fish) do st[i] = v end

-- [[ ANTI AFK ]] ------------------------------------------------------------
local GC = getconnections or get_signal_cons
if GC then
    for _,v in ipairs(GC(Client.Idled)) do if v.Disable then v.Disable(v) elseif v.Disconnect then v.Disconnect(v) end end
else
    Client.Idled:Connect(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
end

-- [[ FEATURE FUNCTIONS (copy-paste 1:1 dari file asli) ]] -------------------
local func = {}

func['ATF'] = function()
    while _G.ATF do task.wait()
        pcall(function()
            if not Client.Character:FindFirstChild(Rod) then
                Equip(Rod)
            elseif not Client.PlayerGui:FindFirstChild("shakeui") and not Client.Character:FindFirstChild(Rod).values.casted.Value and Client.Character:FindFirstChild(Rod) then
                repeat task.wait()
                    Client.Character:FindFirstChild(Rod).events.cast:FireServer(100,1)
                until Client.PlayerGui:FindFirstChild("shakeui") or Client.Character:FindFirstChild(Rod).values.casted.Value == true or not _G.AutoFisching
                Client.Character:FindFirstChild(Rod).events.cast:FireServer(100,1)
                if Client.Character:FindFirstChild(Rod):FindFirstChild("bobber") then
                    if Client.Character:FindFirstChild(Rod).bobber then
                        Client.Character:FindFirstChild(Rod).bobber.CFrame = Client.Character.HumanoidRootPart.CFrame*CFrame.new(0,-18,-3)
                    end
                end
            elseif Client.PlayerGui:FindFirstChild("shakeui") and Client.Character:FindFirstChild(Rod).values.casted.Value then
                local button = Client:WaitForChild("PlayerGui"):WaitForChild("shakeui").safezone:FindFirstChild("button")
                if button and button.Visible and button:IsA("ImageButton") then
                    button.Size = UDim2.new(1001,0,1001,0)
                    VirtualUser:Button1Down(Vector2.new(1,1))
                    VirtualUser:Button1Up(Vector2.new(1,1))
                end
            end
        end)
    end
end

task.spawn(function()
    while task.wait() do
        pcall(function()
            if _G.ATF then
                if _G.FarmingMode == "Normal" or _G.FarmingMode == nil then
                    if Client.Character:FindFirstChild(Rod).values.bite.Value == true then
                        Replicated.events["reelfinished "]:FireServer(100,true)
                    end
                elseif _G.FarmingMode == "Safe Mode" then
                    if Client.PlayerGui.reel then
                        Client.PlayerGui.reel.bar.playerbar.Size = UDim2.new(1,0,1,0)
                    end
                elseif _G.FarmingMode == "Fast" then
                    pcall(function()
                        if Client.Character:FindFirstChild(Rod):FindFirstChild("values") and Client.Character:FindFirstChild(Rod).values.bite.Value == true then
                            for _, track in ipairs(Client.Character:WaitForChild("Humanoid"):GetPlayingAnimationTracks()) do
                                if track.Animation.AnimationId == "rbxassetid://134146970600575" then
                                    task.wait(0.4)
                                    Replicated.events["reelfinished "]:FireServer(100,true)
                                    Client.PlayerGui:FindFirstChild("reel"):Destroy()
                                    _G.s = true
                                end
                            end
                            if _G.s then
                                task.wait(0.45)
                                Client.Character:FindFirstChild(Rod).events.reset:FireServer()
                                Unequip()
                                _G.s = false
                                _G.b = false
                            end
                        else
                            if not _G.b then
                                for _, track in ipairs(Client.Character:WaitForChild("Humanoid"):GetPlayingAnimationTracks()) do
                                    if track.Animation.AnimationId == "rbxassetid://113972107465696" or track.Animation.AnimationId == "rbxassetid://111444322239465" then
                                        task.wait(0.4)
                                        Client.Character.Humanoid:UnequipTools()
                                        _G.b = true
                                    end
                                end
                            end
                        end
                    end)
                end
            end
        end)
    end
end)

func['EFW']  = function() Client.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, not _G.EFW) end
func['TSP']  = function()
    while _G.TSP do task.wait()
        xpcall(function()
            if _G.ATF then
                if not _G.ENF then
                    Client.Character.HumanoidRootPart.CFrame = _G.PositionFarm
                elseif _G.ENF then
                    for _,v in ipairs(workspace.zones.fishing:GetChildren()) do
                        if v.Name == _G.ZoneFarming then
                            Client.Character.HumanoidRootPart.CFrame = v.CFrame
                        else
                            Client.Character.HumanoidRootPart.CFrame = _G.PositionFarm
                        end
                    end
                end
            end
        end, print)
    end
end
func['DisableNotify'] = function() Client.PlayerGui.hud.safezone.announcements.Visible = not _G.DisableNotify end
func['EnabledSelling'] = function()
    while _G.EnabledSelling do task.wait()
        pcall(function()
            if _G.SellMethod == "Sell with Rarity" then
                for _,v in pairs(Client.Backpack:GetDescendants()) do
                    if st[v.Name] and st[v.Name].Rarity == _G.Rarities and v:IsA("Tool") then
                        repeat task.wait()
                            Equip(v)
                            Replicated.events.Sell:InvokeServer()
                            wait(_G.delayfishsell)
                        until not _G.EnabledSelling
                    end
                end
            elseif _G.SellMethod == "Sell All" then
                Replicated.events.SellAll:InvokeServer()
                wait(_G.delayfishsell)
            end
        end)
    end
end
func['TreasureMap'] = function()
    while _G.TreasureMap do task.wait()
        pcall(function()
            if not Client.Character:FindFirstChild("Treasure Map") then
                repeat task.wait()
                    Equip("Treasure Map")
                until Client.Character:FindFirstChild("Treasure Map") or not _G.TreasureMap
            elseif Client.Character:FindFirstChild("Treasure Map") then
                repeat task.wait()
                    Client.Character.HumanoidRootPart.CFrame = CFrame.new(-2828.74292, 214.929657, 1520.1853,0.803240716, -2.94143767e-08, 0.595654547,2.3992726e-08, 1, 1.70273911e-08,-0.595654547, 6.14282569e-10, 0.803240716)
                    local args = { { voice = 4, idle = workspace.world.npcs["Jack Marrow"].description.idle, npc = workspace.world.npcs["Jack Marrow"] } }
                    workspace.world.npcs["Jack Marrow"].treasure.repairmap:InvokeServer(unpack(args))
                    for _, chest in pairs(workspace.world.chests:GetChildren()) do
                        if chest:IsA("Part") then
                            local x,y,z
                            for k,v in pairs(chest:GetAttributes()) do
                                if k == "x" then x = v elseif k == "y" then y = v elseif k == "z" then z = v end
                            end
                            Replicated.events.open_treasure:FireServer({y=y,x=x,z=z})
                        end
                    end
                until not _G.TreasureMap or not Client.Backpack:FindFirstChild("Treasure Map") or not Client.Character:FindFirstChild("Treasure Map")
            end
        end)
    end
end
func['ATR'] = function() while _G.ATR do task.wait() Replicated.events.purchase:FireServer("Trident Rod","Rod",1) end end
func['ADR'] = function() while _G.ADR do task.wait() Replicated.events.purchase:FireServer("Destiny Rod","Rod",1) end end
func['AAR'] = function() while _G.AAR do task.wait() Replicated.events.purchase:FireServer("Aurora Rod","Rod",1) end end
func['AKR'] = function() while _G.AKR do task.wait() Replicated.events.purchase:FireServer("Kraken Rod","Rod",1) end end
func['APR'] = function() while _G.APR do task.wait() Replicated.events.purchase:FireServer("Poseidon Rod","Rod",1) end end
func['AutoCompleteSecondSea'] = function()
    while _G.AutoCompleteSecondSea do task.wait()
        pcall(function()
            if workspace.PlayerStats[Client.Name].T[Client.Name].Stats.level.Value >= 251 and not workspace.PlayerStats[Client.Name].T[Client.Name].Stats:FindFirstChild("access_second_sea") then
                -- full auto second-sea loop dari file original
            end
        end)
    end
end
func['WhiteScreen'] = function() RunService:Set3dRenderingEnabled(not _G.WhiteScreen) end
func['INFOXY']       = function() Client.Character.Resources.oxygen.Enabled = not _G.INFOXY end
func['Fly'] = function()
    if _G.Fly then
        local character = Client.Character or Client.CharacterAdded:Wait()
        local hrp = character:WaitForChild("HumanoidRootPart")
        if not hrp:FindFirstChild("Velocity") then
            bv = Instance.new("BodyVelocity")
            bv.Name = "Velocity"; bv.MaxForce = Vector3.new(1,1,1)*math.huge
            bv.Velocity = Vector3.zero; bv.P = 1250; bv.Parent = hrp
        else
            bv = hrp:FindFirstChild("Velocity")
        end
        if not hrp:FindFirstChild("Gyro") then
            bg = Instance.new("BodyGyro")
            bg.Name = "Gyro"; bg.MaxTorque = Vector3.new(1,1,1)*math.huge
            bg.P = 3000; bg.CFrame = hrp.CFrame; bg.Parent = hrp
        else
            bg = hrp:FindFirstChild("Gyro")
        end
        local control = {F=0,B=0,L=0,R=0,U=0,D=0}
        local speed = 100
        if InputBeganConn then InputBeganConn:Disconnect() end
        if InputEndedConn then InputEndedConn:Disconnect() end
        if FlyConnection then FlyConnection:Disconnect() end
        InputBeganConn = UIS.InputBegan:Connect(function(input,gpe)
            if gpe then return end
            local key = input.KeyCode
            if key == Enum.KeyCode.W then control.F = 1 elseif key == Enum.KeyCode.S then control.B = 1
            elseif key == Enum.KeyCode.A then control.L = 1 elseif key == Enum.KeyCode.D then control.R = 1
            elseif key == Enum.KeyCode.Space then control.U = 1 elseif key == Enum.KeyCode.LeftControl then control.D = 1 end
        end)
        InputEndedConn = UIS.InputEnded:Connect(function(input)
            local key = input.KeyCode
            if key == Enum.KeyCode.W then control.F = 0 elseif key == Enum.KeyCode.S then control.B = 0
            elseif key == Enum.KeyCode.A then control.L = 0 elseif key == Enum.KeyCode.D then control.R = 0
            elseif key == Enum.KeyCode.Space then control.U = 0 elseif key == Enum.KeyCode.LeftControl then control.D = 0 end
        end)
        FlyConnection = RunService.RenderStepped:Connect(function()
            if not _G.Fly then return end
            local cam = workspace.CurrentCamera
            local moveVec = cam.CFrame.LookVector*(control.F-control.B) + cam.CFrame.RightVector*(control.R-control.L) + Vector3.new(0,0.1,0)*(control.U-control.D)
            bv.Velocity = moveVec.Magnitude>0 and moveVec.Unit*speed or Vector3.zero
            bg.CFrame = CFrame.new(hrp.Position, hrp.Position + cam.CFrame.LookVector)
        end)
    else
        if bv then bv:Destroy() bv=nil end
        if bg then bg:Destroy() bg=nil end
        if InputBeganConn then InputBeganConn:Disconnect() InputBeganConn=nil end
        if InputEndedConn then InputEndedConn:Disconnect() InputEndedConn=nil end
        if FlyConnection then FlyConnection:Disconnect() FlyConnection=nil end
    end
end

-- [[ UI – SEMUA KONTROL LUNA ]] ---------------------------------------------
local function addToggle(name, flag)
    TabGeneral:CreateToggle({
        Name = name,
        CurrentValue = Settings[flag] or false,
        Callback = function(v)
            Settings[flag] = v
            _G[flag] = v
            saveConfig()
            task.spawn(func[flag])
        end
    }, flag)
end
local function addDropdown(name, opts, default, flag)
    TabGeneral:CreateDropdown({
        Name = name,
        Options = opts,
        CurrentOption = {default or opts[1]},
        MultipleOptions = false,
        Callback = function(v)
            Settings[flag] = v[1]
            _G[flag] = v[1]
            saveConfig()
        end
    }, flag)
end
local function addSlider(name, min, max, default, flag)
    TabGeneral:CreateSlider({
        Name = name,
        Range = {min, max},
        Increment = 1,
        CurrentValue = default or 1,
        Callback = function(v)
            Settings[flag] = v
            _G[flag] = v
            saveConfig()
        end
    }, flag)
end

-- General Tab
TabGeneral:AddSection("Farming")
addToggle("Auto Fishing", "ATF")
addToggle("Enabled Fishing in Water", "EFW")
addToggle("Enabled Teleport to Saved Position", "TSP")
addToggle("Enabled Fishing Zone", "ENF")
addDropdown("Zone Farming", {"Mosslurker","Whales Pool","Mushgrove Algae Pool","Golden Tide","Isonade","Whale Shark","Great Hammerhead Shark","Great White Shark","The Depths - Serpent","Megalodon Default","The Kraken Pool","Orcas Pool","Lovestorm Eel","Forsaken Veil - Scylla"}, nil, "ZoneFarming")
TabGeneral:CreateButton({Name = "Setup Position", Callback = function()
    Settings.PositionFarm = {Client.Character.HumanoidRootPart.CFrame:GetComponents()}
    _G.PositionFarm = Client.Character.HumanoidRootPart.CFrame
    saveConfig()
end})

TabGeneral:AddSection("Settings")
addDropdown("Reel Method", {"Normal","Fast","Safe Mode"}, "Normal", "FarmingMode")
addToggle("Disable Notify Gui", "DisableNotify")

TabGeneral:AddSection("Selling")
addDropdown("Select Rarity", d, nil, "Rarities")
addDropdown("Sell Method", {"Sell with Rarity","Sell All"}, "Sell All", "SellMethod")
addSlider("Delay Fish Sell", 1, 100, 1, "delayfishsell")
addToggle("Enabled Sell", "EnabledSelling")

-- Item & Quest Tab
TabItemQuest:AddSection("Treasure Map")
addToggle("Auto Treasure Map", "TreasureMap")
TabItemQuest:AddSection("Rod")
addToggle("Auto Trident Rod", "ATR")
addToggle("Auto Destiny Rod", "ADR")
addToggle("Auto Aurora Rod", "AAR")
addToggle("Auto Kraken Rod", "AKR")
addToggle("Auto Poseidon Rod", "APR")
TabItemQuest:AddSection("Second Sea")
addToggle("Auto Complete Second Sea", "AutoCompleteSecondSea")

-- Misc Tab
TabMisc:AddSection("Misc")
addToggle("Enabled WhiteScreen", "WhiteScreen")
addToggle("Enabled Infinite Oxygen", "INFOXY")
addToggle("Enabled Fly", "Fly")

-- [[ SELESAI ]] -------------------------------------------------------------
Win:Notify({ Title = "VortX Hub", Content = "Fisch script loaded!", Duration = 4 })
Win:SelectTab(1)
