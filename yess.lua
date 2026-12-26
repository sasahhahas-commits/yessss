-- [[ SERVICES ]] --
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

-- [[ THEME CONFIG & OBJECT REGISTRY ]] --
local Theme = {
    MainBg = Color3.fromRGB(20, 20, 20),
    ContentBg = Color3.fromRGB(25, 25, 25),
    BorderBlue = Color3.fromRGB(0, 140, 255),
    TabActive = Color3.fromRGB(35, 35, 35),
    TabInactive = Color3.fromRGB(20, 20, 20),
    TextColor = Color3.fromRGB(230, 230, 230),
    OutlineColor = Color3.fromRGB(45, 45, 45),
    TextDim = Color3.fromRGB(140, 140, 140),
    Font = Enum.Font.Code
}

local ColorObjects = {
    MainBg = {},
    ContentBg = {},
    BorderBlue = {},
    TextColor = {},
    OutlineColor = {}
}

local currentPresetName = "Default"

local function updateThemeColor(themeKey, newColor)
    Theme[themeKey] = newColor
    for _, obj in ipairs(ColorObjects[themeKey]) do
        if obj and obj.Parent then
            if themeKey == "MainBg" or themeKey == "ContentBg" then
                obj.BackgroundColor3 = newColor
            elseif themeKey == "BorderBlue" or themeKey == "OutlineColor" then
                if obj:IsA("UIStroke") then
                    obj.Color = newColor
                else
                    obj.BackgroundColor3 = newColor
                end
            elseif themeKey == "TextColor" then
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    obj.TextColor3 = newColor
                end
            end
        end
    end
end

local Presets = {
    ["Default"] = {
        MainBg = Color3.fromRGB(20, 20, 20),
        ContentBg = Color3.fromRGB(25, 25, 25),
        BorderBlue = Color3.fromRGB(0, 140, 255),
        OutlineColor = Color3.fromRGB(45, 45, 45),
        TextColor = Color3.fromRGB(230, 230, 230)
    },
    ["Vampire Red"] = {
        MainBg = Color3.fromRGB(15, 10, 10),
        ContentBg = Color3.fromRGB(22, 15, 15),
        BorderBlue = Color3.fromRGB(200, 0, 0),
        OutlineColor = Color3.fromRGB(55, 30, 30),
        TextColor = Color3.fromRGB(240, 220, 220)
    },
    ["Neon Midnight"] = {
        MainBg = Color3.fromRGB(15, 10, 25),
        ContentBg = Color3.fromRGB(20, 15, 35),
        BorderBlue = Color3.fromRGB(0, 255, 200),
        OutlineColor = Color3.fromRGB(70, 30, 100),
        TextColor = Color3.fromRGB(220, 240, 255)
    },
    ["Sakura Pastel"] = {
        MainBg = Color3.fromRGB(255, 240, 245),
        ContentBg = Color3.fromRGB(255, 225, 235),
        BorderBlue = Color3.fromRGB(255, 105, 180),
        OutlineColor = Color3.fromRGB(230, 180, 200),
        TextColor = Color3.fromRGB(80, 50, 60)
    }
}

local function applyPreset(name)
    local p = Presets[name]
    if not p then return end
    currentPresetName = name
    for k, color in pairs(p) do
        updateThemeColor(k, color)
    end
end

local CONFIG_FILE = "grey_shader_config.json"

local function saveDefaultTheme()
    local success, err = pcall(function()
        if writefile then
            local data = { DefaultTheme = currentPresetName }
            writefile(CONFIG_FILE, HttpService:JSONEncode(data))
        else
            warn("[GREYSHADER] Executor 'writefile' desteklemiyor.")
        end
    end)
    if not success then warn("[GREYSHADER] Kaydetme hatası:", err) end
end

local function loadDefaultTheme()
    pcall(function()
        if readfile and isfile and isfile(CONFIG_FILE) then
            local rawData = readfile(CONFIG_FILE)
            local data = HttpService:JSONDecode(rawData)
            if data and data.DefaultTheme and Presets[data.DefaultTheme] then
                task.spawn(function()
                    task.wait(0.1)
                    applyPreset(data.DefaultTheme)
                    if _G.UpdateDropdownText then _G.UpdateDropdownText(data.DefaultTheme) end
                end)
            end
        end
    end)
end

------------------------------------------------
-- VARIABLES & DATA STATE
------------------------------------------------
local isUnloaded = false
local strafeEnabled = false
local resetEnabled = false
local autoTP = false
local pressingE = false
local autoReloadEnabled = false 
local autoWalkEnabled = false
local adminCheckEnabled = false
local autoClaimAllowanceEnabled = false 
local adminConnection = nil
local uiVisible = true
local locations = {}
local selectedLocation = nil
local coordCount = 0
local lastHealth = 100
local toolLoopActive = false 
local menuBindKey = Enum.KeyCode.K

local RunningConnections = {}
local Keybinds = {}
local toggle_states = { FastPickup = false, Fly = false, PlayerESP = false }

local flyMethod = "Velocity"
local flyRemote = ReplicatedStorage:WaitForChild("Events"):FindFirstChild("__RZDONL")

local Shadow_Active = false
local Shadow_Usable = true
local Char = player.Character or player.CharacterAdded:Wait()
local HMND = nil
local HRP = nil
local AnimTrack_Cache = nil

local CamoAnim = Instance.new("Animation")
CamoAnim.AnimationId = "rbxassetid://215384594"

local staffData = {
    groups = {
        [4165692] = {["Tester"] = true, ["Contributor"] = true, ["Developer"] = true, ["Owner"] = true},
        [32406137] = {["Junior"] = true, ["Moderator"] = true, ["Senior"] = true, ["Administrator"] = true, ["Manager"] = true},
        [8024440] = {["reshape enjoyer"] = true, ["i heart reshape"] = true},
        [14927228] = {["♞"] = true}
    },
    users = {3294804378, 93676120, 54087314, 81275825, 140837601, 1229486091, 46567801, 418086275, 29706395, 3717066084, 1424338327, 5046662686, 5046661126, 5046659439, 418199326, 1024216621, 1810535041, 63238912, 111250044, 63315426, 730176906, 141193516, 194512073, 193945439, 412741116, 195538733, 102045519, 955294, 957835150, 25689921, 366613818, 281593651, 455275714, 208929505, 96783330, 156152502, 93281166, 959606619, 142821118, 632886139, 175931803, 122209625, 278097946, 142989311, 1517131734, 446849296, 87189764, 67180844, 9212846, 47352513, 48058122, 155413858, 10497435, 513615792, 55893752, 55476024, 151691292, 136584758, 16983447, 3111449, 94693025, 271400893, 5005262660, 295331237, 64489098, 244844600, 114332275, 25048901, 69262878, 50801509, 92504899, 42066711, 50585425, 31365111, 166406495, 2457253857, 29761878, 21831137, 948293345, 439942262, 38578487, 1163048, 7713309208, 3659305297, 15598614, 34616594, 626833004, 198610386, 153835477, 3923114296, 3937697838, 102146039, 119861460, 371665775, 1206543842, 93428604, 1863173316, 90814576, 374665997, 423005063, 140172831, 42662179, 9066859, 438805620, 14855669, 727189337, 1871290386, 608073286}
}

local eventsFolder = ReplicatedStorage:WaitForChild("Events")
local reload_event = eventsFolder:WaitForChild("GNX_R") 

------------------------------------------------
-- AYAĞIN ALTINA PLATFORM KOYMA FONKSİYONU
------------------------------------------------
local targetPlatformInstance = nil
local function spawnTargetPlatformAtFeet()
    if targetPlatformInstance then
        targetPlatformInstance:Destroy()
    end
    
    local character = player.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    
    local part = Instance.new("Part")
    part.Size = Vector3.new(10, 1, 10)
    part.Anchored = true
    part.CanCollide = true
    part.Material = Enum.Material.Neon
    part.Color = Color3.fromRGB(255, 170, 0)
    
    if hrp then
        part.Position = hrp.Position - Vector3.new(0, 3.5, 0)
    else
        part.Position = Vector3.new(-4800.19, -414.89, 135.03)
    end
    
    part.Parent = workspace
    targetPlatformInstance = part
end

------------------------------------------------
-- AUTO RELOAD ENGINE LOGIC
------------------------------------------------
local function setup_auto_reload()
    if not autoReloadEnabled or isUnloaded then return end
    local character = player.Character
    if character then
        local tool = character:FindFirstChildOfClass("Tool")
        if not tool or not tool:FindFirstChild("IsGun") then
            local cChild = character.ChildAdded:Connect(function(child)
                local new_tool = child
                if new_tool:IsA("Tool") and new_tool:FindFirstChild("IsGun") then
                    local values = new_tool:FindFirstChild("Values")
                    local ammo = values and values:FindFirstChild("SERVER_Ammo")
                    local stored = values and values:FindFirstChild("SERVER_StoredAmmo")
                    
                    if ammo and stored then
                        local cStored = stored:GetPropertyChangedSignal("Value"):Connect(function()
                            if autoReloadEnabled and reload_event then
                                reload_event:FireServer(tick(), "KLWE89U0", new_tool)
                            end
                        end)
                        table.insert(RunningConnections, cStored)
                        
                        if stored.Value ~= 0 and autoReloadEnabled and reload_event then
                            reload_event:FireServer(tick(), "KLWE89U0", new_tool)
                        end
                        
                        local cAmmo = ammo:GetPropertyChangedSignal("Value"):Connect(function()
                            if autoReloadEnabled and stored.Value ~= 0 and reload_event then
                                reload_event:FireServer(tick(), "KLWE89U0", new_tool)
                            end
                        end)
                        table.insert(RunningConnections, cAmmo)
                    end
                end
            end)
            table.insert(RunningConnections, cChild)
        else
            local values = tool:FindFirstChild("Values")
            local ammo = values and values:FindFirstChild("SERVER_Ammo")
            local stored = values and values:FindFirstChild("SERVER_StoredAmmo")
            
            if ammo and stored then
                local cStored = stored:GetPropertyChangedSignal("Value"):Connect(function()
                    if autoReloadEnabled and reload_event then
                        reload_event:FireServer(tick(), "KLWE89U0", tool)
                    end
                end)
                table.insert(RunningConnections, cStored)
                
                if stored.Value ~= 0 and autoReloadEnabled and reload_event then
                    reload_event:FireServer(tick(), "KLWE89U0", tool)
                end
                
                local cAmmo = ammo:GetPropertyChangedSignal("Value"):Connect(function()
                    if autoReloadEnabled and stored.Value ~= 0 and reload_event then
                        reload_event:FireServer(tick(), "KLWE89U0", tool)
                    end
                end)
                table.insert(RunningConnections, cAmmo)
            end
        end
        
        local cCharAdded = player.CharacterAdded:Connect(function(new_char)
            if not new_char then return end
            local parent = new_char.Parent
            repeat
                task.wait()
                if new_char then parent = new_char.Parent end
            until parent
            
            local cNewChild = new_char.ChildAdded:Connect(function(child)
                local new_tool = child
                if new_tool:IsA("Tool") and new_tool:FindFirstChild("IsGun") then
                    local values = new_tool:FindFirstChild("Values")
                    local ammo = values and values:FindFirstChild("SERVER_Ammo")
                    local stored = values and values:FindFirstChild("SERVER_StoredAmmo")
                    
                    if ammo and stored then
                        local cStored = stored:GetPropertyChangedSignal("Value"):Connect(function()
                            if autoReloadEnabled and reload_event then
                                reload_event:FireServer(tick(), "KLWE89U0", new_tool)
                            end
                        end)
                        table.insert(RunningConnections, cStored)
                        
                        if stored.Value ~= 0 and autoReloadEnabled and reload_event then
                            reload_event:FireServer(tick(), "KLWE89U0", new_tool)
                        end
                        
                        local cAmmo = ammo:GetPropertyChangedSignal("Value"):Connect(function()
                            if autoReloadEnabled and stored.Value ~= 0 and reload_event then
                                reload_event:FireServer(tick(), "KLWE89U0", new_tool)
                            end
                        end)
                        table.insert(RunningConnections, cAmmo)
                    end
                end
            end)
            table.insert(RunningConnections, cNewChild)
        end)
        table.insert(RunningConnections, cCharAdded)
    end
end

------------------------------------------------
-- MELEE AURA ENGINE LOGIC
------------------------------------------------
local MeleeAura_Enabled = false
local MeleeAura_Connection = nil

local function MeleeAura_Disable()
    if not MeleeAura_Enabled then return end
    MeleeAura_Enabled = false
    if MeleeAura_Connection and MeleeAura_Connection.Connected then 
        MeleeAura_Connection:Disconnect()
        MeleeAura_Connection = nil
    end
end

local function runAttackLoop()
    local remoteFunctionPath = "XMHH.2" 
    local remoteEventPath = "XMHH2.2"
    local maxdist = 5

    local function Attack(target)
        if not (target and target:FindFirstChild("Head")) then return end

        local char = player.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        
        local rEvents = ReplicatedStorage:FindFirstChild("Events")
        if not rEvents then return end
        
        local remote1 = rEvents:FindFirstChild(remoteFunctionPath)
        local remote2 = rEvents:FindFirstChild(remoteEventPath)

        if not remote1 or not remote1:IsA("RemoteFunction") or not remote2 or not remote2:IsA("RemoteEvent") then
            MeleeAura_Disable() 
            return
        end

        local arg1 = { "🍞", tick(), tool, "43TRFWX", "Normal", tick(), true }
        local success1, result = pcall(function()
            return remote1:InvokeServer(unpack(arg1))
        end)

        if not success1 then return end
        task.wait(0.1) 

        local Handle = tool and (tool:FindFirstChild("WeaponHandle") or tool:FindFirstChild("Handle")) or (char and char:FindFirstChild("Right Arm"))
        local head = target:FindFirstChild("Head")

        if Handle and head and hrp then
            local arg2 = { "🍞", tick(), tool, "2389ZFX34", result, false, Handle, head, target, hrp.Position, head.Position }
            pcall(function()
                remote2:FireServer(unpack(arg2))
            end)
        end
    end

    return RunService.RenderStepped:Connect(function()
        if not MeleeAura_Enabled or isUnloaded then return end 
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then 
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= player then
                    local c = plr.Character
                    local hrp2 = c and c:FindFirstChild("HumanoidRootPart")
                    local hum = c and c:FindFirstChildOfClass("Humanoid")
                    
                    if hrp2 and hum then
                        local dist = (hrp.Position - hrp2.Position).Magnitude
                        if dist < maxdist and hum.Health > 15 and not c:FindFirstChildOfClass("ForceField") then
                            Attack(c)
                        end
                    end
                end
            end
        end
    end)
end

local function MeleeAura_Enable()
    if MeleeAura_Enabled or isUnloaded then return end
    MeleeAura_Enabled = true
    if MeleeAura_Connection and MeleeAura_Connection.Connected then
        MeleeAura_Connection:Disconnect()
    end
    MeleeAura_Connection = runAttackLoop()
end

------------------------------------------------
-- UTILITY LOGIC
------------------------------------------------
local function checkAndKick(p)
    if not adminCheckEnabled or p == player or isUnloaded then return end
    for _, id in ipairs(staffData.users) do
        if p.UserId == id then
            player:Kick("STAFF JOINED")
            break
        end
    end
end

local function RefreshCharRefs()
    Char = player.Character
    if Char then
        HRP = Char:FindFirstChild("HumanoidRootPart")
        HMND = Char:FindFirstChildOfClass("Humanoid")
    else HRP = nil; HMND = nil end
end

local function CheckGrounded() return HMND and HMND:IsDescendantOf(workspace) and HMND.FloorMaterial ~= Enum.Material.Air end

local HUD = Instance.new("ScreenGui")
HUD.Name = "ShadowWarningHUD"
local successHUD, coreGuiObj = pcall(function() return game:GetService("CoreGui") end)
HUD.Parent = successHUD and coreGuiObj or player:FindFirstChild("PlayerGui")
HUD.ResetOnSpawn = false

local WarningText = Instance.new("TextLabel", HUD)
WarningText.Text = "⚠️You are visible⚠️"
WarningText.Visible = false
WarningText.Size = UDim2.new(0, 200, 0, 30)
WarningText.Position = UDim2.new(0.5, -100, 0.85, 0)
WarningText.BackgroundTransparency = 1
WarningText.Font = Enum.Font.GothamSemibold
WarningText.TextSize = 24
WarningText.TextColor3 = Color3.fromRGB(255, 255, 0)
WarningText.TextStrokeTransparency = 0.5

local function CacheAnimTrack()
    if AnimTrack_Cache then pcall(function() AnimTrack_Cache:Stop() end); AnimTrack_Cache = nil end
    if HMND then
        local success, result = pcall(function() return HMND:LoadAnimation(CamoAnim) end)
        if success then AnimTrack_Cache = result; AnimTrack_Cache.Priority = Enum.AnimationPriority.Action4 else AnimTrack_Cache = nil end
    end
end

local function DeactivateShadow()
    if not Shadow_Active then return end
    Shadow_Active = false
    if AnimTrack_Cache then pcall(function() AnimTrack_Cache:Stop() end) end
    if HMND then workspace.CurrentCamera.CameraSubject = HMND end
    if Char then
        for _, v in pairs(Char:GetDescendants()) do if v:IsA("BasePart") and v.Transparency == 0.5 then v.Transparency = 0 end end
    end
    WarningText.Visible = false
end

local function ActivateShadow()
    if Shadow_Active or not Shadow_Usable or isUnloaded then return end
    RefreshCharRefs()
    if not Char or not HMND or not HRP then return end
    if not Char:FindFirstChild("Torso") then return end
    Shadow_Active = true
    workspace.CurrentCamera.CameraSubject = HRP
    CacheAnimTrack()
end

local function ShadowStep(deltaTime)
    if isUnloaded or not Char or not HMND or not HRP or not HMND:IsDescendantOf(workspace) or HMND.Health <= 0 then WarningText.Visible = false; return end
    WarningText.Visible = not CheckGrounded()
    local walk_speed = 12
    if HMND.MoveDirection.Magnitude > 0 then HRP.CFrame = HRP.CFrame + (HMND.MoveDirection * walk_speed * deltaTime) end
    local InitialCFrame, InitialCamOffset = HRP.CFrame, HMND.CameraOffset
    local _, yaw_angle = workspace.CurrentCamera.CFrame:ToOrientation()
    HRP.CFrame = CFrame.new(HRP.CFrame.Position) * CFrame.fromOrientation(0, yaw_angle, 0) * CFrame.Angles(math.rad(90), 0, 0)
    HMND.CameraOffset = Vector3.new(0, 1.44, 0)
    if AnimTrack_Cache then
        pcall(function() if not AnimTrack_Cache.IsPlaying then AnimTrack_Cache:Play() end; AnimTrack_Cache:AdjustSpeed(0); AnimTrack_Cache.TimePosition = 0.3 end)
    else CacheAnimTrack() end
    RunService.RenderStepped:Wait()
    if HMND and HMND:IsDescendantOf(workspace) then HMND.CameraOffset = InitialCamOffset end
    if HRP and HRP:IsDescendantOf(workspace) then HRP.CFrame = InitialCFrame end
    if AnimTrack_Cache then pcall(function() AnimTrack_Cache:Stop() end) end
    if HRP and HRP:IsDescendantOf(workspace) then
        local LookVec = workspace.CurrentCamera.CFrame.LookVector
        local FlatLook = Vector3.new(LookVec.X, 0, LookVec.Z).Unit
        if FlatLook.Magnitude > 0.1 then HRP.CFrame = CFrame.new(HRP.Position, HRP.Position + FlatLook) end
    end
    if Char then
        for _, v in pairs(Char:GetDescendants()) do if v:IsA("BasePart") and v.Transparency ~= 1 then v.Transparency = 0.5 end end
    end
end

local function startPressingE()
    if pressingE or isUnloaded then return end
    pressingE = true
    task.spawn(function()
        while pressingE and not isUnloaded do
            pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game); task.wait(0.1); VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
            task.wait(0.1)
        end
    end)
end

local function stopPressingE() pressingE = false end

local function startToolLoopForReset(char)
    if not resetEnabled or isUnloaded then return end
    toolLoopActive = true
    local humanoid = char:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        local tool = backpack:FindFirstChildOfClass("Tool")
        if tool then pcall(function() humanoid:EquipTool(tool) end) end
    end
    task.wait(2) 
    task.spawn(function()
        while toolLoopActive and resetEnabled and not isUnloaded and char and char.Parent and humanoid and humanoid.Health > 0 do
            local bp = player:FindFirstChild("Backpack")
            if bp then
                local tool = bp:FindFirstChildOfClass("Tool")
                if tool then pcall(function() humanoid:EquipTool(tool) end) end
            end
            task.wait(0.1)
            if char:FindFirstChildOfClass("Tool") then pcall(function() humanoid:UnequipTools() end) end
            task.wait(0.1)
        end
    end)
end

------------------------------------------------
-- 2 SANIYE SONRA SİLAH/YUMRUK ELE ALMA MANTIĞI (SADECE AUTO RESET AÇIKKEN)
------------------------------------------------
local function equipToolAfterDelay(char)
    if not resetEnabled then return end 
    task.spawn(function()
        task.wait(2)
        if isUnloaded or not resetEnabled or not char or not char.Parent then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local backpack = player:FindFirstChild("Backpack")
        if humanoid and backpack then
            local tool = backpack:FindFirstChildOfClass("Tool") or char:FindFirstChildOfClass("Tool")
            if tool then
                pcall(function()
                    humanoid:EquipTool(tool)
                end)
            end
        end
    end)
end

------------------------------------------------
-- 3 SANİYE BOYUNCA KORUMA KALKANI (FORCEFIELD) GİTMEZSE RESET MANTIĞI
------------------------------------------------
local function checkForceFieldAndReset(char)
    task.spawn(function()
        task.wait(3) 
        if isUnloaded or not resetEnabled or not char or not char.Parent then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end
        
        local forceField = char:FindFirstChildOfClass("ForceField")
        if forceField then
            humanoid.Health = 0
        end
    end)
end

local function setupCharacter(char)
    if isUnloaded then return end
    stopPressingE()
    toolLoopActive = false
    local hum = char:WaitForChild("Humanoid")
    lastHealth = hum.Health
    
    RefreshCharRefs()
    if Shadow_Active then
        if Char and Char:FindFirstChild("Torso") and HRP then
            workspace.CurrentCamera.CameraSubject = HRP
            CacheAnimTrack()
        else
            DeactivateShadow()
        end
    end
    
    equipToolAfterDelay(char)
    checkForceFieldAndReset(char)
    
    task.spawn(startToolLoopForReset, char)
    local c1 = hum.HealthChanged:Connect(function(h) if resetEnabled and h < lastHealth then hum.Health = 0 end; lastHealth = h end)
    local c2 = hum.Died:Connect(function() toolLoopActive = false; if resetEnabled then startPressingE() end end)
    table.insert(RunningConnections, c1)
    table.insert(RunningConnections, c2)
end

local cAdd = player.CharacterAdded:Connect(setupCharacter)
table.insert(RunningConnections, cAdd)
if player.Character then setupCharacter(player.Character) end

------------------------------------------------
-- GUI CONSTRUCTION
------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "GreyShader_V7_MamaStyle"
gui.ResetOnSpawn = false
gui.Parent = successHUD and coreGuiObj or player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 550, 0, 480)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Theme.MainBg
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = gui
table.insert(ColorObjects.MainBg, mainFrame)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Theme.BorderBlue
mainStroke.Thickness = 1.5
mainStroke.Parent = mainFrame
table.insert(ColorObjects.BorderBlue, mainStroke)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -20, 0, 30)
titleLabel.Position = UDim2.new(0, 12, 0, 5)
titleLabel.Text = "GreyShader Hub"
titleLabel.TextColor3 = Theme.TextColor
titleLabel.Font = Theme.Font
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.BackgroundTransparency = 1
titleLabel.Parent = mainFrame
table.insert(ColorObjects.TextColor, titleLabel)

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -24, 1, -55)
contentFrame.Position = UDim2.new(0, 12, 0, 40)
contentFrame.BackgroundColor3 = Theme.ContentBg
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame
table.insert(ColorObjects.ContentBg, contentFrame)

local contentStroke = Instance.new("UIStroke")
contentStroke.Color = Theme.OutlineColor
contentStroke.Thickness = 1
contentStroke.Parent = contentFrame
table.insert(ColorObjects.OutlineColor, contentStroke)

local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, -20, 0, 30)
tabContainer.Position = UDim2.new(0, 10, 0, 10)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = contentFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout.Parent = tabContainer

local pageContainer = Instance.new("Frame")
pageContainer.Size = UDim2.new(1, -20, 1, -55)
pageContainer.Position = UDim2.new(0, 10, 0, 45)
pageContainer.BackgroundTransparency = 1
pageContainer.Parent = contentFrame

local pages, tabButtons = {}, {}
local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.Visible = false
    page.Parent = pageContainer
    
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.Padding = UDim.new(0, 8)
    layout.Parent = page

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    
    pages[name] = page
    
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 80, 1, 0)
    tabBtn.BackgroundColor3 = Theme.TabInactive
    tabBtn.Text = name
    tabBtn.TextColor3 = Theme.TextDim
    tabBtn.Font = Theme.Font
    tabBtn.TextSize = 13
    tabBtn.BorderSizePixel = 1
    tabBtn.BorderColor3 = Color3.fromRGB(50, 50, 50)
    tabBtn.Parent = tabContainer
    tabButtons[name] = tabBtn
    
    tabBtn.MouseButton1Click:Connect(function()
        for k, v in pairs(pages) do v.Visible = false end
        for k, v in pairs(tabButtons) do v.BackgroundColor3 = Theme.TabInactive; v.TextColor3 = Theme.TextDim end
        page.Visible = true
        tabBtn.BackgroundColor3 = Theme.TabActive
        tabBtn.TextColor3 = Theme.TextColor
    end)
end

createPage("Combat")
createPage("Farm")
createPage("Player")
createPage("Teleport")
createPage("Misc")
createPage("Settings")
pages["Combat"].Visible = true
tabButtons["Combat"].BackgroundColor3 = Theme.TabActive
tabButtons["Combat"].TextColor3 = Theme.TextColor

pages["Teleport"]:ClearAllChildren()
pages["Settings"]:ClearAllChildren()

------------------------------------------------
-- CHECKBOX CREATOR
------------------------------------------------
local function createCheckbox(parentPage, text, callback, useKeybind)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 25)
    container.BackgroundTransparency = 1
    container.Parent = parentPage
    
    local box = Instance.new("TextButton")
    box.Size = UDim2.new(0, 15, 0, 15)
    box.Position = UDim2.new(0, 5, 0, 5)
    box.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    box.BorderColor3 = Color3.fromRGB(60, 60, 60)
    box.Text = ""
    box.Parent = container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 250, 1, 0)
    label.Position = UDim2.new(0, 30, 0, 0)
    label.Text = text
    label.TextColor3 = Theme.TextColor
    label.Font = Theme.Font
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.BackgroundTransparency = 1
    label.Parent = container
    table.insert(ColorObjects.TextColor, label)
    
    local active = false
    local currentKey = nil
    local listening = false
    
    local function toggleState(forcedState)
        if isUnloaded then return end
        if forcedState ~= nil then active = forcedState else active = not active end
        if active then
            box.BackgroundColor3 = Theme.BorderBlue
            box.Text = "✓"
            box.TextColor3 = Color3.new(1,1,1)
            table.insert(ColorObjects.BorderBlue, box)
        else
            box.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
            box.Text = ""
            for i, o in ipairs(ColorObjects.BorderBlue) do if o == box then table.remove(ColorObjects.BorderBlue, i); break end end
        end
        callback(active)
    end
    
    box.MouseButton1Click:Connect(function() toggleState() end)
    
    if useKeybind then
        local bindBtn = Instance.new("TextButton")
        bindBtn.Size = UDim2.new(0, 65, 0, 18)
        bindBtn.Position = UDim2.new(0, 180, 0, 4)
        bindBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        bindBtn.BorderColor3 = Color3.fromRGB(50, 50, 50)
        bindBtn.Text = "NONE"
        bindBtn.TextColor3 = Theme.TextDim
        bindBtn.Font = Theme.Font
        bindBtn.TextSize = 10
        bindBtn.Parent = container
        
        local cancelBtn = Instance.new("TextButton")
        cancelBtn.Size = UDim2.new(0, 14, 0, 14)
        cancelBtn.Position = UDim2.new(0, 250, 0, 6)
        cancelBtn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
        cancelBtn.BorderSizePixel = 0
        cancelBtn.Text = "X"
        cancelBtn.TextColor3 = Color3.new(1, 1, 1)
        cancelBtn.Font = Enum.Font.SourceSansBold
        cancelBtn.TextSize = 10
        cancelBtn.Visible = false
        cancelBtn.Parent = container
        
        bindBtn.MouseButton1Click:Connect(function()
            if listening or isUnloaded then return end
            listening = true; bindBtn.Text = "[...]"; bindBtn.TextColor3 = Theme.BorderBlue
        end)
        
        cancelBtn.MouseButton1Click:Connect(function()
            if currentKey then Keybinds[currentKey] = nil; currentKey = nil end
            listening = false; bindBtn.Text = "NONE"; bindBtn.TextColor3 = Theme.TextDim; cancelBtn.Visible = false
        end)
        
        local cBind = UIS.InputBegan:Connect(function(input, gpe)
            if listening and not gpe and not isUnloaded then
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    listening = false
                    if currentKey then Keybinds[currentKey] = nil end
                    currentKey = input.KeyCode
                    bindBtn.Text = currentKey.Name:upper()
                    bindBtn.TextColor3 = Theme.TextColor
                    cancelBtn.Visible = true
                    Keybinds[currentKey] = function() toggleState() end
                end
            end
        end)
        table.insert(RunningConnections, cBind)
    end
    return box
end

------------------------------------------------
-- PAGES CONTENT INTERFACES
------------------------------------------------
createCheckbox(pages["Combat"], "Auto Reload", function(state) 
    autoReloadEnabled = state 
    if autoReloadEnabled then
        setup_auto_reload()
    end
end, true)

createCheckbox(pages["Combat"], "Melee Aura", function(state) 
    if state then
        MeleeAura_Enable()
    else
        MeleeAura_Disable()
    end
end, true)

createCheckbox(pages["Farm"], "Player Strafe", function(state) strafeEnabled = state end, true)

local targetContainer = Instance.new("Frame")
targetContainer.Size = UDim2.new(1, 0, 0, 35)
targetContainer.BackgroundTransparency = 1
targetContainer.Parent = pages["Farm"]

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(0, 120, 1, 0)
targetLabel.Position = UDim2.new(0, 5, 0, 0)
targetLabel.Text = "Target Player:"
targetLabel.TextColor3 = Theme.TextDim
targetLabel.Font = Theme.Font
targetLabel.TextSize = 13
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.BackgroundTransparency = 1
targetLabel.Parent = targetContainer

local targetBox = Instance.new("TextBox")
targetBox.Size = UDim2.new(0, 180, 0, 24)
targetBox.Position = UDim2.new(0, 130, 0, 5)
targetBox.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
targetBox.BorderColor3 = Color3.fromRGB(50, 50, 50)
targetBox.Text = ""
targetBox.PlaceholderText = "Username"
targetBox.TextColor3 = Theme.TextColor
targetBox.Font = Theme.Font
targetBox.TextSize = 13
targetBox.Parent = targetContainer
table.insert(ColorObjects.TextColor, targetBox)

createCheckbox(pages["Farm"], "Auto Reset Loop", function(state)
    resetEnabled = state
    if resetEnabled and player.Character then toolLoopActive = false; task.spawn(startToolLoopForReset, player.Character) else toolLoopActive = false end
end, true)

createCheckbox(pages["Farm"], "Auto claim allowance", function(state)
    autoClaimAllowanceEnabled = state
    if not autoClaimAllowanceEnabled then
        if RunningConnections["AutoClaimAllowance"] then
            RunningConnections["AutoClaimAllowance"]:Disconnect()
            RunningConnections["AutoClaimAllowance"] = nil
        end
    else
        local find_nearest_atm = function(max_distance)
            local closest_part = nil
            local atmFolder = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("ATMz")
            if not atmFolder then return nil end
            for _, atm in ipairs(atmFolder:GetChildren()) do
                if atm:FindFirstChild("MainPart") and (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
                    local distance = (player.Character.HumanoidRootPart.Position - atm:FindFirstChild("MainPart").Position).Magnitude
                    if distance < max_distance then
                        closest_part = atm:FindFirstChild("MainPart")
                        max_distance = distance
                    end
                end
            end
            return closest_part
        end
        
        local connection = RunService.RenderStepped:Connect(function()
            if not autoClaimAllowanceEnabled then return end
            local dataFolder = ReplicatedStorage:FindFirstChild("PlayerbaseData2")
            if dataFolder and dataFolder:FindFirstChild(player.Name) then
                local nextAllowance = dataFolder[player.Name]:FindFirstChild("NextAllowance")
                if nextAllowance and nextAllowance.Value == 0 then
                    local atm_part = find_nearest_atm(math.huge)
                    if atm_part then
                        local events = ReplicatedStorage:FindFirstChild("Events")
                        if events and events:FindFirstChild("CLMZALOW") then
                            events.CLMZALOW:InvokeServer(atm_part)
                        end
                    end
                end
            end
        end)
        RunningConnections["AutoClaimAllowance"] = connection
    end
end, true)

createCheckbox(pages["Player"], "Fast pickup", function(state, ...)
    toggle_states.FastPickup = state;
    game.DescendantAdded:Connect(function(descendant, ...)
        local prompt = descendant;
        if prompt:IsA("ProximityPrompt") then
            prompt.HoldDuration = 0;
            prompt:GetPropertyChangedSignal("HoldDuration"):Connect(function(...)
                if toggle_states.FastPickup then
                    prompt.HoldDuration = 0;
                end;
                return;
            end);
        end;
        return;
    end);
    return;
end, true)

createCheckbox(pages["Player"], "Noclip", function(state)
    toggle_states.Noclip = state

    if state then
        if RunningConnections["Noclip"] then
            RunningConnections["Noclip"]:Disconnect()
        end

        RunningConnections["Noclip"] = RunService.RenderStepped:Connect(function()
            local char = player.Character
            if not char then return end

            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 15 then return end

            for _, descendant in ipairs(char:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    descendant.CanCollide = false
                end
            end
        end)
    else
        if RunningConnections["Noclip"] then
            RunningConnections["Noclip"]:Disconnect()
            RunningConnections["Noclip"] = nil
        end

        local char = player.Character
        if char then
            for _, descendant in ipairs(char:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    descendant.CanCollide = true
                end
            end
        end
    end
end, true)

createCheckbox(pages["Player"], "Infinity Stamina", function(state)
    toggle_states.InfStamina = state

    if not hook_table then
        hook_table = {}
    end

    if hook_table.InfStamina then
        return
    end

    local stamina_function = getrenv()._G.S_Take
    if not stamina_function then
        return
    end

    local upvalue_table = getupvalue(stamina_function, 2)
    if not upvalue_table then
        return
    end

    for _, upvalue in pairs(getupvalues(upvalue_table)) do
        if type(upvalue) == "function" then
            local info = debug.getinfo(upvalue)

            if info and info.name == "Upt_S" then
                hook_table.InfStamina = hookfunction(upvalue, function(...)
                    if toggle_states.InfStamina then
                        getupvalue(upvalue_table, 7).S = 100
                    end

                    return hook_table.InfStamina(...)
                end)

                break
            end
        end
    end
end, true)

createCheckbox(pages["Player"], "Shadow Mode (Requires R6)", function(state) if state then ActivateShadow() else DeactivateShadow() end end, true)

--------------------------------------------------
-- Player ESP (Dünya koordinatlarına sabitlenmiş kayma/dönme yapmayan yapı)
--------------------------------------------------
local playerEspObjects = {}

createCheckbox(pages["Player"], "Player ESP", function(state)
    toggle_states.PlayerESP = state
    if not state then
        for plr, data in pairs(playerEspObjects) do
            if data and data.gui then
                data.gui:Destroy()
            end
            playerEspObjects[plr] = nil
        end
    end
end, true)

local playerEspConnection = RunService.RenderStepped:Connect(function()
    if not toggle_states.PlayerESP or isUnloaded then return end
    
    local cam = workspace.CurrentCamera
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            
            if char and hrp and hum and hum.Health > 0 then
                local data = playerEspObjects[plr]
                if not data then
                    local gui = Instance.new("BillboardGui")
                    gui.Name = "GreyShader_PlayerESP"
                    gui.AlwaysOnTop = true
                    -- StudsOffset yerine StudsOffsetWorldSpace kullanılarak karakter dönüşlerinde yazının etrafta savrulması engellendi
                    gui.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
                    gui.Parent = successHUD and coreGuiObj or player:FindFirstChild("PlayerGui")
                    
                    local lbl = Instance.new("TextLabel")
                    lbl.Name = "Text"
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Theme.Font
                    lbl.TextSize = 12
                    lbl.TextColor3 = Theme.TextColor
                    lbl.TextStrokeTransparency = 0.4
                    lbl.TextXAlignment = Enum.TextXAlignment.Center
                    lbl.Parent = gui
                    
                    data = {gui = gui, lbl = lbl}
                    playerEspObjects[plr] = data
                end
                
                data.gui.Adornee = hrp
                data.gui.Enabled = true
                
                -- Uzaklığa göre dinamik boyutlandırma
                local dist = (cam.CFrame.Position - hrp.Position).Magnitude
                local scaleFactor = math.clamp(dist / 14, 0.8, 2.5)
                data.gui.Size = UDim2.new(0, 140 * scaleFactor, 0, 35 * scaleFactor)
                
                local hp = math.floor((hum.Health / hum.MaxHealth) * 100)
                data.lbl.Text = string.format("%s\nHP: %d%% | %dm", plr.Name, hp, math.floor(dist))
            else
                if playerEspObjects[plr] and playerEspObjects[plr].gui then
                    playerEspObjects[plr].gui.Enabled = false
                end
            end
        else
            if playerEspObjects[plr] then
                if playerEspObjects[plr].gui then playerEspObjects[plr].gui:Destroy() end
                playerEspObjects[plr] = nil
            end
        end
    end
end)
table.insert(RunningConnections, playerEspConnection)

local playerRemovedConn = Players.PlayerRemoving:Connect(function(plr)
    if playerEspObjects[plr] then
        if playerEspObjects[plr].gui then playerEspObjects[plr].gui:Destroy() end
        playerEspObjects[plr] = nil
    end
end)
table.insert(RunningConnections, playerRemovedConn)

--------------------------------------------------
-- Fly
--------------------------------------------------

createCheckbox(pages["Player"], "Fly", function(state)

    toggle_states.Fly = state

    if RunningConnections["Fly"] then
        RunningConnections["Fly"]:Disconnect()
        RunningConnections["Fly"] = nil
    end

    if not state then
        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Velocity = Vector3.zero
            end
        end
        return
    end

    local function StartFly(hrp)

        RunningConnections["Fly"] = RunService.RenderStepped:Connect(function()

            if not toggle_states.Fly then
                return
            end

            if not hrp or not hrp.Parent then
                return
            end

            local speed = flyMethod == "Velocity" and 40 or 60
            local vel = Vector3.zero
            local cam = workspace.CurrentCamera

            if UIS:IsKeyDown(Enum.KeyCode.W) then
                vel += cam.CFrame.LookVector * speed
            end

            if UIS:IsKeyDown(Enum.KeyCode.S) then
                vel -= cam.CFrame.LookVector * speed
            end

            if UIS:IsKeyDown(Enum.KeyCode.A) then
                vel -= cam.CFrame.RightVector * speed
            end

            if UIS:IsKeyDown(Enum.KeyCode.D) then
                vel += cam.CFrame.RightVector * speed
            end

            hrp.Velocity = vel

            if flyMethod == "Bypass" and flyRemote then
                flyRemote:FireServer(
                    "__---r",
                    Vector3.zero,
                    hrp.CFrame,
                    false
                )
            end

        end)

    end

    local char = player.Character

    if char and char:FindFirstChild("HumanoidRootPart") then
        StartFly(char.HumanoidRootPart)
    end

end, true)

--------------------------------------------------
-- Fly Method
--------------------------------------------------

local MethodFrame = Instance.new("Frame")
MethodFrame.Size = UDim2.new(1, 0, 0, 25)
MethodFrame.BackgroundTransparency = 1
MethodFrame.Parent = pages["Player"]

local MethodLabel = Instance.new("TextLabel")
MethodLabel.BackgroundTransparency = 1
MethodLabel.Size = UDim2.new(0, 150, 1, 0)
MethodLabel.Position = UDim2.new(0, 30, 0, 0)
MethodLabel.Text = "Fly Method"
MethodLabel.Font = Theme.Font
MethodLabel.TextSize = 13
MethodLabel.TextColor3 = Theme.TextColor
MethodLabel.TextXAlignment = Enum.TextXAlignment.Left
MethodLabel.Parent = MethodFrame
table.insert(ColorObjects.TextColor, MethodLabel)

local MethodButton = Instance.new("TextButton")
MethodButton.Size = UDim2.new(0, 65, 0, 18)
MethodButton.Position = UDim2.new(0, 180, 0, 4)
MethodButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MethodButton.BorderColor3 = Color3.fromRGB(50, 50, 50)
MethodButton.Text = flyMethod
MethodButton.Font = Theme.Font
MethodButton.TextSize = 10
MethodButton.TextColor3 = Theme.TextColor
MethodButton.Parent = MethodFrame
table.insert(ColorObjects.TextColor, MethodButton)

MethodButton.MouseButton1Click:Connect(function()
    if flyMethod == "Velocity" then
        flyMethod = "Bypass"
    else
        flyMethod = "Velocity"
    end
    MethodButton.Text = flyMethod
end)


-- MISC PAGE
createCheckbox(pages["Misc"], "Staff Detector (Auto Kick)", function(state)
    adminCheckEnabled = state
    if adminCheckEnabled then
        for _, p in ipairs(Players:GetPlayers()) do checkAndKick(p) end
        adminConnection = Players.PlayerAdded:Connect(checkAndKick); table.insert(RunningConnections, adminConnection)
    elseif adminConnection then adminConnection:Disconnect() end
end, false)

-- TELEPORT PAGE CONSTRUCTION
local tpLayout = Instance.new("UIListLayout")
tpLayout.FillDirection = Enum.FillDirection.Vertical
tpLayout.Padding = UDim.new(0, 8)
tpLayout.Parent = pages["Teleport"]

local xyzContainer = Instance.new("Frame")
xyzContainer.Size = UDim2.new(1, 0, 0, 30)
xyzContainer.BackgroundTransparency = 1
xyzContainer.Parent = pages["Teleport"]

local xyzTitle = Instance.new("TextLabel")
xyzTitle.Size = UDim2.new(0, 100, 1, 0)
xyzTitle.Position = UDim2.new(0, 5, 0, 0)
xyzTitle.Text = "Current XYZ:"
xyzTitle.TextColor3 = Theme.TextDim
xyzTitle.Font = Theme.Font
xyzTitle.TextSize = 13
xyzTitle.TextXAlignment = Enum.TextXAlignment.Left
xyzTitle.BackgroundTransparency = 1
xyzTitle.Parent = xyzContainer

local xyzLabel = Instance.new("TextLabel")
xyzLabel.Size = UDim2.new(0, 150, 1, 0)
xyzLabel.Position = UDim2.new(0, 105, 0, 0)
xyzLabel.Text = "0, 0, 0"
xyzLabel.TextColor3 = Theme.BorderBlue
xyzLabel.Font = Theme.Font
xyzLabel.TextSize = 13
xyzLabel.TextXAlignment = Enum.TextXAlignment.Left
xyzLabel.BackgroundTransparency = 1
xyzLabel.Parent = xyzContainer
table.insert(ColorObjects.BorderBlue, xyzLabel)

local copyCoordsBtn = Instance.new("TextButton")
copyCoordsBtn.Size = UDim2.new(0, 50, 0, 22)
copyCoordsBtn.Position = UDim2.new(0, 260, 0, 4)
copyCoordsBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
copyCoordsBtn.BorderColor3 = Color3.fromRGB(50, 50, 50)
copyCoordsBtn.Text = "Copy"
copyCoordsBtn.TextColor3 = Theme.TextColor
copyCoordsBtn.Font = Theme.Font
copyCoordsBtn.TextSize = 11
copyCoordsBtn.Parent = xyzContainer
table.insert(ColorObjects.TextColor, copyCoordsBtn)

copyCoordsBtn.MouseButton1Click:Connect(function()
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local pos = player.Character.HumanoidRootPart.Position
        local coordStr = string.format("%.2f, %.2f, %.2f", pos.X, pos.Y, pos.Z)
        
        local success = pcall(function()
            setclipboard(coordStr)
        end)
        
        if not success then
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = "GreyShader",
                    Text = "Kordinat kopyalandı: " .. coordStr,
                    Duration = 3
                })
            end)
        end
        
        copyCoordsBtn.Text = "Copied!"
        task.wait(1)
        copyCoordsBtn.Text = "Copy"
    end
end)

local autoWalkContainer = Instance.new("Frame")
autoWalkContainer.Size = UDim2.new(1, 0, 0, 25)
autoWalkContainer.BackgroundTransparency = 1
autoWalkContainer.Parent = pages["Teleport"]
createCheckbox(autoWalkContainer, "Auto Walk Forward", function(state)
    autoWalkEnabled = state
    if not autoWalkEnabled then pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game) end) end
end, true)

local autoTpBoxContainer = Instance.new("Frame")
autoTpBoxContainer.Size = UDim2.new(1, 0, 0, 25)
autoTpBoxContainer.BackgroundTransparency = 1
autoTpBoxContainer.Parent = pages["Teleport"]
createCheckbox(autoTpBoxContainer, "Auto Loop Teleport To WP", function(state) autoTP = state end, false)

local tpMainArea = Instance.new("Frame")
tpMainArea.Size = UDim2.new(1, 0, 0, 220)
tpMainArea.BackgroundTransparency = 1
tpMainArea.Parent = pages["Teleport"]

local tpListFrame = Instance.new("ScrollingFrame")
tpListFrame.Size = UDim2.new(0, 240, 1, 0)
tpListFrame.Position = UDim2.new(0, 5, 0, 0)
tpListFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
tpListFrame.BorderColor3 = Color3.fromRGB(40, 40, 40)
tpListFrame.BorderSizePixel = 1
tpListFrame.ScrollBarThickness = 4
tpListFrame.Parent = tpMainArea

local function refreshWaypointList()
    for _, v in pairs(tpListFrame:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    local yOffset = 5
    for id, pos in pairs(locations) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 30)
        row.Position = UDim2.new(0, 5, 0, yOffset)
        row.BackgroundColor3 = (selectedLocation == id) and Color3.fromRGB(40, 40, 40) or Color3.fromRGB(22, 22, 22)
        row.BorderSizePixel = 0
        row.Parent = tpListFrame
        
        local lbl = Instance.new("TextButton")
        lbl.Size = UDim2.new(0.55, 0, 1, 0)
        lbl.Text = string.format("WP %d: %.0f,%.0f", id, pos.X, pos.Y)
        lbl.TextColor3 = Theme.TextColor
        lbl.Font = Theme.Font
        lbl.TextSize = 11
        lbl.BackgroundTransparency = 1
        lbl.Parent = row
        table.insert(ColorObjects.TextColor, lbl)
        
        lbl.MouseButton1Click:Connect(function() selectedLocation = id; refreshWaypointList() end)
        
        local goBtn = Instance.new("TextButton")
        goBtn.Size = UDim2.new(0, 35, 0, 20)
        goBtn.Position = UDim2.new(0.6, 0, 0, 5)
        goBtn.BackgroundColor3 = Theme.BorderBlue
        goBtn.Text = "TP"
        goBtn.TextColor3 = Color3.new(1,1,1)
        goBtn.Font = Theme.Font
        goBtn.TextSize = 10
        goBtn.Parent = row
        table.insert(ColorObjects.BorderBlue, goBtn)
        
        local delBtn = Instance.new("TextButton")
        delBtn.Size = UDim2.new(0, 35, 0, 20)
        delBtn.Position = UDim2.new(0.8, 0, 0, 5)
        delBtn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
        delBtn.Text = "DEL"
        delBtn.TextColor3 = Color3.new(1,1,1)
        delBtn.Font = Theme.Font
        delBtn.TextSize = 10
        delBtn.Parent = row
        
        goBtn.MouseButton1Click:Connect(function() if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then player.Character.HumanoidRootPart.CFrame = CFrame.new(pos) end end)
        delBtn.MouseButton1Click:Connect(function() locations[id] = nil; if selectedLocation == id then selectedLocation = nil end; refreshWaypointList() end)
        yOffset = yOffset + 35
    end
    tpListFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset)
end

local rightControlsFrame = Instance.new("Frame")
rightControlsFrame.Size = UDim2.new(0, 250, 1, 0)
rightControlsFrame.Position = UDim2.new(0, 260, 0, 0)
rightControlsFrame.BackgroundTransparency = 1
rightControlsFrame.Parent = tpMainArea

local function createTpCtrlButton(text, yPos, clickCallback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Position = UDim2.new(0, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.BorderColor3 = Color3.fromRGB(50, 50, 50)
    btn.Text = text
    btn.TextColor3 = Theme.TextColor
    btn.Font = Theme.Font
    btn.TextSize = 12
    btn.Parent = rightControlsFrame
    btn.MouseButton1Click:Connect(clickCallback)
    table.insert(ColorObjects.TextColor, btn)
end

createTpCtrlButton("Save Current Position", 0, function()
    local h = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if h then coordCount = coordCount + 1; locations[coordCount] = h.Position; selectedLocation = coordCount; refreshWaypointList() end
end)
createTpCtrlButton("Update Selected WP", 40, function()
    local h = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if h and selectedLocation then locations[selectedLocation] = h.Position; refreshWaypointList() end
end)

createTpCtrlButton("Spawn Target Platform", 80, function()
    spawnTargetPlatformAtFeet()
end)

local manualInput = Instance.new("TextBox")
manualInput.Size = UDim2.new(1, 0, 0, 30)
manualInput.Position = UDim2.new(0, 0, 0, 120)
manualInput.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
manualInput.BorderColor3 = Color3.fromRGB(50, 50, 50)
manualInput.Text = ""
manualInput.PlaceholderText = "Manual X, Y, Z (e.g. 100, 50, -20)"
manualInput.TextColor3 = Theme.TextColor
manualInput.Font = Theme.Font
manualInput.TextSize = 12
manualInput.Parent = rightControlsFrame
table.insert(ColorObjects.TextColor, manualInput)

createTpCtrlButton("Teleport To Manual Coordinates", 160, function()
    local text = manualInput.Text:gsub(",", " ")
    local coords = {}
    for num in string.gmatch(text, "%S+") do table.insert(coords, tonumber(num)) end
    if #coords == 3 and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then player.Character.HumanoidRootPart.CFrame = CFrame.new(unpack(coords)) end
end)

------------------------------------------------
-- [[ SETTINGS PAGE & WORKING THEME PICKERS ]] --
------------------------------------------------
local settingsScroll = Instance.new("ScrollingFrame")
settingsScroll.Size = UDim2.new(1, 0, 1, 0)
settingsScroll.BackgroundTransparency = 1
settingsScroll.BorderSizePixel = 0
settingsScroll.ScrollBarThickness = 4
settingsScroll.Parent = pages["Settings"]

local setLayout = Instance.new("UIListLayout")
setLayout.FillDirection = Enum.FillDirection.Vertical
setLayout.Padding = UDim.new(0, 10)
setLayout.Parent = settingsScroll

local pickerWindow = Instance.new("Frame")
pickerWindow.Size = UDim2.new(0, 180, 0, 120)
pickerWindow.Position = UDim2.new(0.5, -90, 0.5, -60)
pickerWindow.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
pickerWindow.BorderColor3 = Theme.BorderBlue
pickerWindow.BorderSizePixel = 1
pickerWindow.Visible = false
pickerWindow.ZIndex = 20
pickerWindow.Parent = gui
table.insert(ColorObjects.BorderBlue, pickerWindow)

local pickerTitle = Instance.new("TextLabel")
pickerTitle.Size = UDim2.new(1, 0, 0, 20)
pickerTitle.Text = "Color Picker (RGB)"
pickerTitle.TextColor3 = Color3.new(1,1,1)
pickerTitle.Font = Theme.Font
pickerTitle.TextSize = 11
pickerTitle.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
pickerTitle.ZIndex = 20
pickerTitle.Parent = pickerWindow

local function createRGBInput(placeholder, xOffset)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 45, 0, 25)
    box.Position = UDim2.new(0, xOffset, 0, 35)
    box.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    box.BorderColor3 = Color3.fromRGB(65, 65, 65)
    box.Text = ""
    box.PlaceholderText = placeholder
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Font = Theme.Font
    box.TextSize = 12
    box.ZIndex = 20
    box.Parent = pickerWindow
    return box
end

local rInput = createRGBInput("R", 15)
local gInput = createRGBInput("G", 68)
local bInput = createRGBInput("B", 120)

local applyColorBtn = Instance.new("TextButton")
applyColorBtn.Size = UDim2.new(1, -30, 0, 25)
applyColorBtn.Position = UDim2.new(0, 15, 0, 75)
applyColorBtn.BackgroundColor3 = Color3.fromRGB(20, 120, 20)
applyColorBtn.Text = "Apply Color"
applyColorBtn.TextColor3 = Color3.new(1, 1, 1)
applyColorBtn.Font = Theme.Font
applyColorBtn.TextSize = 12
applyColorBtn.ZIndex = 20
applyColorBtn.Parent = pickerWindow

local activeThemeKey = nil
local activeDisplayBox = nil

applyColorBtn.MouseButton1Click:Connect(function()
    local r = tonumber(rInput.Text) or 255
    local g = tonumber(gInput.Text) or 255
    local b = tonumber(bInput.Text) or 255
    local finalColor = Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
    
    if activeThemeKey then
        updateThemeColor(activeThemeKey, finalColor)
        if activeDisplayBox then activeDisplayBox.BackgroundColor3 = finalColor end
        currentPresetName = "Custom"
        if _G.UpdateDropdownText then _G.UpdateDropdownText("Custom") end
    end
    pickerWindow.Visible = false
end)

local function UnloadCheat()
    if isUnloaded then return end
    isUnloaded = true
    MeleeAura_Disable()
    strafeEnabled, resetEnabled, autoTP, pressingE, autoReloadEnabled, autoWalkEnabled, adminCheckEnabled, autoClaimAllowanceEnabled, toolLoopActive = false, false, false, false, false, false, false, false, false
    DeactivateShadow()
    pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game) end)
    
    for _, c in pairs(RunningConnections) do 
        if typeof(c) == "RBXScriptConnection" then 
            pcall(function() c:Disconnect() end) 
        end 
    end
    table.clear(RunningConnections); table.clear(Keybinds)
    if HUD then HUD:Destroy() end
    if gui then gui:Destroy() end
end

-- MENU GROUP
local menuGroup = Instance.new("Frame")
menuGroup.Size = UDim2.new(1, -10, 0, 75)
menuGroup.BackgroundColor3 = Theme.MainBg
menuGroup.BorderColor3 = Color3.fromRGB(35, 35, 35)
menuGroup.Parent = settingsScroll
table.insert(ColorObjects.MainBg, menuGroup)

local menuTitle = Instance.new("TextLabel")
menuTitle.Size = UDim2.new(1, -10, 0, 20)
menuTitle.Position = UDim2.new(0, 6, 0, 2)
menuTitle.Text = "Menu"
menuTitle.TextColor3 = Theme.TextColor
menuTitle.Font = Theme.Font
menuTitle.TextSize = 12
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.BackgroundTransparency = 1
menuTitle.Parent = menuGroup
table.insert(ColorObjects.TextColor, menuTitle)

local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.new(1, -12, 0, 22)
unloadBtn.Position = UDim2.new(0, 6, 0, 24)
unloadBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
unloadBtn.BorderColor3 = Color3.fromRGB(45, 45, 45)
unloadBtn.Text = "Unload"
unloadBtn.TextColor3 = Theme.TextColor
unloadBtn.Font = Theme.Font
unloadBtn.TextSize = 12
unloadBtn.Parent = menuGroup
unloadBtn.MouseButton1Click:Connect(UnloadCheat)
table.insert(ColorObjects.TextColor, unloadBtn)

local bindRow = Instance.new("Frame")
bindRow.Size = UDim2.new(1, -12, 0, 20)
bindRow.Position = UDim2.new(0, 6, 0, 50)
bindRow.BackgroundTransparency = 1
bindRow.Parent = menuGroup

local bindLbl = Instance.new("TextLabel")
bindLbl.Size = UDim2.new(0, 150, 1, 0)
bindLbl.Text = "Menu bind"
bindLbl.TextColor3 = Theme.TextColor
bindLbl.Font = Theme.Font
bindLbl.TextSize = 12
bindLbl.TextXAlignment = Enum.TextXAlignment.Left
bindLbl.BackgroundTransparency = 1
bindLbl.Parent = bindRow
table.insert(ColorObjects.TextColor, bindLbl)

local menuBindBtn = Instance.new("TextButton")
menuBindBtn.Size = UDim2.new(0, 65, 0, 18)
menuBindBtn.Position = UDim2.new(1, -85, 0, 1)
menuBindBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
menuBindBtn.BorderColor3 = Color3.fromRGB(45, 45, 45)
menuBindBtn.Text = menuBindKey.Name:upper()
menuBindBtn.TextColor3 = Theme.TextColor
menuBindBtn.Font = Theme.Font
menuBindBtn.TextSize = 10
menuBindBtn.Parent = bindRow
table.insert(ColorObjects.TextColor, menuBindBtn)

local menuBindCancel = Instance.new("TextButton")
menuBindCancel.Size = UDim2.new(0, 14, 0, 14)
menuBindCancel.Position = UDim2.new(1, -15, 0, 3)
menuBindCancel.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
menuBindCancel.BorderSizePixel = 0
menuBindCancel.Text = "X"
menuBindCancel.TextColor3 = Color3.new(1, 1, 1)
menuBindCancel.Font = Enum.Font.SourceSansBold
menuBindCancel.TextSize = 10
menuBindCancel.Parent = bindRow

local menuListening = false
menuBindBtn.MouseButton1Click:Connect(function()
    if menuListening or isUnloaded then return end
    menuListening = true; menuBindBtn.Text = "[...]"; menuBindBtn.TextColor3 = Theme.BorderBlue
end)

menuBindCancel.MouseButton1Click:Connect(function() menuBindKey = Enum.KeyCode.Unknown; menuBindBtn.Text = "NONE"; menuBindBtn.TextColor3 = Theme.TextDim end)

local cMenuKey = UIS.InputBegan:Connect(function(input, gpe)
    if menuListening and not gpe and not isUnloaded then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            menuListening = false; menuBindKey = input.KeyCode; menuBindBtn.Text = menuBindKey.Name:upper(); menuBindBtn.TextColor3 = Theme.TextColor
        end
    end
end)
table.insert(RunningConnections, cMenuKey)

-- THEMES GROUP
local themesGroup = Instance.new("Frame")
themesGroup.Size = UDim2.new(1, -10, 0, 215)
themesGroup.BackgroundColor3 = Theme.MainBg
themesGroup.BorderColor3 = Color3.fromRGB(35, 35, 35)
themesGroup.Parent = settingsScroll
table.insert(ColorObjects.MainBg, themesGroup)

local themesTitle = Instance.new("TextLabel")
themesTitle.Size = UDim2.new(1, -10, 0, 20)
themesTitle.Position = UDim2.new(0, 6, 0, 2)
themesTitle.Text = "Themes"
themesTitle.TextColor3 = Theme.TextColor
themesTitle.Font = Theme.Font
themesTitle.TextSize = 12
themesTitle.TextXAlignment = Enum.TextXAlignment.Left
themesTitle.BackgroundTransparency = 1
themesTitle.Parent = themesGroup
table.insert(ColorObjects.TextColor, themesTitle)

local blueLine = Instance.new("Frame")
blueLine.Size = UDim2.new(1, 0, 0, 1.5)
blueLine.BackgroundColor3 = Theme.BorderBlue
blueLine.BorderSizePixel = 0
blueLine.Parent = themesGroup
table.insert(ColorObjects.BorderBlue, blueLine)

local function createThemeRow(text, themeKey, yPos)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 22)
    row.Position = UDim2.new(0, 6, 0, yPos)
    row.BackgroundTransparency = 1
    row.Parent = themesGroup
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 1, 0)
    lbl.Text = text
    lbl.TextColor3 = Theme.TextColor
    lbl.Font = Theme.Font
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.Parent = row
    table.insert(ColorObjects.TextColor, lbl)
    
    local colorBox = Instance.new("TextButton")
    colorBox.Size = UDim2.new(0, 30, 0, 15)
    colorBox.Position = UDim2.new(1, -30, 0, 3)
    colorBox.BackgroundColor3 = Theme[themeKey]
    colorBox.BorderColor3 = Color3.fromRGB(45, 45, 45)
    colorBox.Text = ""
    colorBox.Parent = row
    
    if themeKey == "BorderBlue" then table.insert(ColorObjects.BorderBlue, colorBox)
    elseif themeKey == "OutlineColor" then table.insert(ColorObjects.OutlineColor, colorBox) end
    
    colorBox.MouseButton1Click:Connect(function()
        activeThemeKey = themeKey
        activeDisplayBox = colorBox
        rInput.Text = tostring(math.floor(Theme[themeKey].R * 255))
        gInput.Text = tostring(math.floor(Theme[themeKey].G * 255))
        bInput.Text = tostring(math.floor(Theme[themeKey].B * 255))
        pickerWindow.Visible = true
    end)
end

createThemeRow("Background color", "MainBg", 24)
createThemeRow("Main color", "ContentBg", 48)
createThemeRow("Accent color", "BorderBlue", 72)
createThemeRow("Outline color", "OutlineColor", 96)
createThemeRow("Font color", "TextColor", 120)

local sepLine = Instance.new("Frame")
sepLine.Size = UDim2.new(1, -12, 0, 1)
sepLine.Position = UDim2.new(0, 6, 0, 146)
sepLine.BackgroundColor3 = Theme.OutlineColor
sepLine.BorderSizePixel = 0
sepLine.Parent = themesGroup
table.insert(ColorObjects.OutlineColor, sepLine)

local dropdownRow = Instance.new("Frame")
dropdownRow.Size = UDim2.new(1, -12, 0, 35)
dropdownRow.Position = UDim2.new(0, 6, 0, 150)
dropdownRow.BackgroundTransparency = 1
dropdownRow.Parent = themesGroup

local ddTitle = Instance.new("TextLabel")
ddTitle.Size = UDim2.new(1, 0, 0, 14)
ddTitle.Text = "Theme list"
ddTitle.TextColor3 = Theme.TextColor
ddTitle.Font = Theme.Font
ddTitle.TextSize = 11
ddTitle.TextXAlignment = Enum.TextXAlignment.Left
ddTitle.BackgroundTransparency = 1
ddTitle.Parent = dropdownRow
table.insert(ColorObjects.TextColor, ddTitle)

local ddBox = Instance.new("TextButton")
ddBox.Size = UDim2.new(1, 0, 0, 18)
ddBox.Position = UDim2.new(0, 0, 0, 16)
ddBox.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
ddBox.BorderColor3 = Color3.fromRGB(45, 45, 45)
ddBox.Text = "  Default"
ddBox.TextColor3 = Theme.TextColor
ddBox.Font = Theme.Font
ddBox.TextSize = 11
ddBox.TextXAlignment = Enum.TextXAlignment.Left
ddBox.Parent = dropdownRow
table.insert(ColorObjects.TextColor, ddBox)

_G.UpdateDropdownText = function(text)
    ddBox.Text = "  " .. text
end

local arrow = Instance.new("TextLabel")
arrow.Size = UDim2.new(0, 20, 1, 0)
arrow.Position = UDim2.new(1, -20, 0, 0)
arrow.Text = "▼"
arrow.TextColor3 = Theme.TextDim
arrow.Font = Theme.Font
arrow.TextSize = 10
arrow.BackgroundTransparency = 1
arrow.Parent = ddBox

local ddMenu = Instance.new("Frame")
ddMenu.Size = UDim2.new(1, 0, 0, 80)
ddMenu.Position = UDim2.new(0, 0, 1, 0)
ddMenu.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ddMenu.BorderColor3 = Color3.fromRGB(50, 50, 50)
ddMenu.Visible = false
ddMenu.ZIndex = 15
ddMenu.Parent = ddBox

local ddLayout = Instance.new("UIListLayout")
ddLayout.Parent = ddMenu

local function createDropdownItem(name)
    local item = Instance.new("TextButton")
    item.Size = UDim2.new(1, 0, 0, 20)
    item.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    item.BorderSizePixel = 0
    item.Text = "  " .. name
    item.TextColor3 = Color3.fromRGB(200, 200, 200)
    item.Font = Theme.Font
    item.TextSize = 11
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.ZIndex = 15
    item.Parent = ddMenu
    
    item.MouseButton1Click:Connect(function()
        ddBox.Text = "  " .. name
        ddMenu.Visible = false
        applyPreset(name)
    end)
end

createDropdownItem("Default")
createDropdownItem("Vampire Red")
createDropdownItem("Neon Midnight")
createDropdownItem("Sakura Pastel")

ddBox.MouseButton1Click:Connect(function() ddMenu.Visible = not ddMenu.Visible end)

local setDefaultBtn = Instance.new("TextButton")
setDefaultBtn.Size = UDim2.new(1, -12, 0, 22)
setDefaultBtn.Position = UDim2.new(0, 6, 0, 188)
setDefaultBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
setDefaultBtn.BorderColor3 = Color3.fromRGB(45, 45, 45)
setDefaultBtn.Text = "Set as default"
setDefaultBtn.TextColor3 = Theme.TextColor
setDefaultBtn.Font = Theme.Font
setDefaultBtn.TextSize = 12
setDefaultBtn.Parent = themesGroup
table.insert(ColorObjects.TextColor, setDefaultBtn)

setDefaultBtn.MouseButton1Click:Connect(function()
    if currentPresetName == "Custom" then
        setDefaultBtn.Text = "Can't default custom colors!"
        task.wait(1.5)
        setDefaultBtn.Text = "Set as default"
    else
        saveDefaultTheme()
        setDefaultBtn.Text = "Saved Successfully!"
        task.wait(1.5)
        setDefaultBtn.Text = "Set as default"
    end
end)

settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 310)

------------------------------------------------
-- GLOBAL KEYBIND & ENGINE LISTENERS
------------------------------------------------
local cGlobalKey = UIS.InputBegan:Connect(function(input, gpe)
    if not gpe and input.UserInputType == Enum.UserInputType.Keyboard and not isUnloaded then
        if Keybinds[input.KeyCode] then Keybinds[input.KeyCode]() end
    end
end)
table.insert(RunningConnections, cGlobalKey)

local cHb = RunService.Heartbeat:Connect(function(deltaTime)
    if isUnloaded then return end
    if not Shadow_Active or not Shadow_Usable then
        if not Shadow_Active and Char then
            for _, v in pairs(Char:GetDescendants()) do if v:IsA("BasePart") and v.Transparency == 0.5 then v.Transparency = 0 end end
        end
        WarningText.Visible = false; return
    end
    ShadowStep(deltaTime)
end)
table.insert(RunningConnections, cHb)

local cRs = RunService.RenderStepped:Connect(function()
    if isUnloaded or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrpObj = player.Character.HumanoidRootPart
    xyzLabel.Text = string.format("%.0f, %.0f, %.0f", hrpObj.Position.X, hrpObj.Position.Y, hrpObj.Position.Z)
    
    if autoWalkEnabled and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
        pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game) end)
    end
    if strafeEnabled then
        local target = Players:FindFirstChild(targetBox.Text)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then 
            hrpObj.CFrame = target.Character.HumanoidRootPart.CFrame + (target.Character.HumanoidRootPart.CFrame.LookVector * 3) 
        end
    end
    if autoTP and selectedLocation and locations[selectedLocation] then hrpObj.CFrame = CFrame.new(locations[selectedLocation]) end
end)
table.insert(RunningConnections, cRs)

local dragging, dragStart, startPos
local cDrag1 = mainFrame.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = i.Position; startPos = mainFrame.Position end end)
local cDrag2 = UIS.InputChanged:Connect(function(i) 
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end 
end)
local cDrag3 = UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
table.insert(RunningConnections, cDrag1) table.insert(RunningConnections, cDrag2) table.insert(RunningConnections, cDrag3)

local cIdle = player.Idled:Connect(function() if isUnloaded then return end; pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end) end)
table.insert(RunningConnections, cIdle)

local cToggle = UIS.InputBegan:Connect(function(i, gpe)
    if not gpe and i.KeyCode == menuBindKey and not isUnloaded and menuBindKey ~= Enum.KeyCode.Unknown then
        uiVisible = not uiVisible; mainFrame.Visible = uiVisible
    end
end)
table.insert(RunningConnections, cToggle)

loadDefaultTheme()
