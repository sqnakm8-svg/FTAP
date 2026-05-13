-- Delta Script: Object Possession & Flight
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera
local rs = game:GetService("RunService")

local isControlling = false
local controlledPart = nil
local bp, bg -- قوى الحركة

-- إنشاء الواجهة (مربع صغير جداً فوق يسار)
local sg = Instance.new("ScreenGui", player.PlayerGui)
local btn = Instance.new("TextButton", sg)
btn.Size = UDim2.new(0, 40, 0, 40)
btn.Position = UDim2.new(0, 10, 0, 10)
btn.BackgroundColor3 = Color3.fromRGB(0, 255, 120) -- لون أخضر "Ab_aste"
btn.Text = "OFF"
btn.TextColor3 = Color3.new(0, 0, 0)
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 14

local corner = Instance.new("UICorner", btn)
corner.CornerRadius = ToolUnit.new(0, 8)

-- وظيفة التحكم
local function startControl(part)
    controlledPart = part
    isControlling = true
    btn.Text = "ON"
    
    -- إخفاء اللاعب
    if player.Character then
        player.Character.HumanoidRootPart.Anchored = true
        for _, v in pairs(player.Character:GetChildren()) do
            if v:IsA("BasePart") then v.Transparency = 1 v.CanCollide = false end
        end
    end

    -- إضافة القوى
    bp = Instance.new("BodyPosition", controlledPart)
    bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bp.P = 10000
    
    bg = Instance.new("BodyGyro", controlledPart)
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    
    print("الان تقدر تتحكم فيه")
end

-- وظيفة الإلغاء
local function release()
    if controlledPart then
        if bp then bp:Destroy() end
        if bg then bg:Destroy() end
        if player.Character then
            player.Character.HumanoidRootPart.Anchored = false
            for _, v in pairs(player.Character:GetChildren()) do
                if v:IsA("BasePart") then v.Transparency = 0 v.CanCollide = true end
            end
        end
        controlledPart = nil
        isControlling = false
        btn.Text = "OFF"
    end
end

-- ضغط الزر (إلغاء التحكم)
btn.MouseButton1Click:Connect(function()
    if isControlling then
        release()
    end
end)

-- اللمس (الاختيار)
mouse.Button1Down:Connect(function()
    if not isControlling and mouse.Target then
        if not mouse.Target:IsDescendantOf(player.Character) then
            startControl(mouse.Target)
        end
    end
end)

-- تحديث الطيران (RenderStepped)
rs.RenderStepped:Connect(function()
    if isControlling and controlledPart and bp and bg then
        -- الطيران باتجاه الكاميرا
        bp.Position = camera.CFrame.Position + (camera.CFrame.LookVector * 15)
        bg.CFrame = camera.CFrame
        
        -- نقل الشخصية خلف الجسم لضمان التحميل
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = controlledPart.CFrame * CFrame.new(0,0,2)
        end
    end
end)
