-- Banana Cat Hub v2 - Full Lua Loader & Recovery Fix (v2)
-- Chống chạy chồng, dọn UI/loop cũ, fallback HttpGet/request, chống treo timeout,
-- tối ưu FPS nhẹ máy (tắt shadow/particle/terrain deco an toàn) và bọc lỗi runtime.

local CONFIG = {
    TIMEOUT = 10,
    AUTO_ANTI_LAG = true,
    CLEAR_OLD_UI = true,
    DEBUG_LOG = true,
    local CONFIG = {
    TIMEOUT = 10,
    AUTO_ANTI_LAG = true,
    CLEAR_OLD_UI = true,
    DEBUG_LOG = true,
    SOURCES = {
        "https://raw.githubusercontent.com/truongcte/ewwwwwwwwwwwwww2ewdqfdsf6tyjkylr-/refs/heads/main/truong_hub_v3.lua",
    },
    UI_NAMES = {
        "BananaHub", "BananaCatHub", "BananaUI", "BananaHubV2", "BananaCatV2", "TruongCteLoading",
    },
}

local function logInfo(msg)
    if CONFIG.DEBUG_LOG then
        print("[BananaV2-Fix] " .. tostring(msg))
    end
end

local function logWarn(msg)
    warn("[BananaV2-Fix] " .. tostring(msg))
end

-- 1. Chống chạy chồng (double execute)
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.__BANANA_V2_FULL_LOCK then
    logWarn("Đang load hoặc đã chạy rồi, bỏ qua lần execute trùng.")
    return
end
env.__BANANA_V2_FULL_LOCK = true

local function unlock()
    env.__BANANA_V2_FULL_LOCK = false
end

-- 2. Chờ game & player sẵn sàng
if not game:IsLoaded() then
    pcall(function()
        game.Loaded:Wait()
    end)
end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

local tWait = os.clock()
while LocalPlayer and not LocalPlayer:FindFirstChild("PlayerGui") and (os.clock() - tWait) < 10 do
    task.wait(0.2)
end

-- 3. Dọn dẹp GUI cũ bị kẹt từ lần lỗi trước
local function cleanupOldUI()
    if not CONFIG.CLEAR_OLD_UI then return end
    local containers = { CoreGui }
    local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        table.insert(containers, pg)
    end
    for _, container in ipairs(containers) do
        if container then
            for _, name in ipairs(CONFIG.UI_NAMES) do
                local inst = container:FindFirstChild(name)
                if inst then
                    pcall(function() inst:Destroy() end)
                end
            end
        end
    end
end

-- 4. Anti-Lag nhẹ (chỉ chỉnh đồ họa client, không đụng hitbox/character)
local function applyAntiLag()
    if not CONFIG.AUTO_ANTI_LAG then return end
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") then
                v.Enabled = false
            end
        end
    end)
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end
    end)
end

-- 5. Lấy hàm request tương thích đa executor
local function getRequester()
    if syn and type(syn.request) == "function" then return syn.request end
    if http and type(http.request) == "function" then return http.request end
    if type(http_request) == "function" then return http_request end
    if type(request) == "function" then return request end
    return nil
end

local requester = getRequester()

-- 6. Tải script có timeout + chống trả về HTML/404
local function fetchSource(url, timeout)
    local done = false
    local payload = nil

    task.spawn(function()
        local body = nil

        pcall(function()
            if type(game.HttpGet) == "function" then
                body = game:HttpGet(url, true)
            end
        end)

        if (type(body) ~= "string" or #body < 50) and requester then
            pcall(function()
                local resp = requester({ Url = url, Method = "GET" })
                if type(resp) == "table" and type(resp.Body) == "string" then
                    body = resp.Body
                end
            end)
        end

        if type(body) == "string" and #body >= 50 then
            local lower = string.sub(body, 1, 200):lower()
            if not lower:find("<!doctype", 1, true) and not lower:find("<html", 1, true) then
                payload = body
            end
        end

        done = true
    end)

    local start = os.clock()
    while not done and (os.clock() - start) < (timeout or 10) do
        task.wait(0.1)
    end

    return payload
end

-- 7. Thực thi chính
local okRun, fatalErr = pcall(function()
    cleanupOldUI()
    applyAntiLag()

    local loaded = false
    for idx, url in ipairs(CONFIG.SOURCES) do
        logInfo(string.format("Đang thử source #%d...", idx))
        local src = fetchSource(url, CONFIG.TIMEOUT)

        if not src then
            logWarn(string.format("Source #%d timeout / bị chặn / trả HTML.", idx))
        else
            local loaderFn = (type(loadstring) == "function" and loadstring) or load
            local fn, compileErr = loaderFn(src)
            if not fn then
                logWarn(string.format("Source #%d lỗi compile: %s", idx, tostring(compileErr)))
            else
                local execOk, execErr = pcall(function()
                    local res = fn()
                    if type(res) == "function" then
                        res()
                    end
                end)
                if execOk then
                    loaded = true
                    logInfo(string.format("Chạy thành công từ source #%d!", idx))
                    break
                else
                    logWarn(string.format("Source #%d lỗi runtime: %s", idx, tostring(execErr)))
                end
            end
        end
    end

    if not loaded then
        error("Không tải/chạy được bất kỳ source nào. Kiểm tra link v2, mạng/DNS hoặc executor.")
    end
end)

unlock()

if not okRun then
    logWarn("Fatal error: " .. tostring(fatalErr))
end
