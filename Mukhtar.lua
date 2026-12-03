local API_CONFIG = {
 DISCORD_INVITE = "https://discord.gg/quantumonyx",
 KEY_LINKS = {
 Lootlabs = "https://ads.luarmor.net/get_key?for=Quantum_Onyx_Keysytem-kHpMaTAIVYzX",
 Linkvertise = "https://ads.luarmor.net/get_key?for=Quantum_Onyx_Key_Sytem-BlvCDdtfIvfJ",
 }
}

local Directory = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/Games"
local Scripts = {
 Free = {
 [994732206] = Directory .. "/BloxFruits.lua",
 [9186719164] = Directory .. "/SailorPiece.lua",
 [8191429227] = Directory .. "/CutTrees.lua",
 },
}

local STOCK_LOADER_URL = "https://api.luarmor.net/files/v4/loaders/0ae9fe4cf963e3a13d25eed0e2ce5940.lua"

local FOLDER = "مختار Hub"
local KEY_FILE = FOLDER .. "/Key.json"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local gameId = game.GameId

local IsFileFunc = isfile or function() return false end
local ReadFileFunc = readfile or function() return "" end
local WriteFileFunc = writefile or function() end
local MakeFolderFunc= makefolder or function() end
local IsFolderFunc = isfolder or function() return false end

local function GetExecutorName()
 if identifyexecutor then return identifyexecutor() end
 if syn then return "Synapse X" end
 if KRNL_LOADED then return "Krnl" end
 if fluxus then return "Fluxus" end
 if is_sirhurt_closure then return "SirHurt" end
 return "Unknown Executor"
end

local function GetHWID()
 local hwid
 if gethwid then pcall(function() hwid = gethwid() end) end
 if get_hwid then pcall(function() hwid = get_hwid() end) end
 if not hwid or tostring(hwid) == "" then
 pcall(function()
 hwid = game:GetService("RbxAnalyticsService"):GetClientId()
 end)
 end
 if not hwid or tostring(hwid) == "" then
 hwid = "FALLBACK-" .. tostring(LocalPlayer.UserId) .. "-" .. tostring(game.PlaceId)
 end
 return tostring(hwid)
end

local function Tween(obj, props, t, style, dir)
 style = style or Enum.EasingStyle.Quint
 dir = dir or Enum.EasingDirection.Out
 TweenService:Create(obj, TweenInfo.new(t, style, dir), props):Play()
end

local function Protect(gui)
 local env = (getgenv and getgenv()) or _G
 if env.HIDEUI then
 gui.Parent = env.HIDEUI
 elseif gethui then
 gui.Parent = gethui()
 elseif syn and syn.protect_gui then
 syn.protect_gui(gui)
 gui.Parent = game:GetService("CoreGui")
 else
 gui.Parent = game:GetService("CoreGui")
 end
end

local function New(class, props, parent)
 local inst = Instance.new(class)
 for k, v in pairs(props) do
 if k ~= "Children" and k ~= "Parent" then
 pcall(function() inst[k] = v end)
 end
 end
 if props.Children then
 for _, c in ipairs(props.Children) do
 pcall(function() c.Parent = inst end)
 end
 end
 inst.Parent = props.Parent or parent
 return inst
end

local function CircleRipple(btn, mx, my)
 task.spawn(function()
 btn.ClipsDescendants = true
 local nx = mx - btn.AbsolutePosition.X
 local ny = my - btn.AbsolutePosition.Y
 local sz = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 1.6
 local c = New("ImageLabel", {
 Name = "Ripple",
 Image = "rbxassetid://266543268",
 ImageColor3 = Color3.fromRGB(255, 255, 255),
 ImageTransparency = 0.82,
 BackgroundTransparency = 1,
 ZIndex = btn.ZIndex + 5,
 Size = UDim2.new(0, 0, 0, 0),
 Position = UDim2.new(0, nx, 0, ny),
 }, btn)
 Tween(c, { Size = UDim2.new(0, sz, 0, sz), Position = UDim2.new(0.5, -sz/2, 0.5, -sz/2) }, 0.45, Enum.EasingStyle.Quad)
 Tween(c, { ImageTransparency = 1 }, 0.45, Enum.EasingStyle.Linear)
 task.wait(0.46)
 c:Destroy()
 end)
end

local function Notify(title, desc, accent, duration)
 pcall(function()
 StarterGui:SetCore("SendNotification", {
 Title = title or "مختار",
 Text = desc or "",
 Duration = duration or 5,
 })
 end)
end

local function ToTime(expire)
 if not expire or expire <= 0 then return "مدى الحياة" end
 local left = expire - os.time()
 if left < 0 then return "منتهي الصلاحية" end
 local days = math.floor(left / 86400)
 local hours = math.floor((left % 86400) / 3600)
 local minutes = math.floor((left % 3600) / 60)
 if days > 0 then return string.format("%dd %dh", days, hours) end
 if hours > 0 then return string.format("%dh %dm", hours, minutes) end
 return string.format("%dm", minutes)
end

local function SaveKey(key)
 pcall(function()
 if not IsFolderFunc(FOLDER) then MakeFolderFunc(FOLDER) end
 WriteFileFunc(KEY_FILE, HttpService:JSONEncode({ key = tostring(key):gsub("%s+", "") }))
 end)
end

local function LoadSavedKey()
 if IsFolderFunc(FOLDER) and IsFileFunc(KEY_FILE) then
 local ok, v = pcall(function()
 return HttpService:JSONDecode(ReadFileFunc(KEY_FILE))
 end)
 if ok and type(v) == "table" and v.key then
 return tostring(v.key):gsub("%s+", "")
 end
 end
 return ""
end

local function ClearKey()
 pcall(function()
 if not IsFolderFunc(FOLDER) then MakeFolderFunc(FOLDER) end
 WriteFileFunc(KEY_FILE, HttpService:JSONEncode({}))
 end)
end

local function LoadStockLoader()
 pcall(function()
 loadstring(game:HttpGet(STOCK_LOADER_URL))()
 end)
end

local function LoadScript(tier)
 if tier == "Free" then
 local url = Scripts.Free[gameId]
 if url then
 local ok, err = pcall(function()
  local source = game:HttpGet(url)
  local run = loadstring(source)
  if not run then error("تعذر تحويل ملف Blox Fruits إلى كود قابل للتشغيل") end
  run()
 end)
 if not ok then warn("[مختار] فشل تحميل سكربت Blox Fruits: " .. tostring(err)) end
 else
 -- تم إخفاء رسالة عدم توفر النسخة المجانية.
 end
 elseif tier == "Premium" then
 LoadStockLoader()
 end
end

local function ResolveAndLoadKey(keyStr, hooks)
 hooks = hooks or {}
 local onStatus = hooks.onStatus or function() end
 local onSuccess = hooks.onSuccess or function() end
 local onFail = hooks.onFail or function() end

 keyStr = keyStr and tostring(keyStr):gsub("%s+", "") or ""
 if keyStr == "" then
 onFail("empty")
 return
 end

 local startTime = os.clock()
 onStatus("جارٍ التحقق من المفتاح...")

 local sdkOk, LuarmorAPI = pcall(function()
 return loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua"))()
 end)

 if not sdkOk or type(LuarmorAPI) ~= "table" then
 onFail("sdk_unreachable")
 return
 end

 LuarmorAPI.script_id = "0ae9fe4cf963e3a13d25eed0e2ce5940"

 local checkOk, status = pcall(function()
 return LuarmorAPI.check_key(keyStr)
 end)

 if not checkOk or type(status) ~= "table" then
 onFail("check_error")
 return
 end

 local code = status.code or ""
 local data = status.data

 if code ~= "KEY_VALID" then
 ClearKey()
 onFail(code, status.message)
 return
 end

 local expire = data and data.auth_expire or 0
 if expire and expire > 0 and expire ~= -1 and expire <= os.time() then
 ClearKey()
 onFail("KEY_EXPIRED", "انتهت صلاحية المفتاح")
 return
 end

 local permanent = (not expire) or expire == 0 or expire == -1
 local elapsedStr = string.format("%.2fs", os.clock() - startTime)

 SaveKey(keyStr)
 getgenv().script_key = keyStr
 getgenv().key = keyStr
 getgenv().key_expire = expire
 getgenv().key_note = (data and data.note) or ""
 getgenv().key_executions = (data and data.total_executions) or 0
 if type(_G) == "table" then _G.script_key = keyStr end
 if type(shared)== "table" then shared.script_key = keyStr end
 pcall(function()
 if type(getrenv) == "function" then
 local env = getrenv()
 if type(env) == "table" then env.script_key = keyStr end
 end
 end)

 onStatus("المفتاح صحيح! جارٍ التحميل...")

 onSuccess({
 permanent = permanent,
 expire = expire,
 elapsedStr = elapsedStr,
 })

 LoadStockLoader()
end

local function ShowKeyUI()
 local submitting = false

 local supportInfo = {
 { label = "ديسكورد", value = "discord.gg/quantumonyx" },
 { label = "اللعبة", value = (pcall(function()
 return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
 end) and game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name)
 or "Unknown" },
 { label = "الإصدار", value = "v.مجاني" },
 }

 local SG = Instance.new("ScreenGui")
 SG.Name = "KL_" .. tostring(math.random(1e6))
 SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
 SG.ResetOnSpawn = false
 SG.IgnoreGuiInset = true
 Protect(SG)

 local Backdrop = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(0, 0, 0),
 BackgroundTransparency = 0.45,
 BorderSizePixel = 0,
 Size = UDim2.new(1, 0, 1, 0),
 ZIndex = 200,
 Parent = SG,
 })

 local W, H = 450, 310
 local Card = New("Frame", {
 AnchorPoint = Vector2.new(0.5, 0.5),
 Position = UDim2.new(0.5, 0, 0.5, 0),
 Size = UDim2.new(0, W, 0, H),
 BackgroundColor3 = Color3.fromRGB(12, 12, 14),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 ZIndex = 201,
 ClipsDescendants = true,
 Parent = SG,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 14) }),
 New("UIStroke", {
 Color = Color3.fromRGB(190, 35, 48),
 Transparency = 0.3,
 Thickness = 1.5,
 ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
 }),
 }
 })

 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(105, 12, 22),
 BackgroundTransparency = 0.85,
 BorderSizePixel = 0,
 Position = UDim2.new(0, -60, 0, -60),
 Size = UDim2.new(0, 220, 0, 220),
 ZIndex = 201,
 Parent = Card,
 Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
 })
 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(55, 8, 14),
 BackgroundTransparency = 0.85,
 BorderSizePixel = 0,
 Position = UDim2.new(1, -100, 1, -100),
 Size = UDim2.new(0, 180, 0, 180),
 ZIndex = 201,
 Parent = Card,
 Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
 })

 local Header = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(24, 16, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Size = UDim2.new(1, 0, 0, 44),
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 14) }),
 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(24, 16, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 0, 0.5, 0),
 Size = UDim2.new(1, 0, 0.5, 0),
 ZIndex = 202
 }),
 }
 })

 New("ImageLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 13, 0.5, -8),
 Size = UDim2.new(0, 16, 0, 16),
 Image = "rbxassetid://7733992528",
 ImageColor3 = Color3.fromRGB(235, 45, 60),
 ZIndex = 203,
 Parent = Header
 })

 New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 35, 0, 0),
 Size = UDim2.new(1, -130, 1, 0),
 Font = Enum.Font.FredokaOne,
 Text = "مختار — نظام المفتاح",
 TextColor3 = Color3.fromRGB(220, 200, 255),
 TextSize = 14,
 TextXAlignment = Enum.TextXAlignment.Left,
 ZIndex = 203,
 Parent = Header
 })

 New("Frame", {
 AnchorPoint = Vector2.new(1, 0.5),
 BackgroundColor3 = Color3.fromRGB(30, 60, 20),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(1, -40, 0.5, 0),
 Size = UDim2.new(0, 72, 0, 20),
 ZIndex = 203,
 Parent = Header,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 5) }),
 New("UIStroke", { Color = Color3.fromRGB(80, 200, 110), Transparency = 0.3, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
 New("TextLabel", {
 BackgroundTransparency = 1,
 Size = UDim2.new(1, 0, 1, 0),
 Font = Enum.Font.GothamBold,
 Text = "مجاني",
 TextColor3 = Color3.fromRGB(130, 235, 160),
 TextSize = 10,
 TextXAlignment = Enum.TextXAlignment.Center,
 ZIndex = 204
 }),
 }
 })

 local CloseBtn = New("ImageButton", {
 BackgroundTransparency = 1,
 AnchorPoint = Vector2.new(1, 0.5),
 Position = UDim2.new(1, -8, 0.5, 0),
 Size = UDim2.new(0, 20, 0, 20),
 Image = "rbxassetid://79324227570635",
 ImageColor3 = Color3.fromRGB(200, 80, 80),
 ZIndex = 203,
 Parent = Header
 })
 CloseBtn.MouseButton1Click:Connect(function() SG:Destroy() end)

 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(190, 35, 48),
 BackgroundTransparency = 0.3,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 0, 0, 44),
 Size = UDim2.new(1, 0, 0, 1),
 ZIndex = 202,
 Parent = Card,
 })

 local LW = 180
 local RX = LW + 18
 local RW = W - RX - 10

 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(150, 25, 38),
 BackgroundTransparency = 0.5,
 BorderSizePixel = 0,
 Position = UDim2.new(0, LW + 8, 0, 52),
 Size = UDim2.new(0, 1, 0, H - 60),
 ZIndex = 202,
 Parent = Card,
 })

 local InfoBox = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(24, 16, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 8, 0, 52),
 Size = UDim2.new(0, LW, 0, 112),
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 8) }),
 New("UIStroke", { Color = Color3.fromRGB(150, 25, 38), Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
 }
 })
 New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 9, 0, 5),
 Size = UDim2.new(1, -14, 0, 13),
 Font = Enum.Font.GothamBold,
 Text = "معلومات",
 TextColor3 = Color3.fromRGB(245, 90, 100),
 TextSize = 9,
 TextXAlignment = Enum.TextXAlignment.Left,
 ZIndex = 203,
 Parent = InfoBox
 })
 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(180, 30, 42),
 BackgroundTransparency = 0.6,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 7, 0, 20),
 Size = UDim2.new(1, -14, 0, 1),
 ZIndex = 203,
 Parent = InfoBox,
 })

 local rowY = 26
 for _, info in ipairs(supportInfo) do
 New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 9, 0, rowY),
 Size = UDim2.new(0, 55, 0, 12),
 Font = Enum.Font.GothamBold,
 Text = (info.label or "") .. ":",
 TextColor3 = Color3.fromRGB(190, 95, 105),
 TextSize = 9,
 TextXAlignment = Enum.TextXAlignment.Left,
 ZIndex = 203,
 Parent = InfoBox
 })
 New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 64, 0, rowY),
 Size = UDim2.new(1, -70, 0, 12),
 Font = Enum.Font.Gotham,
 Text = tostring(info.value or ""),
 TextColor3 = Color3.fromRGB(245, 205, 210),
 TextSize = 9,
 TextXAlignment = Enum.TextXAlignment.Left,
 TextTruncate = Enum.TextTruncate.AtEnd,
 ZIndex = 203,
 Parent = InfoBox
 })
 rowY = rowY + 16
 if rowY > 96 then break end
 end

 local ProfileBox = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(24, 16, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 8, 0, 170),
 Size = UDim2.new(0, LW, 0, 128),
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 8) }),
 New("UIStroke", { Color = Color3.fromRGB(150, 25, 38), Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
 }
 })
 New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 9, 0, 5),
 Size = UDim2.new(1, -14, 0, 13),
 Font = Enum.Font.GothamBold,
 Text = "الملف الشخصي",
 TextColor3 = Color3.fromRGB(245, 90, 100),
 TextSize = 9,
 TextXAlignment = Enum.TextXAlignment.Left,
 ZIndex = 203,
 Parent = ProfileBox
 })
 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(180, 30, 42),
 BackgroundTransparency = 0.6,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 7, 0, 20),
 Size = UDim2.new(1, -14, 0, 1),
 ZIndex = 203,
 Parent = ProfileBox,
 })

 local AvatarRing = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(170, 25, 40),
 BackgroundTransparency = 0.3,
 BorderSizePixel = 0,
 AnchorPoint = Vector2.new(0.5, 0),
 Position = UDim2.new(0.5, 0, 0, 28),
 Size = UDim2.new(0, 52, 0, 52),
 ZIndex = 203,
 Parent = ProfileBox,
 Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
 })
 local AvatarImg = New("ImageLabel", {
 BackgroundColor3 = Color3.fromRGB(20, 10, 12),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 AnchorPoint = Vector2.new(0.5, 0.5),
 Position = UDim2.new(0.5, 0, 0.5, 0),
 Size = UDim2.new(0, 46, 0, 46),
 Image = "",
 ZIndex = 204,
 Parent = AvatarRing,
 Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
 })
 local DisplayNameLbl = New("TextLabel", {
 BackgroundTransparency = 1,
 AnchorPoint = Vector2.new(0.5, 0),
 Position = UDim2.new(0.5, 0, 0, 86),
 Size = UDim2.new(1, -12, 0, 14),
 Font = Enum.Font.GothamBold,
 Text = LocalPlayer.DisplayName,
 TextColor3 = Color3.fromRGB(255, 220, 220),
 TextSize = 11,
 TextXAlignment = Enum.TextXAlignment.Center,
 TextTruncate = Enum.TextTruncate.AtEnd,
 ZIndex = 203,
 Parent = ProfileBox
 })
 New("TextLabel", {
 BackgroundTransparency = 1,
 AnchorPoint = Vector2.new(0.5, 0),
 Position = UDim2.new(0.5, 0, 0, 102),
 Size = UDim2.new(1, -12, 0, 12),
 Font = Enum.Font.Gotham,
 Text = "@" .. LocalPlayer.Name,
 TextColor3 = Color3.fromRGB(180, 135, 140),
 TextSize = 9,
 TextXAlignment = Enum.TextXAlignment.Center,
 TextTruncate = Enum.TextTruncate.AtEnd,
 ZIndex = 203,
 Parent = ProfileBox
 })

 task.spawn(function()
 local ok, img = pcall(function()
 return game:GetService("Players"):GetUserThumbnailAsync(
 LocalPlayer.UserId,
 Enum.ThumbnailType.HeadShot,
 Enum.ThumbnailSize.Size100x100
 )
 end)
 if ok and img then AvatarImg.Image = img end
 end)

 local NoticeBg = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(24, 16, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, RX, 0, 52),
 Size = UDim2.new(0, RW, 0, 50),
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 7) }),
 New("UIStroke", { Color = Color3.fromRGB(80, 200, 110), Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
 New("Frame", {
 BackgroundColor3 = Color3.fromRGB(80, 200, 110),
 BorderSizePixel = 0,
 Position = UDim2.new(0, 0, 0.5, -10),
 Size = UDim2.new(0, 3, 0, 20),
 ZIndex = 203,
 Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
 })
 }
 })
 New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 12, 0, 0),
 Size = UDim2.new(1, -16, 1, 0),
 Font = Enum.Font.Gotham,
 TextColor3 = Color3.fromRGB(140, 230, 170),
 TextSize = 10,
 TextWrapped = true,
 TextXAlignment = Enum.TextXAlignment.Left,
 TextYAlignment = Enum.TextYAlignment.Center,
 ZIndex = 203,
 Text = "مجاني — key is optional.\nEnter a key to unlock premium features.",
 Parent = NoticeBg
 })

 local LRMBar = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(24, 16, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, RX, 0, 110),
 Size = UDim2.new(0, RW, 0, 28),
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 6) }),
 New("UIStroke", { Color = Color3.fromRGB(150, 25, 38), Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
 }
 })
 New("ImageLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 8, 0.5, -6),
 Size = UDim2.new(0, 12, 0, 12),
 Image = "rbxassetid://7733992528",
 ImageColor3 = Color3.fromRGB(230, 45, 60),
 ZIndex = 203,
 Parent = LRMBar
 })
 local LRMStatusLabel = New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 25, 0, 0),
 Size = UDim2.new(1, -30, 1, 0),
 Font = Enum.Font.GothamBold,
 Text = "جاهز للتحقق",
 TextColor3 = Color3.fromRGB(230, 175, 180),
 TextSize = 10,
 TextXAlignment = Enum.TextXAlignment.Left,
 ZIndex = 203,
 Parent = LRMBar
 })

 local InputBg = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(8, 8, 10),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, RX, 0, 146),
 Size = UDim2.new(0, RW, 0, 34),
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 7) }),
 New("UIStroke", { Color = Color3.fromRGB(190, 35, 48), Transparency = 0.3, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
 }
 })
 New("ImageLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 10, 0.5, -7),
 Size = UDim2.new(0, 14, 0, 14),
 Image = "rbxassetid://7733992528",
 ImageColor3 = Color3.fromRGB(220, 45, 58),
 ZIndex = 203,
 Parent = InputBg
 })
 local KeyInput = New("TextBox", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, 30, 0, 0),
 Size = UDim2.new(1, -38, 1, 0),
 Font = Enum.Font.GothamBold,
 PlaceholderText = "أدخل مفتاح التفعيل...",
 PlaceholderColor3 = Color3.fromRGB(110, 85, 155),
 Text = LoadSavedKey(),
 TextColor3 = Color3.fromRGB(225, 205, 255),
 TextSize = 11,
 TextXAlignment = Enum.TextXAlignment.Left,
 ClearTextOnFocus = false,
 ZIndex = 203,
 Parent = InputBg
 })

 local StatusLabel = New("TextLabel", {
 BackgroundTransparency = 1,
 Position = UDim2.new(0, RX, 0, 185),
 Size = UDim2.new(0, RW, 0, 13),
 Font = Enum.Font.GothamBold,
 Text = "معرّف الجهاز: " .. GetHWID():sub(1, 12) .. "...",
 TextColor3 = Color3.fromRGB(225, 170, 175),
 TextSize = 9,
 TextXAlignment = Enum.TextXAlignment.Center,
 ZIndex = 202,
 Parent = Card
 })

 local function SetStatus(msg, col)
 StatusLabel.Text = msg
 StatusLabel.TextColor3 = col or Color3.fromRGB(225, 170, 175)
 end

 local function AnimateClose()
 Tween(Card, { Size = UDim2.new(0, W * 0.65, 0, H * 0.65), BackgroundTransparency = 1 }, 0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
 Tween(Backdrop, { BackgroundTransparency = 1 }, 0.20, Enum.EasingStyle.Quint)
 task.delay(0.22, function() SG:Destroy() end)
 end

 local function SubmitKey(keyStr)
 if submitting then return end
 submitting = true

 ResolveAndLoadKey(keyStr, {
 onStatus = function(msg)
 SetStatus(msg, Color3.fromRGB(255, 145, 155))
 end,

 onSuccess = function(info)
 submitting = false

 LRMStatusLabel.Text = info.permanent and "الميزات المميزة مفعّلة" or "المفتاح مفعّل لفترة محدودة"
 LRMStatusLabel.TextColor3 = Color3.fromRGB(80, 230, 130)
 DisplayNameLbl.TextColor3 = Color3.fromRGB(130, 220, 160)

 SetStatus("Verified in " .. info.elapsedStr .. "! Loading via Luarmor...", Color3.fromRGB(80, 230, 130))
 Notify("تم التحقق من المفتاح (" .. info.elapsedStr .. ")", "Expires: " .. ToTime(info.expire), Color3.fromRGB(80, 230, 130))

 task.wait(0.3)
 AnimateClose()
 end,

 onFail = function(code, message)
 submitting = false

 local msgMap = {
 empty = "يرجى إدخال المفتاح أولاً.",
 sdk_unreachable = "تعذّر الاتصال بخدمة التحقق.",
 check_error = "خطأ في التحقق — حاول مجدداً.",
 KEY_HWID_LOCKED = "معرّف الجهاز غير مطابق — أعد ضبط المفتاح.",
 KEY_EXPIRED = "انتهت صلاحية المفتاح — احصل على مفتاح جديد.",
 KEY_BANNED = "هذا المفتاح محظور.",
 KEY_INCORRECT = "المفتاح غير صحيح.",
 }
 local col = (code == "empty") and Color3.fromRGB(255, 175, 80) or Color3.fromRGB(255, 90, 110)
 local shown = msgMap[code] or tostring(message or ("Error: " .. tostring(code)))
 SetStatus(shown, col)
 if code ~= "empty" then
 Notify("تم رفض المفتاح", shown, Color3.fromRGB(255, 90, 110))
 end
 end,
 })
 end

 local BtnY = 202
 local BtnH = 30
 local BtnGap = 6
 local BtnW = math.floor((RW - BtnGap * 2) / 3)

 local function MakeBtn(label, px, w, bg, tc, cb)
 local btn = New("TextButton", {
 BackgroundColor3 = bg,
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, px, 0, BtnY),
 Size = UDim2.new(0, w, 0, BtnH),
 AutoButtonColor = false,
 Text = "",
 ClipsDescendants = true,
 ZIndex = 202,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 7) }),
 New("TextLabel", {
 BackgroundTransparency = 1,
 Size = UDim2.new(1, 0, 1, 0),
 Font = Enum.Font.FredokaOne,
 Text = label,
 TextColor3 = tc,
 TextSize = 13,
 TextXAlignment = Enum.TextXAlignment.Center,
 ZIndex = 203
 })
 }
 })
 btn.MouseEnter:Connect(function()
 Tween(btn, { BackgroundColor3 = bg:Lerp(Color3.fromRGB(255, 255, 255), 0.15) }, 0.12)
 end)
 btn.MouseLeave:Connect(function()
 Tween(btn, { BackgroundColor3 = bg }, 0.16)
 end)
 btn.MouseButton1Click:Connect(function()
 CircleRipple(btn, Mouse.X, Mouse.Y)
 cb()
 end)
 return btn
 end

 MakeBtn("النسخة المجانية", RX, BtnW, Color3.fromRGB(65, 14, 22), Color3.fromRGB(255, 195, 200), function()
 if not Scripts.Free[gameId] then
 SetStatus("لا توجد نسخة مجانية لهذه اللعبة.", Color3.fromRGB(255, 150, 80))
 else
 AnimateClose()
 LoadScript("Free")
 end
 end)

 local panelOpen = false
 local OptionPanel = New("Frame", {
 BackgroundColor3 = Color3.fromRGB(12, 12, 14),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, RX + BtnW + BtnGap, 0, BtnY - 78),
 Size = UDim2.new(0, BtnW, 0, 72),
 ZIndex = 215,
 Visible = false,
 ClipsDescendants = false,
 Parent = Card,
 Children = {
 New("UICorner", { CornerRadius = UDim.new(0, 7) }),
 New("UIStroke", {
 Color = Color3.fromRGB(190, 35, 48),
 Transparency = 0.3,
 Thickness = 1,
 ApplyStrokeMode = Enum.ApplyStrokeMode.Border
 }),
 }
 })

 local function MakeOptionBtn(label, yPos, link, statusMsg)
 local btn = New("TextButton", {
 BackgroundColor3 = Color3.fromRGB(55, 12, 18),
 BackgroundTransparency = 0,
 BorderSizePixel = 0,
 Position = UDim2.new(0, 4, 0, yPos),
 Size = UDim2.new(1, -8, 0, 30),
 AutoButtonColor = false,
 Text = label,
 Font = Enum.Font.GothamBold,
 TextColor3 = Color3.fromRGB(255, 210, 215),
 TextSize = 11,
 ZIndex = 216,
 Parent = OptionPanel,
 Children = { New("UICorner", { CornerRadius = UDim.new(0, 5) }) }
 })
 btn.MouseEnter:Connect(function() Tween(btn, { BackgroundColor3 = Color3.fromRGB(95, 18, 28) }, 0.10) end)
 btn.MouseLeave:Connect(function() Tween(btn, { BackgroundColor3 = Color3.fromRGB(55, 12, 18) }, 0.12) end)
 btn.MouseButton1Click:Connect(function()
 CircleRipple(btn, Mouse.X, Mouse.Y)
 pcall(function() (setclipboard or toclipboard)(link) end)
 SetStatus(statusMsg, Color3.fromRGB(105, 195, 255))
 task.delay(0.12, function()
 panelOpen = false
 OptionPanel.Visible = false
 end)
 end)
 return btn
 end

 MakeOptionBtn("Lootlabs", 4, API_CONFIG.KEY_LINKS.Lootlabs, "تم نسخ الرابط!")
 MakeOptionBtn("Linkvertise", 38, API_CONFIG.KEY_LINKS.Linkvertise, "تم نسخ الرابط!")

 local getKeyBtn = MakeBtn("الحصول على مفتاح", RX + BtnW + BtnGap, BtnW, Color3.fromRGB(20, 45, 90), Color3.fromRGB(130, 195, 255), function()
 panelOpen = not panelOpen
 OptionPanel.Visible = panelOpen
 end)

 UserInputService.InputBegan:Connect(function(input)
 if not panelOpen then return end
 if input.UserInputType ~= Enum.UserInputType.MouseButton1 and
 input.UserInputType ~= Enum.UserInputType.Touch then return end
 local pos = input.Position
 local ap, as = OptionPanel.AbsolutePosition, OptionPanel.AbsoluteSize
 local gkp, gks = getKeyBtn.AbsolutePosition, getKeyBtn.AbsoluteSize
 local onPanel = pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
 local onBtn = pos.X >= gkp.X and pos.X <= gkp.X + gks.X and pos.Y >= gkp.Y and pos.Y <= gkp.Y + gks.Y
 if not onPanel and not onBtn then
 panelOpen = false
 OptionPanel.Visible = false
 end
 end)

 MakeBtn("تفعيل المفتاح", RX + (BtnW + BtnGap) * 2, BtnW, Color3.fromRGB(125, 18, 30), Color3.fromRGB(255, 215, 220), function()
 SubmitKey(KeyInput.Text)
 end)

 KeyInput.FocusLost:Connect(function(enterPressed)
 if enterPressed then SubmitKey(KeyInput.Text) end
 end)
end

local function AuthenticateAndLoad()
 local savedKey = LoadSavedKey()
 if savedKey and #savedKey > 0 then
 task.spawn(function()
 ResolveAndLoadKey(savedKey, {
 onStatus = function() end,
 onSuccess = function(info)
 Notify("أهلاً بعودتك", "تم تسجيل الدخول تلقائياً خلال " .. info.elapsedStr .. ".", Color3.fromRGB(80, 230, 130))
 end,
 onFail = function()
 ClearKey()
 ShowKeyUI()
 end,
 })
 end)
 else
 ShowKeyUI()
 end
end

-- واجهة مختار M: تشغيل النسخة المجانية وإظهار/إخفاء واجهة السكربت.
-- ملاحظة: وظائف اللعبة الأصلية يتم تحميلها من ملف BloxFruits.lua الخارجي المحدد في Scripts.Free.
local ToggleGui = Instance.new("ScreenGui")
ToggleGui.Name = "Mukhtar_M_Toggle"
ToggleGui.ResetOnSpawn = false
ToggleGui.IgnoreGuiInset = true
ToggleGui.DisplayOrder = 999999
pcall(function() ToggleGui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not ToggleGui.Parent then ToggleGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MButton = Instance.new("TextButton")
MButton.Name = "M"
MButton.Size = UDim2.new(0, 48, 0, 48)
MButton.Position = UDim2.new(0, 18, 0.45, 0)
MButton.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
MButton.BorderSizePixel = 0
MButton.Text = "M"
MButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MButton.TextSize = 24
MButton.Font = Enum.Font.GothamBlack
MButton.AutoButtonColor = true
MButton.Parent = ToggleGui
local MCorner = Instance.new("UICorner")
MCorner.CornerRadius = UDim.new(1, 0)
MCorner.Parent = MButton
local MStroke = Instance.new("UIStroke")
MStroke.Color = Color3.fromRGB(220, 25, 45)
MStroke.Thickness = 2
MStroke.Parent = MButton

local hiddenGuis = {}
local function TrackGui(obj)
    if obj:IsA("ScreenGui") and obj ~= ToggleGui and obj.Name ~= "Mukhtar_M_Toggle" then
        hiddenGuis[obj] = obj.Enabled
    end
end
local function ToggleScriptUi()
    local shouldShow = false
    for gui, wasEnabled in pairs(hiddenGuis) do
        if gui and gui.Parent then
            shouldShow = shouldShow or (gui.Enabled == false)
        end
    end
    for gui, wasEnabled in pairs(hiddenGuis) do
        if gui and gui.Parent then gui.Enabled = shouldShow end
    end
end
MButton.MouseButton1Click:Connect(ToggleScriptUi)

-- التقاط الواجهات التي ينشئها ملف اللعبة بعد تشغيله.
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
playerGui.ChildAdded:Connect(TrackGui)
pcall(function()
    local core = (gethui and gethui()) or game:GetService("CoreGui")
    core.ChildAdded:Connect(TrackGui)
end)

-- تشغيل النسخة المجانية مباشرة بدون طلب مفتاح.
LoadScript("Free")
task.defer(function()
    for _, gui in ipairs(playerGui:GetChildren()) do TrackGui(gui) end
    pcall(function()
        local core = (gethui and gethui()) or game:GetService("CoreGui")
        for _, gui in ipairs(core:GetChildren()) do TrackGui(gui) end
    end)
end)
