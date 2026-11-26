-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- حذف پنل قبلی در صورت اجرای مجدد اسکریپت
local existingGui = (gethui and gethui():FindFirstChild("AntiVoid_C00LSOKO")) or CoreGui:FindFirstChild("AntiVoid_C00LSOKO")
if existingGui then
    existingGui:Destroy()
end

-- ساخت رابط کاربری (UI)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntiVoid_C00LSOKO"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = (gethui and gethui()) or CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 230, 0, 115)
MainFrame.Position = UDim2.new(0.5, -115, 0.35, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 255, 120)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

-- هدر پنل
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 34)
TitleBar.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = TitleBar

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0, 10)
TitleFix.Position = UDim2.new(0, 0, 1, -10)
TitleFix.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "anti void C00LSOKO"
TitleLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.Parent = TitleBar

-- دکمه Anti-vod
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0.84, 0, 0, 44)
ToggleBtn.Position = UDim2.new(0.08, 0, 0.48, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
ToggleBtn.Text = "Anti-vod"
ToggleBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 15
ToggleBtn.AutoButtonColor = false
ToggleBtn.Parent = MainFrame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = ToggleBtn

local BtnStroke = Instance.new("UIStroke")
BtnStroke.Color = Color3.fromRGB(70, 70, 80)
BtnStroke.Thickness = 1
BtnStroke.Parent = ToggleBtn

-- قابلیت جابه‌جایی نرم پنل (موبایل و کامپیوتر)
local dragging, dragInput, dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- منطق اصلی Anti-Void و Anti-Teleport/Fling
local isEnabled = false
local lastSafeCFrame = nil
local isRecovering = false

-- تنظیمات حساسیت
local MAX_SAFE_VELOCITY = 115 -- حداکثر سرعت مجاز قبل از تشخیص پرتاب شدن
local MAX_TELEPORT_DIST = 45  -- حداکثر جابه‌جایی ناگهانی در یک فریم
local VOID_BUFFER = 25        -- فاصله ایمنی بالای خط نابودی مپ

ToggleBtn.MouseButton1Click:Connect(function()
    isEnabled = not isEnabled
    if isEnabled then
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 83) -- سبز روشن
        ToggleBtn.TextColor3 = Color3.fromRGB(10, 15, 10)
        BtnStroke.Color = Color3.fromRGB(150, 255, 180)
        
        -- ثبت فوری موقعیت فعلی هنگام روشن کردن
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            lastSafeCFrame = root.CFrame
        end
    else
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
        ToggleBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
        BtnStroke.Color = Color3.fromRGB(70, 70, 80)
    end
end)

local function zeroOutPhysics(character)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

local function recoverPlayer(character, root, humanoid)
    if isRecovering or not lastSafeCFrame then return end
    isRecovering = true

    -- خنثی کردن وضعیت افتادن یا پرتاب شدن
    if humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end

    -- صفر کردن کامل شتاب تمام قطعات کاراکتر برای جلوگیری از پرتاب مجدد
    zeroOutPhysics(character)
    root.CFrame = lastSafeCFrame + Vector3.new(0, 2, 0)
    
    -- تثبیت در فریم بعدی برای حذف کامل باگ‌های فیزیکی
    task.defer(function()
        if character and root then
            zeroOutPhysics(character)
            root.CFrame = lastSafeCFrame + Vector3.new(0, 2, 0)
        end
        isRecovering = false
    end)
end

RunService.Heartbeat:Connect(function()
    if not isEnabled or isRecovering then return end

    local character = LocalPlayer.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return end

    local currentPos = root.Position
    local velocity = root.AssemblyLinearVelocity
    local speed = velocity.Magnitude
    local voidLimit = workspace.FallenPartsDestroyHeight + VOID_BUFFER

    -- بررسی اینکه آیا کاراکتر روی زمین و در وضعیت پایدار است یا خیر
    local isGrounded = humanoid.FloorMaterial ~= Enum.Material.Air
    if isGrounded and speed < 50 and currentPos.Y > voidLimit then
        lastSafeCFrame = root.CFrame
        return
    end

    if not lastSafeCFrame then return end

    -- ۱. تشخیص سقوط به سمت Void
    local fallingIntoVoid = currentPos.Y <= voidLimit

    -- ۲. تشخیص پرتاب شدن ناگهانی (Fling)
    local isFlung = speed > MAX_SAFE_VELOCITY

    -- ۳. تشخیص تلپورت ناخواسته به مکان دور
    local distFromSafe = (currentPos - lastSafeCFrame.Position).Magnitude
    local suddenTeleport = (distFromSafe > MAX_TELEPORT_DIST) and not isGrounded

    if fallingIntoVoid or isFlung or suddenTeleport then
        recoverPlayer(character, root, humanoid)
    end
end)
