-- ============================================================================
-- truong cte | STANDALONE ULTRA VIP HUB (KEYLESS • ANTI-BAN • ZERO CRASH)
-- Self-contained UI + Combat + Shop + Status & Server Browser
-- ============================================================================

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local MENU_NAME = "truong cte"
local FOLDER_NAME = "truong cte"
local PREFIX_TAG = "truongcte-"

local function getLocalPlayer()
    local lp = Players.LocalPlayer
    if not lp then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        lp = Players.LocalPlayer
    end
    return lp
end

local LocalPlayer = getLocalPlayer()
local SaveFileName = LocalPlayer.Name .. "-TruongCTE_VIP.json"

-- ============================================================================
-- 1. PERSISTENT SETTINGS & SAFE FILE I/O
-- ============================================================================
local Settings = {}
local function ensureFolder()
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
            if not isfolder(FOLDER_NAME) then
                makefolder(FOLDER_NAME)
            end
        end
    end)
end

local function SaveSettings(key, val, subVal)
    if subVal ~= nil then
        Settings[key] = Settings[key] or {}
        Settings[key][val] = subVal
    elseif key ~= nil then
        Settings[key] = val
    end
    ensureFolder()
    pcall(function()
        if type(writefile) == "function" then
            writefile(FOLDER_NAME .. "/" .. SaveFileName, HttpService:JSONEncode(Settings))
        end
    end)
end

local function LoadSettings()
    ensureFolder()
    local ok, data = pcall(function()
        if type(readfile) == "function" then
            return HttpService:JSONDecode(readfile(FOLDER_NAME .. "/" .. SaveFileName))
        end
        return nil
    end)
    if ok and type(data) == "table" then
        Settings = data
    else
        Settings = {}
        SaveSettings()
    end
    getgenv().Settings = Settings
end

LoadSettings()

-- ============================================================================
-- 2. ANTI-BAN, ANTI-AFK & SAFE MOVEMENT ENGINE (TREO MAY 24/24 KHONG CRASH)
-- ============================================================================
local AntiBan = {
    AntiAfk = true,
    SafeTweenSpeed = 300,
    MaxBringCount = 25,
    BringRadius = 350,
    AttackDelay = 0.04,
}

-- Anti-AFK (chong kick 20 phut treo may)
LocalPlayer.Idled:Connect(function()
    if AntiBan.AntiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

-- Safe Tween (tự hủy tween cũ, dọn BodyVelocity chống rubberband/ban)
local activeTween = nil
local function stopTween()
    getgenv().noclip = false
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local bv = root:FindFirstChild("TruongCTE_BV")
        if bv then bv:Destroy() end
    end
end

local function safeTweenTo(targetCFrame, customSpeed)
    if typeof(targetCFrame) ~= "CFrame" then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local dist = (root.Position - targetCFrame.Position).Magnitude
    if dist <= 6 then
        root.CFrame = targetCFrame
        return
    end

    stopTween()
    local speed = customSpeed or AntiBan.SafeTweenSpeed
    local duration = math.clamp(dist / speed, 0.08, 15)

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
        if bv and bv.Parent then bv:Destroy() end
        activeTween = nil
    end)
end

-- ============================================================================
-- 3. COMBAT ENGINE: SUPER FAST ATTACK + MASS BRING MOBS + AUTO BUSO
-- ============================================================================
local Combat = {
    FastAttack = Settings["FastAttack"] ~= false,
    BringMob = Settings["BringMob"] ~= false,
    AutoBuso = Settings["AutoBuso"] ~= false,
    AttackRange = 75,
    BringRadius = 350,
    MaxMobs = 30,
    LastAttack = 0,
    LastBuso = 0,
    CachedNet = nil,
}

local function getEquippedTool()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") then
            return v
        end
    end
    return nil
end

local function ensureBusoHaki()
    if not Combat.AutoBuso then return end
    local now = os.clock()
    if now - Combat.LastBuso < 3 then return end
    Combat.LastBuso = now
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        pcall(function()
            local commF = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
            if commF then
                commF:InvokeServer("Buso")
            end
        end)
    end
end

local function collectEnemies(radius)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return {} end

    local origin = root.Position
    local result = {}
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob:IsA("Model") then
            local hum = mob:FindFirstChildWhichIsA("Humanoid")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp then
                local d = (origin - hrp.Position).Magnitude
                if d <= radius then
                    result[#result + 1] = { model = mob, hrp = hrp, hum = hum, dist = d }
                end
            end
        end
    end
    table.sort(result, function(a, b) return a.dist < b.dist end)
    return result
end

-- Fast Attack (Cache Remote + Classic CombatFramework bypass cooldown)
local function stepFastAttack()
    if not Combat.FastAttack then return end
    local now = os.clock()
    if now - Combat.LastAttack < AntiBan.AttackDelay then return end
    Combat.LastAttack = now

    local tool = getEquippedTool()
    if not tool then return end

    local targets = collectEnemies(Combat.AttackRange)
    if #targets == 0 then return end

    -- Cache Net Remotes để không FindFirstChild mỗi frame (giảm lag tối đa)
    if not Combat.CachedNet then
        local mods = ReplicatedStorage:FindFirstChild("Modules")
        local net = mods and mods:FindFirstChild("Net")
        if net then
            Combat.CachedNet = {
                attack = net:FindFirstChild("RE/RegisterAttack"),
                hit = net:FindFirstChild("RE/RegisterHit"),
            }
        end
    end

    if Combat.CachedNet and Combat.CachedNet.attack and Combat.CachedNet.hit then
        pcall(function()
            local hitTargets = {}
            local count = math.min(#targets, 10)
            for i = 1, count do
                local part = targets[i].model:FindFirstChild("Head") or targets[i].hrp
                hitTargets[i] = { targets[i].model, part }
            end
            Combat.CachedNet.attack:FireServer(0)
            Combat.CachedNet.hit:FireServer(hitTargets[1][2], hitTargets)
        end)
    end

    -- Classic CombatFramework fast swing
    pcall(function()
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        local cf = ps and ps:FindFirstChild("CombatFramework")
        if cf and type(getsenv) == "function" then
            local env = getsenv(cf)
            local ac = (env and env._G and env._G.activeController) or (env and env.activeController)
            if ac then
                ac.timeToNextAttack = 0
                ac.timeToNextBlock = 0
                ac.attacking = false
                ac.blocking = false
                ac.hitboxMagnitude = Combat.AttackRange
                if ac.blades and #ac.blades > 0 then
                    ac:attack()
                end
            end
        end
    end)

    pcall(function() tool:Activate() end)
end

-- Bring All Mobs (Gom siêu nhiều quái vào 1 điểm trước mặt, khóa vận tốc & animation, né Boss lớn chống ban)
local function stepBringMobs()
    if not Combat.BringMob then return end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local targets = collectEnemies(Combat.BringRadius)
    if #targets == 0 then return end

    -- Mở rộng SimulationRadius để giữ quyền điều khiển vật lý quái mượt mà
    pcall(function()
        if type(sethiddenproperty) == "function" then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
        end
    end)

    -- Điểm gom cố định ngay trước mặt hoặc vị trí quái gần nhất
    local gatherCFrame = targets[1].hrp.CFrame
    if (root.Position - gatherCFrame.Position).Magnitude > 22 then
        gatherCFrame = root.CFrame * CFrame.new(0, 0, -9)
    end

    local limit = math.min(#targets, Combat.MaxMobs)
    for i = 1, limit do
        local entry = targets[i]
        local mob = entry.model
        local hrp = entry.hrp
        local hum = entry.hum

        -- Chống ban: Không kéo Raid Boss / Sea Beast có máu cực lớn
        local isBoss = mob:GetAttribute("IsBoss") == true or hum.MaxHealth >= 65000
        if not isBoss and hrp and hum and hum.Health > 0 then
            pcall(function()
                hrp.CFrame = gatherCFrame
                hrp.CanCollide = false
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hum.WalkSpeed = 0
                hum.JumpPower = 0
                local anim = hum:FindFirstChildOfClass("Animator")
                if anim then
                    for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
                        tr:Stop(0)
                    end
                end
            end)
        end
    end
end

RunService.Heartbeat:Connect(function()
    ensureBusoHaki()
    stepFastAttack()
end)

RunService.Stepped:Connect(function()
    stepBringMobs()
end)

-- ============================================================================
-- 4. GAME HELPERS (REMOTE, NPC, STATUS, SERVER HOP)
-- ============================================================================
local function Remote(a, b, c)
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local commF = remotes and remotes:FindFirstChild("CommF_")
    if not commF then return nil end
    if not a and c then
        return commF:InvokeServer(b, true)
    end
    return commF:InvokeServer(a, b, c)
end

local function getHttpRequest()
    local req = (syn and syn.request) or http_request or request or (http and http.request)
    if type(req) == "function" then return req end
    return function(opts)
        local ok, body = pcall(game.HttpGet, game, opts.Url)
        return { StatusCode = ok and 200 or 500, Body = ok and body or "" }
    end
end

local function DetectNpc(npcName)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local bestDist, bestNpc = math.huge, nil
    for _, folder in ipairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
        if folder then
            for _, npc in ipairs(folder:GetChildren()) do
                local hrp = npc:FindFirstChild("HumanoidRootPart")
                if npc.Name == npcName and hrp then
                    local d = (root.Position - hrp.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestNpc = npc
                    end
                end
            end
        end
    end
    return bestNpc, bestDist
end

local function CheckMoon()
    local sky = Lighting:FindFirstChild("FantasySky") or Lighting:FindFirstChild("Sky")
    local tex = sky and sky.MoonTextureId or ""
    if tex == "http://www.roblox.com/asset/?id=9709149431" then return "Full Moon 🌕"
    elseif tex == "http://www.roblox.com/asset/?id=9709149052" then return "Next Night 🌔" end
    return "Normal Moon 🌑"
end

local eliteNames = { "Deandre", "Urban", "Diablo" }
local function DetectEliteHunter()
    for _, container in ipairs({ ReplicatedStorage, Workspace:FindFirstChild("Enemies") }) do
        if container then
            for _, obj in ipairs(container:GetChildren()) do
                if obj:IsA("Model") and table.find(eliteNames, obj.Name) then
                    local hum = obj:FindFirstChildWhichIsA("Humanoid")
                    if hum and hum.Health > 0 then return obj end
                end
            end
        end
    end
    return nil
end

local function HopLowPlayerServer()
    local placeId = game.PlaceId
    local req = getHttpRequest()
    local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", placeId)
    local ok, res = pcall(function()
        return req({ Url = url, Method = "GET", Headers = { Accept = "application/json" } })
    end)
    if ok and res and res.Body then
        local okJ, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
        if okJ and type(data) == "table" and type(data.data) == "table" then
            for _, srv in ipairs(data.data) do
                if srv.id and srv.id ~= game.JobId and (srv.playing or 99) <= 4 and (srv.playing or 0) < (srv.maxPlayers or 12) then
                    pcall(function()
                        ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", srv.id)
                    end)
                    return true
                end
            end
        end
    end
    return false
end

-- ============================================================================
-- 5. ULTRA VIP CUSTOM UI LIBRARY (GLASSMORPHISM + NEON CYBER + ZERO LAG)
-- ============================================================================
local CoreGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
if CoreGui:FindFirstChild("TruongCTE_VIP_Hub") then
    CoreGui.TruongCTE_VIP_Hub:Destroy()
end

local Theme = {
    Bg = Color3.fromRGB(10, 12, 18),
    Sidebar = Color3.fromRGB(14, 17, 26),
    Card = Color3.fromRGB(20, 24, 38),
    CardHover = Color3.fromRGB(28, 34, 54),
    Accent = Color3.fromRGB(0, 229, 255),
    Purple = Color3.fromRGB(168, 85, 247),
    Gold = Color3.fromRGB(255, 204, 64),
    Success = Color3.fromRGB(16, 225, 135),
    Danger = Color3.fromRGB(255, 68, 96),
    Text = Color3.fromRGB(242, 245, 255),
    SubText = Color3.fromRGB(135, 148, 180),
    Border = Color3.fromRGB(36, 44, 68),
}

local function create(cls, props, parent)
    local inst = Instance.new(cls)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

local function round(r, p) return create("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
local function stroke(thick, col, alpha, p) return create("UIStroke", { Thickness = thick, Color = col, Transparency = alpha or 0 }, p) end
local function tween(obj, goal, dur)
    TweenService:Create(obj, TweenInfo.new(dur or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goal):Play()
end

local ScreenGui = create("ScreenGui", {
    Name = "TruongCTE_VIP_Hub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, CoreGui)

-- Floating Toggle Pill (thu nhỏ / mở lại menu siêu gọn)
local MiniBtn = create("TextButton", {
    Name = "MiniToggle",
    Size = UDim2.new(0, 128, 0, 34),
    Position = UDim2.new(0, 16, 0.5, -17),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0,
    Text = "⚡ truong cte",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
}, ScreenGui)
round(10, MiniBtn)
local miniStroke = stroke(1.4, Theme.Accent, 0.2, MiniBtn)
local miniGrad = create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(0.5, Theme.Purple),
        ColorSequenceKeypoint.new(1, Theme.Gold),
    })
}, miniStroke)

-- Main Window
local MainFrame = create("Frame", {
    Name = "MainFrame",
    Size = UDim2.new(0, 620, 0, 410),
    Position = UDim2.new(0.5, -310, 0.5, -205),
    BackgroundColor3 = Theme.Bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
round(12, MainFrame)
local mainStroke = stroke(1.5, Theme.Accent, 0.25, MainFrame)
create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(0.5, Theme.Purple),
        ColorSequenceKeypoint.new(1, Theme.Gold),
    })
}, mainStroke)

-- Smooth Dragging for MainFrame & MiniBtn
local function makeDraggable(dragHandle, targetFrame)
    local dragging, dragStart, startPos = false, nil, nil
    dragHandle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = targetFrame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- Header Bar
local TopBar = create("Frame", {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0,
}, MainFrame)
makeDraggable(TopBar, MainFrame)
makeDraggable(MiniBtn, MiniBtn)

create("TextLabel", {
    Size = UDim2.new(0, 260, 0, 20),
    Position = UDim2.new(0, 16, 0, 6),
    BackgroundTransparency = 1,
    Text = "⚡ " .. MENU_NAME .. "  |  ULTRA VIP",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, TopBar)

create("TextLabel", {
    Size = UDim2.new(0, 320, 0, 14),
    Position = UDim2.new(0, 16, 0, 26),
    BackgroundTransparency = 1,
    Text = "KEYLESS • SUPER FAST ATTACK • MASS BRING • ANTI-BAN",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, TopBar)

local HideBtn = create("TextButton", {
    Size = UDim2.new(0, 28, 0, 26),
    Position = UDim2.new(1, -38, 0.5, -13),
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Text = "—",
    TextColor3 = Theme.Gold,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
}, TopBar)
round(6, HideBtn)

HideBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)
MiniBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)
UserInputService.InputBegan:Connect(function(inp, gpe)
    if not gpe and inp.KeyCode == Enum.KeyCode.RightControl then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- Sidebar & Content Container
local Sidebar = create("Frame", {
    Size = UDim2.new(0, 148, 1, -46),
    Position = UDim2.new(0, 0, 0, 46),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0,
}, MainFrame)
create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Sidebar)
create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Sidebar)

local PagesFolder = create("Frame", {
    Size = UDim2.new(1, -156, 1, -54),
    Position = UDim2.new(0, 152, 0, 50),
    BackgroundTransparency = 1,
}, MainFrame)

local tabs = {}
local function createTab(tabName, iconText, order)
    local tabBtn = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Card,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        Text = "  " .. iconText .. "  " .. tabName,
        TextColor3 = Theme.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order,
        AutoButtonColor = false,
    }, Sidebar)
    round(8, tabBtn)
    local tabStroke = stroke(1, Theme.Border, 0.6, tabBtn)

    local pageScroll = create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, PagesFolder)
    create("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, pageScroll)
    create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6) }, pageScroll)

    local function activate()
        for _, t in ipairs(tabs) do
            t.page.Visible = false
            tween(t.btn, { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.5, TextColor3 = Theme.SubText })
            tween(t.stroke, { Color = Theme.Border, Transparency = 0.6 })
        end
        pageScroll.Visible = true
        tween(tabBtn, { BackgroundColor3 = Color3.fromRGB(22, 42, 62), BackgroundTransparency = 0, TextColor3 = Theme.Accent })
        tween(tabStroke, { Color = Theme.Accent, Transparency = 0.1 })
    end

    tabBtn.MouseButton1Click:Connect(activate)
    table.insert(tabs, { btn = tabBtn, stroke = tabStroke, page = pageScroll, activate = activate })

    local itemOrder = 0
    local api = {}

    function api:Section(title)
        itemOrder += 1
        create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = "▸ " .. string.upper(title),
            TextColor3 = Theme.Gold,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = itemOrder,
        }, pageScroll)
    end

    function api:Label(initialText)
        itemOrder += 1
        local card = create("Frame", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            LayoutOrder = itemOrder,
        }, pageScroll)
        round(7, card)
        stroke(1, Theme.Border, 0.4, card)
        local lbl = create("TextLabel", {
            Size = UDim2.new(1, -16, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = initialText,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        return {
            SetText = function(txt) lbl.Text = tostring(txt) end
        }
    end

    function api:Button(title, desc, callback)
        itemOrder += 1
        local h = desc and 46 or 34
        local btn = create("TextButton", {
            Size = UDim2.new(1, 0, 0, h),
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = itemOrder,
        }, pageScroll)
        round(8, btn)
        local st = stroke(1, Theme.Border, 0.35, btn)

        btn.MouseEnter:Connect(function()
            tween(btn, { BackgroundColor3 = Theme.CardHover })
            tween(st, { Color = Theme.Accent, Transparency = 0.2 })
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, { BackgroundColor3 = Theme.Card })
            tween(st, { Color = Theme.Border, Transparency = 0.35 })
        end)

        create("TextLabel", {
            Size = UDim2.new(1, -46, 0, 18),
            Position = UDim2.new(0, 12, 0, desc and 6 or 8),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, btn)

        if desc then
            create("TextLabel", {
                Size = UDim2.new(1, -46, 0, 14),
                Position = UDim2.new(0, 12, 0, 25),
                BackgroundTransparency = 1,
                Text = desc,
                TextColor3 = Theme.SubText,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, btn)
        end

        create("TextLabel", {
            Size = UDim2.new(0, 24, 1, 0),
            Position = UDim2.new(1, -28, 0, 0),
            BackgroundTransparency = 1,
            Text = "›",
            TextColor3 = Theme.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 16,
        }, btn)

        btn.MouseButton1Click:Connect(function()
            tween(btn, { BackgroundColor3 = Color3.fromRGB(24, 52, 74) }, 0.08)
            task.delay(0.12, function()
                if btn.Parent then tween(btn, { BackgroundColor3 = Theme.Card }, 0.15) end
            end)
            if callback then task.spawn(callback) end
        end)
    end

    function api:Toggle(title, desc, defaultState, callback)
        itemOrder += 1
        local state = defaultState == true
        local h = desc and 48 or 36
        local row = create("TextButton", {
            Size = UDim2.new(1, 0, 0, h),
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = itemOrder,
        }, pageScroll)
        round(8, row)
        local st = stroke(1, state and Theme.Accent or Theme.Border, state and 0.25 or 0.4, row)

        create("TextLabel", {
            Size = UDim2.new(1, -66, 0, 18),
            Position = UDim2.new(0, 12, 0, desc and 7 or 9),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)

        if desc then
            create("TextLabel", {
                Size = UDim2.new(1, -66, 0, 14),
                Position = UDim2.new(0, 12, 0, 26),
                BackgroundTransparency = 1,
                Text = desc,
                TextColor3 = Theme.SubText,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, row)
        end

        local pill = create("Frame", {
            Size = UDim2.new(0, 42, 0, 22),
            Position = UDim2.new(1, -54, 0.5, -11),
            BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(40, 46, 68),
            BorderSizePixel = 0,
        }, row)
        round(99, pill)

        local knob = create("Frame", {
            Size = UDim2.new(0, 16, 0, 16),
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        }, pill)
        round(99, knob)

        local function setState(newVal)
            state = newVal
            tween(pill, { BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(40, 46, 68) })
            tween(knob, { Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) })
            tween(st, { Color = state and Theme.Accent or Theme.Border, Transparency = state and 0.25 or 0.4 })
            if callback then task.spawn(callback, state) end
        end

        row.MouseButton1Click:Connect(function()
            setState(not state)
        end)

        return { Set = setState, Get = function() return state end }
    end

    function api:Textbox(title, placeholder, callback)
        itemOrder += 1
        local card = create("Frame", {
            Size = UDim2.new(1, 0, 0, 56),
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            LayoutOrder = itemOrder,
        }, pageScroll)
        round(8, card)
        stroke(1, Theme.Border, 0.35, card)

        create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 16),
            Position = UDim2.new(0, 12, 0, 6),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, card)

        local box = create("TextBox", {
            Size = UDim2.new(1, -24, 0, 24),
            Position = UDim2.new(0, 12, 0, 25),
            BackgroundColor3 = Theme.Bg,
            BorderSizePixel = 0,
            PlaceholderText = placeholder or "Nhập nội dung...",
            PlaceholderColor3 = Theme.SubText,
            Text = "",
            TextColor3 = Theme.Accent,
            Font = Enum.Font.Code,
            TextSize = 11,
            ClearTextOnFocus = false,
        }, card)
        round(5, box)
        stroke(1, Theme.Border, 0.3, box)

        box.FocusLost:Connect(function()
            if callback then callback(box.Text) end
        end)
        return box
    end

    return api
end

-- ============================================================================
-- 6. BUILD ALL TABS & FUNCTIONAL BUTTONS
-- ============================================================================
local TabCombat = createTab("Combat & Farm", "⚔️", 1)
local TabShop = createTab("Shop & Styles", "🛒", 2)
local TabServer = createTab("Status & Server", "🌐", 3)
local TabPerf = createTab("Anti-Lag & VIP", "🚀", 4)

-- TAB 1: COMBAT & FARM
TabCombat:Section("Siêu Tốc Độ & Gom Quái VIP")
TabCombat:Toggle("⚡ Super Fast Attack (Đánh Siêu Nhanh)", "Tốc độ đánh cực cao, bypass cooldown, không kẹt animation", Combat.FastAttack, function(v)
    Combat.FastAttack = v
    SaveSettings("FastAttack", v)
end)

TabCombat:Toggle("🧲 Mass Bring Mobs (Gom Quái Siêu Nhiều)", "Gom tối đa 30 quái quanh 350m vào 1 chỗ, tự né Boss chống ban", Combat.BringMob, function(v)
    Combat.BringMob = v
    SaveSettings("BringMob", v)
end)

TabCombat:Toggle("🛡️ Auto Buso Haki (Tự Bật Haki Vũ Trang)", "Tự động kích hoạt Haki khi farm", Combat.AutoBuso, function(v)
    Combat.AutoBuso = v
    SaveSettings("AutoBuso", v)
end)

TabCombat:Toggle("💤 Anti-AFK 24/24 (Treo Máy Không Bị Kick)", "Chống văng game khi treo farm qua đêm", true, function(v)
    AntiBan.AntiAfk = v
end)

TabCombat:Section("Điều Khiển Di Chuyển An Toàn")
TabCombat:Button("⏹ Stop Tween Ngay Lập Tức", "Dừng di chuyển và xóa lực đẩy tránh giật lag", function()
    stopTween()
end)

-- TAB 2: SHOP & FIGHTING STYLES
TabShop:Section("Dịch Chuyển Thế Giới (Sea Travel)")
TabShop:Button("🌊 Teleport Sea 1 (Old World)", nil, function() Remote("TravelMain") end)
TabShop:Button("🏝️ Teleport Sea 2 (New World)", nil, function() Remote("TravelDressrosa") end)
TabShop:Button("🐉 Teleport Sea 3 (Third Sea)", nil, function() Remote("TravelZou") end)

TabShop:Section("Tiện Ích & Tộc (Misc & Race)")
TabShop:Button("🎁 Redeem All Codes (Nhập Full Code EXP)", nil, function()
    local codes = {
        "SUB2GAMERROBOT_EXP1", "StrawHatMaine", "Sub2OfficialNoobie", "THEGREATACE",
        "SUB2NOOBMASTER123", "Sub2Daigrock", "Axiore", "TantaiGaming", "Bluxxy",
        "STRAWHATMAINE", "3BVISITS", "UPD16", "Sub2Fer999", "Enyu_is_Pro", "JCWK",
        "StarcodeHEO", "MagicBUS", "KittGaming", "Sub2CaptainMaui", "CODESLIDE",
        "NOOB2ADMIN", "NOEXPLOIT", "FIGHT4FRUIT", "EARN_FRUITS", "EXP_5B"
    }
    local redeem = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Redeem")
    if redeem then
        for _, c in ipairs(codes) do
            task.spawn(function() pcall(function() redeem:InvokeServer(c) end) end)
        end
    end
end)
TabShop:Button("🧬 Reroll Race (Đổi Tộc - 3,000 Frags)", nil, function() Remote("BlackbeardReward", "Reroll", "2") end)
TabShop:Button("🔄 Reset Stats (Tẩy Điểm - 2,500 Frags)", nil, function()
    Remote("BlackbeardReward", "Refund", "1")
    Remote("BlackbeardReward", "Refund", "2")
end)
TabShop:Button("🤖 Buy Race Cyborg", nil, function() Remote("CyborgTrainer", "Buy") end)
TabShop:Button("👻 Buy Race Ghoul", nil, function()
    Remote("Ectoplasm", "BuyCheck", 4)
    Remote("Ectoplasm", "Change", 4)
end)

TabShop:Section("Mua Kỹ Năng (Abilities)")
TabShop:Button("🦘 Skyjump ($10,000 Beli)", nil, function() Remote("BuyHaki", "Geppo") end)
TabShop:Button("🖤 Buso Haki ($25,000 Beli)", nil, function() Remote("BuyHaki", "Buso") end)
TabShop:Button("👁️ Observation Haki ($750,000 Beli)", nil, function() Remote("KenTalk", "Buy") end)
TabShop:Button("💨 Soru ($100,000 Beli)", nil, function() Remote("BuyHaki", "Soru") end)

TabShop:Section("Mua Võ (Fighting Styles)")
local styles = {
    { "Black Leg", "Dark Step Teacher", function() Remote("BuyBlackLeg") end },
    { "Electro", "Mad Scientist", function() Remote("BuyElectro") end },
    { "Fishman Karate", "Water Kung-fu Teacher", function() Remote("BuyFishmanKarate") end },
    { "Dragon Breath", "Sabi", function()
        Remote("BlackbeardReward", "DragonClaw", "1")
        Remote("BlackbeardReward", "DragonClaw", "2")
    end },
    { "SuperHuman", "Martial Arts Master", function() Remote("BuySuperhuman") end },
    { "Death Step", "Phoeyu, the Reformed", function() Remote("BuyDeathStep") end },
    { "Sharkman Karate", "Sharkman Teacher", function() Remote("BuySharkmanKarate") end },
    { "Electric Claw", "Previous Hero", function() Remote("BuyElectricClaw") end },
    { "Dragon Talon", "Uzoth", function() Remote("BuyDragonTalon") end },
    { "God Human", "Ancient Monk", function() Remote("BuyGodhuman") end },
    { "Sanguine Art", "Shafi", function() Remote("BuySanguineArt") end },
}

for _, st in ipairs(styles) do
    local sName, npcName, buyFn = st[1], st[2], st[3]
    TabShop:Toggle("🥋 Auto Buy " .. sName, "Bay tới NPC " .. npcName .. " và mua tự động", false, function(on)
        getgenv()["AutoBuy_" .. sName] = on
        if on then
            task.spawn(function()
                while getgenv()["AutoBuy_" .. sName] do
                    task.wait(0.2)
                    pcall(function()
                        local npc = DetectNpc(npcName)
                        local hrp = npc and npc:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            if LocalPlayer:DistanceFromCharacter(hrp.Position) < 10 then
                                buyFn()
                            else
                                safeTweenTo(hrp.CFrame * CFrame.new(0, 3, 4))
                            end
                        end
                    end)
                end
            end)
        end
    end)
end

-- TAB 3: STATUS & SERVER
TabServer:Section("Trạng Thái Server Thời Gian Thực")
local LblTimer = TabServer:Label("⏱️ Server Uptime: ...")
local LblMoon = TabServer:Label("🌙 Moon Phase: ...")
local LblElite = TabServer:Label("💀 Elite Hunter: ...")
local LblMirage = TabServer:Label("🏝️ Mirage Island: ...")
local LblPrehistoric = TabServer:Label("🌋 Prehistoric Island: ...")

TabServer:Section("Chuyển Server & JobId")
local targetJobId = ""
TabServer:Textbox("Nhập JobId Server", "Dán JobId thường hoặc truongcte-...", function(txt)
    targetJobId = tostring(txt or ""):gsub("^truongcte%-", ""):gsub("^BananaCat%-", "")
end)

TabServer:Button("🚀 Join JobId Đã Nhập", "Vào thẳng server theo JobId", function()
    if targetJobId ~= "" then
        pcall(function()
            ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", targetJobId)
        end)
    end
end)

TabServer:Button("📋 Copy JobId Hiện Tại", "Sao chép JobId server đang đứng", function()
    if type(setclipboard) == "function" then
        setclipboard(tostring(game.JobId))
    end
end)

TabServer:Button("🌐 Hop Server Ít Người (<= 4 Players)", "Tự động tìm server vắng để farm mượt không bị KS", function()
    HopLowPlayerServer()
end)

-- TAB 4: ANTI-LAG & VIP OPTIMIZER
TabPerf:Section("Tối Ưu Phần Cứng & Treo Máy Siêu Mượt")
TabPerf:Button("🚀 Kích Hoạt Boost FPS & Giảm Lag 90%", "Xóa bóng đổ, hiệu ứng hạt, đưa vật liệu về SmoothPlastic", function()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
                obj.Enabled = false
            end
        end
    end)
end)

TabPerf:Button("🧹 Dọn Rác Bộ Nhớ (Clear Memory Cache)", "Giảm tràn RAM khi treo máy nhiều giờ", function()
    Combat.CachedNet = nil
    collectgarbage("collect")
end)

TabPerf:Button("🔧 Fix Lỗi Kẹt Nút Điều Khiển Game", "Khôi phục cảm ứng/nút bấm khi bị đơ UI", function()
    pcall(function()
        require(ReplicatedStorage.Modules.LastInput).IsMobile = function() return true end
    end)
end)

-- Lightweight 1s Status Loop (không gây tụt FPS)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        pcall(function()
            local t = Workspace.DistributedGameTime
            LblTimer.SetText(string.format("⏱️ Server Uptime: %02dh %02dm %02ds", math.floor(t / 3600), math.floor((t % 3600) / 60), math.floor(t % 60)))
            LblMoon.SetText("🌙 Moon Phase: " .. CheckMoon())
            LblElite.SetText(DetectEliteHunter() and "💀 Elite Hunter: ĐÃ XUẤT HIỆN ✅" or "💀 Elite Hunter: Chưa có ❌")
            local map = Workspace:FindFirstChild("Map")
            LblMirage.SetText((map and map:FindFirstChild("MysticIsland")) and "🏝️ Mirage Island: CÓ ✅" or "🏝️ Mirage Island: Không ❌")
            LblPrehistoric.SetText((map and map:FindFirstChild("PrehistoricIsland")) and "🌋 Prehistoric Island: CÓ ✅" or "🌋 Prehistoric Island: Không ❌")
        end)
        task.wait(1)
    end
end)

-- Activate Default Tab
if tabs[1] then
    tabs[1].activate()
end

print("[truong cte] Loaded Standalone Ultra VIP Hub successfully!")
