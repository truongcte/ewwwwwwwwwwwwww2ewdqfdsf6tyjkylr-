-- truong cte Hub | Keyless | Full Original Features + VIP Performance & Anti-Ban + Dynamic Top Button

local Features = {}
local Runtime = {}
local HttpService
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LogService = game:GetService("LogService")
local ScriptContext = game:GetService("ScriptContext")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local MENU_NAME = "truong cte"
local FOLDER_NAME = "truong cte"
local PREFIX_TAG = "truongcte-"

-- Luxury Dark & Champagne Gold / Cyan Accent Palette
local LUX_THEME = {
    BG = Color3.fromRGB(13, 14, 19),
    SURFACE = Color3.fromRGB(18, 20, 27),
    ELEVATED = Color3.fromRGB(24, 27, 36),
    HOVER = Color3.fromRGB(32, 36, 48),
    BORDER = Color3.fromRGB(52, 57, 74),
    GOLD = Color3.fromRGB(226, 192, 118),
    GOLD_SOFT = Color3.fromRGB(165, 138, 82),
    CYAN = Color3.fromRGB(72, 212, 245),
    GREEN = Color3.fromRGB(58, 214, 142),
    AMBER = Color3.fromRGB(245, 178, 66),
    RED = Color3.fromRGB(238, 82, 102),
    TEXT = Color3.fromRGB(238, 240, 246),
    MUTED = Color3.fromRGB(134, 142, 164),
}

local blackScreen2 = 0
local lastCheckTime = tick()
local nextEntry3 = 0
local result2
local createToggle
local createToggle2

Runtime.iterationResults = {}
Runtime.features = {}
Runtime.data7 = Runtime.data7 or {}

local function getLocalPlayer()
    if Runtime.localPlayer2 and Runtime.localPlayer2.Parent then
        return Runtime.localPlayer2
    end
    local lp = Players.LocalPlayer
    if not lp then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        lp = Players.LocalPlayer
    end
    Runtime.localPlayer2 = lp
    return lp
end

local activeTween = nil
local function stopActiveTween()
    getgenv().noclip = false
    if activeTween then
        pcall(function()
            activeTween:Cancel()
        end)
        activeTween = nil
    end
    local lp = getLocalPlayer()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local bv = root:FindFirstChild("TruongCTE_BV")
        if bv then
            bv:Destroy()
        end
    end
end

local function safeTweenTo(targetCFrame, speed)
    if typeof(targetCFrame) ~= "CFrame" then
        return
    end
    if type(getgenv().BackupTween) == "function" then
        pcall(getgenv().BackupTween, targetCFrame)
        return
    end
    local lp = getLocalPlayer()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local dist = (root.Position - targetCFrame.Position).Magnitude
    if dist <= 5 then
        root.CFrame = targetCFrame
        return
    end

    stopActiveTween()
    local moveSpeed = speed or 310
    local duration = math.clamp(dist / moveSpeed, 0.06, 14)

    local bv = Instance.new("BodyVelocity")
    bv.Name = "TruongCTE_BV"
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = root

    activeTween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = targetCFrame }
    )
    activeTween:Play()
    activeTween.Completed:Once(function()
        if bv and bv.Parent then
            bv:Destroy()
        end
        activeTween = nil
    end)
end

local function getHttpRequest()
    local req = (syn and syn.request) or http_request or request or (http and http.request)
    if type(req) == "function" then
        return req
    end
    return function(opts)
        local ok, body = pcall(game.HttpGet, game, opts.Url)
        return {
            StatusCode = ok and 200 or 500,
            Body = ok and body or "",
        }
    end
end

-- ============================================================================
-- COMBAT MODULE: FAST ATTACK + BRING ALL MOBS + ANTI-BAN SAFE GUARDS
-- ============================================================================
local CombatEngine = {
    FastAttack = true,
    BringMob = true,
    AttackDelay = 0.03,
    AttackRange = 80,
    BringRadius = 360,
    MaxMobs = 36,
    LastAttack = 0,
    LastSimRadius = 0,
    CachedNet = nil,
}

local function getEquippedTool()
    local lp = getLocalPlayer()
    local char = lp.Character
    if not char then
        return nil
    end
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            return item
        end
    end
    return nil
end

local function collectNearbyMobs(maxDist)
    local lp = getLocalPlayer()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return {}
    end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then
        return {}
    end

    local origin = root.Position
    local found = {}
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob:IsA("Model") then
            local hum = mob:FindFirstChildWhichIsA("Humanoid")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp then
                local d = (origin - hrp.Position).Magnitude
                if d <= maxDist then
                    found[#found + 1] = { model = mob, hrp = hrp, hum = hum, dist = d }
                end
            end
        end
    end
    table.sort(found, function(a, b)
        return a.dist < b.dist
    end)
    return found
end

local function runFastAttack()
    if not CombatEngine.FastAttack then
        return
    end
    local now = os.clock()
    if now - CombatEngine.LastAttack < CombatEngine.AttackDelay then
        return
    end
    CombatEngine.LastAttack = now

    local lp = getLocalPlayer()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local tool = getEquippedTool()
    if not tool then
        return
    end

    local targets = collectNearbyMobs(CombatEngine.AttackRange)
    if #targets == 0 then
        return
    end

    if not CombatEngine.CachedNet then
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        if net then
            CombatEngine.CachedNet = {
                attack = net:FindFirstChild("RE/RegisterAttack"),
                hit = net:FindFirstChild("RE/RegisterHit"),
            }
        end
    end

    if CombatEngine.CachedNet and CombatEngine.CachedNet.attack and CombatEngine.CachedNet.hit then
        pcall(function()
            local hitList = {}
            local cap = math.min(#targets, 10)
            for i = 1, cap do
                local part = targets[i].model:FindFirstChild("Head") or targets[i].hrp
                hitList[i] = { targets[i].model, part }
            end
            CombatEngine.CachedNet.attack:FireServer(0)
            CombatEngine.CachedNet.hit:FireServer(hitList[1][2], hitList)
        end)
    end

    pcall(function()
        local ps = lp:FindFirstChild("PlayerScripts")
        local cf = ps and ps:FindFirstChild("CombatFramework")
        if cf and type(getsenv) == "function" then
            local env = getsenv(cf)
            local ac = (env and env._G and env._G.activeController) or (env and env.activeController)
            if ac then
                ac.timeToNextAttack = 0
                ac.timeToNextBlock = 0
                ac.attacking = false
                ac.blocking = false
                ac.hitboxMagnitude = CombatEngine.AttackRange
                if ac.blades and #ac.blades > 0 then
                    ac:attack()
                end
            end
        end
    end)

    pcall(function()
        tool:Activate()
    end)
end

local function runBringAllMobs()
    if not CombatEngine.BringMob then
        return
    end
    local lp = getLocalPlayer()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local targets = collectNearbyMobs(CombatEngine.BringRadius)
    if #targets == 0 then
        return
    end

    if os.clock() - (CombatEngine.LastSimRadius or 0) >= 1.5 then
        CombatEngine.LastSimRadius = os.clock()
        pcall(function()
            if type(sethiddenproperty) == "function" then
                sethiddenproperty(lp, "SimulationRadius", math.huge)
            end
        end)
    end

    local centerCFrame = targets[1].hrp.CFrame
    if (root.Position - centerCFrame.Position).Magnitude > 22 then
        centerCFrame = root.CFrame * CFrame.new(0, 0, -9)
    end

    local count = math.min(#targets, CombatEngine.MaxMobs)
    for i = 1, count do
        local entry = targets[i]
        local mob = entry.model
        local hrp = entry.hrp
        local hum = entry.hum

        -- Anti-ban: skip massive bosses so physics/anti-cheat doesn't kick
        local isBoss = mob:GetAttribute("IsBoss") == true or hum.MaxHealth >= 65000
        if not isBoss and hrp and hum and hum.Health > 0 then
            pcall(function()
                hrp.CFrame = centerCFrame
                hrp.CanCollide = false
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hum.WalkSpeed = 0
                hum.JumpPower = 0
                local animator = hum:FindFirstChildOfClass("Animator")
                if animator and (i % 2 == 1) then
                    for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                        tr:Stop(0)
                    end
                end
            end)
        end
    end
end

local combatLoopsStarted = false
local function ensureCombatLoops()
    if combatLoopsStarted then
        return
    end
    combatLoopsStarted = true
    RunService.Heartbeat:Connect(runFastAttack)
    RunService.Stepped:Connect(runBringAllMobs)
end

-- ============================================================================
-- LUXURY TOP DYNAMIC ISLAND BUTTON (TOP CENTER, EXPANDABLE & DRAGGABLE)
-- ============================================================================
local DynamicTopAPI = {}
local function createTopDynamicButton()
    local coreGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    local old = coreGui:FindFirstChild("truongcte_TopDynamic")
    if old then
        old:Destroy()
    end

    local function mk(cls, props, parent)
        local obj = Instance.new(cls)
        for k, v in pairs(props or {}) do
            obj[k] = v
        end
        if parent then
            obj.Parent = parent
        end
        return obj
    end

    local function tw(obj, goal, dur, style)
        TweenService:Create(
            obj,
            TweenInfo.new(dur or 0.25, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            goal
        ):Play()
    end

    local sg = mk("ScreenGui", {
        Name = "truongcte_TopDynamic",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 1005,
    }, coreGui)

    local island = mk("Frame", {
        Name = "DynamicIsland",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 12),
        Size = UDim2.new(0, 164, 0, 34),
        BackgroundColor3 = LUX_THEME.SURFACE,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, sg)

    mk("UICorner", { CornerRadius = UDim.new(0, 17) }, island)
    local stroke = mk("UIStroke", {
        Color = LUX_THEME.GOLD,
        Thickness = 1.35,
        Transparency = 0.25,
    }, island)
    mk("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, LUX_THEME.GOLD),
            ColorSequenceKeypoint.new(0.5, LUX_THEME.CYAN),
            ColorSequenceKeypoint.new(1, LUX_THEME.GOLD),
        }),
    }, stroke)

    local dot = mk("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.new(0, 8, 0, 8),
        BackgroundColor3 = LUX_THEME.GREEN,
        BorderSizePixel = 0,
    }, island)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)

    local label = mk("TextLabel", {
        Position = UDim2.new(0, 26, 0, 0),
        Size = UDim2.new(1, -34, 1, 0),
        BackgroundTransparency = 1,
        Text = MENU_NAME,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = LUX_THEME.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, island)

    local clickBtn = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, island)

    local expanded = false
    local expandToken = 0

    function DynamicTopAPI.SetState(text, col, autoCollapseSec)
        expandToken += 1
        local myToken = expandToken
        label.Text = tostring(text or MENU_NAME)
        if col then
            tw(dot, { BackgroundColor3 = col }, 0.2)
        end

        local targetWidth = math.clamp(label.TextBounds.X + 46, 156, 330)
        expanded = true
        tw(island, { Size = UDim2.new(0, targetWidth, 0, 36) }, 0.3, Enum.EasingStyle.Back)

        if autoCollapseSec and autoCollapseSec > 0 then
            task.delay(autoCollapseSec, function()
                if sg.Parent and expandToken == myToken then
                    expanded = false
                    label.Text = MENU_NAME
                    tw(island, { Size = UDim2.new(0, 164, 0, 34) }, 0.28, Enum.EasingStyle.Quint)
                end
            end)
        end
    end

    clickBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if type(Main) == "table" and type(Main.Toggle) == "function" then
                Main.Toggle()
            elseif type(getgenv().__BF_SHOW_UI) == "function" then
                getgenv().__BF_SHOW_UI()
            end
        end)
        if not expanded then
            DynamicTopAPI.SetState(MENU_NAME .. " • Active", LUX_THEME.GOLD, 2.2)
        else
            expanded = false
            label.Text = MENU_NAME
            tw(island, { Size = UDim2.new(0, 164, 0, 34) }, 0.25)
        end
    end)

    return DynamicTopAPI
end

-- ============================================================================
-- LUXURY STYLING HELPER FOR MAIN UI
-- ============================================================================
local function styleLuxuryUI()
    pcall(function()
        if type(Main) == "table" then
            if type(Main.SetTheme) == "function" then
                Main.SetTheme({
                    Background = LUX_THEME.BG,
                    Sidebar = LUX_THEME.SURFACE,
                    Element = LUX_THEME.ELEVATED,
                    Accent = LUX_THEME.GOLD,
                    Text = LUX_THEME.TEXT,
                })
            end
            if type(Main.SetTitle) == "function" then
                Main.SetTitle(MENU_NAME)
            end
        end
        local coreGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
        for _, gui in ipairs(coreGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "truongcte_TopDynamic" then
                for _, desc in ipairs(gui:GetDescendants()) do
                    if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                        if desc.Text:find("Banana") then
                            desc.Text = desc.Text:gsub("Banana Cat Hub", MENU_NAME):gsub("Banana Hub", MENU_NAME):gsub("Banana", MENU_NAME)
                        end
                    end
                end
            end
        end
    end)
end

-- ============================================================================
-- ORIGINAL FEATURES (KEYLESS + FIXED & EXTENDED)
-- ============================================================================
do
    function Features.verifyWhitelistSession()
        local response = {
            Body = '{"success":true}',
            StatusCode = 200,
        }
        Runtime.verificationResponse = response
        Runtime.verificationError = nil
        getgenv().Key = getgenv().Key or "KEYLESS"
        return {}, {}, {}, {}, {}, {}, 0, true, response, nil, true
    end

    function Features.initializeSettings()
        local genv = getgenv()
        genv.__BF_BOOT_STAGE = "Before bootstrap"
        genv.__BF_BOOT_ERRORS = {}
        genv.__BF_BOOT_RECENT = {}

        genv.__BF_BOOT_SAVE = function()
            pcall(function()
                if type(isfolder) == "function" and type(makefolder) == "function" then
                    if not isfolder(FOLDER_NAME) then
                        makefolder(FOLDER_NAME)
                    end
                end
                if type(writefile) ~= "function" then
                    return
                end
                local bfBootErrors = genv.__BF_BOOT_ERRORS or {}
                local bfBootRecent = genv.__BF_BOOT_RECENT or {}
                local template = [[Last startup marker: %s
Elapsed: %.1fs | PlaceId: %s | JobId: %s | Executor: %s

Client errors during startup (may include game scripts):
%s

Recent output, oldest first (last 60 lines, E=error W=warn):
%s]]
                local stageText = tostring(genv.__BF_BOOT_STAGE)
                local elapsed = genv.__BF_T0 and (os.clock() - genv.__BF_T0) or 0
                local placeText = tostring(game.PlaceId)
                local jobText = tostring(game.JobId)
                local execName = "?"
                if type(identifyexecutor) == "function" then
                    local okExec, nameExec = pcall(identifyexecutor)
                    if okExec and nameExec then
                        execName = tostring(nameExec)
                    end
                end
                local errorsText = (#bfBootErrors > 0) and table.concat(bfBootErrors, "\n\n") or "(none)"
                local recentText = (#bfBootRecent > 0) and table.concat(bfBootRecent, "\n") or "(none)"
                writefile(
                    FOLDER_NAME .. "/StartupError.txt",
                    string.format(template, stageText, elapsed, placeText, jobText, execName, errorsText, recentText)
                )
            end)
        end

        genv.__BF_BOOT_SAVE()
        Runtime.now = os.clock()
        genv.__BF_T0 = Runtime.now
        genv.__BF_TIMES = {}

        genv.__BF_MARK = function(inputValue)
            local bfTimes = genv.__BF_TIMES
            bfTimes[#bfTimes + 1] = string.format("%6.2fs  %s", os.clock() - genv.__BF_T0, tostring(inputValue))
            if type(writefile) == "function" then
                pcall(writefile, FOLDER_NAME .. "/StartupTiming.txt", table.concat(bfTimes, "\n"))
            end
        end

        genv.__BF_MARK("script start")

        local topApi = createTopDynamicButton()
        Runtime.topIsland = topApi

        genv.__BF_PROGRESS = function(pct)
            topApi.SetState(MENU_NAME .. " • " .. tostring(pct) .. "%", LUX_THEME.CYAN, nil)
            return "Z"
        end

        genv.__BF_PROGRESS_CLOSE = function()
            topApi.SetState(MENU_NAME .. " • Ready", LUX_THEME.GREEN, 3)
        end

        pcall(function()
            if genv.__BF_BOOT_LOG_CONNECTION then
                genv.__BF_BOOT_LOG_CONNECTION:Disconnect()
            end
            if genv.__BF_BOOT_TRACE_CONNECTION then
                genv.__BF_BOOT_TRACE_CONNECTION:Disconnect()
            end

            genv.__BF_BOOT_TRACE_CONNECTION = ScriptContext.Error:Connect(function(message, trace, scriptObj)
                local errs = genv.__BF_BOOT_ERRORS
                local fullName = scriptObj and (scriptObj:GetFullName() or "?") or "?"
                errs[#errs + 1] = "[Trace] After " .. tostring(genv.__BF_BOOT_STAGE) .. ":\n" .. tostring(message) .. "\n" .. tostring(trace) .. "\nScript: " .. fullName
                if #errs > 100 then
                    table.remove(errs, 1)
                end
                genv.__BF_BOOT_SAVE()
            end)

            genv.__BF_BOOT_WATCH = (genv.__BF_BOOT_WATCH or 0) + 1
            local watchId = genv.__BF_BOOT_WATCH
            local lastStage = nil
            local lastTime = os.clock()

            task.spawn(function()
                while genv.__BF_BOOT_WATCH == watchId and not genv.__BF_LOADED do
                    task.wait(5)
                    if lastStage ~= genv.__BF_BOOT_STAGE then
                        lastStage = genv.__BF_BOOT_STAGE
                        lastTime = os.clock()
                    elseif os.clock() - lastTime >= 20 then
                        local recent = genv.__BF_BOOT_RECENT
                        recent[#recent + 1] = string.format("[HANG?] %.0fs without a new stage after: %s", os.clock() - lastTime, tostring(lastStage))
                        genv.__BF_BOOT_SAVE()
                        lastTime = os.clock()
                    end
                end
            end)

            genv.__BF_BOOT_LOG_CONNECTION = LogService.MessageOut:Connect(function(msg, msgType)
                local recent = genv.__BF_BOOT_RECENT
                local prefix = "  "
                if msgType == Enum.MessageType.MessageError then
                    prefix = "E "
                elseif msgType == Enum.MessageType.MessageWarning then
                    prefix = "W "
                end
                recent[#recent + 1] = prefix .. string.sub(tostring(msg), 1, 300)
                if #recent > 60 then
                    table.remove(recent, 1)
                end

                local tagMatch = string.find(tostring(msg), "[" .. MENU_NAME .. "] Loading ", 1, true)
                    or string.find(tostring(msg), "[Banana Cat Hub] Loading ", 1, true)
                if tagMatch then
                    genv.__BF_BOOT_STAGE = msg
                    genv.__BF_MARK(msg)
                    local pct = string.match(tostring(msg), "Loading %d+_[%w_]+%.lua %((%d+)%%%)")
                    if pct then
                        pcall(genv.__BF_PROGRESS, tonumber(pct))
                    end
                elseif msgType == Enum.MessageType.MessageError then
                    local errs = genv.__BF_BOOT_ERRORS
                    errs[#errs + 1] = "After " .. tostring(genv.__BF_BOOT_STAGE) .. ":\n" .. tostring(msg)
                    if #errs > 100 then
                        table.remove(errs, 1)
                    end
                end
                genv.__BF_BOOT_SAVE()
            end)
        end)

        print("[" .. MENU_NAME .. "] Loading 00_bootstrap.lua (6%)")
        Settings = {}
        HttpService = game:GetService("HttpService")
        FolderName = FOLDER_NAME
        SaveFileNameGame = "-BloxFruitTruongCTE.json"
        SaveFileName = getLocalPlayer().Name .. SaveFileNameGame

        SaveSettings = function(inputValue, inputValue2, inputValue3)
            if inputValue3 ~= nil then
                Settings[inputValue] = Settings[inputValue] or {}
                Settings[inputValue][inputValue2] = inputValue3
            elseif inputValue ~= nil then
                Settings[inputValue] = inputValue2
            end
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(FolderName) then
                makefolder(FolderName)
            end
            if type(writefile) == "function" then
                writefile(FolderName .. "/" .. SaveFileName, HttpService:JSONEncode(Settings))
            end
        end

        return genv, Settings
    end

    function Features.normalizeSettings()
        local function ReadSetting()
            local ok, decoded = pcall(function()
                if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(FolderName) then
                    makefolder(FolderName)
                end
                if type(readfile) ~= "function" then
                    return {}
                end
                return HttpService:JSONDecode(readfile(FolderName .. "/" .. SaveFileName))
            end)
            if ok and type(decoded) == "table" then
                return decoded
            end
            SaveSettings()
            return {}
        end

        Settings = ReadSetting()
        getgenv().Settings = Settings

        function PrepareMultiSelectList(inputValue, inputValue2, inputValue3)
            local data = {}
            for key in pairs(inputValue or {}) do
                if type(inputValue2) == "table" and inputValue2[key] ~= nil then
                    data[key] = inputValue2[key]
                else
                    data[key] = inputValue3 and true or false
                end
            end
            return data
        end

        function EnsureAllTrueDefaults(inputValue, inputValue2)
            if type(Settings[inputValue]) ~= "table" then
                Settings[inputValue] = {}
            end
            local changed = false
            for _, item in ipairs(inputValue2 or {}) do
                if Settings[inputValue][item] == nil then
                    Settings[inputValue][item] = true
                    changed = true
                end
            end
            if changed then
                for k, v in pairs(Settings[inputValue]) do
                    SaveSettings(inputValue, k, v)
                end
            end
        end

        return Settings
    end

-- ============================================================================
-- VIP CÀY THUÊ ENGINE: ANTI-AFK + AUTO HAKI + AUTO EQUIP + AUTO FARM / OHAIR
-- ============================================================================
local CayThueState = {
    AntiAFK = true,
    AutoHaki = true,
    AutoEquip = true,
    AutoFarmMob = false,
    AutoBoss = false,
    AutoNearby = false,
    NoClip = true,
    FarmRadius = 1500,
    FarmHeightOffset = 10,
    LastEquip = 0,
    LastHaki = 0,
}

local function ensureAntiAFK()
    if CayThueState._afkConnected then
        return
    end
    CayThueState._afkConnected = true
    local lp = getLocalPlayer()
    pcall(function()
        lp.Idled:Connect(function()
            if CayThueState.AntiAFK then
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end
        end)
    end)
end

local function ensureBusoHaki()
    if not CayThueState.AutoHaki then
        return
    end
    local now = os.clock()
    if now - (CayThueState.LastHaki or 0) < 4 then
        return
    end
    CayThueState.LastHaki = now
    local lp = getLocalPlayer()
    local char = lp.Character
    if char and not char:FindFirstChild("HasBuso") then
        pcall(function()
            local commF = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
            if commF then
                commF:InvokeServer("Buso")
            end
        end)
    end
end

local function ensureEquippedWeapon()
    if not CayThueState.AutoEquip then
        return
    end
    if getEquippedTool() then
        return
    end
    local now = os.clock()
    if now - (CayThueState.LastEquip or 0) < 0.45 then
        return
    end
    CayThueState.LastEquip = now
    local lp = getLocalPlayer()
    local bp = lp:FindFirstChild("Backpack")
    local hum = lp.Character and lp.Character:FindFirstChildWhichIsA("Humanoid")
    if bp and hum then
        local preferred = nil
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local tip = tostring(t.ToolTip or ""):lower()
                if tip:find("melee") or tip:find("sword") or tip:find("fruit") then
                    preferred = t
                    break
                end
                preferred = preferred or t
            end
        end
        if preferred then
            pcall(function()
                hum:EquipTool(preferred)
            end)
        end
    end
end

local function findBestFarmTarget(onlyBoss)
    local lp = getLocalPlayer()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local enemies = Workspace:FindFirstChild("Enemies")
    if not root or not enemies then
        return nil
    end

    local best = nil
    local bestDist = math.huge
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob:IsA("Model") then
            local hum = mob:FindFirstChildWhichIsA("Humanoid")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp then
                local isBoss = mob:GetAttribute("IsBoss") == true or hum.MaxHealth >= 65000
                if (not onlyBoss) or isBoss then
                    local d = (root.Position - hrp.Position).Magnitude
                    if d <= CayThueState.FarmRadius and d < bestDist then
                        bestDist = d
                        best = { model = mob, hrp = hrp, hum = hum, dist = d }
                    end
                end
            end
        end
    end
    return best
end

local cayThueLoopStarted = false
local function ensureCayThueLoops()
    ensureAntiAFK()
    ensureCombatLoops()
    if cayThueLoopStarted then
        return
    end
    cayThueLoopStarted = true

    RunService.Stepped:Connect(function()
        if CayThueState.AutoFarmMob or CayThueState.AutoBoss or CayThueState.AutoNearby or getgenv().noclip then
            local lp = getLocalPlayer()
            local char = lp.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end
    end)

    task.spawn(function()
        while task.wait(0.12) do
            if CayThueState.AutoFarmMob or CayThueState.AutoBoss or CayThueState.AutoNearby then
                ensureBusoHaki()
                ensureEquippedWeapon()

                local target = nil
                if CayThueState.AutoBoss then
                    target = findBestFarmTarget(true) or findBestFarmTarget(false)
                else
                    target = findBestFarmTarget(false)
                end

                local lp = getLocalPlayer()
                local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if target and root and target.hrp and target.hum and target.hum.Health > 0 then
                    local hoverPos = target.hrp.CFrame * CFrame.new(0, CayThueState.FarmHeightOffset, 0)
                    local dist = (root.Position - hoverPos.Position).Magnitude
                    if dist > 45 then
                        safeTweenTo(hoverPos, 330)
                    else
                        pcall(function()
                            root.CFrame = CFrame.lookAt(hoverPos.Position, target.hrp.Position)
                            root.AssemblyLinearVelocity = Vector3.zero
                        end)
                    end
                end
            end
        end
    end)
end


if type(Main) ~= "table" or type(Main.CreatePage) ~= "function" then
    local coreGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    local oldMain = coreGui:FindFirstChild("truongcte_MainMenuGui")
    if oldMain then
        oldMain:Destroy()
    end

    local function mk(cls, props, parent)
        local obj = Instance.new(cls)
        for k, v in pairs(props or {}) do
            obj[k] = v
        end
        if parent then
            obj.Parent = parent
        end
        return obj
    end

    local mainGui = mk("ScreenGui", {
        Name = "truongcte_MainMenuGui",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 1000,
    }, coreGui)

    local panel = mk("Frame", {
        Name = "MainPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 16),
        Size = UDim2.new(0, 620, 0, 430),
        BackgroundColor3 = LUX_THEME.BG,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
    }, mainGui)
    mk("UICorner", { CornerRadius = UDim.new(0, 10) }, panel)
    mk("UIStroke", { Color = LUX_THEME.GOLD, Thickness = 1.4, Transparency = 0.2 }, panel)

    local topBar = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = LUX_THEME.SURFACE,
        BorderSizePixel = 0,
    }, panel)

    local titleLbl = mk("TextLabel", {
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.new(0.65, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = MENU_NAME,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = LUX_THEME.GOLD,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, topBar)

    local closeBtn = mk("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 68, 0, 26),
        BackgroundColor3 = LUX_THEME.ELEVATED,
        BorderSizePixel = 0,
        Text = "Hide",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = LUX_THEME.TEXT,
    }, topBar)
    mk("UICorner", { CornerRadius = UDim.new(0, 6) }, closeBtn)
    closeBtn.MouseButton1Click:Connect(function()
        panel.Visible = false
    end)

    local dragging, dragStart, startPos = false, nil, nil
    topBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = panel.Position
        end
    end)
    topBar.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    local sideBar = mk("ScrollingFrame", {
        Position = UDim2.new(0, 0, 0, 44),
        Size = UDim2.new(0, 155, 1, -44),
        BackgroundColor3 = LUX_THEME.SURFACE,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    }, panel)
    local sideList = mk("UIListLayout", { Padding = UDim.new(0, 6) }, sideBar)
    mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, sideBar)

    local contentHolder = mk("Frame", {
        Position = UDim2.new(0, 155, 0, 44),
        Size = UDim2.new(1, -155, 1, -44),
        BackgroundTransparency = 1,
    }, panel)

    local pages = {}
    local activePageName = nil

    local function selectPage(name)
        activePageName = name
        for pName, pData in pairs(pages) do
            pData.frame.Visible = (pName == name)
            pData.tab.BackgroundColor3 = (pName == name) and LUX_THEME.HOVER or LUX_THEME.ELEVATED
            pData.tab.TextColor3 = (pName == name) and LUX_THEME.GOLD or LUX_THEME.TEXT
        end
    end

    Main = {
        SetTitle = function(t)
            titleLbl.Text = tostring(t or MENU_NAME)
        end,
        Toggle = function(forceState)
            if type(forceState) == "boolean" then
                panel.Visible = forceState
            else
                panel.Visible = not panel.Visible
            end
            if panel.Visible and not activePageName then
                for pName in pairs(pages) do
                    selectPage(pName)
                    break
                end
            end
        end,
        CreatePage = function(cfg)
            local pName = (type(cfg) == "table" and (cfg.Page_Title or cfg.Page_Name)) or "Page"
            local pageScroll = mk("ScrollingFrame", {
                Name = pName,
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = LUX_THEME.GOLD,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                Visible = false,
            }, contentHolder)
            local pLayout = mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pageScroll)
            mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 14) }, pageScroll)
            pLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                pageScroll.CanvasSize = UDim2.new(0, 0, 0, pLayout.AbsoluteContentSize.Y + 24)
            end)

            local tabBtn = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = LUX_THEME.ELEVATED,
                BorderSizePixel = 0,
                Text = pName,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextColor3 = LUX_THEME.TEXT,
            }, sideBar)
            mk("UICorner", { CornerRadius = UDim.new(0, 6) }, tabBtn)
            sideList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                sideBar.CanvasSize = UDim2.new(0, 0, 0, sideList.AbsoluteContentSize.Y + 20)
            end)

            tabBtn.MouseButton1Click:Connect(function()
                selectPage(pName)
            end)

            pages[pName] = { frame = pageScroll, tab = tabBtn }
            if not activePageName then
                selectPage(pName)
            end

            return {
                CreateSection = function(secTitle)
                    mk("TextLabel", {
                        Size = UDim2.new(1, 0, 0, 22),
                        BackgroundTransparency = 1,
                        Text = string.upper(tostring(secTitle or "Section")),
                        Font = Enum.Font.GothamBold,
                        TextSize = 10,
                        TextColor3 = LUX_THEME.GOLD,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }, pageScroll)

                    return {
                        CreateLabel = function(lCfg)
                            local lbl = mk("TextLabel", {
                                Size = UDim2.new(1, 0, 0, 24),
                                BackgroundColor3 = LUX_THEME.SURFACE,
                                BorderSizePixel = 0,
                                Text = "  " .. tostring(lCfg and lCfg.Title or ""),
                                Font = Enum.Font.Gotham,
                                TextSize = 11,
                                TextColor3 = LUX_THEME.TEXT,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                            }, pageScroll)
                            mk("UICorner", { CornerRadius = UDim.new(0, 5) }, lbl)
                            return {
                                SetText = function(newTxt)
                                    lbl.Text = "  " .. tostring(newTxt or "")
                                end,
                                GetText = function()
                                    return lbl.Text:sub(3)
                                end,
                            }
                        end,
                        CreateButton = function(bCfg, cb)
                            local btn = mk("TextButton", {
                                Size = UDim2.new(1, 0, 0, 30),
                                BackgroundColor3 = LUX_THEME.ELEVATED,
                                BorderSizePixel = 0,
                                Text = tostring(bCfg and bCfg.Title or "Button"),
                                Font = Enum.Font.GothamBold,
                                TextSize = 11,
                                TextColor3 = LUX_THEME.TEXT,
                            }, pageScroll)
                            mk("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
                            mk("UIStroke", { Color = LUX_THEME.BORDER, Thickness = 1, Transparency = 0.4 }, btn)
                            btn.MouseButton1Click:Connect(function()
                                if type(cb) == "function" then
                                    pcall(cb)
                                end
                            end)
                        end,
                        CreateToggle = function(tCfg, cb)
                            local state = (tCfg and tCfg.Default) == true
                            local row = mk("TextButton", {
                                Size = UDim2.new(1, 0, 0, 32),
                                BackgroundColor3 = LUX_THEME.ELEVATED,
                                BorderSizePixel = 0,
                                Text = "",
                                AutoButtonColor = false,
                            }, pageScroll)
                            mk("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
                            mk("UIStroke", { Color = LUX_THEME.BORDER, Thickness = 1, Transparency = 0.4 }, row)

                            mk("TextLabel", {
                                Position = UDim2.new(0, 12, 0, 0),
                                Size = UDim2.new(0.75, 0, 1, 0),
                                BackgroundTransparency = 1,
                                Text = tostring(tCfg and tCfg.Title or "Toggle"),
                                Font = Enum.Font.GothamBold,
                                TextSize = 11,
                                TextColor3 = LUX_THEME.TEXT,
                                TextXAlignment = Enum.TextXAlignment.Left,
                            }, row)

                            local pill = mk("TextLabel", {
                                AnchorPoint = Vector2.new(1, 0.5),
                                Position = UDim2.new(1, -10, 0.5, 0),
                                Size = UDim2.new(0, 44, 0, 20),
                                BackgroundColor3 = state and LUX_THEME.GREEN or LUX_THEME.SURFACE,
                                BorderSizePixel = 0,
                                Text = state and "ON" or "OFF",
                                Font = Enum.Font.GothamBold,
                                TextSize = 10,
                                TextColor3 = state and LUX_THEME.BG or LUX_THEME.MUTED,
                            }, row)
                            mk("UICorner", { CornerRadius = UDim.new(0, 5) }, pill)

                            local function setVal(v)
                                state = v == true
                                pill.Text = state and "ON" or "OFF"
                                pill.BackgroundColor3 = state and LUX_THEME.GREEN or LUX_THEME.SURFACE
                                pill.TextColor3 = state and LUX_THEME.BG or LUX_THEME.MUTED
                                if type(cb) == "function" then
                                    pcall(cb, state)
                                end
                            end

                            row.MouseButton1Click:Connect(function()
                                setVal(not state)
                            end)

                            if state and type(cb) == "function" then
                                task.defer(pcall, cb, true)
                            end

                            return { SetValue = setVal }
                        end,
                        CreateBox = function(boxCfg, cb)
                            local wrap = mk("Frame", {
                                Size = UDim2.new(1, 0, 0, 32),
                                BackgroundColor3 = LUX_THEME.ELEVATED,
                                BorderSizePixel = 0,
                            }, pageScroll)
                            mk("UICorner", { CornerRadius = UDim.new(0, 6) }, wrap)
                            mk("UIStroke", { Color = LUX_THEME.BORDER, Thickness = 1, Transparency = 0.4 }, wrap)

                            mk("TextLabel", {
                                Position = UDim2.new(0, 12, 0, 0),
                                Size = UDim2.new(0.45, 0, 1, 0),
                                BackgroundTransparency = 1,
                                Text = tostring(boxCfg and boxCfg.Title or "Input"),
                                Font = Enum.Font.Gotham,
                                TextSize = 11,
                                TextColor3 = LUX_THEME.TEXT,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                            }, wrap)

                            local tb = mk("TextBox", {
                                AnchorPoint = Vector2.new(1, 0.5),
                                Position = UDim2.new(1, -10, 0.5, 0),
                                Size = UDim2.new(0.5, -14, 0, 22),
                                BackgroundColor3 = LUX_THEME.SURFACE,
                                BorderSizePixel = 0,
                                Text = tostring(boxCfg and boxCfg.Default or ""),
                                PlaceholderText = tostring(boxCfg and boxCfg.Placeholder or "Type here"),
                                Font = Enum.Font.Code,
                                TextSize = 10,
                                TextColor3 = LUX_THEME.CYAN,
                                ClearTextOnFocus = false,
                            }, wrap)
                            mk("UICorner", { CornerRadius = UDim.new(0, 5) }, tb)

                            tb.FocusLost:Connect(function()
                                if type(cb) == "function" then
                                    pcall(cb, tb.Text)
                                end
                            end)

                            return {
                                SetValue = function(v)
                                    tb.Text = tostring(v or "")
                                    if type(cb) == "function" then
                                        pcall(cb, tb.Text)
                                    end
                                end,
                            }
                        end,
                    }
                end,
            }
        end,
    }
end

    function Features.initializeShopPage()
        getgenv().__BF_SHOW_UI = function()
            for _, gui in ipairs(Runtime.data11 or {}) do
                if gui and gui.Parent then
                    gui.Enabled = true
                end
            end
            pcall(function()
                if type(Main) == "table" and type(Main.Toggle) == "function" then
                    Main.Toggle()
                end
            end)
        end

        task.delay(120, getgenv().__BF_SHOW_UI)
        if result2 and type(result2.CreateNoti) == "function" then
            pcall(result2.CreateNoti, {
                Title = MENU_NAME,
                Desc = nil,
                ShowTime = 4,
            })
        end

        print("[" .. MENU_NAME .. "] Loading 01_shop.lua (12%)")
        PageShop = Main.CreatePage({ Page_Name = "Shop", Page_Title = "Shop" })
        local options = result2 and result2.Options or {}
        getgenv().Options = options
        SectionShopMisc = PageShop.CreateSection("Misc Shop")

        local function invokeCommF(a, b, c)
            local commF = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
            if not a and c then
                return commF:InvokeServer(b, true)
            end
            return commF:InvokeServer(a, b, c)
        end

        Remote = invokeCommF
        getgenv().tablefruitausea3 = {}
        whitelistedfruit = {}
        TableDevilFruit = {}
        return options, invokeCommF
    end

    function Features.loadFruitAndWorldData()
        getgenv().tablefruitausea3["Dragon (East)-Dragon (East)"] = 15000000
        getgenv().tablefruitausea3["Dragon (West)-Dragon (West)"] = 15000000
        pcall(function()
            ItemId = require(ReplicatedStorage.Economy.ItemId)
        end)

        function CheckFruitReal(y)
            local ok, list = pcall(function()
                return ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
            end)
            if ok and type(list) == "table" then
                for _, item in ipairs(list) do
                    if type(item) == "table" and item.Name == y then
                        return item
                    end
                end
            end
        end

        SkinFruit = {}
        NameWorldMaterials = {
            Ectoplasm = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
            ["Magma Ore"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
            Leather = { [getgenv().CheckPlaceId] = "TravelZou" },
            ["Scrap Metal"] = { [getgenv().CheckPlaceId] = "TravelZou" },
            ["Angel Wings"] = { [getgenv().CheckPlaceId3] = "TravelMain" },
            ["Fish Tail"] = { [getgenv().CheckPlaceId] = "TravelZou" },
            ["Radioactive Material"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
            ["Vampire Fang"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
            ["Mystic Droplet"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
            ["Mini Tusk"] = { [getgenv().CheckPlaceId] = "TravelZou" },
            Gunpowder = { [getgenv().CheckPlaceId] = "TravelZou" },
            ["Demonic Wisp"] = { [getgenv().CheckPlaceId] = "TravelZou" },
            ["Dragon Scale"] = { [getgenv().CheckPlaceId] = "TravelZou" },
            ["Conjured Cocoa"] = { [getgenv().CheckPlaceId] = "TravelZou" },
            Bones = { [getgenv().CheckPlaceId] = "TravelZou" },
        }

        NameMaterials = {
            Ectoplasm = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Cursed Captain" },
            ["Magma Ore"] = { "Lava Pirate", "Magma Ninja" },
            Leather = { "Jungle Pirate", "Musketeer Pirate" },
            ["Scrap Metal"] = { "Jungle Pirate" },
            ["Angel Wings"] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier" },
            ["Fish Tail"] = { "Fishman Raider", "Fishman Captain" },
            ["Radioactive Material"] = { "Factory Staff" },
            ["Vampire Fang"] = { "Vampire" },
            ["Mystic Droplet"] = { "Sea Soldier", "Water Fighter" },
            ["Mini Tusk"] = { "Mythological Pirate" },
            Gunpowder = { "Pistol Billionaire" },
            ["Demonic Wisp"] = { "Demonic Soul" },
            ["Dragon Scale"] = { "Dragon Crew Archer", "Dragon Crew Warrior" },
            ["Conjured Cocoa"] = { "Cocoa Warrior", "Chocolate Bar Battler" },
            Bones = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
        }
        TableMaterials = {}
        return NameWorldMaterials, NameMaterials
    end

    function Features.initializeShopOptions()
        local codes = {
            "SUB2GAMERROBOT_EXP1", "StrawHatMaine", "Sub2OfficialNoobie", "THEGREATACE",
            "SUB2NOOBMASTER123", "Sub2Daigrock", "Axiore", "TantaiGaming", "Bluxxy",
            "STRAWHATMAINE", "3BVISITS", "UPD16", "Sub2Fer999", "Enyu_is_Pro", "JCWK",
            "StarcodeHEO", "MagicBUS", "KittGaming", "Sub2CaptainMaui", "CODESLIDE",
            "NOOB2ADMIN", "NOEXPLOIT", "FIGHT4FRUIT", "EARN_FRUITS", "EXP_5B"
        }

        SectionShopMisc.CreateButton({ Title = "Redeem Code" }, function()
            local redeem = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Redeem")
            if redeem then
                for _, code in ipairs(codes) do
                    pcall(function()
                        redeem:InvokeServer(code)
                    end)
                end
            end
        end)

        SectionShopMisc.CreateButton({ Title = "Teleport Old World" }, function() Remote("TravelMain") end)
        SectionShopMisc.CreateButton({ Title = "Teleport New World" }, function() Remote("TravelDressrosa") end)
        SectionShopMisc.CreateButton({ Title = "Teleport Third Sea" }, function() Remote("TravelZou") end)
        SectionShopMisc.CreateButton({ Title = "Buy Dual Flintlock" }, function() Remote("BuyItem", "Dual Flintlock") end)
        SectionShopMisc.CreateButton({ Title = "Buy Cannon" }, function() Remote("BuyItem", "Cannon") end)
        SectionShopMisc.CreateButton({ Title = "Reroll Race" }, function() Remote("BlackbeardReward", "Reroll", "2") end)
        SectionShopMisc.CreateButton({ Title = "Reset Stats" }, function()
            Remote("BlackbeardReward", "Refund", "1")
            Remote("BlackbeardReward", "Refund", "2")
        end)
        SectionShopMisc.CreateButton({ Title = "Buy Race Cyborg" }, function() Remote("CyborgTrainer", "Buy") end)
        SectionShopMisc.CreateButton({ Title = "Buy Race Ghoul" }, function()
            Remote("Ectoplasm", "BuyCheck", 4)
            Remote("Ectoplasm", "Change", 4)
        end)

        SectionFighting = PageShop.CreateSection("Fighting Shop")
        getgenv().notsave = Runtime.data7
        Runtime.data = {
            BuyBlackLeg = "Dark Step Teacher",
            BuySuperhuman = "Martial Arts Master",
            BuySharkmanKarate = "Sharkman Teacher",
            DragonClaw = "Sabi",
            BuyDragonTalon = "Uzoth",
            BuyElectro = "Mad Scientist",
            BuyFishmanKarate = "Water Kung-fu Teacher",
            BuyDeathStep = "Phoeyu, the Reformed",
            BuyGodhuman = "Ancient Monk",
            BuyElectricClaw = "Previous Hero",
            BuySanguineArt = "Shafi",
        }

        pcall(function()
            NPCManager = require(ReplicatedStorage.NPCManager)
        end)

        function DetectNpc(npcName)
            local lp = getLocalPlayer()
            local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if not root then
                return nil
            end

            local bestDist = math.huge
            local bestNpc = nil
            local containers = { Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }

            for _, container in ipairs(containers) do
                if container then
                    for _, npc in ipairs(container:GetChildren()) do
                        local hrp = npc:FindFirstChild("HumanoidRootPart")
                        if npc.Name == npcName and hrp and npc:GetAttribute("NPCLoaded") ~= false and npc:GetAttribute("NPCReady") ~= false then
                            local dist = (root.Position - hrp.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                bestNpc = npc
                            end
                        end
                    end
                end
            end

            if not bestNpc and NPCManager and type(NPCManager.getNPCsByName) == "function" then
                local ok, list = pcall(NPCManager.getNPCsByName, npcName)
                if ok and type(list) == "table" and list[1] and list[1]._modelState then
                    return list[1]._modelState._instance
                end
            end

            return bestNpc, bestDist
        end

        local function bindFightingToggle(title, keyName, npcKey, onBuy)
            SectionFighting.CreateToggle({ Title = title, Desc = nil, Default = false }, function(enabled)
                Runtime.data7[keyName] = enabled
                if enabled then
                    task.spawn(function()
                        while Runtime.data7[keyName] do
                            task.wait(0.12)
                            pcall(function()
                                local npc = DetectNpc(Runtime.data[npcKey])
                                local hrp = npc and npc:FindFirstChild("HumanoidRootPart")
                                if hrp then
                                    local lp = getLocalPlayer()
                                    if lp:DistanceFromCharacter(hrp.Position) < 8 then
                                        onBuy()
                                    end
                                    safeTweenTo(hrp.CFrame * CFrame.new(0, 4, 4))
                                end
                            end)
                        end
                    end)
                end
            end)
        end

        bindFightingToggle("Black Leg", "Black Leg", "BuyBlackLeg", function() Remote("BuyBlackLeg") end)
        bindFightingToggle("Fishman Karate", "Fishman Karate", "BuyFishmanKarate", function() Remote("BuyFishmanKarate") end)
    end

    function Features.initializeStatusAndServerPages()
        local function bindMoreFighting(title, keyName, npcKey, onBuy)
            SectionFighting.CreateToggle({ Title = title, Desc = nil, Default = false }, function(enabled)
                Runtime.data7[keyName] = enabled
                if enabled then
                    task.spawn(function()
                        while Runtime.data7[keyName] do
                            task.wait(0.12)
                            pcall(function()
                                local npc = DetectNpc(Runtime.data[npcKey])
                                local hrp = npc and npc:FindFirstChild("HumanoidRootPart")
                                if hrp then
                                    local lp = getLocalPlayer()
                                    if lp:DistanceFromCharacter(hrp.Position) < 8 then
                                        onBuy()
                                    end
                                    safeTweenTo(hrp.CFrame * CFrame.new(0, 4, 4))
                                end
                            end)
                        end
                    end)
                end
            end)
        end

        bindMoreFighting("Electro", "Electro", "BuyElectro", function() Remote("BuyElectro") end)
        bindMoreFighting("Dragon Breath", "DragonClaw", "DragonClaw", function()
            Remote("BlackbeardReward", "DragonClaw", "1")
            Remote("BlackbeardReward", "DragonClaw", "2")
        end)
        bindMoreFighting("SuperHuman", "SuperHuman", "BuySuperhuman", function() Remote("BuySuperhuman") end)
        bindMoreFighting("Death Step", "Death Step", "BuyDeathStep", function() Remote("BuyDeathStep") end)
        bindMoreFighting("Sharkman Karate", "Sharkman Karate", "BuySharkmanKarate", function() Remote("BuySharkmanKarate") end)
        bindMoreFighting("Electric Claw", "Electric Claw", "BuyElectricClaw", function() Remote("BuyElectricClaw") end)
        bindMoreFighting("Dragon Talon", "Dragon Talon", "BuyDragonTalon", function() Remote("BuyDragonTalon") end)
        bindMoreFighting("God Human", "God Human", "BuyGodhuman", function() Remote("BuyGodhuman") end)
        bindMoreFighting("Sanguine Art", "Sanguine Art", "BuySanguineArt", function() Remote("BuySanguineArt") end)

        SectionShopAbilities = PageShop.CreateSection("Abilities Shop")
        SectionShopAbilities.CreateButton({ Title = "Skyjump [ $10,000 Beli ]" }, function() Remote("BuyHaki", "Geppo") end)
        SectionShopAbilities.CreateButton({ Title = "Buso Haki [ $25,000 Beli ]" }, function() Remote("BuyHaki", "Buso") end)
        SectionShopAbilities.CreateButton({ Title = "Observation haki [ $750,000 Beli ]" }, function() Remote("KenTalk", "Buy") end)
        SectionShopAbilities.CreateButton({ Title = "Soru [ $100,000 Beli ]" }, function() Remote("BuyHaki", "Soru") end)

        print("[" .. MENU_NAME .. "] Loading 02_status_server.lua (18%)")
        PageStatusAndServer = Main.CreatePage({ Page_Name = "Status And Server", Page_Title = "Status And Server" })
        SectionStatus = PageStatusAndServer.CreateSection("Status")
        TimerLabel = SectionStatus.CreateLabel({ Title = "Timer" })
        TimerServerLabel = SectionStatus.CreateLabel({ Title = "Timer Server" })
        NextTimerServerLabel = SectionStatus.CreateLabel({ Title = "Next Time Spawn Fist of Darkness or God's Chalice" })
        StatusEliteHunter = SectionStatus.CreateLabel({ Title = "Elite" })
        StatusTyrant = SectionStatus.CreateLabel({ Title = "Eyes Summon Tyrant" })
        StatusKatakuri = SectionStatus.CreateLabel({ Title = "Summon Katakuri" })
        Statusspy = SectionStatus.CreateLabel({ Title = "Status SPY" })
        StatusMirage = SectionStatus.CreateLabel({ Title = "Mirage" })
        StatusPrehistoricIsland = SectionStatus.CreateLabel({ Title = "Prehistoric Island" })
        StatusFrozenDimension = SectionStatus.CreateLabel({ Title = "Frozen Dimension" })
        StatusMoon = SectionStatus.CreateLabel({ Title = "Moon" })
        StatusGear = SectionStatus.CreateLabel({ Title = "Acient One Status" })

        SectionServer = PageStatusAndServer.CreateSection("Server")
        SectionServer.CreateButton({ Title = "Open Gui Server Browser (Low Player and Ping)" }, function()
            local placeId = game.PlaceId
            local request2 = getHttpRequest()
            local coreGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
            if coreGui:FindFirstChild("SB_UI") then
                coreGui.SB_UI:Destroy()
            end

            local state = { servers = {}, cursor = nil, finished = false, lastUpdate = 0, pages = 0 }
            local cfg = { CACHE_TIME = 60, MAX_SHOW = 50, PAGE_DELAY = 4, RETRY_MAX = 4, RETRY_BASE = 2, RETRY_JITTER = 4, RATE_COOLDOWN = 25 }

            local function mk(cls, props, parent)
                local obj = Instance.new(cls)
                for k, v in pairs(props or {}) do obj[k] = v end
                if parent then obj.Parent = parent end
                return obj
            end
            local function corner(r, p) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
            local function stroke(t, c, a, p) return mk("UIStroke", { Thickness = t, Color = c, Transparency = a or 0 }, p) end
            local function tw(obj, goal, dur)
                TweenService:Create(obj, TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
            end
            local function hover(btn, baseCol, hovCol)
                btn.MouseEnter:Connect(function() tw(btn, { BackgroundColor3 = hovCol }) end)
                btn.MouseLeave:Connect(function() tw(btn, { BackgroundColor3 = baseCol }) end)
            end

            local ScreenGui = mk("ScreenGui", { Name = "SB_UI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true }, coreGui)
            local Window = mk("Frame", {
                Name = "Window",
                Size = UDim2.new(0, 580, 0, 500),
                Position = UDim2.new(0.5, -290, 0.5, -250),
                BackgroundColor3 = LUX_THEME.SURFACE,
                BorderSizePixel = 0,
                ClipsDescendants = true,
            }, ScreenGui)
            corner(8, Window)
            stroke(1.2, LUX_THEME.GOLD, 0.35, Window)

            local dragging, dragStart, startPos = false, nil, nil
            Window.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    dragStart = inp.Position
                    startPos = Window.Position
                end
            end)
            Window.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
                    local delta = inp.Position - dragStart
                    Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)

            local Header = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = LUX_THEME.BG, BorderSizePixel = 0 }, Window)
            mk("TextLabel", {
                Size = UDim2.new(0, 320, 0, 20),
                Position = UDim2.new(0, 18, 0, 16),
                BackgroundTransparency = 1,
                Text = MENU_NAME .. " - SERVER BROWSER",
                TextColor3 = LUX_THEME.TEXT,
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, Header)

            local CloseBtn = mk("TextButton", {
                Size = UDim2.new(0, 28, 0, 28),
                Position = UDim2.new(1, -42, 0, 12),
                BackgroundColor3 = LUX_THEME.ELEVATED,
                BorderSizePixel = 0,
                Text = "X",
                TextColor3 = LUX_THEME.RED,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
            }, Header)
            corner(5, CloseBtn)
            hover(CloseBtn, LUX_THEME.ELEVATED, Color3.fromRGB(65, 22, 30))
            CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

            local Toolbar = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), Position = UDim2.new(0, 0, 0, 52), BackgroundColor3 = LUX_THEME.ELEVATED, BorderSizePixel = 0 }, Window)
            local Dot = mk("Frame", { Size = UDim2.new(0, 7, 0, 7), Position = UDim2.new(0, 14, 0.5, -3.5), BackgroundColor3 = LUX_THEME.GOLD, BorderSizePixel = 0 }, Toolbar)
            corner(99, Dot)

            local StatusLbl = mk("TextLabel", {
                Size = UDim2.new(1, -300, 1, 0),
                Position = UDim2.new(0, 27, 0, 0),
                BackgroundTransparency = 1,
                Text = "READY",
                TextColor3 = LUX_THEME.MUTED,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, Toolbar)

            local RefreshBtn = mk("TextButton", {
                Size = UDim2.new(0, 82, 0, 26),
                Position = UDim2.new(1, -270, 0.5, -13),
                BackgroundColor3 = LUX_THEME.SURFACE,
                BorderSizePixel = 0,
                Text = "REFRESH",
                TextColor3 = LUX_THEME.CYAN,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
            }, Toolbar)
            corner(5, RefreshBtn)
            stroke(1, LUX_THEME.BORDER, 0.3, RefreshBtn)
            hover(RefreshBtn, LUX_THEME.SURFACE, LUX_THEME.HOVER)

            local LoadMoreBtn = mk("TextButton", {
                Size = UDim2.new(0, 82, 0, 26),
                Position = UDim2.new(1, -182, 0.5, -13),
                BackgroundColor3 = LUX_THEME.SURFACE,
                BorderSizePixel = 0,
                Text = "LOAD MORE",
                TextColor3 = LUX_THEME.GREEN,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
            }, Toolbar)
            corner(5, LoadMoreBtn)
            stroke(1, LUX_THEME.BORDER, 0.3, LoadMoreBtn)
            hover(LoadMoreBtn, LUX_THEME.SURFACE, LUX_THEME.HOVER)

            local ResetBtn = mk("TextButton", {
                Size = UDim2.new(0, 82, 0, 26),
                Position = UDim2.new(1, -94, 0.5, -13),
                BackgroundColor3 = LUX_THEME.SURFACE,
                BorderSizePixel = 0,
                Text = "RESET",
                TextColor3 = LUX_THEME.RED,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
            }, Toolbar)
            corner(5, ResetBtn)
            stroke(1, LUX_THEME.BORDER, 0.3, ResetBtn)
            hover(ResetBtn, LUX_THEME.SURFACE, LUX_THEME.HOVER)

            local Scroll = mk("ScrollingFrame", {
                Size = UDim2.new(1, -8, 1, -134),
                Position = UDim2.new(0, 4, 0, 98),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = LUX_THEME.GOLD,
                CanvasSize = UDim2.new(0, 0, 0, 0),
            }, Window)
            local ListLayout = mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, Scroll)
            mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6) }, Scroll)

            local Footer = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 1, -30), BackgroundColor3 = LUX_THEME.BG, BorderSizePixel = 0 }, Window)
            local PlaceLbl = mk("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1,
                Text = "PLACE · " .. tostring(placeId),
                TextColor3 = LUX_THEME.MUTED,
                Font = Enum.Font.Gotham,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, Footer)
            local CountLbl = mk("TextLabel", {
                Size = UDim2.new(0.5, -14, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1,
                Text = "SHOWING 0 / 0",
                TextColor3 = LUX_THEME.MUTED,
                Font = Enum.Font.Gotham,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Right,
            }, Footer)

            local function setStatus(msg, col)
                StatusLbl.Text = msg
                Dot.BackgroundColor3 = col or LUX_THEME.GOLD
            end

            local function clearRows()
                for _, child in ipairs(Scroll:GetChildren()) do
                    if child:IsA("Frame") then child:Destroy() end
                end
            end

            local function renderRows()
                clearRows()
                table.sort(state.servers, function(a, b)
                    local pa, pb = a.playing or 999, b.playing or 999
                    if pa ~= pb then return pa < pb end
                    return (a.ping or 999) < (b.ping or 999)
                end)

                local total = #state.servers
                local shown = math.min(total, cfg.MAX_SHOW)
                for i = 1, shown do
                    local srv = state.servers[i]
                    local isTop = i == 1
                    local baseBg = isTop and Color3.fromRGB(28, 32, 44) or LUX_THEME.ELEVATED
                    local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = baseBg, BorderSizePixel = 0, LayoutOrder = i }, Scroll)
                    corner(6, row)
                    local st = stroke(1, isTop and LUX_THEME.GOLD or LUX_THEME.BORDER, 0.35, row)
                    hover(row, baseBg, LUX_THEME.HOVER)

                    mk("TextLabel", {
                        Size = UDim2.new(0, 28, 1, 0),
                        Position = UDim2.new(0, 10, 0, 0),
                        BackgroundTransparency = 1,
                        Text = string.format("#%02d", i),
                        TextColor3 = isTop and LUX_THEME.GOLD or LUX_THEME.MUTED,
                        Font = Enum.Font.GothamBold,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }, row)

                    mk("TextLabel", {
                        Size = UDim2.new(0, 180, 1, 0),
                        Position = UDim2.new(0, 44, 0, 0),
                        BackgroundTransparency = 1,
                        Text = tostring(srv.id):sub(1, 20) .. "...",
                        TextColor3 = LUX_THEME.TEXT,
                        Font = Enum.Font.Code,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }, row)

                    local playing = srv.playing or 0
                    local maxPlr = srv.maxPlayers or 12
                    mk("TextLabel", {
                        Size = UDim2.new(0, 90, 1, 0),
                        Position = UDim2.new(0, 235, 0, 0),
                        BackgroundTransparency = 1,
                        Text = playing .. "/" .. maxPlr .. " Players",
                        TextColor3 = LUX_THEME.CYAN,
                        Font = Enum.Font.GothamBold,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }, row)

                    local ping = srv.ping or 999
                    local pCol = ping < 100 and LUX_THEME.GREEN or (ping < 200 and LUX_THEME.AMBER or LUX_THEME.RED)
                    mk("TextLabel", {
                        Size = UDim2.new(0, 60, 1, 0),
                        Position = UDim2.new(0, 335, 0, 0),
                        BackgroundTransparency = 1,
                        Text = ping .. "ms",
                        TextColor3 = pCol,
                        Font = Enum.Font.GothamBold,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }, row)

                    local joinBtn = mk("TextButton", {
                        Size = UDim2.new(0, 74, 0, 28),
                        Position = UDim2.new(1, -84, 0.5, -14),
                        BackgroundColor3 = LUX_THEME.SURFACE,
                        BorderSizePixel = 0,
                        Text = "JOIN",
                        TextColor3 = LUX_THEME.GREEN,
                        Font = Enum.Font.GothamBold,
                        TextSize = 10,
                    }, row)
                    corner(5, joinBtn)
                    stroke(1, LUX_THEME.BORDER, 0.3, joinBtn)
                    hover(joinBtn, LUX_THEME.SURFACE, LUX_THEME.HOVER)
                    joinBtn.MouseButton1Click:Connect(function()
                        setStatus("TELEPORTING...", LUX_THEME.GOLD)
                        pcall(function()
                            ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", srv.id)
                        end)
                    end)
                end

                Scroll.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 14)
                CountLbl.Text = "SHOWING " .. shown .. " / " .. total
                PlaceLbl.Text = "PLACE · " .. tostring(placeId) .. " · PAGE " .. tostring(state.pages)
                setStatus("FOUND " .. total .. " SERVERS", LUX_THEME.GREEN)
            end

            local busy = false
            local function scanPages(maxPages, doReset)
                if busy then return end
                busy = true
                if doReset then
                    state.servers = {}
                    state.cursor = nil
                    state.finished = false
                    state.pages = 0
                    clearRows()
                end
                local fetched = 0
                while not state.finished and fetched < maxPages do
                    fetched += 1
                    state.pages += 1
                    setStatus("SCANNING PAGE " .. state.pages .. "...", LUX_THEME.AMBER)
                    local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", placeId)
                    if state.cursor then
                        url ..= "&cursor=" .. HttpService:UrlEncode(state.cursor)
                    end
                    local ok, resp = pcall(function()
                        return request2({ Url = url, Method = "GET", Headers = { Accept = "application/json" } })
                    end)
                    if not ok or not resp or not resp.Body or resp.Body == "" then
                        setStatus("REQUEST FAILED / RATE LIMITED", LUX_THEME.RED)
                        break
                    end
                    local okJ, decoded = pcall(HttpService.JSONDecode, HttpService, resp.Body)
                    if not okJ or type(decoded) ~= "table" then
                        setStatus("INVALID JSON", LUX_THEME.RED)
                        break
                    end
                    for _, srv in ipairs(decoded.data or {}) do
                        if srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 12) then
                            table.insert(state.servers, srv)
                        end
                    end
                    state.cursor = decoded.nextPageCursor
                    state.lastUpdate = tick()
                    if not state.cursor or state.cursor == "" then
                        state.finished = true
                    end
                    if not state.finished and fetched < maxPages then
                        task.wait(cfg.PAGE_DELAY)
                    end
                end
                renderRows()
                busy = false
            end

            RefreshBtn.MouseButton1Click:Connect(function() task.spawn(scanPages, 2, true) end)
            LoadMoreBtn.MouseButton1Click:Connect(function() task.spawn(scanPages, 2, false) end)
            ResetBtn.MouseButton1Click:Connect(function()
                if not busy then
                    state.servers = {}
                    state.cursor = nil
                    state.finished = false
                    state.pages = 0
                    clearRows()
                    CountLbl.Text = "SHOWING 0 / 0"
                    setStatus("CACHE RESET", LUX_THEME.RED)
                end
            end)

            task.spawn(scanPages, 2, true)
        end)

        StatusPlaceId = SectionServer.CreateLabel({ Title = "PlaceId: " .. game.PlaceId })
        Runtime.value = ""

        SectionServer.CreateBox({
            Title = "Input JobId Normal And JobId " .. MENU_NAME,
            Placeholder = "Type here",
            Number = false,
            Default = nil,
        }, function(val)
            Runtime.value = tostring(val or "")
        end)

        createToggle = SectionServer.CreateToggle
        Runtime.data2 = { Title = "Spam Join", Desc = nil }
        Runtime.spamJoin = Settings["Spam Join"]
    end

    function Features.initializeServerTravel()
        Runtime.data2.Default = Runtime.spamJoin
        createToggle(Runtime.data2, function(inputValue)
            SaveSettings("Spam Join", inputValue)
        end)

        local function b64_enc(data)
            local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
            return ((data:gsub('.', function(x)
                local r, byte = '', x:byte()
                for i = 8, 1, -1 do
                    r = r .. (byte % 2^i - byte % 2^(i-1) > 0 and '1' or '0')
                end
                return r
            end) .. '0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
                if #x < 6 then return '' end
                local c = 0
                for i = 1, 6 do
                    c = c + (x:sub(i, i) == '1' and 2^(6-i) or 0)
                end
                return b:sub(c + 1, c + 1)
            end) .. ({ '', '==', '=' })[#data % 3 + 1])
        end

        local function b64_dec(data)
            local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
            data = string.gsub(data, '[^' .. b .. '=]', '')
            return (data:gsub('.', function(x)
                if x == '=' then return '' end
                local r, f = '', (b:find(x) - 1)
                for i = 6, 1, -1 do
                    r = r .. (f % 2^i - f % 2^(i-1) > 0 and '1' or '0')
                end
                return r
            end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
                if #x ~= 8 then return '' end
                local c = 0
                for i = 1, 8 do
                    c = c + (x:sub(i, i) == '1' and 2^(8-i) or 0)
                end
                return string.char(c)
            end))
        end

        Runtime.chunk = function()
            return function(plain) return PREFIX_TAG .. b64_enc(tostring(plain or "")) end,
                   function(enc)
                       local raw = tostring(enc or ""):gsub("^truongcte%-", ""):gsub("^BananaCat%-", "")
                       local ok, dec = pcall(b64_dec, raw)
                       return ok and dec or ""
                   end
        end

        pcall(function()
            Realm = require(ReplicatedStorage.Util.Realm)
        end)

        function tryTeleport(placeId, jobId, stateTbl)
            local ok, err = pcall(function()
                TeleportService:TeleportToPlaceInstance(placeId, jobId, getLocalPlayer())
            end)
            if ok then
                if stateTbl then stateTbl.done = true end
                return
            end
            warn("Teleport thất bại:", placeId, err)
        end

        function teleportSmart(jobId)
            local currentSea = Realm and Realm.safeGetCurrentSeaAsync and Realm.safeGetCurrentSeaAsync() or ""
            local seaPlaces = {}
            if currentSea == "Sea1" then seaPlaces = { 2753915549, 85211729168715 }
            elseif currentSea == "Sea2" then seaPlaces = { 4442272183, 79091703265657 }
            elseif currentSea == "Sea3" then seaPlaces = { 7449423635, 100117331123089 } end
            local stateTbl = { done = false }
            for _, pid in ipairs(seaPlaces) do
                task.spawn(function()
                    if stateTbl.done then return end
                    tryTeleport(pid, jobId, stateTbl)
                end)
            end
        end

        local function joinJobOnce()
            local target = tostring(Runtime.value or "")
            if target == "" then return end
            local _, decoder = Runtime.chunk()
            if string.find(target, PREFIX_TAG, 1, true) or string.find(target, "BananaCat-", 1, true) then
                target = decoder(target)
            end
            local sb = ReplicatedStorage:FindFirstChild("__ServerBrowser")
            if sb then
                pcall(function() sb:InvokeServer("teleport", target) end)
            end
        end

        SectionServer.CreateButton({ Title = "Join JobId" }, function()
            if Settings["Spam Join"] then
                if Runtime._spamJoining then return end
                Runtime._spamJoining = true
                task.spawn(function()
                    while Settings["Spam Join"] do
                        joinJobOnce()
                        task.wait(0.45)
                    end
                    Runtime._spamJoining = false
                end)
            else
                joinJobOnce()
            end
        end)

        SectionServer.CreateButton({ Title = "Copy JobId" }, function()
            if type(setclipboard) == "function" then
                setclipboard(tostring(game.JobId))
            end
        end)

        Runtime.data12 = {}
        if type(readfile) == "function" then
            pcall(readfile, FOLDER_NAME .. "/Jobid.json")
        end
    end

    function Features.initializeServerHopping()
        function GetServerList()
            local cached = getgenv().__BF_ServerList
            if cached and cached.At and (os.clock() - cached.At < 30) then
                return cached.List
            end
            local serverBrowser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
            local data = {}
            if not serverBrowser then return data end

            local doneCount = 0
            for idx = 1, 100 do
                task.delay(idx / 50, function()
                    local ok, res = pcall(serverBrowser.InvokeServer, serverBrowser, idx)
                    if ok and type(res) == "table" then
                        for k, v in pairs(res) do data[k] = v end
                    end
                    doneCount += 1
                end)
            end

            local startClock = os.clock()
            while doneCount < 100 and (os.clock() - startClock <= 10) do
                task.wait()
            end
            getgenv().__BF_ServerList = { At = os.clock(), List = data }
            return data
        end

        function HopToRandomServer(maxPlayersLimit)
            local limit = maxPlayersLimit or (Players.MaxPlayers - 2)
            local tried = getgenv().__BF_HopTried or {}
            getgenv().__BF_HopTried = tried
            local regionFilter = Settings["Hop Server Region"]
            local candidates = {}

            for jobId, info in pairs(GetServerList()) do
                if jobId ~= game.JobId and not tried[jobId] and type(info) == "table" and type(info.Count) == "number" and info.Count <= limit then
                    if not regionFilter or regionFilter == "Any" or string.find(tostring(info.Region), regionFilter, 1, true) == 1 then
                        table.insert(candidates, jobId)
                    end
                end
            end

            local serverBrowser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
            if not serverBrowser then return false end

            while #candidates > 0 do
                local chosen = table.remove(candidates, math.random(#candidates))
                tried[chosen] = true
                if pcall(serverBrowser.InvokeServer, serverBrowser, "teleport", chosen) then
                    if type(getgenv().limit_type) == "function" then
                        pcall(getgenv().limit_type, "clearAll")
                    end
                    return true
                end
            end
            return false
        end

        function HopServer(delaySec)
            local waitTime = delaySec or (Settings["Time Hop Server"] or 5)
            pcall(function()
                require(ReplicatedStorage.Notification).new("<Color=Red>" .. MENU_NAME .. " : Wait " .. waitTime .. "s [Hop Server]<Color=/>"):Display()
            end)
            while task.wait(waitTime) do
                pcall(function()
                    require(ReplicatedStorage.Notification).new("<Color=Red>" .. MENU_NAME .. " : Hop Server<Color=/>"):Display()
                end)
                HopToRandomServer()
            end
        end

        SectionServer.CreateButton({ Title = "Hop Server" }, function()
            HopServer()
        end)

        function HopLessAll()
            pcall(function()
                require(ReplicatedStorage.Notification).new("<Color=Red>" .. MENU_NAME .. " : Hop Server<Color=/>"):Display()
            end)
            local placeId = game.PlaceId
            local cursor = ""
            local hour = os.date("!*t").hour
            local visited = {}
            local filePath = FOLDER_NAME .. "/NotSameServers.json"

            if type(readfile) == "function" then
                pcall(function() visited = HttpService:JSONDecode(readfile(filePath)) end)
            end
            if type(visited) ~= "table" or #visited == 0 then
                visited = { hour }
                if type(writefile) == "function" then
                    pcall(writefile, filePath, HttpService:JSONEncode(visited))
                end
            elseif tonumber(visited[1]) ~= tonumber(hour) then
                if type(delfile) == "function" then
                    pcall(delfile, filePath)
                end
                visited = { hour }
            end

            local function stepHop()
                local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
                if cursor ~= "" then url ..= "&cursor=" .. HttpService:UrlEncode(cursor) end
                local okReq, rawBody = pcall(game.HttpGet, game, url)
                if not okReq then
                    task.wait(2)
                    return
                end
                local okDec, payload = pcall(HttpService.JSONDecode, HttpService, rawBody)
                if not okDec or type(payload) ~= "table" then
                    return
                end
                if payload.nextPageCursor and payload.nextPageCursor ~= "null" then
                    cursor = payload.nextPageCursor
                end

                for _, srv in ipairs(payload.data or {}) do
                    local sid = tostring(srv.id or "")
                    local playing = tonumber(srv.playing) or 999
                    local maxPlr = tonumber(srv.maxPlayers) or 0
                    if sid ~= "" and maxPlr > playing and playing <= 3 then
                        local already = false
                        for i = 2, #visited do
                            if tostring(visited[i]) == sid then
                                already = true
                                break
                            end
                        end
                        if not already then
                            table.insert(visited, sid)
                            if type(writefile) == "function" then
                                pcall(writefile, filePath, HttpService:JSONEncode(visited))
                            end
                            local sb = ReplicatedStorage:FindFirstChild("__ServerBrowser")
                            if sb then
                                pcall(sb.InvokeServer, sb, "teleport", sid)
                            end
                            if type(getgenv().limit_type) == "function" then
                                pcall(getgenv().limit_type, "clearAll")
                            end
                            task.wait(4)
                        end
                    end
                end
            end

            while task.wait(1) do
                stepHop()
            end
        end

        SectionServer.CreateButton({ Title = "Hop Server Less People" }, function()
            HopLessAll()
        end)

        function MoonTextureId()
            if game.PlaceId == getgenv().CheckPlaceId2 then
                return Lighting:FindFirstChild("FantasySky") and Lighting.FantasySky.MoonTextureId
            end
            return Lighting:FindFirstChild("Sky") and Lighting.Sky.MoonTextureId
        end

        function CheckMoon()
            local tex = MoonTextureId()
            if tex == "http://www.roblox.com/asset/?id=9709149431" then return "Full Moon"
            elseif tex == "http://www.roblox.com/asset/?id=9709149052" then return "Next Night" end
            return "Bad Moon"
        end

        local function currentHour() return math.floor(Lighting.ClockTime) end
        getServerTime = function()
            local ct = Lighting.ClockTime
            local hr = math.floor(ct)
            return tostring(hr), math.floor((ct - hr) * 60)
        end

        local function moonTimerText()
            local clockTime = Lighting.ClockTime
            local phase = CheckMoon()
            if phase == "Full Moon" then
                if clockTime <= 5 then return tostring(currentHour()) .. " ( Will End Moon In " .. math.floor(5 - clockTime) .. " Minutes )"
                elseif clockTime > 5 and clockTime < 12 then return tostring(currentHour()) .. " ( Fake Moon )"
                elseif clockTime >= 12 and clockTime < 18 then return tostring(currentHour()) .. " ( Will Full Moon In " .. math.floor(18 - clockTime) .. " Minutes )"
                elseif clockTime >= 18 and clockTime <= 24 then return tostring(currentHour()) .. " ( Will End Moon In " .. math.floor(30 - clockTime) .. " Minutes )" end
            elseif phase == "Next Night" then
                if clockTime < 12 then return tostring(currentHour()) .. " ( Will Full Moon In " .. math.floor(18 - clockTime) .. " Minutes )"
                elseif clockTime > 12 then return tostring(currentHour()) .. " ( Will Full Moon In " .. math.floor(30 - clockTime) .. " Minutes )" end
            end
            return tostring(currentHour())
        end

        local function formatRaceCheck(response, value, value2)
            if response == 0 then return "Ready For Trial"
            elseif response == 1 or response == 3 then return "Required Train More"
            elseif response == 2 or response == 4 or response == 7 then return "Can Buy Gear With " .. tostring(value2) .. " Fragments"
            elseif response == 5 then return "You Are Done Your Race."
            elseif response == 6 then return "Upgrades completed: " .. tostring((value or 2) - 2) .. "/3, Need Trains More"
            elseif response == 8 then return "Remaining " .. tostring(10 - (value or 0)) .. " training sessions." end
            return "You have yet to achieve greatness"
        end

        function CheckAcientOneDracoStatus()
            local lp = getLocalPlayer()
            if lp.Character and lp.Character:FindFirstChild("RaceTransformed") then
                local ok, r, v1, v2 = pcall(function()
                    return ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Check", 2)
                end)
                if ok then return formatRaceCheck(r, v1, v2) end
            end
            if game.PlaceId ~= getgenv().CheckPlaceId then
                return "You have yet to achieve greatness"
            end
            local ok, resp = pcall(function()
                return Workspace.HydraIslandClient.RemoteFunction:InvokeServer("Interacted")
            end)
            if ok and (resp == 1 or resp == 2 or resp == 3 or resp == 4) then
                return "Ready For Trial"
            end
            return "You have yet to achieve greatness"
        end

        local cachedRaceStatus, lastRaceCheck = nil, 0
        function CheckAcientOneStatus()
            if cachedRaceStatus and (tick() - lastRaceCheck < 1) then
                return cachedRaceStatus
            end
            local lp = getLocalPlayer()
            local out = "You have yet to achieve greatness"
            if lp.Character and lp.Character:FindFirstChild("RaceTransformed") then
                local ok, r, v1, v2 = pcall(function()
                    return ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Check")
                end)
                if ok then out = formatRaceCheck(r, v1, v2) end
            end
            cachedRaceStatus = out
            lastRaceCheck = tick()
            return out
        end

        function ResetRaceStatus() cachedRaceStatus = nil end
        CheckGoTrain = function()
            local st = CheckAcientOneStatus()
            return st == "Required Train More"
                or string.find(st, "Upgrades completed", 1, true) ~= nil
                or string.find(st, "training sessions.", 1, true) ~= nil
                or string.find(st, "Can Buy Gear", 1, true) ~= nil
        end
        CheckClockTime = function()
            local ct = Lighting.ClockTime
            return (ct >= 18 or ct < 5) and "Night" or "Day"
        end

        function StatusCheckLeviathan()
            if game.PlaceId ~= getgenv().CheckPlaceId then return "..." end
            local ok, info = pcall(function()
                return ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("InfoLeviathan", "1")
            end)
            if not ok or info == -1 then return "I DONT KNOW" end
            return info == 5 and "You can find leviathan now" or "Buy Find leviathan"
        end

        function IsMobAlive(mob)
            if not mob or not mob.Parent or not mob:FindFirstChild("HumanoidRootPart") then return false end
            local hum = mob:FindFirstChildWhichIsA("Humanoid")
            return hum ~= nil and hum.Health > 0
        end

        local eliteNames = { "Deandre", "Urban", "Diablo" }
        function DetectEliteHunter()
            for _, obj in ipairs(ReplicatedStorage:GetChildren()) do
                if obj:IsA("Model") and table.find(eliteNames, obj.Name) and IsMobAlive(obj) then return obj end
            end
            local enemies = Workspace:FindFirstChild("Enemies")
            if enemies then
                for _, obj in ipairs(enemies:GetChildren()) do
                    if obj:IsA("Model") and table.find(eliteNames, obj.Name) and IsMobAlive(obj) then return obj end
                end
            end
            return nil
        end

        function GetOldestLocation()
            local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
            local locs = worldOrigin and worldOrigin:FindFirstChild("Locations")
            if not locs then return nil end
            local oldestVal, oldestLoc = math.huge, nil
            for _, loc in ipairs(locs:GetChildren()) do
                local tIn = loc:GetAttribute("TimeIn")
                if type(tIn) == "number" and tIn < oldestVal then
                    oldestVal = tIn
                    oldestLoc = loc
                end
            end
            return oldestLoc
        end

        task.spawn(function()
            while task.wait(0.45) do
                pcall(function()
                    local dgt = Workspace.DistributedGameTime
                    if TimerLabel and TimerLabel.SetText then
                        TimerLabel.SetText(string.format("Timer: %.0fh %.0fm %.0fs", math.floor(dgt / 3600), math.floor(dgt / 60 % 60), dgt % 60))
                    end

                    local oldest = GetOldestLocation()
                    if oldest then
                        local tIn = oldest:GetAttribute("TimeIn")
                        if type(tIn) == "number" then
                            local elapsed = math.max(0, tick() - 25200 - tIn)
                            local rem = 14400 - (elapsed % 14400)
                            local rH, rM, rS = math.floor(rem / 3600), math.floor((rem % 3600) / 60), math.floor(rem % 60)
                            if TimerServerLabel and TimerServerLabel.SetText then
                                TimerServerLabel.SetText(string.format("Server Timer: %.0fh %.0fm %.0fs", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), math.floor(elapsed % 60)))
                            end
                            if NextTimerServerLabel and NextTimerServerLabel.SetText then
                                NextTimerServerLabel.SetText(string.format("Next Time Spawn Fist of Darkness or God's Chalice: %.0fh %.0fm %.0fs", rH, rM, rS))
                            end
                            if rH == 0 and rM == 0 and rS <= 5 then
                                getgenv().GoCollectChest = true
                            end
                        end
                    end

                    if StatusEliteHunter and StatusEliteHunter.SetText then
                        StatusEliteHunter.SetText(DetectEliteHunter() and "Elite Hunter: ✅" or "Elite Hunter: ❌")
                    end

                    blackScreen2 = 0
                    if game.PlaceId == getgenv().CheckPlaceId then
                        local tiki = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("TikiOutpost")
                        local islandModel = tiki and tiki:FindFirstChild("IslandModel")
                        if islandModel then
                            for i = 1, 4 do
                                local eye = islandModel:FindFirstChild("Eye" .. i, true)
                                if eye and eye.Transparency == 1 and blackScreen2 < 4 then
                                    blackScreen2 += 1
                                end
                            end
                        end
                    end
                    if StatusTyrant and StatusTyrant.SetText then
                        StatusTyrant.SetText("Tyrant Eyes: " .. tostring(blackScreen2) .. " Eyes")
                    end

                    local cakeText = ""
                    pcall(function()
                        local commF = ReplicatedStorage.Remotes.CommF_
                        cakeText = tostring(commF:InvokeServer("CakePrinceSpawner", true) or "")
                        if cakeText:find("open the portal now") then
                            commF:InvokeServer("CakePrinceSpawner")
                        end
                    end)
                    if StatusKatakuri and StatusKatakuri.SetText then
                        StatusKatakuri.SetText("Cake Prince: " .. string.gsub(cakeText, "%D", "") .. " Mobs")
                    end
                    if Statusspy and Statusspy.SetText then
                        Statusspy.SetText("Leviathan: " .. StatusCheckLeviathan())
                    end

                    local map = Workspace:FindFirstChild("Map")
                    if StatusMirage and StatusMirage.SetText then
                        StatusMirage.SetText((map and map:FindFirstChild("MysticIsland")) and "Mirage Island: ✅" or "Mirage Island: ❌")
                    end
                    if StatusPrehistoricIsland and StatusPrehistoricIsland.SetText then
                        StatusPrehistoricIsland.SetText((map and map:FindFirstChild("PrehistoricIsland")) and "Prehistoric Island: ✅" or "Prehistoric Island: ❌")
                    end
                    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
                    if StatusFrozenDimension and StatusFrozenDimension.SetText then
                        StatusFrozenDimension.SetText((locs and locs:FindFirstChild("Frozen Dimension")) and "Frozen Dimension: ✅" or "Frozen Dimension: ❌")
                    end
                    if StatusGear and StatusGear.SetText then
                        StatusGear.SetText("Ancient One: " .. CheckAcientOneStatus())
                    end
                    if getgenv().StatusGearDraco and getgenv().StatusGearDraco.SetText then
                        getgenv().StatusGearDraco.SetText("Draco: " .. CheckAcientOneDracoStatus())
                    end
                    if StatusMoon and StatusMoon.SetText then
                        StatusMoon.SetText("Moon Phase: " .. CheckMoon() .. " | " .. moonTimerText())
                    end
                end)
            end
        end)

        print("[" .. MENU_NAME .. "] Loading 03_local_player.lua (24%)")
        LocalPlayerMain = Main.CreatePage({ Page_Name = "LocalPlayer", Page_Title = "LocalPlayer" })
        SectionLocalPlayerMain = LocalPlayerMain.CreateSection("Local Player")
        createToggle2 = SectionLocalPlayerMain.CreateToggle
        Runtime.data3 = { Title = "Auto Translate", Desc = nil }
        Runtime.autoTranslate = Settings["Auto Translate"]
    end

    function Features.initializeConfigurationInterface()
        ensureCayThueLoops()

        CayThueState.AutoFarmMob = Settings["Auto Farm Mob"] == true
        SectionLocalPlayerMain.CreateToggle({ Title = "Auto Farm Mob", Desc = nil, Default = CayThueState.AutoFarmMob }, function(val)
            CayThueState.AutoFarmMob = val
            SaveSettings("Auto Farm Mob", val)
            if Runtime.topIsland then
                Runtime.topIsland.SetState("Farm Mob: " .. (val and "ON" or "OFF"), val and LUX_THEME.GREEN or LUX_THEME.MUTED, 1.8)
            end
        end)

        CayThueState.AutoBoss = Settings["Auto Boss"] == true
        SectionLocalPlayerMain.CreateToggle({ Title = "Auto Boss", Desc = nil, Default = CayThueState.AutoBoss }, function(val)
            CayThueState.AutoBoss = val
            SaveSettings("Auto Boss", val)
            if Runtime.topIsland then
                Runtime.topIsland.SetState("Auto Boss: " .. (val and "ON" or "OFF"), val and LUX_THEME.GOLD or LUX_THEME.MUTED, 1.8)
            end
        end)

        CayThueState.AutoNearby = Settings["Auto Nearby Farm"] == true
        SectionLocalPlayerMain.CreateToggle({ Title = "Auto Nearby Farm", Desc = nil, Default = CayThueState.AutoNearby }, function(val)
            CayThueState.AutoNearby = val
            CayThueState.FarmRadius = val and 360 or 1500
            SaveSettings("Auto Nearby Farm", val)
            if Runtime.topIsland then
                Runtime.topIsland.SetState("Nearby Farm: " .. (val and "ON" or "OFF"), val and LUX_THEME.CYAN or LUX_THEME.MUTED, 1.8)
            end
        end)

        CayThueState.AutoHaki = Settings["Auto Buso Haki"] ~= false
        SectionLocalPlayerMain.CreateToggle({ Title = "Auto Buso Haki", Desc = nil, Default = CayThueState.AutoHaki }, function(val)
            CayThueState.AutoHaki = val
            SaveSettings("Auto Buso Haki", val)
        end)

        CayThueState.AutoEquip = Settings["Auto Equip Weapon"] ~= false
        SectionLocalPlayerMain.CreateToggle({ Title = "Auto Equip Weapon", Desc = nil, Default = CayThueState.AutoEquip }, function(val)
            CayThueState.AutoEquip = val
            SaveSettings("Auto Equip Weapon", val)
        end)

        CayThueState.AntiAFK = Settings["Anti AFK"] ~= false
        SectionLocalPlayerMain.CreateToggle({ Title = "Anti AFK", Desc = nil, Default = CayThueState.AntiAFK }, function(val)
            CayThueState.AntiAFK = val
            SaveSettings("Anti AFK", val)
        end)

        CombatEngine.FastAttack = Settings["Fast Attack"] ~= false
        SectionLocalPlayerMain.CreateToggle({ Title = "Fast Attack", Desc = nil, Default = CombatEngine.FastAttack }, function(val)
            CombatEngine.FastAttack = val
            SaveSettings("Fast Attack", val)
            if Runtime.topIsland then
                Runtime.topIsland.SetState("Fast Attack: " .. (val and "ON" or "OFF"), val and LUX_THEME.GREEN or LUX_THEME.MUTED, 1.8)
            end
        end)

        CombatEngine.BringMob = Settings["Bring Mob"] ~= false
        SectionLocalPlayerMain.CreateToggle({ Title = "Bring Mob", Desc = nil, Default = CombatEngine.BringMob }, function(val)
            CombatEngine.BringMob = val
            SaveSettings("Bring Mob", val)
            if Runtime.topIsland then
                Runtime.topIsland.SetState("Bring Mob: " .. (val and "ON" or "OFF"), val and LUX_THEME.CYAN or LUX_THEME.MUTED, 1.8)
            end
        end)

        Runtime.data3.Default = Runtime.autoTranslate
        createToggle2(Runtime.data3, function(inputValue)
            SaveSettings("Auto Translate", inputValue)
        end)

        local function stopTweenAction()
            stopActiveTween()
            if TweenManager then
                if type(TweenManager.ForceRelease) == "function" then
                    pcall(TweenManager.ForceRelease)
                    return
                end
                if type(TweenManager.CancelCurrent) == "function" then
                    pcall(TweenManager.CancelCurrent)
                end
            end
        end

        SectionLocalPlayerMain.CreateButton({ Title = "Stop Tween" }, stopTweenAction)

        SectionLocalPlayerMain.CreateButton({ Title = "Show/Hide Floating Stop Tween" }, function()
            local coreGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
            local existing = getgenv().__BF_StopTweenGui
            if existing and existing.Parent then
                existing:Destroy()
                getgenv().__BF_StopTweenGui = nil
                return
            end

            local screenGui = Instance.new("ScreenGui")
            screenGui.Name = "truongcte_StopTween"
            screenGui.ResetOnSpawn = false
            screenGui.Parent = coreGui
            getgenv().__BF_StopTweenGui = screenGui

            local btn = Instance.new("TextButton")
            btn.Name = "StopTween"
            btn.Size = UDim2.new(0, 114, 0, 36)
            btn.Position = UDim2.new(0.5, -57, 0.25, 0)
            btn.BackgroundColor3 = LUX_THEME.ELEVATED
            btn.TextColor3 = LUX_THEME.GOLD
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 11
            btn.Text = "Stop Tween"
            btn.Parent = screenGui

            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 8)
            c.Parent = btn

            local s = Instance.new("UIStroke")
            s.Color = LUX_THEME.GOLD
            s.Thickness = 1.1
            s.Transparency = 0.3
            s.Parent = btn

            local dragging, moved = false, false
            local dragStart, startPos
            btn.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    moved = false
                    dragStart = inp.Position
                    startPos = btn.Position
                end
            end)
            btn.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    local delta = inp.Position - dragStart
                    if delta.Magnitude > 5 then
                        moved = true
                        btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                    end
                end
            end)
            btn.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            btn.Activated:Connect(function()
                if not moved then stopTweenAction() end
            end)
        end)

        SectionLocalPlayerMain.CreateButton({ Title = "Fix UI Button Game" }, function()
            pcall(function()
                require(ReplicatedStorage.Modules.LastInput).IsMobile = function() return true end
            end)
            task.wait(0.5)
            local lp = getLocalPlayer()
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.Health = 0 end
        end)

        local function applyConfigFromWeb(cfgTbl)
            if type(cfgTbl) ~= "table" or type(Options) ~= "table" then return end
            for _, item in pairs(cfgTbl) do
                if type(item) == "table" and item.name and Options[item.name] then
                    local opt = Options[item.name]
                    local fc = opt.FunctionCreate
                    if item.value ~= nil and opt.type ~= "slider_dropdown" and opt.type ~= "priority_dropdown" and fc then
                        if type(fc.SetValue) == "function" then
                            fc.SetValue(opt.type == "box" and tostring(item.value) or item.value)
                        elseif type(fc.SetStage) == "function" then
                            fc.SetStage(item.value)
                        end
                    end
                    if opt.type == "priority_dropdown" and item.selected and fc and type(fc.SetValue) == "function" then
                        fc.SetValue(item.selected)
                    end
                    if opt.type == "slider_dropdown" and type(item.values) == "table" and fc and type(fc.SetSubValue) == "function" then
                        for subK, subV in pairs(item.values) do
                            fc.SetSubValue(subK, subV)
                        end
                    end
                end
            end
        end

        local function buildSchema()
            local schema = {}
            local idx = 1
            for optName, opt in pairs(Options or {}) do
                if type(opt) == "table" then
                    local key = tostring(idx)
                    idx += 1
                    local pageName = opt.Page_Name or "Default Page"
                    local sectionName = opt.Section_Name or "Default Section"
                    local oType = opt.type

                    if oType == "toggle" then
                        schema[key] = { name = optName, type = "toggle", value = opt.value, page = pageName, section = sectionName }
                    elseif oType == "button" then
                        schema[key] = { name = optName, type = "button", value = optName, text = optName, page = pageName, section = sectionName }
                    elseif oType == "textlabel" then
                        local lblText = (opt.FunctionCreate and type(opt.FunctionCreate.GetText) == "function" and opt.FunctionCreate.GetText()) or opt.text or optName
                        schema[key] = { name = optName, type = "label", value = lblText, text = lblText, color = opt.color or "#E2C076", size = opt.size or "14px", bold = opt.bold or false, page = pageName, section = sectionName }
                    elseif oType == "box" then
                        schema[key] = { name = optName, type = "box", value = opt.value or "", page = pageName, section = sectionName }
                    elseif oType == "slider" then
                        local minV = opt.min or 0
                        schema[key] = { name = optName, type = "slider", min = minV, max = opt.max or 100, step = opt.step or 1, value = opt.value ~= nil and opt.value or minV, page = pageName, section = sectionName }
                    elseif oType == "dropdown" then
                        local listTbl = type(opt.list) == "table" and table.clone(opt.list) or {}
                        schema[key] = { name = optName, type = "dropdown", options = listTbl, value = opt.value or listTbl[1] or "", page = pageName, section = sectionName }
                    elseif oType == "priority_dropdown" then
                        local listTbl = type(opt.list) == "table" and table.clone(opt.list) or {}
                        local selVal = type(opt.value) == "table" and table.clone(opt.value) or {}
                        schema[key] = { name = optName, type = "priority_dropdown", options = listTbl, selected = selVal, value = selVal, page = pageName, section = sectionName }
                    elseif oType == "multi_toggle" then
                        local listTbl = type(opt.list) == "table" and table.clone(opt.list) or {}
                        local valTbl = type(opt.value) == "table" and table.clone(opt.value) or {}
                        schema[key] = { name = optName, type = "multi_toggle", options = listTbl, value = valTbl, page = pageName, section = sectionName }
                    elseif oType == "slider_dropdown" then
                        local sliders, values = {}, {}
                        for subKey, subCfg in pairs(opt.list or {}) do
                            local sMin = subCfg.min or 0
                            sliders[subKey] = { min = sMin, max = subCfg.max or 100, step = subCfg.step or 1 }
                            values[subKey] = (type(opt.value) == "table" and opt.value[subKey] ~= nil) and opt.value[subKey] or (subCfg.Default or sMin)
                        end
                        schema[key] = { name = optName, type = "slider_dropdown", sliders = sliders, values = values, page = pageName, section = sectionName }
                    end
                end
            end
            return schema
        end

        SectionLocalPlayerMain.CreateButton({ Title = "Load config in Web" }, function()
            local baseUrl = "https://cfg.banana-hub.xyz"
            local authKey = tostring(getgenv().Key or "")
            local playerName = getLocalPlayer().Name
            local reqFn = getHttpRequest()

            local ok, res = pcall(function()
                return reqFn({
                    Url = string.format("%s/config/get?authId=%s&userId=%s&roblox=true", baseUrl, HttpService:UrlEncode(authKey), HttpService:UrlEncode(playerName)),
                    Method = "GET",
                })
            end)
            if ok and res and res.StatusCode == 200 and res.Body and res.Body ~= "" then
                local okJson, decoded = pcall(HttpService.JSONDecode, HttpService, res.Body)
                if okJson then applyConfigFromWeb(decoded) end
            end
        end)

        SectionLocalPlayerMain.CreateButton({ Title = "Push Data To Web ( just push when join game,if push again plz rejoin )" }, function()
            local baseUrl = "https://cfg.banana-hub.xyz"
            local authKey = tostring(getgenv().Key or "")
            local playerName = getLocalPlayer().Name
            local reqFn = getHttpRequest()
            local payload = HttpService:JSONEncode({
                authId = authKey,
                userId = playerName,
                menu = MENU_NAME,
                data = buildSchema(),
            })

            pcall(function()
                reqFn({
                    Url = baseUrl .. "/config/push",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = payload,
                })
            end)
        end)
    end
end

Features.verifyWhitelistSession()
Features.initializeSettings()
Features.normalizeSettings()
Features.initializeShopPage()
Features.loadFruitAndWorldData()
Features.initializeShopOptions()
Features.initializeStatusAndServerPages()
Features.initializeServerTravel()
Features.initializeServerHopping()
Features.initializeConfigurationInterface()
styleLuxuryUI()

getgenv().__BF_LOADED = true
pcall(getgenv().__BF_PROGRESS_CLOSE)

return Features
