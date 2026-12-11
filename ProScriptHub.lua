-- ==============================================================================
-- Project: เรื่องโปร Hub | ProScript - Universal Key Gate (Multi-Map)
-- Platform: PC & Mobile (Universal Executor Support)
-- ==============================================================================

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ==============================================================================
-- รายชื่อแมพที่รองรับ: [เลข PlaceId] = "Script ID จากหน้าเว็บ"
-- (อนาคตทำแมพใหม่เพิ่ม แค่เพิ่มบรรทัดใหม่ในตารางนี้ได้เลย)
-- ==============================================================================
local SUPPORTED_GAMES = {
    [92700843475315] = "ROlbXOSgY9XKlkZ0qQ6V", -- River Hunter
    [120219252362013] = "vheecYDNuzIHHY6YbbDQ", -- แมพที่ 2
    -- 99 คืนในป่า (ล็อบบี้ + ในแมพ)
    [79546208627805] = "VnJSgX2DFTZicZbJDXur", -- 99 คืนในป่า (ล็อบบี้)
    [126509999114328] = "VnJSgX2DFTZicZbJDXur", -- 99 คืนในป่า (ในแมพ)
    -- Blox Fruits (ครบทั้ง 3 โลก)
    [2753915549] = "ityzqC4bsxRcHZitkrLJ", -- Blox Fruits โลก 1
    [85211729168715] = "ityzqC4bsxRcHZitkrLJ", -- Blox Fruits โลก 1 (สำรอง)
    [4442272183] = "ityzqC4bsxRcHZitkrLJ", -- Blox Fruits โลก 2
    [79091703265657] = "ityzqC4bsxRcHZitkrLJ", -- Blox Fruits โลก 2 (สำรอง)
    [7449423635] = "ityzqC4bsxRcHZitkrLJ", -- Blox Fruits โลก 3
    [100117331123089] = "ityzqC4bsxRcHZitkrLJ", -- Blox Fruits โลก 3 (สำรอง)
    -- The Pran (ล็อบบี้ + ในแมพ)
    [82610847982078] = "CMsD1XvfQxUI16XzLp6p", -- The Pran (ล็อบบี้)
    [88776416366388] = "CMsD1XvfQxUI16XzLp6p", -- The Pran (ในแมพ)
    -- แมพใหม่ (ชีวิตภาคใต้ / NS_UI)
    [129481103505596] = "fpUTPIsIk58BFUK0nmtD", -- แมพใหม่
}

-- ==============================================================================
-- CONSTANTS & CONFIGURATION
-- ==============================================================================
local BASE_URL = "https://proscripthub.vercel.app"
local LOADER_URL = "https://proscripthub.vercel.app/api/loader"
local GET_KEY_URL = "https://proscripthub.vercel.app/scripts.html"
local DISCORD_URL = "https://discord.gg/vUx3GPDEQ6"

local CURRENT_SCRIPT_ID = SUPPORTED_GAMES[game.PlaceId]
local SAVE_KEY_FILE = CURRENT_SCRIPT_ID and ("ProScript_Key_" .. CURRENT_SCRIPT_ID .. ".txt") or "ProScript_Key_Temp.txt"
local SAVE_HWID_FILE = "ProScript_Device_HWID.txt"

-- ==============================================================================
-- UNIVERSAL EXECUTOR FUNCTIONS (PC & MOBILE)
-- ==============================================================================
local _gethui = (type(gethui) == "function" and gethui) or nil
local _setclipboard = (type(setclipboard) == "function" and setclipboard)
    or (type(toclipboard) == "function" and toclipboard)
    or (type(set_clipboard) == "function" and set_clipboard)
    or nil
local _getcustomasset = (type(getcustomasset) == "function" and getcustomasset)
    or (type(getsynasset) == "function" and getsynasset)
    or nil
local _gethwid = (type(gethwid) == "function" and gethwid)
    or (type(get_hwid) == "function" and get_hwid)
    or nil

local _request = (type(request) == "function" and request)
    or (type(http_request) == "function" and http_request)
    or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
    or (type(http) == "table" and type(http.request) == "function" and http.request)
    or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
    or nil

local function GetStableHWID()
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, saved = pcall(function()
            if isfile(SAVE_HWID_FILE) then
                return readfile(SAVE_HWID_FILE)
            end
            return nil
        end)
        if ok and type(saved) == "string" and #saved >= 8 and #saved <= 200 then
            return saved
        end
    end

    local rawId = nil
    if _gethwid then
        local ok, res = pcall(_gethwid)
        if ok and type(res) == "string" and #res > 4 then
            rawId = res
        end
    end

    if not rawId then
        local ok, cid = pcall(function()
            return RbxAnalyticsService:GetClientId()
        end)
        if ok and type(cid) == "string" and #cid > 4 then
            rawId = cid
        end
    end

    if not rawId then
        rawId = "PSH-" .. tostring(LocalPlayer.UserId) .. "-" .. HttpService:GenerateGUID(false)
    end

    rawId = string.sub(tostring(rawId), 1, 180)

    if type(writefile) == "function" then
        pcall(function()
            writefile(SAVE_HWID_FILE, rawId)
        end)
    end

    return rawId
end

local function GetGuiParent()
    if _gethui then
        local ok, hui = pcall(_gethui)
        if ok and hui then return hui end
    end
    local okCore = pcall(function()
        local f = Instance.new("Folder", CoreGui)
        f:Destroy()
    end)
    return okCore and CoreGui or PlayerGui
end

local GuiParent = GetGuiParent()
for _, container in ipairs({PlayerGui, CoreGui, GuiParent}) do
    pcall(function()
        if container and container:FindFirstChild("ProScriptKeyGate") then
            container.ProScriptKeyGate:Destroy()
        end
    end)
end

-- ==============================================================================
-- PALETTE & UI DESIGN
-- ==============================================================================
local Theme = {
    BgMain = Color3.fromRGB(13, 19, 16),
    BgHeader = Color3.fromRGB(18, 27, 22),
    BgCard = Color3.fromRGB(20, 31, 25),
    BgCardHover = Color3.fromRGB(27, 42, 34),
    BgInput = Color3.fromRGB(10, 15, 12),
    Accent = Color3.fromRGB(52, 218, 122),
    AccentHover = Color3.fromRGB(72, 235, 140),
    BorderMain = Color3.fromRGB(42, 74, 55),
    BorderSubtle = Color3.fromRGB(32, 56, 42),
    TextWhite = Color3.fromRGB(245, 251, 247),
    TextSub = Color3.fromRGB(165, 194, 176),
    TextMuted = Color3.fromRGB(115, 142, 126),
    TextDark = Color3.fromRGB(9, 22, 14),
    StatusIdle = Color3.fromRGB(165, 194, 176),
    StatusWarn = Color3.fromRGB(250, 204, 75),
    StatusSuccess = Color3.fromRGB(64, 230, 134),
    StatusError = Color3.fromRGB(255, 98, 108),
    CloseBg = Color3.fromRGB(48, 22, 26),
    CloseHover = Color3.fromRGB(210, 50, 62)
}

local FastInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function Tween(obj, info, props)
    if obj and obj.Parent then
        TweenService:Create(obj, info, props):Play()
    end
end

local function AddBorderStroke(parent, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = color
    stroke.Thickness = thickness or 1.2
    stroke.Transparency = transparency or 0
    stroke.Parent = parent
    return stroke
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProScriptKeyGate"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999999
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
end)
ScreenGui.Parent = GuiParent

-- Main Window
local WinW, WinH = 460, 344
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, WinW, 0, WinH)
MainFrame.BackgroundColor3 = Theme.BgMain
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

AddBorderStroke(MainFrame, Theme.BorderMain, 1.5, 0)

-- Responsive Scale สำหรับมือถือและจอเล็ก
local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = MainFrame
local function UpdateScale()
    local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
    local sx = (vp.X - 24) / WinW
    local sy = (vp.Y - 24) / WinH
    UIScaleObj.Scale = math.clamp(math.min(sx, sy), 0.55, 1)
end
UpdateScale()
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)

-- Draggable Window
do
    local dragging, dragInput, dragStart, startPos
    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    MainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Header Bar (แสดงชื่อค่ายกลาง ไม่แสดงชื่อแมพ)
local Header = Instance.new("Frame")
Header.Parent = MainFrame
Header.BackgroundColor3 = Theme.BgHeader
Header.BorderSizePixel = 0
Header.Size = UDim2.new(1, 0, 0, 64)

local HeaderDivider = Instance.new("Frame")
HeaderDivider.Parent = Header
HeaderDivider.BackgroundColor3 = Theme.BorderSubtle
HeaderDivider.BorderSizePixel = 0
HeaderDivider.Position = UDim2.new(0, 0, 1, -1)
HeaderDivider.Size = UDim2.new(1, 0, 0, 1)

local DefaultLogo = "rbxassetid://10723414902"
local LogoUrl = "https://i.postimg.cc/BQHJQMyH/loko-kemm-ng-P-re-xng-por-Hub-(1).png"

local LogoImg = Instance.new("ImageLabel")
LogoImg.Parent = Header
LogoImg.BackgroundColor3 = Theme.BgInput
LogoImg.Position = UDim2.new(0, 18, 0.5, -20)
LogoImg.Size = UDim2.new(0, 40, 0, 40)
LogoImg.Image = DefaultLogo

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1, 0)
LogoCorner.Parent = LogoImg

AddBorderStroke(LogoImg, Theme.Accent, 1.5, 0)

task.spawn(function()
    pcall(function()
        if _getcustomasset and writefile and isfile then
            local file = "ProScript_Logo_V3.png"
            if not isfile(file) then writefile(file, game:HttpGet(LogoUrl)) end
            local asset = _getcustomasset(file)
            if asset then LogoImg.Image = asset end
        end
    end)
end)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Parent = Header
TitleLbl.BackgroundTransparency = 1
TitleLbl.Position = UDim2.new(0, 68, 0, 11)
TitleLbl.Size = UDim2.new(1, -120, 0, 22)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.Text = "ProScript Hub  |  Key System"
TitleLbl.TextColor3 = Theme.TextWhite
TitleLbl.TextStrokeTransparency = 1
TitleLbl.TextSize = 16
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left

local SubTitleLbl = Instance.new("TextLabel")
SubTitleLbl.Parent = Header
SubTitleLbl.BackgroundTransparency = 1
SubTitleLbl.Position = UDim2.new(0, 68, 0, 34)
SubTitleLbl.Size = UDim2.new(1, -120, 0, 18)
SubTitleLbl.Font = Enum.Font.GothamMedium
SubTitleLbl.Text = "ระบบยืนยันคีย์เข้าใช้งาน  •  ช่องนี้เรื่องโปร"
SubTitleLbl.TextColor3 = Theme.Accent
SubTitleLbl.TextStrokeTransparency = 1
SubTitleLbl.TextSize = 12
SubTitleLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = Header
CloseBtn.BackgroundColor3 = Theme.CloseBg
CloseBtn.Position = UDim2.new(1, -46, 0.5, -15)
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.AutoButtonColor = false
CloseBtn.Text = ""

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

AddBorderStroke(CloseBtn, Color3.fromRGB(130, 48, 56), 1.1, 0)

local X1 = Instance.new("Frame")
X1.Parent = CloseBtn
X1.AnchorPoint = Vector2.new(0.5, 0.5)
X1.Position = UDim2.new(0.5, 0, 0.5, 0)
X1.Size = UDim2.new(0, 13, 0, 2)
X1.Rotation = 45
X1.BackgroundColor3 = Theme.StatusError
X1.BorderSizePixel = 0

local X2 = Instance.new("Frame")
X2.Parent = CloseBtn
X2.AnchorPoint = Vector2.new(0.5, 0.5)
X2.Position = UDim2.new(0.5, 0, 0.5, 0)
X2.Size = UDim2.new(0, 13, 0, 2)
X2.Rotation = -45
X2.BackgroundColor3 = Theme.StatusError
X2.BorderSizePixel = 0

CloseBtn.MouseEnter:Connect(function()
    Tween(CloseBtn, FastInfo, {BackgroundColor3 = Theme.CloseHover})
    Tween(X1, FastInfo, {BackgroundColor3 = Theme.TextWhite})
    Tween(X2, FastInfo, {BackgroundColor3 = Theme.TextWhite})
end)
CloseBtn.MouseLeave:Connect(function()
    Tween(CloseBtn, FastInfo, {BackgroundColor3 = Theme.CloseBg})
    Tween(X1, FastInfo, {BackgroundColor3 = Theme.StatusError})
    Tween(X2, FastInfo, {BackgroundColor3 = Theme.StatusError})
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Input Label
local GuideLbl = Instance.new("TextLabel")
GuideLbl.Parent = MainFrame
GuideLbl.BackgroundTransparency = 1
GuideLbl.Position = UDim2.new(0, 22, 0, 78)
GuideLbl.Size = UDim2.new(1, -44, 0, 20)
GuideLbl.Font = Enum.Font.GothamMedium
GuideLbl.Text = "กรอกคีย์ของคุณ (PSH-XXXXXX-XXXXXX-XXXXXX)"
GuideLbl.TextColor3 = Theme.TextSub
GuideLbl.TextStrokeTransparency = 1
GuideLbl.TextSize = 13
GuideLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Key Input Box + Quick Clear Button
local InputHolder = Instance.new("Frame")
InputHolder.Parent = MainFrame
InputHolder.BackgroundColor3 = Theme.BgInput
InputHolder.Position = UDim2.new(0, 22, 0, 104)
InputHolder.Size = UDim2.new(1, -44, 0, 46)

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 9)
InputCorner.Parent = InputHolder

local InputStroke = AddBorderStroke(InputHolder, Theme.BorderMain, 1.4, 0)

local KeyBox = Instance.new("TextBox")
KeyBox.Parent = InputHolder
KeyBox.BackgroundTransparency = 1
KeyBox.Position = UDim2.new(0, 14, 0, 0)
KeyBox.Size = UDim2.new(1, -68, 1, 0)
KeyBox.ClearTextOnFocus = false
KeyBox.Font = Enum.Font.GothamBold
KeyBox.PlaceholderText = "วางคีย์ที่นี่ เช่น PSH-A1B2C3-D4E5F6-A7B8C9"
KeyBox.PlaceholderColor3 = Theme.TextMuted
KeyBox.Text = ""
KeyBox.TextColor3 = Theme.TextWhite
KeyBox.TextStrokeTransparency = 1
KeyBox.TextSize = 13
KeyBox.TextXAlignment = Enum.TextXAlignment.Left

local ClearBtn = Instance.new("TextButton")
ClearBtn.Parent = InputHolder
ClearBtn.BackgroundColor3 = Theme.BgCard
ClearBtn.Position = UDim2.new(1, -48, 0.5, -13)
ClearBtn.Size = UDim2.new(0, 40, 0, 26)
ClearBtn.AutoButtonColor = false
ClearBtn.Font = Enum.Font.GothamMedium
ClearBtn.Text = "ล้าง"
ClearBtn.TextColor3 = Theme.TextSub
ClearBtn.TextStrokeTransparency = 1
ClearBtn.TextSize = 12

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 6)
ClearCorner.Parent = ClearBtn

ClearBtn.MouseButton1Click:Connect(function()
    KeyBox.Text = ""
    KeyBox:CaptureFocus()
end)

KeyBox.Focused:Connect(function()
    Tween(InputStroke, FastInfo, {Color = Theme.Accent, Thickness = 1.6})
end)
KeyBox.FocusLost:Connect(function()
    Tween(InputStroke, FastInfo, {Color = Theme.BorderMain, Thickness = 1.4})
end)

pcall(function()
    if CURRENT_SCRIPT_ID and type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_KEY_FILE) then
        local savedKey = readfile(SAVE_KEY_FILE)
        if type(savedKey) == "string" and #savedKey > 0 then
            KeyBox.Text = savedKey
        end
    end
end)

-- Status Indicator Card
local StatusCard = Instance.new("Frame")
StatusCard.Parent = MainFrame
StatusCard.BackgroundColor3 = Theme.BgCard
StatusCard.Position = UDim2.new(0, 22, 0, 160)
StatusCard.Size = UDim2.new(1, -44, 0, 44)
StatusCard.ClipsDescendants = true

local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 9)
StatusCorner.Parent = StatusCard

AddBorderStroke(StatusCard, Theme.BorderSubtle, 1.1, 0)

local StatusBar = Instance.new("Frame")
StatusBar.Parent = StatusCard
StatusBar.BackgroundColor3 = Theme.Accent
StatusBar.BorderSizePixel = 0
StatusBar.Size = UDim2.new(0, 4, 1, 0)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Parent = StatusCard
StatusLbl.BackgroundTransparency = 1
StatusLbl.Position = UDim2.new(0, 14, 0, 4)
StatusLbl.Size = UDim2.new(1, -24, 1, -8)
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.Text = "สถานะ: พร้อมตรวจสอบคีย์"
StatusLbl.TextColor3 = Theme.StatusIdle
StatusLbl.TextStrokeTransparency = 1
StatusLbl.TextSize = 13
StatusLbl.TextWrapped = true
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextYAlignment = Enum.TextYAlignment.Center

local function SetStatus(msg, color)
    local activeColor = color or Theme.StatusIdle
    StatusLbl.Text = msg
    StatusLbl.TextColor3 = activeColor
    Tween(StatusBar, FastInfo, {BackgroundColor3 = activeColor})
end

-- Primary Action Buttons
local VerifyBtn = Instance.new("TextButton")
VerifyBtn.Parent = MainFrame
VerifyBtn.BackgroundColor3 = Theme.Accent
VerifyBtn.Position = UDim2.new(0, 22, 0, 216)
VerifyBtn.Size = UDim2.new(0.5, -27, 0, 44)
VerifyBtn.AutoButtonColor = false
VerifyBtn.Font = Enum.Font.GothamBold
VerifyBtn.Text = "ยืนยันคีย์ (Verify)"
VerifyBtn.TextColor3 = Theme.TextDark
VerifyBtn.TextStrokeTransparency = 1
VerifyBtn.TextSize = 14

local VerifyCorner = Instance.new("UICorner")
VerifyCorner.CornerRadius = UDim.new(0, 9)
VerifyCorner.Parent = VerifyBtn

VerifyBtn.MouseEnter:Connect(function()
    if VerifyBtn.Active then
        Tween(VerifyBtn, FastInfo, {BackgroundColor3 = Theme.AccentHover})
    end
end)
VerifyBtn.MouseLeave:Connect(function()
    if VerifyBtn.Active then
        Tween(VerifyBtn, FastInfo, {BackgroundColor3 = Theme.Accent})
    end
end)

local GetKeyBtn = Instance.new("TextButton")
GetKeyBtn.Parent = MainFrame
GetKeyBtn.BackgroundColor3 = Theme.BgCard
GetKeyBtn.Position = UDim2.new(0.5, 5, 0, 216)
GetKeyBtn.Size = UDim2.new(0.5, -27, 0, 44)
GetKeyBtn.AutoButtonColor = false
GetKeyBtn.Font = Enum.Font.GothamBold
GetKeyBtn.Text = "รับคีย์ฟรี (Get Key)"
GetKeyBtn.TextColor3 = Theme.TextWhite
GetKeyBtn.TextStrokeTransparency = 1
GetKeyBtn.TextSize = 14

local GetKeyCorner = Instance.new("UICorner")
GetKeyCorner.CornerRadius = UDim.new(0, 9)
GetKeyCorner.Parent = GetKeyBtn

AddBorderStroke(GetKeyBtn, Theme.Accent, 1.4, 0)

GetKeyBtn.MouseEnter:Connect(function()
    Tween(GetKeyBtn, FastInfo, {BackgroundColor3 = Theme.BgCardHover})
end)
GetKeyBtn.MouseLeave:Connect(function()
    Tween(GetKeyBtn, FastInfo, {BackgroundColor3 = Theme.BgCard})
end)

-- Discord Support Footer Button
local DiscordBtn = Instance.new("TextButton")
DiscordBtn.Parent = MainFrame
DiscordBtn.BackgroundColor3 = Theme.BgHeader
DiscordBtn.Position = UDim2.new(0, 22, 0, 272)
DiscordBtn.Size = UDim2.new(1, -44, 0, 38)
DiscordBtn.AutoButtonColor = false
DiscordBtn.Font = Enum.Font.GothamMedium
DiscordBtn.Text = "ติดปัญหา / รีเซ็ตเครื่อง? กดคัดลอกลิงก์ Discord"
DiscordBtn.TextColor3 = Theme.TextSub
DiscordBtn.TextStrokeTransparency = 1
DiscordBtn.TextSize = 13

local DiscordCorner = Instance.new("UICorner")
DiscordCorner.CornerRadius = UDim.new(0, 9)
DiscordCorner.Parent = DiscordBtn

AddBorderStroke(DiscordBtn, Theme.BorderSubtle, 1.1, 0)

DiscordBtn.MouseEnter:Connect(function()
    Tween(DiscordBtn, FastInfo, {BackgroundColor3 = Theme.BgCardHover, TextColor3 = Theme.TextWhite})
end)
DiscordBtn.MouseLeave:Connect(function()
    Tween(DiscordBtn, FastInfo, {BackgroundColor3 = Theme.BgHeader, TextColor3 = Theme.TextSub})
end)

DiscordBtn.MouseButton1Click:Connect(function()
    if _setclipboard then
        pcall(function() _setclipboard(DISCORD_URL) end)
        SetStatus("คัดลอกลิงก์ Discord แล้ว: " .. DISCORD_URL, Theme.StatusSuccess)
    else
        SetStatus("Discord: " .. DISCORD_URL, Theme.StatusWarn)
    end
end)

-- ==============================================================================
-- VERIFICATION & MULTI-MAP ROUTING LOGIC
-- ==============================================================================
if not CURRENT_SCRIPT_ID then
    SetStatus("ยังไม่รองรับแมพนี้ (PlaceId: " .. tostring(game.PlaceId) .. ")", Theme.StatusError)
    VerifyBtn.Active = false
    VerifyBtn.BackgroundColor3 = Theme.BgCard
    VerifyBtn.TextColor3 = Theme.TextMuted
    VerifyBtn.Text = "ไม่รองรับแมพนี้"
end

local isChecking = false

local ReasonMessages = {
    missing = "กรุณาใส่คีย์",
    not_found = "คีย์ไม่ถูกต้อง ตรวจสอบตัวอักษรอีกครั้ง",
    expired = "คีย์หมดอายุแล้ว กดรับคีย์ใหม่",
    revoked = "คีย์นี้ถูกยกเลิก กรุณาติดต่อแอดมิน",
    hwid_mismatch = "คีย์นี้ผูกกับเครื่องอื่นอยู่ รีเซ็ตได้ที่หน้าเว็บ เมนู คีย์ของฉัน",
    wrong_game = "คีย์นี้ใช้กับแมพนี้ไม่ได้",
    script_off = "สคริปต์ปิดปรับปรุงชั่วคราว"
}

local function TrimString(s)
    return (tostring(s or ""):gsub("^%s*(.-)%s*$", "%1"))
end

local function SaveKeyToDisk(keyStr)
    if type(writefile) == "function" then
        pcall(function()
            writefile(SAVE_KEY_FILE, keyStr)
        end)
    end
end

local function ClearSavedKey()
    if type(delfile) == "function" and type(isfile) == "function" then
        pcall(function()
            if isfile(SAVE_KEY_FILE) then delfile(SAVE_KEY_FILE) end
        end)
    elseif type(writefile) == "function" then
        pcall(function()
            writefile(SAVE_KEY_FILE, "")
        end)
    end
end

GetKeyBtn.MouseButton1Click:Connect(function()
    if _setclipboard then
        pcall(function() _setclipboard(GET_KEY_URL) end)
        SetStatus("คัดลอกลิงก์แล้ว นำไปเปิดในเบราว์เซอร์:\n" .. GET_KEY_URL, Theme.StatusSuccess)
    else
        SetStatus("กรุณาเปิดลิงก์นี้ในเบราว์เซอร์:\n" .. GET_KEY_URL, Theme.StatusWarn)
    end
end)

local function PostLoaderRequest(payloadJson)
    if not _request then
        return nil, "no_http"
    end

    local done = false
    local responseData = nil
    local errState = nil

    task.spawn(function()
        local ok, res = pcall(function()
            return _request({
                Url = LOADER_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = payloadJson
            })
        end)
        if not done then
            if ok and type(res) == "table" then
                responseData = res
            else
                errState = "network_error"
            end
            done = true
        end
    end)

    local startWait = os.clock()
    while not done and (os.clock() - startWait < 15) do
        task.wait(0.05)
    end

    if not done then
        done = true
        return nil, "timeout"
    end

    return responseData, errState
end

VerifyBtn.MouseButton1Click:Connect(function()
    if isChecking or not CURRENT_SCRIPT_ID then return end

    local cleanKey = TrimString(KeyBox.Text)
    KeyBox.Text = cleanKey

    if cleanKey == "" then
        SetStatus("กรุณาใส่คีย์", Theme.StatusError)
        return
    end

    isChecking = true
    VerifyBtn.Active = false
    VerifyBtn.Text = "กำลังตรวจสอบ..."
    Tween(VerifyBtn, FastInfo, {BackgroundColor3 = Theme.BgCard})
    VerifyBtn.TextColor3 = Theme.TextSub
    SetStatus("กำลังเชื่อมต่อเซิร์ฟเวอร์...", Theme.StatusWarn)

    task.spawn(function()
        local hwid = GetStableHWID()
        local payload = HttpService:JSONEncode({
            key = cleanKey,
            hwid = hwid,
            game = CURRENT_SCRIPT_ID
        })

        local res, reqErr = PostLoaderRequest(payload)

        local function ResetVerifyButton()
            isChecking = false
            VerifyBtn.Active = true
            VerifyBtn.Text = "ยืนยันคีย์ (Verify)"
            Tween(VerifyBtn, FastInfo, {BackgroundColor3 = Theme.Accent})
            VerifyBtn.TextColor3 = Theme.TextDark
        end

        if reqErr or not res or not res.Body then
            SetStatus("เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ กรุณาลองใหม่", Theme.StatusError)
            ResetVerifyButton()
            return
        end

        local okJson, data = pcall(function()
            return HttpService:JSONDecode(res.Body)
        end)

        if not okJson or type(data) ~= "table" then
            SetStatus("ตรวจสอบไม่สำเร็จ กรุณาลองใหม่", Theme.StatusError)
            ResetVerifyButton()
            return
        end

        if data.ok == true then
            local scriptSource = data.source
            if type(scriptSource) ~= "string" or TrimString(scriptSource) == "" then
                SetStatus("ตรวจสอบไม่สำเร็จ กรุณาลองใหม่", Theme.StatusError)
                ResetVerifyButton()
                return
            end

            SaveKeyToDisk(cleanKey)
            SetStatus("ยืนยันคีย์สำเร็จ! กำลังเปิดเมนูหลัก...", Theme.StatusSuccess)

            local compiledFunc, compileErr = loadstring(scriptSource)
            if not compiledFunc then
                SetStatus("โหลดสคริปต์ผิดพลาด: " .. tostring(compileErr), Theme.StatusError)
                ResetVerifyButton()
                return
            end

            task.wait(0.35)
            ScreenGui:Destroy()

            local runOk, runErr = pcall(compiledFunc)
            if not runOk then
                warn("[ProScript Hub] Runtime Error: " .. tostring(runErr))
            end
            return
        end

        ClearSavedKey()
        local reasonKey = tostring(data.reason or "")
        local userMsg = ReasonMessages[reasonKey] or "ตรวจสอบไม่สำเร็จ กรุณาลองใหม่"
        SetStatus(userMsg, Theme.StatusError)
        ResetVerifyButton()
    end)
end)
