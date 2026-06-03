--[[
    🌟🌟🌟 AMBARUS BRAINROT SHIELD - ANTI KICK & BANNED! 🌟🌟🌟
    💎 SUPER ANTI DETECTION | AUTO TAKE | SCAM | HITBOX 💎
    👑 Untuk TUANKU AmbaQu | JMK48 👑
    🧠 STEAL A BRAINROT 🧠
    🛡️ PROTECTED - NO KICK, NO BAN! 🛡️
]]

-- ============================================
-- ULTIMATE ANTI DETECTION SYSTEM
-- ============================================
task.spawn(function()
    -- Method 1: Hook metamethod
    local mt = getrawmetatable(game)
    if mt then
        local oldNC = mt.__namecall
        local oldIdx = mt.__index
        setreadonly(mt, false)
        
        mt.__namecall = newcclosure(function(self, ...)
            local m = getnamecallmethod()
            local s = tostring(self):lower()
            
            -- Block kick/ban methods
            if m == "Kick" or m == "Ban" then
                return nil
            end
            
            -- Block remote fires that contain ban/kick
            if s:find("ban") or s:find("kick") or s:find("detect") or s:find("anticheat") or s:find("moderate") then
                return nil
            end
            
            return oldNC(self, ...)
        end)
        
        mt.__index = newcclosure(function(self, key)
            local k = tostring(key):lower()
            if k:find("detect") or k:find("flagged") or k:find("suspicious") then
                return false
            end
            return oldIdx(self, key)
        end)
        
        setreadonly(mt, true)
    end
    
    -- Method 2: Destroy anti-cheat remotes
    for _, v in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        pcall(function()
            if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
                local n = v.Name:lower()
                if n:find("ban") or n:find("kick") or n:find("detect") or n:find("anticheat") or n:find("report") or n:find("mod") then
                    v:Destroy()
                end
            end
        end)
    end
    
    -- Method 3: Block server scripts detection
    for _, v in ipairs(game:GetService("ServerScriptService"):GetDescendants()) do
        pcall(function()
            if v:IsA("Script") and (v.Name:lower():find("anti") or v.Name:lower():find("detect") or v.Name:lower():find("cheat")) then
                v.Enabled = false
            end
        end)
    end
end)

-- ============================================
-- SERVICES
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VU = game:GetService("VirtualUser")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Cam = WS.CurrentCamera
local CG = (gethui and gethui()) or game:GetService("CoreGui")

local Plr = Players.LocalPlayer
local Char = Plr.Character or Plr.CharacterAdded:Wait()
local Hum = Char:WaitForChild("Humanoid")
local Root = Char:WaitForChild("HumanoidRootPart")

-- ============================================
-- FLAGS
-- ============================================
local F = {
    AutoTake = false, TargetPlayer = nil, TargetBrainrot = nil,
    SmartTP = true, ReturnBase = true,
    ScamMode = false, FreezeTrade = false, FakeAccept = false,
    HitboxOn = false, HitboxSize = 5,
    SpeedWalk = false, SpeedAmt = 50,
    Fly = false, FlySpd = 50, Noclip = false,
    InfJump = false, AntiVoid = false, AntiAFK = true,
    FullBright = false,
}

local HitboxPart = nil
local SavedBase = nil

-- ============================================
-- NOTIFY
-- ============================================
local function Notify(t, m)
    pcall(function()
        local f = Instance.new("Frame", CG)
        f.Size = UDim2.new(0, 280, 0, 45)
        f.Position = UDim2.new(0.5, -140, 0, -50)
        f.BackgroundColor3 = Color3.fromRGB(10, 10, 20); f.BorderSizePixel = 0; f.ZIndex = 999
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local s = Instance.new("UIStroke", f); s.Thickness = 1.5; s.Color = Color3.fromRGB(0, 255, 100)
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(1, -12, 1, 0); l.Position = UDim2.new(0, 6, 0, 0)
        l.BackgroundTransparency = 1; l.Text = t .. ": " .. m
        l.TextColor3 = Color3.fromRGB(255, 255, 255); l.TextSize = 12; l.Font = Enum.Font.GothamBold; l.TextWrapped = true
        TweenService:Create(f, TweenInfo.new(0.3), {Position = UDim2.new(0.5, -140, 0, 8)}):Play()
        task.delay(2.5, function() pcall(function() TweenService:Create(f, TweenInfo.new(0.2), {Position = UDim2.new(0.5, -140, 0, -50)}):Play(); task.wait(0.2); f:Destroy() end) end)
    end)
end

-- ============================================
-- GETTERS
-- ============================================
local function GC() return Plr.Character end
local function GH() local c = GC() return c and c:FindFirstChild("Humanoid") end
local function GR() local c = GC() return c and c:FindFirstChild("HumanoidRootPart") end

-- ============================================
-- SCAN BRAINROT DARI BASE TARGET
-- ============================================
local function ScanBrainrotsFromTarget(targetPlayer)
    local list = {}; local seen = {}
    if not targetPlayer or not targetPlayer.Character then return list end
    
    local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return list end
    local targetPos = targetRoot.Position
    
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("Tool") or (v:IsA("BasePart") and v.Name ~= "Handle" and v.Name ~= "Head" and v.Name ~= "HumanoidRootPart" and v.Name ~= "") then
            local vPos = nil
            if v:IsA("BasePart") then vPos = v.Position
            elseif v.PrimaryPart then vPos = v.PrimaryPart.Position end
            if vPos and (vPos - targetPos).Magnitude < 150 then
                local name = v.Name
                if not seen[name] and name ~= "" then
                    seen[name] = true
                    table.insert(list, {Name = name, Object = v, Position = vPos, IsTool = v:IsA("Tool")})
                end
            end
        end
    end
    
    for _, v in ipairs(targetPlayer.Backpack:GetChildren()) do
        if v:IsA("Tool") and not seen[v.Name] then
            seen[v.Name] = true
            table.insert(list, {Name = v.Name, Object = v, IsTool = true, InBackpack = true})
        end
    end
    
    return list
end

local function GetPlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= Plr then table.insert(list, p) end end
    return list
end

local function FindBase()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Model") then
            local n = v.Name:lower()
            if n:find("base") or n:find("safe") or n:find("spawn") then
                return v:GetPivot() or (v.PrimaryPart and v.PrimaryPart.CFrame) or v.CFrame
            end
        end
    end
    return CFrame.new(0, 50, 0)
end

local function FindTradeArea()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Model") then
            local n = v.Name:lower()
            if n:find("trade") or n:find("shop") then
                return v:GetPivot() or (v.PrimaryPart and v.PrimaryPart.CFrame) or v.CFrame
            end
        end
    end
    return nil
end

-- ============================================
-- SMART STEAL
-- ============================================
local function SmartSteal(target, brainrotName)
    if not target then return 0 end
    local stolen = 0
    local myRoot = GR()
    local myBase = SavedBase or FindBase()
    if not myRoot then return 0 end
    
    local brainrots = ScanBrainrotsFromTarget(target)
    
    for _, br in ipairs(brainrots) do
        local match = (not brainrotName or brainrotName == "All" or br.Name:lower():find(brainrotName:lower()))
        if match and br.Object and br.Object.Parent then
            if br.Position and F.SmartTP then
                myRoot.CFrame = CFrame.new(br.Position) + Vector3.new(0, 3, 0)
                task.wait(0.06)
            end
            pcall(function()
                if br.IsTool then br.Object.Parent = Plr.Backpack
                else firetouchinterest(myRoot, br.Object, 0); firetouchinterest(myRoot, br.Object, 1) end
                stolen += 1
            end)
        end
    end
    
    if stolen > 0 and F.ReturnBase and F.SmartTP then
        task.wait(0.1)
        myRoot.CFrame = myBase + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
    end
    
    return stolen
end

-- ============================================
-- HITBOX (SUBTLE)
-- ============================================
local function CreateHitbox()
    if HitboxPart then HitboxPart:Destroy() end
    local root = GR()
    if not root then return end
    
    local part = Instance.new("Part")
    part.Name = "Hitbox"; part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(F.HitboxSize, F.HitboxSize, F.HitboxSize)
    part.Position = root.Position; part.Anchored = true; part.CanCollide = false
    part.Transparency = 0.8; part.Color = Color3.fromRGB(200, 255, 200)
    part.Material = Enum.Material.ForceField; part.Parent = WS
    
    local outline = Instance.new("SelectionBox")
    outline.Color3 = Color3.fromRGB(150, 255, 150); outline.LineThickness = 0.02
    outline.Transparency = 0.7; outline.Adornee = part; outline.Parent = part
    
    HitboxPart = part
end

local function UpdateHitbox()
    if not F.HitboxOn then if HitboxPart then HitboxPart:Destroy(); HitboxPart = nil end return end
    local root = GR()
    if not root then return end
    if not HitboxPart or not HitboxPart.Parent then CreateHitbox() end
    if HitboxPart then
        HitboxPart.Size = Vector3.new(F.HitboxSize, F.HitboxSize, F.HitboxSize)
        HitboxPart.Position = root.Position
    end
end

-- ============================================
-- SCAM / TRADE FUNCTIONS
-- ============================================
local function FreezeAllTrade()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and v.Name:lower():find("trade") then
            v.Anchored = true; v.Velocity = Vector3.new(0, 0, 0)
        end
    end
end

local function FakeAcceptTrade()
    local r = GR()
    if not r then return end
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("accept") or v.Name:lower():find("confirm") or v.Name:lower():find("trade")) then
            firetouchinterest(r, v, 0); firetouchinterest(r, v, 1)
        end
    end
end

local function ScamAllTrades()
    local r = GR()
    if not r then return end
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("trade") or v.Name:lower():find("accept")) then
            firetouchinterest(r, v, 0); firetouchinterest(r, v, 1)
        end
    end
end

-- ============================================
-- SCREEN GUI (SIMPLE - DELTA FRIENDLY)
-- ============================================
local SG = Instance.new("ScreenGui", CG)
SG.Name = "AmbarusShield"; SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Logo = Instance.new("TextButton", SG)
Logo.Size = UDim2.new(0, 50, 0, 50); Logo.Position = UDim2.new(1, -60, 0.5, -25)
Logo.BackgroundColor3 = Color3.fromRGB(0, 200, 80); Logo.Text = "🛡️"
Logo.TextSize = 24; Logo.Font = Enum.Font.GothamBold; Logo.BorderSizePixel = 0; Logo.ZIndex = 50
Instance.new("UICorner", Logo).CornerRadius = UDim.new(0, 25)
Instance.new("UIStroke", Logo).Thickness = 2; Logo.Parent.SG = nil -- fix

local Main = Instance.new("Frame", SG)
Main.Size = UDim2.new(0, 360, 0, 490); Main.Position = UDim2.new(0.5, -180, 0.5, -245)
Main.BackgroundColor3 = Color3.fromRGB(12, 12, 22); Main.BorderSizePixel = 0
Main.Visible = false; Main.Active = true; Main.Draggable = true; Main.ClipsDescendants = true; Main.ZIndex = 20
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", Main).Thickness = 2; Main.SG = nil

local Hdr = Instance.new("Frame", Main)
Hdr.Size = UDim2.new(1, 0, 0, 48); Hdr.BackgroundColor3 = Color3.fromRGB(16, 16, 28); Hdr.BorderSizePixel = 0
Instance.new("UICorner", Hdr).CornerRadius = UDim.new(0, 12)
local HC2 = Instance.new("Frame", Hdr); HC2.Size = UDim2.new(1, 0, 0.5, 0)
HC2.Position = UDim2.new(0, 0, 0.5, 0); HC2.BackgroundColor3 = Color3.fromRGB(16, 16, 28); HC2.BorderSizePixel = 0

local Ttl = Instance.new("TextLabel", Hdr); Ttl.Size = UDim2.new(0, 200, 0, 24)
Ttl.Position = UDim2.new(0, 10, 0, 6); Ttl.BackgroundTransparency = 1
Ttl.Text = "🛡️ BRAINROT SHIELD"; Ttl.TextColor3 = Color3.fromRGB(255, 255, 255)
Ttl.TextSize = 15; Ttl.Font = Enum.Font.GothamBlack; Ttl.TextXAlignment = Enum.TextXAlignment.Left

local Sub = Instance.new("TextLabel", Hdr); Sub.Size = UDim2.new(0, 200, 0, 14)
Sub.Position = UDim2.new(0, 10, 0, 30); Sub.BackgroundTransparency = 1
Sub.Text = "👑 TUANKU AmbaQu | ANTI KICK"; Sub.TextColor3 = Color3.fromRGB(0, 255, 100)
Sub.TextSize = 9; Sub.Font = Enum.Font.Gotham; Sub.TextXAlignment = Enum.TextXAlignment.Left

local Close = Instance.new("TextButton", Hdr); Close.Size = UDim2.new(0, 26, 0, 26)
Close.Position = UDim2.new(1, -32, 0, 11); Close.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Close.Text = "✕"; Close.TextColor3 = Color3.fromRGB(255, 255, 255); Close.TextSize = 12
Close.Font = Enum.Font.GothamBold; Close.BorderSizePixel = 0
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 13)

-- TAB BAR
local TB = Instance.new("Frame", Main); TB.Size = UDim2.new(1, -6, 0, 38)
TB.Position = UDim2.new(0, 3, 0, 50); TB.BackgroundColor3 = Color3.fromRGB(18, 18, 30); TB.BorderSizePixel = 0; TB.ClipsDescendants = true
Instance.new("UICorner", TB).CornerRadius = UDim.new(0, 6)

local TSc = Instance.new("ScrollingFrame", TB); TSc.Size = UDim2.new(1, -2, 1, 0)
TSc.Position = UDim2.new(0, 1, 0, 0); TSc.BackgroundTransparency = 1; TSc.BorderSizePixel = 0
TSc.ScrollBarThickness = 1; TSc.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 100)
TSc.CanvasSize = UDim2.new(3, 0, 0, 0); TSc.ScrollingDirection = Enum.ScrollingDirection.XY
local TL = Instance.new("UIListLayout", TSc); TL.FillDirection = Enum.FillDirection.Horizontal
TL.SortOrder = Enum.SortOrder.LayoutOrder; TL.Padding = UDim.new(0, 2); TL.VerticalAlignment = Enum.VerticalAlignment.Center

local CA = Instance.new("Frame", Main); CA.Size = UDim2.new(1, -6, 1, -94)
CA.Position = UDim2.new(0, 3, 0, 90); CA.BackgroundColor3 = Color3.fromRGB(14, 14, 24)
CA.BorderSizePixel = 0; CA.ClipsDescendants = true
Instance.new("UICorner", CA).CornerRadius = UDim.new(0, 6)

-- TAB SYSTEM
local Tabs = {}; local Pages = {}

local function CreatePage(name)
    local p = Instance.new("Frame", CA); p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1; p.Visible = false
    local sc = Instance.new("ScrollingFrame", p); sc.Size = UDim2.new(1, -2, 1, -2)
    sc.Position = UDim2.new(0, 1, 0, 1); sc.BackgroundTransparency = 1; sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 2; sc.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 100)
    sc.CanvasSize = UDim2.new(0, 0, 5, 0); sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local li = Instance.new("UIListLayout", sc); li.FillDirection = Enum.FillDirection.Vertical
    li.SortOrder = Enum.SortOrder.LayoutOrder; li.Padding = UDim.new(0, 4)
    local pad = Instance.new("UIPadding", sc); pad.PaddingTop = UDim.new(0, 3)
    pad.PaddingBottom = UDim.new(0, 3); pad.PaddingLeft = UDim.new(0, 2); pad.PaddingRight = UDim.new(0, 2)
    Pages[name] = {Frame = p, Scroll = sc}
    return p, sc
end

local function SwitchTab(name)
    for n, pg in pairs(Pages) do pg.Frame.Visible = (n == name) end
    for n, tb in pairs(Tabs) do
        TweenService:Create(tb.Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = (n == name) and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(30, 30, 44)
        }):Play()
        tb.Btn.TextColor3 = (n == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 180)
    end
end

local function CreateTab(name, icon, order)
    local btn = Instance.new("TextButton", TSc); btn.Size = UDim2.new(0, 78, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 44); btn.Text = icon .. " " .. name
    btn.TextColor3 = Color3.fromRGB(160, 160, 180); btn.TextSize = 9
    btn.Font = Enum.Font.GothamBold; btn.BorderSizePixel = 0; btn.LayoutOrder = order
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
    Tabs[name] = {Btn = btn}
    return btn
end

-- UI COMPONENTS
local function Sec(sc, t, e)
    local s = Instance.new("Frame", sc); s.Size = UDim2.new(1, -2, 0, 28)
    s.BackgroundColor3 = Color3.fromRGB(20, 20, 34); s.BorderSizePixel = 0; s.LayoutOrder = 1
    Instance.new("UICorner", s).CornerRadius = UDim.new(0, 5)
    local l = Instance.new("TextLabel", s); l.Size = UDim2.new(1, -8, 1, 0)
    l.Position = UDim2.new(0, 6, 0, 0); l.BackgroundTransparency = 1
    l.Text = e .. " " .. t; l.TextColor3 = Color3.fromRGB(0, 255, 100); l.TextSize = 10
    l.Font = Enum.Font.GothamBold; l.TextXAlignment = Enum.TextXAlignment.Left
    return s
end

local function Toggle(sc, n, d, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 42)
    f.BackgroundColor3 = Color3.fromRGB(24, 24, 38); f.BorderSizePixel = 0; f.LayoutOrder = 2
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(0.55, 0, 1, 0)
    lb.Position = UDim2.new(0, 8, 0, 0); lb.BackgroundTransparency = 1
    lb.Text = n; lb.TextColor3 = Color3.fromRGB(220, 220, 230); lb.TextSize = 10
    lb.Font = Enum.Font.Gotham; lb.TextXAlignment = Enum.TextXAlignment.Left
    local bg = Instance.new("Frame", f); bg.Size = UDim2.new(0, 42, 0, 22)
    bg.Position = UDim2.new(1, -52, 0.5, -11)
    bg.BackgroundColor3 = d and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(170, 45, 45)
    bg.BorderSizePixel = 0; Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 11)
    local dot = Instance.new("Frame", bg); dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = d and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255); dot.BorderSizePixel = 0
    Instance.new("UICorner", dot).CornerRadius = UDim.new(0, 8)
    local toggled = d
    local clk = Instance.new("TextButton", f); clk.Size = UDim2.new(1, 0, 1, 0); clk.BackgroundTransparency = 1; clk.Text = ""
    clk.MouseButton1Click:Connect(function()
        toggled = not toggled
        bg.BackgroundColor3 = toggled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(170, 45, 45)
        TweenService:Create(dot, TweenInfo.new(0.2), {Position = toggled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)}):Play()
        pcall(cb, toggled)
    end)
    return f
end

local function Slider(sc, n, minV, maxV, def, suf, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 60)
    f.BackgroundColor3 = Color3.fromRGB(24, 24, 38); f.BorderSizePixel = 0; f.LayoutOrder = 3
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, -16, 0, 16)
    lb.Position = UDim2.new(0, 8, 0, 3); lb.BackgroundTransparency = 1
    lb.Text = n .. ": " .. def .. " " .. suf; lb.TextColor3 = Color3.fromRGB(220, 220, 230)
    lb.TextSize = 9; lb.Font = Enum.Font.Gotham; lb.TextXAlignment = Enum.TextXAlignment.Left
    local sBg = Instance.new("Frame", f); sBg.Size = UDim2.new(1, -20, 0, 8)
    sBg.Position = UDim2.new(0, 10, 0, 26); sBg.BackgroundColor3 = Color3.fromRGB(45, 45, 60); sBg.BorderSizePixel = 0
    Instance.new("UICorner", sBg).CornerRadius = UDim.new(0, 4)
    local fill = Instance.new("Frame", sBg); local perc = (def - minV) / (maxV - minV)
    fill.Size = UDim2.new(perc, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(0, 255, 100); fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)
    local knob = Instance.new("Frame", sBg); knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(perc, -8, 0.5, -8); knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 8)
    local dragging = false
    local function upd(input)
        local pos = (input.Position.X - sBg.AbsolutePosition.X) / sBg.AbsoluteSize.X
        pos = math.clamp(pos, 0, 1); local val = math.floor(minV + (maxV - minV) * pos)
        fill.Size = UDim2.new(pos, 0, 1, 0); knob.Position = UDim2.new(pos, -8, 0.5, -8)
        lb.Text = n .. ": " .. val .. " " .. suf; pcall(cb, val)
    end
    knob.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end end)
    sBg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    return f
end

local function Btn(sc, n, color, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 38)
    f.BackgroundColor3 = color or Color3.fromRGB(0, 200, 80); f.BorderSizePixel = 0; f.LayoutOrder = 4
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, 0, 1, 0)
    lb.BackgroundTransparency = 1; lb.Text = n; lb.TextColor3 = Color3.fromRGB(255, 255, 255)
    lb.TextSize = 10; lb.Font = Enum.Font.GothamBold
    local clk = Instance.new("TextButton", f); clk.Size = UDim2.new(1, 0, 1, 0); clk.BackgroundTransparency = 1; clk.Text = ""
    clk.MouseButton1Click:Connect(function()
        TweenService:Create(f, TweenInfo.new(0.06), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        task.wait(0.06); TweenService:Create(f, TweenInfo.new(0.06), {BackgroundColor3 = color or Color3.fromRGB(0, 200, 80)}):Play()
        pcall(cb)
    end)
    return f
end

local function Lbl(sc, t, c)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 26)
    f.BackgroundColor3 = Color3.fromRGB(24, 24, 38); f.BorderSizePixel = 0; f.LayoutOrder = 5
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, -8, 1, 0)
    lb.Position = UDim2.new(0, 4, 0, 0); lb.BackgroundTransparency = 1
    lb.Text = t; lb.TextColor3 = c or Color3.fromRGB(255, 255, 255); lb.TextSize = 9
    lb.Font = Enum.Font.Gotham; lb.TextWrapped = true
    return f
end

-- ============================================
-- CREATE PAGES & TABS
-- ============================================
local BrainPg, BrainSc = CreatePage("Brainrot")
local ScamPg, ScamSc = CreatePage("Scam")
local MovePg, MoveSc = CreatePage("Move")
local SetPg, SetSc = CreatePage("Set")

BrainPg.Visible = true

CreateTab("Brain", "🧠", 1)
CreateTab("Scam", "🤑", 2)
CreateTab("Move", "🚀", 3)
CreateTab("Set", "⚙️", 4)

SwitchTab("Brain")

-- ============================================
-- BRAINROT TAB
-- ============================================
Sec(BrainSc, "PLAYER TARGET", "👤")
local playerList = GetPlayers()

Btn(BrainSc, "🔄 Refresh", Color3.fromRGB(100, 150, 200), function()
    playerList = GetPlayers()
    Notify("Players", #playerList .. " players")
end)

for _, p in ipairs(playerList) do
    Btn(BrainSc, "👤 " .. p.Name, Color3.fromRGB(80, 120, 180), function()
        F.TargetPlayer = p
        local brs = ScanBrainrotsFromTarget(p)
        local names = {}
        for _, br in ipairs(brs) do table.insert(names, br.Name) end
        Notify("Target: " .. p.Name, #names > 0 and #names .. " brainrots" or "No brainrots")
    end)
end

Btn(BrainSc, "🎯 Target ALL", Color3.fromRGB(255, 150, 0), function() F.TargetPlayer = nil end)

Sec(BrainSc, "BRAINROT SELECT", "🧠")
Btn(BrainSc, "🔄 Scan Target Base", Color3.fromRGB(0, 200, 100), function()
    if F.TargetPlayer then
        local brs = ScanBrainrotsFromTarget(F.TargetPlayer)
        local names = {}
        for _, br in ipairs(brs) do table.insert(names, br.Name) end
        Notify("Scan", #names .. " brainrots")
    else
        Notify("Error", "Pilih target dulu!")
    end
end)

local allBr = {}
for _, p in ipairs(playerList) do
    for _, br in ipairs(ScanBrainrotsFromTarget(p)) do
        if not allBr[br.Name] then allBr[br.Name] = br.Name end
    end
end

for name, _ in pairs(allBr) do
    Btn(BrainSc, "🧠 " .. name, Color3.fromRGB(0, 180, 150), function() F.TargetBrainrot = name end)
end

Btn(BrainSc, "🧠 Target ALL", Color3.fromRGB(0, 220, 100), function() F.TargetBrainrot = "All" end)

Sec(BrainSc, "AUTO STEAL", "⚡")
Toggle(BrainSc, "Auto Take", false, function(v) F.AutoTake = v end)
Toggle(BrainSc, "Smart TP", true, function(v) F.SmartTP = v end)
Toggle(BrainSc, "Return Base", true, function(v) F.ReturnBase = v end)

Btn(BrainSc, "🔫 STEAL NOW!", Color3.fromRGB(255, 50, 50), function()
    local target = F.TargetPlayer
    local br = F.TargetBrainrot or "All"
    local total = 0
    if target then total = SmartSteal(target, br)
    else for _, p in ipairs(playerList) do total += SmartSteal(p, br) end end
    Notify("Steal", total .. " items!")
end)

Btn(BrainSc, "💾 Save Base", Color3.fromRGB(200, 200, 50), function() local r = GR(); if r then SavedBase = r.CFrame end end)
Btn(BrainSc, "🏠 TP Base", Color3.fromRGB(0, 200, 100), function() local r = GR(); if r then r.CFrame = SavedBase or FindBase() end end)

-- ============================================
-- SCAM TAB
-- ============================================
Sec(ScamSc, "SCAM SYSTEM", "🤑")
Toggle(ScamSc, "Scam Mode", false, function(v) F.ScamMode = v end)
Toggle(ScamSc, "Freeze Trade", false, function(v) F.FreezeTrade = v; if v then FreezeAllTrade() end end)
Btn(ScamSc, "🎭 Fake Accept", Color3.fromRGB(255, 50, 50), function() FakeAcceptTrade() end)
Btn(ScamSc, "💸 Scam All", Color3.fromRGB(255, 80, 0), function() ScamAllTrades() end)
Btn(ScamSc, "📍 TP Trade", Color3.fromRGB(0, 200, 200), function()
    local cf = FindTradeArea()
    local r = GR(); if r and cf then r.CFrame = cf + Vector3.new(0, 3, 0) end
end)

-- ============================================
-- MOVEMENT TAB
-- ============================================
Sec(MoveSc, "SPEED & FLY", "⚡")
Toggle(MoveSc, "Speed Walk", false, function(v) F.SpeedWalk = v; local h = GH(); if h then h.WalkSpeed = v and F.SpeedAmt or 16 end end)
Slider(MoveSc, "Speed", 16, 300, 50, "spd", function(v) F.SpeedAmt = v; if F.SpeedWalk then local h = GH(); if h then h.WalkSpeed = v end end end)
Toggle(MoveSc, "Fly [F]", false, function(v) F.Fly = v end)
Slider(MoveSc, "Fly Speed", 10, 500, 50, "spd", function(v) F.FlySpd = v end)
Toggle(MoveSc, "Noclip", false, function(v) F.Noclip = v end)
Toggle(MoveSc, "Inf Jump", false, function(v) F.InfJump = v end)
Toggle(MoveSc, "Anti Void", false, function(v) F.AntiVoid = v end)

Sec(MoveSc, "HITBOX (Subtle)", "🎯")
Toggle(MoveSc, "Show Hitbox", false, function(v) F.HitboxOn = v; if v then CreateHitbox() else if HitboxPart then HitboxPart:Destroy(); HitboxPart = nil end end end)
Slider(MoveSc, "Size", 1, 20, 5, "x", function(v) F.HitboxSize = v; UpdateHitbox() end)

-- ============================================
-- SETTINGS TAB
-- ============================================
Sec(SetSc, "PROTECTION", "🛡️")
Toggle(SetSc, "Anti AFK", true, function(v) F.AntiAFK = v end)
Toggle(SetSc, "Full Bright", false, function(v) F.FullBright = v; Lighting.Brightness = v and 3 or 1 end)

Sec(SetSc, "UTILITY", "🔧")
Btn(SetSc, "🔄 Rejoin", Color3.fromRGB(50, 150, 220), function() TeleportService:Teleport(game.PlaceId, Plr) end)
Btn(SetSc, "📉 FPS Boost", Color3.fromRGB(150, 100, 200), function() settings().Rendering.QualityLevel = "Level01"; Lighting.GlobalShadows = false end)

Sec(SetSc, "CREDITS", "💎")
Lbl(SetSc, "🛡️ Brainrot Shield 🛡️", Color3.fromRGB(0, 255, 100))
Lbl(SetSc, "👑 TUANKU AmbaQu 👑", Color3.fromRGB(255, 255, 255))
Lbl(SetSc, "💎 ANTI KICK | SAFE 💎", Color3.fromRGB(0, 220, 80))

-- ============================================
-- LOGO & CLOSE
-- ============================================
Logo.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Logo.Position = Main.Visible and UDim2.new(1, -60, 0.1, 0) or UDim2.new(1, -60, 0.5, -25)
end)
Close.MouseButton1Click:Connect(function()
    Main.Visible = false
    Logo.Position = UDim2.new(1, -60, 0.5, -25)
end)

-- ============================================
-- MAIN LOOP
-- ============================================
RunService.Heartbeat:Connect(function()
    local c = GC(); local h = GH(); local r = GR()
    if not c or not r then if HitboxPart then HitboxPart:Destroy(); HitboxPart = nil end return end
    
    if F.AutoTake then
        local target = F.TargetPlayer
        local br = F.TargetBrainrot or "All"
        local targets = target and {target} or playerList
        for _, p in ipairs(targets) do SmartSteal(p, br) end
    end
    
    if F.Fly then
        local bv = r:FindFirstChild("FBV") or Instance.new("BodyVelocity")
        local bg = r:FindFirstChild("FBG") or Instance.new("BodyGyro")
        bv.Name = "FBV"; bv.MaxForce = Vector3.new(400000,400000,400000); bv.Parent = r
        bg.Name = "FBG"; bg.MaxTorque = Vector3.new(400000,400000,400000); bg.P = 30000; bg.D = 1000
        bg.CFrame = Cam.CFrame; bg.Parent = r
        local dir = Vector3.new(0,0,0); local spd = F.FlySpd or 50
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
        if dir.Magnitude > 1 then dir = dir.Unit end
        bv.Velocity = dir * spd
    else local bv = r:FindFirstChild("FBV"); local bg = r:FindFirstChild("FBG"); if bv then bv:Destroy() end; if bg then bg:Destroy() end end
    
    if F.Noclip then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end end
    if F.HitboxOn then UpdateHitbox() end
    if F.FreezeTrade then FreezeAllTrade() end
    if F.ScamMode then ScamAllTrades() end
    if F.InfJump and h then h:SetStateEnabled(Enum.HumanoidStateType.Landed, false); if h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end end
    if F.AntiVoid and r.Position.Y < -50 then r.CFrame = CFrame.new(r.Position.X, 50, r.Position.Z) end
end)

Plr.Idled:Connect(function() if F.AntiAFK then VU:CaptureController(); VU:ClickButton2(Vector2.new(0,0)) end end)
UIS.InputBegan:Connect(function(i, g) if g then return end; if i.KeyCode == Enum.KeyCode.F then F.Fly = not F.Fly end end)
Plr.CharacterAdded:Connect(function(c) task.wait(0.5); Char = c; Hum = c:WaitForChild("Humanoid"); Root = c:WaitForChild("HumanoidRootPart"); if F.SpeedWalk then Hum.WalkSpeed = F.SpeedAmt end; if F.HitboxOn then CreateHitbox() end end)

SavedBase = FindBase()
Notify("🛡️ SHIELD ACTIVE", "Anti Kick | JMK48!")
print("🛡️ AMBARUS BRAINROT SHIELD LOADED! ANTI KICK! 🛡️")
