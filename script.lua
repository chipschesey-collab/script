-- BSSToolkit v2.2 — Frost / 100% sUNC
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local gethui = gethui or function() return CoreGui end
local newcclosure = newcclosure or function(f) return f end
local getrawmetatable = getrawmetatable or getmetatable
local setreadonly = setreadonly or function() end
local checkcaller = checkcaller or function() return false end
local mousemoverel = mousemoverel or function() end
local protect_gui = protect_gui or function() end

-- ===== LOADING =====
local loadingGui = Instance.new("ScreenGui")
loadingGui.Name = "BSSToolkitLoading"
loadingGui.ResetOnSpawn = false
loadingGui.Parent = gethui()
pcall(protect_gui, loadingGui)

local loadingFrame = Instance.new("Frame")
loadingFrame.Size = UDim2.new(1, 0, 1, 0)
loadingFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
loadingFrame.BorderSizePixel = 0
loadingFrame.Parent = loadingGui

local loadingTitle = Instance.new("TextLabel")
loadingTitle.Size = UDim2.new(0, 400, 0, 50)
loadingTitle.Position = UDim2.new(0.5, -200, 0.42, -25)
loadingTitle.BackgroundTransparency = 1
loadingTitle.Text = "BSSToolkit"
loadingTitle.TextColor3 = Color3.fromRGB(120, 180, 255)
loadingTitle.TextScaled = true
loadingTitle.Font = Enum.Font.GothamBlack
loadingTitle.Parent = loadingFrame

local loadingBar = Instance.new("Frame")
loadingBar.Size = UDim2.new(0, 280, 0, 3)
loadingBar.Position = UDim2.new(0.5, -140, 0.58, 0)
loadingBar.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
loadingBar.BorderSizePixel = 0
loadingBar.Parent = loadingFrame

local loadingFill = Instance.new("Frame")
loadingFill.Size = UDim2.new(0, 0, 1, 0)
loadingFill.BackgroundColor3 = Color3.fromRGB(120, 180, 255)
loadingFill.BorderSizePixel = 0
loadingFill.Parent = loadingBar

task.spawn(function()
    for i = 0, 100, 4 do
        loadingFill.Size = UDim2.new(i / 100, 0, 1, 0)
        task.wait(0.012)
    end
    task.wait(0.15)
    loadingGui:Destroy()
end)

-- ===== PALETTE =====
local COL = {
    bg         = Color3.fromRGB(12, 12, 18),
    panel      = Color3.fromRGB(20, 20, 30),
    panelAlt   = Color3.fromRGB(28, 28, 40),
    panelHover = Color3.fromRGB(40, 40, 58),
    stroke     = Color3.fromRGB(50, 50, 72),
    text       = Color3.fromRGB(236, 236, 250),
    textDim    = Color3.fromRGB(132, 132, 156),
    accent     = Color3.fromRGB(120, 180, 255),
    ok         = Color3.fromRGB(120, 220, 160),
    bad        = Color3.fromRGB(255, 120, 130),
    danger     = Color3.fromRGB(220, 70, 90),
    dangerHover= Color3.fromRGB(255, 95, 115),
    sidebar    = Color3.fromRGB(16, 16, 24),
}

local camera = Workspace.CurrentCamera
local orig_fov = camera.FieldOfView
local mouse_obj = player:GetMouse()
local is_mm2 = game.PlaceId == 142823291

-- ===== STATE =====
local state = {
    esp_enabled=false, esp_box=true, esp_name=true, esp_distance=true, esp_health=true,
    esp_tracers=false, esp_skeleton=false, esp_color=Color3.fromRGB(255,80,80),
    esp_team_color=false, esp_range=500,
    fov_enabled=false, fov_value=70,
    saved_spots={},
    aimbot_enabled=false, aimbot_fov=150, aimbot_smooth=0.35, aimbot_part="Head",
    aimbot_teamcheck=true, aimbot_range=500, aimbot_prediction=0.05, aimbot_snap=false,
    aimbot_visible=false, aimbot_priority="Crosshair", aimbot_mode="Camera",
    aimbot_smart=false, aim_lock=false,
    silent_aim=false, silent_aim_visible=true,
    wall_penetration=false, wall_penetration_depth=3,
    triggerbot=false, hit_sound=false, hit_marker=false, no_recoil=false, aim_assist=false,
    aim_assist_strength=0.3,
    bullet_tracer=false,
    fling_return=true,
    hitbox_enabled=false, hitbox_part="HumanoidRootPart", hitbox_look="Box",
    hitbox_size=6, hitbox_transparency=0.5,
    object_name="", object_esp_enabled=false, object_aimbot_enabled=false,
    object_box=true, object_name_lbl=true, object_range=500,
    fly_enabled=false, fly_speed=60, fly_mode="Velocity",
    vehiclefly_enabled=false, vehicle_noclip=false, jb_fly_enabled=false,
    spinbot=false, spinbot_speed=50, mask_enabled=false, mask_display="",
    noclip=false, cf_speed=false, cf_speed_val=50, walkspeed=16,
    inf_jump=false, anti_afk=false, fullbright=false, click_tp=false,
    anti_fling=false, float=false, swim=false, under_map=false, auto_farm=false,
    safe_fly=false, xray_enabled=false, chams_enabled=false,
    rainbow_enabled=false, forcefield_enabled=false,
    ui_blocks_input = true,
}

local keybinds = {
    aimbot  = Enum.KeyCode.E,
    fling   = Enum.KeyCode.F,
    fly     = Enum.KeyCode.G,
    aimlock = Enum.KeyCode.Q,
    hide    = Enum.KeyCode.RightShift,
}

local key_state = {aimbot=false, fling=false, fly=false, aimlock=false}
local fling_active, fling_target, fling_return_cf, fling_conn
local fly_conn, fly_velocity, fly_gyro
local spin_conn, spin_vel, noclip_conn, cf_speed_conn, float_conn, swim_conn
local under_map_conn, loop_tp_conn
local troll_conn, rainbow_task
local rainbow_originals = {}
local xray_originals = {}
local chams_highlights = {}
local hitbox_expanded = {}
local obj_esp_objs = {}
local esp_objects = {}
local hit_sound_conns = {}
local main_render_conn, draw_holder
local original_lighting = {
    Brightness=Lighting.Brightness, ClockTime=Lighting.ClockTime,
    GlobalShadows=Lighting.GlobalShadows, FogEnd=Lighting.FogEnd,
}

local old = CoreGui:FindFirstChild("BSSToolkit")
if old then old:Destroy() end
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj.Name == "BSS_Hitbox" and obj:IsA("BasePart") then obj:Destroy() end
end

-- ===== HELPERS =====
local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end
local function corner(inst, r)
    make("UICorner", {CornerRadius=UDim.new(0, r or 6)}, inst)
    return inst
end
local function stroke(inst, c, t, tr)
    make("UIStroke", {Color=c or COL.stroke, Thickness=t or 1, Transparency=tr or 0}, inst)
    return inst
end
local function tween(inst, props, time, style, dir)
    local t = TweenService:Create(inst, TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end
local function lighten(c, amt)
    amt = amt or 25
    return Color3.fromRGB(
        math.min(255, c.R*255 + amt),
        math.min(255, c.G*255 + amt),
        math.min(255, c.B*255 + amt)
    )
end
local function get_root(p)
    p = p or player
    local char = p.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end
local function same_team(a, b)
    return a.Team and b.Team and a.Team == b.Team
end
local function player_in_game(p)
    local char = p.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    return hum and hrp and hum.Health > 0
end
local function parse_cframe(text)
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    local inner = text:match("CFrame%.new%s*%((.*)%)%s*$") or text
    local nums = {}
    for n in inner:gmatch("-?%d+%.?%d*[eE]?[-+]?%d*") do
        local v = tonumber(n); if v then table.insert(nums, v) end
    end
    if #nums == 3 then return CFrame.new(nums[1], nums[2], nums[3]) end
    if #nums == 12 then return CFrame.new(table.unpack(nums)) end
    return nil
end
local function is_bind_pressed(bind, io)
    if bind == nil then return false end
    if typeof(bind) ~= "EnumItem" then return false end
    if bind.EnumType == Enum.KeyCode then
        return io.UserInputType == Enum.UserInputType.Keyboard and io.KeyCode == bind
    elseif bind.EnumType == Enum.UserInputType then
        return io.UserInputType == bind
    end
    return false
end
local function bind_name(bind)
    if bind == nil then return "none" end
    if typeof(bind) == "EnumItem" then return bind.Name end
    return tostring(bind)
end

-- ===== NOTIFICATIONS =====
local notifHolder
local function notify(text, color)
    if not notifHolder or not notifHolder.Parent then return end
    local f = make("Frame", {
        Size = UDim2.new(0, 240, 0, 32),
        BackgroundColor3 = COL.panelAlt,
        BorderSizePixel = 0,
        Position = UDim2.new(1, 10, 0, 10),
    }, notifHolder)
    corner(f, 6)
    stroke(f, color or COL.accent, 1, 0.4)
    make("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = text,
        TextColor3 = COL.text, TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham, TextSize = 12,
    }, f)
    tween(f, {Position = UDim2.new(1, -260, 0, 10)}, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    task.delay(2.4, function()
        tween(f, {Position = UDim2.new(1, 10, 0, 10)}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.22, function() pcall(function() f:Destroy() end) end)
    end)
end

-- ===== HIT SOUND / MARKER =====
local function play_hit_sound()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://88129661374739"
    s.Volume = 0.6; s.Parent = camera; s:Play()
    task.delay(1, function() pcall(function() s:Destroy() end) end)
end

local function show_hitmarker()
    if not state.hit_marker or not notifHolder then return end
    local marker = make("Frame", {
        Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(0.5, -12, 0.5, -12),
        BackgroundTransparency = 1, ZIndex = 999,
    }, notifHolder)
    for i = 1, 4 do
        make("Frame", {
            Size = UDim2.new(0, 10, 0, 2),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Rotation = 45 + (i - 1) * 90,
            Position = UDim2.new(0.5, 0, 0.5, 0),
        }, marker)
    end
    task.delay(0.15, function() pcall(function() marker:Destroy() end) end)
end

local function monitor_health(p)
    if p == player then return end
    if hit_sound_conns[p] then pcall(function() hit_sound_conns[p]:Disconnect() end) end
    local function bind(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then
            hit_sound_conns[p] = hum.HealthChanged:Connect(function(newHealth)
                if newHealth < hum.MaxHealth then
                    if state.hit_sound then play_hit_sound() end
                    show_hitmarker()
                end
            end)
        end
    end
    if p.Character then bind(p.Character) end
    p.CharacterAdded:Connect(bind)
end

-- ===== ESP OBJECTS =====
local function make_esp_for(p)
    local frame = make("Frame", {BackgroundTransparency=1, Visible=false}, draw_holder)
    local box = make("Frame", {BackgroundTransparency=1, Visible=false, AnchorPoint=Vector2.new(0.5,0.5)}, frame)
    local box_stroke = make("UIStroke", {Color=state.esp_color, Thickness=1}, box)
    local health_bg = make("Frame", {
        BackgroundColor3=Color3.fromRGB(40,40,50), BorderSizePixel=0,
        AnchorPoint=Vector2.new(1,0.5), BackgroundTransparency=0.3,
    }, frame)
    local health_fill = make("Frame", {
        BackgroundColor3=Color3.fromRGB(120,220,160), BorderSizePixel=0,
        Size=UDim2.new(1,0,1,0),
    }, health_bg)
    local nameLbl = make("TextLabel", {
        BackgroundTransparency=1, TextColor3=state.esp_color, Font=Enum.Font.GothamBold,
        TextSize=12, TextStrokeTransparency=0.4, AnchorPoint=Vector2.new(0.5,0.5),
    }, frame)
    local distLbl = make("TextLabel", {
        BackgroundTransparency=1, TextColor3=state.esp_color, Font=Enum.Font.Gotham,
        TextSize=11, TextStrokeTransparency=0.4, AnchorPoint=Vector2.new(0.5,0.5),
    }, frame)
    local tracer = make("Frame", {
        BackgroundColor3=state.esp_color, BorderSizePixel=0, Visible=false,
        AnchorPoint=Vector2.new(0.5, 0.5),
    }, frame)
    local skel = {}
    for i = 1, 16 do
        skel[i] = make("Frame", {
            BackgroundColor3=Color3.fromRGB(200,200,210), BorderSizePixel=0,
            Visible=false, AnchorPoint=Vector2.new(0.5, 0.5),
        }, frame)
    end
    esp_objects[p] = {root=frame, box=box, box_stroke=box_stroke,
        health_bg=health_bg, health_fill=health_fill, name=nameLbl,
        dist=distLbl, tracer=tracer, skel=skel}
end
local function remove_esp_for(p)
    local o = esp_objects[p]
    if o and o.root then pcall(function() o.root:Destroy() end) end
    esp_objects[p] = nil
end

local SKEL_R6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local SKEL_R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}

-- ===== UI ROOT =====
local gui = make("ScreenGui", {
    Name="BSSToolkit", ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, IgnoreGuiInset=true,
}, gethui())
pcall(protect_gui, gui)

notifHolder = make("Frame", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Active=false}, gui)

local shadow = make("Frame", {
    Size=UDim2.new(0,720,0,520), AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.new(0.5,4,0.5,6), BackgroundColor3=Color3.new(0,0,0),
    BackgroundTransparency=0.55, BorderSizePixel=0,
}, gui)
corner(shadow, 14)

local main = make("Frame", {
    Size=UDim2.new(0,720,0,520), AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.new(0.5,0,0.5,0), BackgroundColor3=COL.bg,
    BorderSizePixel=0, Active=false, ClipsDescendants=true,
}, gui)
corner(main, 12)
stroke(main, COL.stroke, 1.5)
local main_scale = make("UIScale", {Scale=0.85}, main)
tween(main_scale, {Scale=1}, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Resize handle (bottom-right corner)
local resizeHandle = make("Frame", {
    Size=UDim2.new(0, 18, 0, 18),
    Position=UDim2.new(1, -22, 1, -22),
    BackgroundColor3=COL.accent,
    BackgroundTransparency=0.5,
    BorderSizePixel=0,
    ZIndex=10,
}, main)
corner(resizeHandle, 9)

local resizeInput = make("TextButton", {
    Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", AutoButtonColor=false,
}, resizeHandle)
local resizing, resize_start, resize_start_size = false, nil, nil
resizeInput.MouseButton1Down:Connect(function()
    resizing = true
    resize_start = UserInputService:GetMouseLocation()
    resize_start_size = main.AbsoluteSize
end)
UserInputService.InputEnded:Connect(function(io)
    if io.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
end)
UserInputService.InputChanged:Connect(function(io)
    if not resizing then return end
    if io.UserInputType == Enum.UserInputType.MouseMovement then
        local cur = UserInputService:GetMouseLocation()
        local dx = cur.X - resize_start.X
        local dy = cur.Y - resize_start.Y
        local newW = math.max(520, resize_start_size.X + dx)
        local newH = math.max(400, resize_start_size.Y + dy)
        main.Size = UDim2.new(0, newW, 0, newH)
        shadow.Size = UDim2.new(0, newW, 0, newH)
    end
end)

-- ===== SIDEBAR =====
local sidebar = make("Frame", {
    Size=UDim2.new(0,160,1,0), BackgroundColor3=COL.sidebar,
    BorderSizePixel=0,
}, main)
corner(sidebar, 12)

local logo = make("TextLabel", {
    Size=UDim2.new(1,-24,0,44), Position=UDim2.new(0,12,0,8),
    BackgroundTransparency=1, Text="BSSToolkit",
    TextColor3=COL.accent, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBlack, TextSize=17,
}, sidebar)
make("UIStroke", {Color=COL.accent, Thickness=1, Transparency=0.7}, logo)

make("Frame", {Size=UDim2.new(1,-24,0,1), Position=UDim2.new(0,12,0,52),
    BackgroundColor3=COL.stroke, BorderSizePixel=0, BackgroundTransparency=0.4}, sidebar)

local navHolder = make("ScrollingFrame", {
    Size=UDim2.new(1,-12,1,-64), Position=UDim2.new(0,6,0,60),
    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=0,
    CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
}, sidebar)
make("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, navHolder)

local tabs = {"ESP","Teleport","Aimbot","Fling","Hitbox","Exploits","Fun","Utility","Config","Info","Settings"}
if is_mm2 then table.insert(tabs, "MM2") end

local pages = {}
local navButtons = {}
for i, name in ipairs(tabs) do
    local btn = make("TextButton", {
        Size=UDim2.new(1,0,0,34), BackgroundColor3=COL.panelAlt,
        BorderSizePixel=0, Text=name, TextColor3=COL.textDim,
        Font=Enum.Font.GothamBold, TextSize=12,
        TextXAlignment=Enum.TextXAlignment.Left, AutoButtonColor=false,
        LayoutOrder=i,
    }, navHolder)
    corner(btn, 6)
    make("UIPadding", {PaddingLeft=UDim.new(0,14)}, btn)
    navButtons[name] = btn
end

local content = make("Frame", {
    Size=UDim2.new(1,-172,1,-56), Position=UDim2.new(0,166,0,44),
    BackgroundTransparency=1,
}, main)

for name, _ in pairs(navButtons) do
    pages[name] = make("Frame", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false}, content)
end

local current_tab = nil
local function switch_tab(name)
    for n, btn in pairs(navButtons) do
        local active = (n == name)
        tween(btn, {BackgroundColor3=active and COL.accent or COL.panelAlt}, 0.18)
        tween(btn, {TextColor3=active and Color3.fromRGB(255,255,255) or COL.textDim}, 0.18)
        pages[n].Visible = active
    end
    current_tab = name
end
for n, btn in pairs(navButtons) do
    btn.MouseButton1Click:Connect(function() switch_tab(n) end)
    btn.MouseEnter:Connect(function()
        if not pages[n].Visible then tween(btn, {BackgroundColor3=COL.panelHover}, 0.12) end
    end)
    btn.MouseLeave:Connect(function()
        if not pages[n].Visible then tween(btn, {BackgroundColor3=COL.panelAlt}, 0.12) end
    end)
end

-- top bar
local topBar = make("Frame", {
    Size=UDim2.new(1,-172,0,36), Position=UDim2.new(0,166,0,4),
    BackgroundTransparency=1,
}, main)

local searchBox = make("TextBox", {
    Size=UDim2.new(0,240,0,28), Position=UDim2.new(0,0,0,4),
    BackgroundColor3=COL.panel, BorderSizePixel=0,
    TextColor3=COL.text, PlaceholderText="search features...",
    PlaceholderColor3=COL.textDim, Text="", Font=Enum.Font.Gotham,
    TextSize=12, ClearTextOnFocus=false,
}, topBar)
corner(searchBox, 6)
local searchStroke = make("UIStroke", {Color=COL.stroke, Thickness=1, Transparency=0.3}, searchBox)
searchBox.Focused:Connect(function() tween(searchStroke, {Color=COL.accent, Transparency=0}, 0.15) end)
searchBox.FocusLost:Connect(function() tween(searchStroke, {Color=COL.stroke, Transparency=0.3}, 0.15) end)

local fpsLbl = make("TextLabel", {
    Size=UDim2.new(0,70,1,0), Position=UDim2.new(1,-140,0,0),
    BackgroundTransparency=1, Text="FPS: --",
    TextColor3=COL.textDim, Font=Enum.Font.Code, TextSize=11,
    TextXAlignment=Enum.TextXAlignment.Right,
}, topBar)

local closeBtn = make("TextButton", {
    Size=UDim2.new(0,28,0,22), Position=UDim2.new(1,-34,0,7),
    BackgroundColor3=COL.danger, BorderSizePixel=0,
    Text="×", TextColor3=Color3.fromRGB(255,220,220),
    Font=Enum.Font.GothamBold, TextSize=14, AutoButtonColor=false,
}, topBar)
corner(closeBtn, 5)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, {BackgroundColor3=COL.dangerHover}, 0.12) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, {BackgroundColor3=COL.danger}, 0.12) end)

local function full_cleanup()
    pcall(function() RunService:UnbindFromRenderStep("BSSToolkitAim") end)
    if main_render_conn then pcall(function() main_render_conn:Disconnect() end) end
    if fling_conn then pcall(function() fling_conn:Disconnect() end) end
    if fly_conn then pcall(function() fly_conn:Disconnect() end) end
    if troll_conn then pcall(function() troll_conn:Disconnect() end) end
    if noclip_conn then pcall(function() noclip_conn:Disconnect() end) end
    if cf_speed_conn then pcall(function() cf_speed_conn:Disconnect() end) end
    if float_conn then pcall(function() float_conn:Disconnect() end) end
    if swim_conn then pcall(function() swim_conn:Disconnect() end) end
    if under_map_conn then pcall(function() under_map_conn:Disconnect() end) end
    if spin_conn then pcall(function() spin_conn:Disconnect() end) end
    if loop_tp_conn then pcall(function() loop_tp_conn:Disconnect() end) end
    if rainbow_task then pcall(function() task.cancel(rainbow_task) end) end
    for obj, orig in pairs(xray_originals) do
        if obj and obj.Parent then pcall(function() obj.Transparency = orig end) end
    end
    for _, hl in pairs(chams_highlights) do
        if hl and hl.Parent then pcall(function() hl:Destroy() end) end
    end
    for part, orig in pairs(rainbow_originals) do
        if part and part.Parent then pcall(function() part.Color = orig end) end
    end
    for _, c in pairs(hit_sound_conns) do pcall(function() c:Disconnect() end) end
    if spin_vel then pcall(function() spin_vel:Destroy() end) end
    if fly_velocity then pcall(function() fly_velocity:Destroy() end) end
    if fly_gyro then pcall(function() fly_gyro:Destroy() end) end
    local cam = Workspace.CurrentCamera
    if cam then pcall(function() cam.FieldOfView = orig_fov end) end
    pcall(function()
        Lighting.Brightness = original_lighting.Brightness
        Lighting.ClockTime = original_lighting.ClockTime
        Lighting.GlobalShadows = original_lighting.GlobalShadows
        Lighting.FogEnd = original_lighting.FogEnd
    end)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.AutoRotate = true
            hum.PlatformStand = false
            hum.WalkSpeed = 16
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
    local root = get_root()
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            for _, child in ipairs(root:GetChildren()) do
                if child:IsA("BodyMover") then child:Destroy() end
            end
        end)
    end
    for _, hb in pairs(hitbox_expanded) do if hb then pcall(function() hb:Destroy() end) end end
    for _, o in pairs(esp_objects) do if o.root then pcall(function() o.root:Destroy() end) end end
    for _, o in pairs(obj_esp_objs) do if o.frame then pcall(function() o.frame:Destroy() end) end end
end

closeBtn.MouseButton1Click:Connect(function()
    pcall(function()
        tween(main_scale, {Scale=0.85}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(shadow, {BackgroundTransparency=1}, 0.15)
    end)
    task.spawn(function()
        task.wait(0.2)
        pcall(full_cleanup)
        task.wait(0.05)
        pcall(function() gui:Destroy() end)
    end)
end)

-- dragging
local dragging, drag_start, drag_start_pos = false, nil, nil
local function bind_drag(handle)
    handle.InputBegan:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            drag_start = io.Position
            drag_start_pos = main.Position
            io:CaptureFocus()
        end
    end)
end
bind_drag(sidebar)
bind_drag(topBar)

UserInputService.InputChanged:Connect(function(io)
    if not dragging then return end
    if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then
        local delta = io.Position - drag_start
        local np = UDim2.new(drag_start_pos.X.Scale, drag_start_pos.X.Offset + delta.X,
                              drag_start_pos.Y.Scale, drag_start_pos.Y.Offset + delta.Y)
        main.Position = np
        shadow.Position = UDim2.new(np.X.Scale, np.X.Offset + 4, np.Y.Scale, np.Y.Offset + 6)
    end
end)

UserInputService.InputEnded:Connect(function(io)
    if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ===== UI COMPONENTS =====
local function section(parent, text, order)
    local row = make("Frame", {Size=UDim2.new(1,0,0,26), BackgroundTransparency=1, LayoutOrder=order or 0}, parent)
    local bar = make("Frame", {Size=UDim2.new(0,3,0,14), Position=UDim2.new(0,0,0.5,-7),
        BackgroundColor3=COL.accent, BorderSizePixel=0}, row)
    corner(bar, 2)
    make("TextLabel", {
        Size=UDim2.new(1,-12,1,0), Position=UDim2.new(0,12,0,0),
        BackgroundTransparency=1, Text=text, TextColor3=COL.text,
        TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.GothamBold, TextSize=12,
    }, row)
    return row
end

local toggle_instances = {}
local function toggle(parent, text, initial, callback, order)
    local row = make("Frame", {
        Size=UDim2.new(1,0,0,34), BackgroundColor3=COL.panelAlt,
        BorderSizePixel=0, LayoutOrder=order or 0,
    }, parent)
    corner(row, 6)
    make("TextLabel", {
        Size=UDim2.new(1,-60,1,0), Position=UDim2.new(0,14,0,0),
        BackgroundTransparency=1, Text=text, TextColor3=COL.text,
        TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=12,
    }, row)
    local track_ui = make("Frame", {
        Size=UDim2.new(0,38,0,20), Position=UDim2.new(1,-50,0.5,-10),
        BackgroundColor3=initial and COL.accent or COL.panel, BorderSizePixel=0,
    }, row)
    corner(track_ui, 10)
    stroke(track_ui, COL.stroke, 1)
    local knob = make("Frame", {
        Size=UDim2.new(0,16,0,16),
        Position=initial and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
        BackgroundColor3=COL.text, BorderSizePixel=0,
    }, track_ui)
    corner(knob, 8)
    local state_on = initial
    local hit = make("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
        Text="", AutoButtonColor=false}, row)
    hit.MouseEnter:Connect(function() tween(row, {BackgroundColor3=COL.panelHover}, 0.12) end)
    hit.MouseLeave:Connect(function() tween(row, {BackgroundColor3=COL.panelAlt}, 0.12) end)
    hit.MouseButton1Click:Connect(function()
        state_on = not state_on
        tween(track_ui, {BackgroundColor3=state_on and COL.accent or COL.panel}, 0.18)
        tween(knob, {Position=state_on and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)}, 0.18)
        callback(state_on)
    end)
    table.insert(toggle_instances, {text=text, parent=parent,
        set_state=function(v)
            state_on = v
            track_ui.BackgroundColor3 = v and COL.accent or COL.panel
            knob.Position = v and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
        end})
    return row
end

local slider_instances = {}
local function slider(parent, text, minv, maxv, initial, callback, order)
    local row = make("Frame", {
        Size=UDim2.new(1,0,0,48), BackgroundColor3=COL.panelAlt,
        BorderSizePixel=0, LayoutOrder=order or 0,
    }, parent)
    corner(row, 6)
    local label = make("TextLabel", {
        Size=UDim2.new(1,-20,0,18), Position=UDim2.new(0,14,0,6),
        BackgroundTransparency=1,
        Text=text .. "  (" .. string.format("%.2f", initial) .. ")",
        TextColor3=COL.text, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=12,
    }, row)
    local track_ui = make("Frame", {
        Size=UDim2.new(1,-28,0,4), Position=UDim2.new(0,14,0,34),
        BackgroundColor3=COL.panel, BorderSizePixel=0,
    }, row)
    corner(track_ui, 2)
    local fill = make("Frame", {
        Size=UDim2.new((initial-minv)/(maxv-minv),0,1,0),
        BackgroundColor3=COL.accent, BorderSizePixel=0,
    }, track_ui)
    corner(fill, 2)
    local thumb = make("Frame", {
        Size=UDim2.new(0,14,0,14),
        Position=UDim2.new((initial-minv)/(maxv-minv),-7,0.5,-7),
        BackgroundColor3=COL.text, BorderSizePixel=0,
    }, track_ui)
    corner(thumb, 7)
    local thumb_stroke = make("UIStroke", {Color=COL.accent, Thickness=1.5, Transparency=0.5}, thumb)
    local grabbing, current_val = false, initial
    local function set_from_x(px)
        local rel = math.clamp((px - track_ui.AbsolutePosition.X) / track_ui.AbsoluteSize.X, 0, 1)
        local val = minv + rel * (maxv - minv)
        current_val = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        thumb.Position = UDim2.new(rel, -7, 0.5, -7)
        label.Text = text .. "  (" .. string.format("%.2f", val) .. ")"
        callback(val)
    end
    thumb.InputBegan:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then
            grabbing = true
            tween(thumb_stroke, {Transparency=0}, 0.12)
            io:CaptureFocus()
        end
    end)
    UserInputService.InputChanged:Connect(function(io)
        if grabbing and io.UserInputType == Enum.UserInputType.MouseMovement then
            set_from_x(io.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then
            grabbing = false
            tween(thumb_stroke, {Transparency=0.5}, 0.12)
        end
    end)
    table.insert(slider_instances, {text=text, parent=parent, minv=minv, maxv=maxv,
        set_val=function(val)
            current_val = val
            local rel = (val - minv) / (maxv - minv)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            thumb.Position = UDim2.new(rel, -7, 0.5, -7)
            label.Text = text .. "  (" .. string.format("%.2f", val) .. ")"
        end})
    return row
end

local function button(parent, text, color, callback, order)
    local base = color or COL.panelAlt
    local hover = lighten(base, 22)
    local b = make("TextButton", {
        Size=UDim2.new(1,0,0,34), BackgroundColor3=base, BorderSizePixel=0,
        Text=text, TextColor3=COL.text, Font=Enum.Font.GothamBold,
        TextSize=12, LayoutOrder=order or 0, AutoButtonColor=false,
    }, parent)
    corner(b, 6)
    b.MouseEnter:Connect(function() tween(b, {BackgroundColor3=hover}, 0.12) end)
    b.MouseLeave:Connect(function() tween(b, {BackgroundColor3=base}, 0.12) end)
    b.MouseButton1Click:Connect(function()
        tween(b, {BackgroundColor3=lighten(base, 45)}, 0.05)
        task.delay(0.08, function() tween(b, {BackgroundColor3=hover}, 0.12) end)
        callback()
    end)
    return b
end

local function textbox(parent, placeholder, order, initial)
    local t = make("TextBox", {
        Size=UDim2.new(1,0,0,34), BackgroundColor3=COL.panel,
        BorderSizePixel=0, TextColor3=COL.text, PlaceholderText=placeholder,
        PlaceholderColor3=COL.textDim, Text=initial or "",
        Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false,
        LayoutOrder=order or 0,
    }, parent)
    corner(t, 6)
    local s = make("UIStroke", {Color=COL.stroke, Thickness=1, Transparency=0.3}, t)
    t.Focused:Connect(function() tween(s, {Color=COL.accent, Transparency=0}, 0.15) end)
    t.FocusLost:Connect(function() tween(s, {Color=COL.stroke, Transparency=0.3}, 0.15) end)
    return t
end

local function scroll_col(parent)
    local s = make("ScrollingFrame", {
        Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0,
        ScrollBarThickness=4, CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollBarImageColor3=COL.accent,
    }, parent)
    make("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, s)
    return s
end

local function split_two(parent)
    local left = make("Frame", {Size=UDim2.new(0.5,-6,1,0), BackgroundTransparency=1}, parent)
    local ls = scroll_col(left)
    local right = make("Frame", {Size=UDim2.new(0.5,-6,1,0), Position=UDim2.new(0.5,6,0,0), BackgroundTransparency=1}, parent)
    local rs = scroll_col(right)
    return ls, rs
end

draw_holder = make("Frame", {
    Size=UDim2.new(1,0,1,0), Position=UDim2.new(0,0,0,0),
    BackgroundTransparency=1, Active=false, ClipsDescendants=false,
}, gui)

local fovCircle = make("Frame", {
    Size=UDim2.new(0, state.aimbot_fov*2, 0, state.aimbot_fov*2),
    AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0.5,0,0.5,0),
    BackgroundTransparency=1, BorderSizePixel=0, Visible=false, ZIndex=5,
}, draw_holder)
make("UICorner", {CornerRadius=UDim.new(1,0)}, fovCircle)
make("UIStroke", {Color=COL.accent, Thickness=1.5, Transparency=0.35}, fovCircle)

local function update_fov_circle()
    local d = state.aimbot_fov * 2
    fovCircle.Size = UDim2.new(0, d, 0, d)
    fovCircle.Visible = state.aimbot_enabled or state.silent_aim
end
update_fov_circle()

-- ===== PLAYER HEALTH MONITOR =====
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then monitor_health(p) end
end
Players.PlayerAdded:Connect(monitor_health)

-- ===== TARGET SELECTION =====
local function is_visible(target_part)
    local origin = camera.CFrame.Position
    local dir = target_part.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {player.Character}
    params.IgnoreWater = true
    local result = Workspace:Raycast(origin, dir, params)
    if not result then return true end
    return result.Instance:IsDescendantOf(target_part.Parent)
end

local function get_smart_part(char)
    local parts = {
        "Head", "UpperTorso", "Torso", "LowerTorso",
        "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
        "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
    }
    local cam_pos = camera.CFrame.Position
    for _, name in ipairs(parts) do
        local part = char:FindFirstChild(name)
        if part then
            local origin = cam_pos
            local dir = part.Position - origin
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Blacklist
            params.FilterDescendantsInstances = {player.Character, char}
            params.IgnoreWater = true
            local result = Workspace:Raycast(origin, dir, params)
            if not result then
                return part
            end
        end
    end
    return nil
end

local function score_target(p, part)
    local cam_pos = camera.CFrame.Position
    local dist = (part.Position - cam_pos).Magnitude
    if state.aimbot_priority == "Distance" then
        return dist
    elseif state.aimbot_priority == "Health" then
        local hum = p.Character:FindFirstChildOfClass("Humanoid")
        return hum and hum.Health or 999
    else
        local sp, onscreen = camera:WorldToViewportPoint(part.Position)
        if not onscreen or sp.Z <= 0 then return math.huge end
        local vp = camera.ViewportSize
        return (Vector2.new(sp.X, sp.Y) - Vector2.new(vp.X/2, vp.Y/2)).Magnitude
    end
end

local function get_aim_target(use_fov)
    local fov = use_fov and state.aimbot_fov or 99999
    local best, best_score = nil, math.huge
    local cam_pos = camera.CFrame.Position
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and not (state.aimbot_teamcheck and same_team(player, p)) and player_in_game(p) then
            local char = p.Character
            local part
            if state.aimbot_smart and char then
                part = get_smart_part(char)
            else
                part = char and char:FindFirstChild(state.aimbot_part)
            end
            if part then
                local dist = (part.Position - cam_pos).Magnitude
                if dist <= state.aimbot_range then
                    local sp, onscreen = camera:WorldToViewportPoint(part.Position)
                    if onscreen and sp.Z > 0 then
                        local vp = camera.ViewportSize
                        local pix_dist = (Vector2.new(sp.X, sp.Y) - Vector2.new(vp.X/2, vp.Y/2)).Magnitude
                        if pix_dist <= fov then
                            if not state.aimbot_visible or is_visible(part) then
                                local score = score_target(p, part)
                                if score < best_score then
                                    best_score = score
                                    best = part
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

-- ===== AIMBOT MAIN LOOP =====
RunService:BindToRenderStep("BSSToolkitAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not gui.Parent then return end
    if state.fov_enabled then camera.FieldOfView = state.fov_value end

    local active = key_state.aimbot or state.aim_lock
    if not active then return end

    local target = get_aim_target(true)
    if not target then return end

    local aim_pos = target.Position
    if target.Parent then
        local hrp = target.Parent:FindFirstChild("HumanoidRootPart")
        if hrp and state.aimbot_prediction > 0 then
            aim_pos = aim_pos + hrp.AssemblyLinearVelocity * state.aimbot_prediction
        end
    end

    local my_char = player.Character
    local my_head = my_char and my_char:FindFirstChild("Head")
    local is_fp = my_head and (camera.CFrame.Position - my_head.Position).Magnitude < 2

    if state.aimbot_mode == "Mouse" or is_fp then
        local sp, onscreen = camera:WorldToViewportPoint(aim_pos)
        if onscreen then
            local vp = camera.ViewportSize
            local dx, dy = sp.X - vp.X/2, sp.Y - vp.Y/2
            local strength = state.aimbot_snap and 1.0 or (1 - state.aimbot_smooth) * 0.8
            mousemoverel(dx * strength, dy * strength)
        end
    else
        local cam_pos = camera.CFrame.Position
        if is_fp and my_head then
            cam_pos = my_head.Position
        end
        local target_cf = CFrame.lookAt(cam_pos, aim_pos)
        if state.aimbot_snap then
            camera.CFrame = target_cf
        else
            local alpha = 1 - math.exp(-(1 - state.aimbot_smooth) * 25 * dt)
            camera.CFrame = camera.CFrame:Lerp(target_cf, alpha)
        end
    end
end)

local function triggerbot_step()
    if not state.triggerbot then return end
    local m = player:GetMouse()
    if m.Target then
        local tp = Players:GetPlayerFromCharacter(m.Target.Parent)
        if not tp and m.Target.Name == "BSS_Hitbox" then
            for p, hb in pairs(hitbox_expanded) do
                if hb == m.Target then tp = p; break end
            end
        end
        if tp and tp ~= player and player_in_game(tp) then
            if not (state.aimbot_teamcheck and same_team(player, tp)) then
                local vim = game:GetService("VirtualInputManager")
                local vp = camera.ViewportSize
                vim:SendMouseButtonEvent(vp.X/2, vp.Y/2, 0, true, game, 0)
                vim:SendMouseButtonEvent(vp.X/2, vp.Y/2, 0, false, game, 0)
            end
        end
    end
end

-- ===== ESP RENDER =====
local function update_esp()
    for p in pairs(esp_objects) do
        if not p.Parent or not p.Character then remove_esp_for(p) end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            if not esp_objects[p] then make_esp_for(p) end
            local o = esp_objects[p]
            local char = p.Character
            local use_color = state.esp_color
            if state.esp_team_color and p.Team then use_color = p.Team.TeamColor.Color end
            o.box_stroke.Color = use_color
            o.name.TextColor3 = use_color
            o.dist.TextColor3 = use_color
            o.tracer.BackgroundColor3 = use_color

            if state.esp_enabled and char and player_in_game(p) then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local sp, onscreen = camera:WorldToViewportPoint(hrp.Position)
                    local dist = (camera.CFrame.Position - hrp.Position).Magnitude
                    if onscreen and sp.Z > 0 and dist <= state.esp_range then
                        local h = 1200 / math.max(dist, 1)
                        local w = h * 0.6
                        o.root.Visible = true
                        if state.esp_box then
                            o.box.Visible = true
                            o.box.Size = UDim2.new(0, w, 0, h)
                            o.box.Position = UDim2.new(0, sp.X, 0, sp.Y)
                        else
                            o.box.Visible = false
                        end
                        if state.esp_health then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum then
                                local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                                o.health_bg.Visible = true
                                o.health_bg.Size = UDim2.new(0, 3, 0, h)
                                o.health_bg.Position = UDim2.new(0, sp.X + w/2 + 3, 0, sp.Y)
                                o.health_fill.Size = UDim2.new(1, 0, pct, 0)
                                o.health_fill.Position = UDim2.new(0, 0, 1 - pct, 0)
                                o.health_fill.BackgroundColor3 = Color3.fromRGB(
                                    math.floor(255*(1-pct)), math.floor(255*pct), 60)
                            else
                                o.health_bg.Visible = false
                            end
                        else
                            o.health_bg.Visible = false
                        end
                        if state.esp_name then
                            o.name.Visible = true
                            o.name.Text = p.Name
                            o.name.Size = UDim2.new(0, 200, 0, 14)
                            o.name.Position = UDim2.new(0, sp.X, 0, sp.Y - h/2 - 10)
                        else
                            o.name.Visible = false
                        end
                        if state.esp_distance then
                            o.dist.Visible = true
                            o.dist.Text = string.format("%d studs", dist)
                            o.dist.Size = UDim2.new(0, 200, 0, 12)
                            o.dist.Position = UDim2.new(0, sp.X, 0, sp.Y + h/2 + 10)
                        else
                            o.dist.Visible = false
                        end
                        if state.esp_tracers then
                            o.tracer.Visible = true
                            local vp = camera.ViewportSize
                            local sv = Vector2.new(vp.X/2, vp.Y/2)
                            local ev = Vector2.new(sp.X, sp.Y)
                            local dl = ev - sv
                            local len = dl.Magnitude
                            o.tracer.AnchorPoint = Vector2.new(0.5, 0.5)
                            o.tracer.Position = UDim2.new(0, (sv.X + ev.X)/2, 0, (sv.Y + ev.Y)/2)
                            o.tracer.Size = UDim2.new(0, len, 0, 1.5)
                            o.tracer.Rotation = math.deg(math.atan2(dl.Y, dl.X))
                        else
                            o.tracer.Visible = false
                        end
                        if state.esp_skeleton then
                            local pairs_list = char:FindFirstChild("UpperTorso") and SKEL_R15 or SKEL_R6
                            local idx = 0
                            for _, pair in ipairs(pairs_list) do
                                local a = char:FindFirstChild(pair[1])
                                local b = char:FindFirstChild(pair[2])
                                if a and b then
                                    local sa, oa = camera:WorldToViewportPoint(a.Position)
                                    local sb, ob = camera:WorldToViewportPoint(b.Position)
                                    if oa and ob then
                                        idx = idx + 1
                                        local line = o.skel[idx]
                                        if line then
                                            local pa = Vector2.new(sa.X, sa.Y)
                                            local pb = Vector2.new(sb.X, sb.Y)
                                            local dl = pb - pa
                                            line.Visible = true
                                            line.AnchorPoint = Vector2.new(0.5, 0.5)
                                            line.Size = UDim2.new(0, dl.Magnitude, 0, 1)
                                            line.Position = UDim2.new(0, (pa.X+pb.X)/2, 0, (pa.Y+pb.Y)/2)
                                            line.Rotation = math.deg(math.atan2(dl.Y, dl.X))
                                        end
                                    end
                                end
                            end
                            for i = idx + 1, #o.skel do o.skel[i].Visible = false end
                        else
                            for _, line in ipairs(o.skel) do line.Visible = false end
                        end
                    else
                        o.root.Visible = false
                    end
                end
            else
                o.root.Visible = false
            end
        end
    end
end

local function update_object_esp()
    for _, o in pairs(obj_esp_objs) do if o.frame then pcall(function() o.frame:Destroy() end) end end
    obj_esp_objs = {}
    if not state.object_esp_enabled or state.object_name == "" then return end
    local cam = camera
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == state.object_name and obj:IsA("BasePart") then
            local dist = (cam.CFrame.Position - obj.Position).Magnitude
            if dist <= state.object_range then
                local sp, onscreen = cam:WorldToViewportPoint(obj.Position)
                if onscreen and sp.Z > 0 then
                    local frame = make("Frame", {BackgroundTransparency=1,
                        Position=UDim2.new(0, sp.X, 0, sp.Y)}, draw_holder)
                    if state.object_box then
                        local box = make("Frame", {Size=UDim2.new(0,50,0,50),
                            Position=UDim2.new(-0.5,0,-0.5,0), BackgroundTransparency=1}, frame)
                        make("UIStroke", {Color=COL.accent, Thickness=1}, box)
                    end
                    if state.object_name_lbl then
                        make("TextLabel", {Size=UDim2.new(0,200,0,14),
                            Position=UDim2.new(-0.5,0,0.5,5), BackgroundTransparency=1,
                            Text=obj.Name, TextColor3=COL.accent,
                            Font=Enum.Font.GothamBold, TextSize=11}, frame)
                    end
                    obj_esp_objs[obj] = {frame=frame}
                end
            end
        end
    end
end

-- ===== ESP TAB =====
local espLeft, espRight = split_two(pages["ESP"])
section(espLeft, "Player ESP", 1)
toggle(espLeft, "Enable ESP", false, function(on) state.esp_enabled = on end, 2)
toggle(espLeft, "Box", true, function(on) state.esp_box = on end, 3)
toggle(espLeft, "Name", true, function(on) state.esp_name = on end, 4)
toggle(espLeft, "Distance", true, function(on) state.esp_distance = on end, 5)
toggle(espLeft, "Health Bar", true, function(on) state.esp_health = on end, 6)
toggle(espLeft, "Tracers", false, function(on) state.esp_tracers = on end, 7)
toggle(espLeft, "Skeleton", false, function(on) state.esp_skeleton = on end, 8)
slider(espLeft, "Max range", 50, 2000, 500, function(v) state.esp_range = v end, 9)
toggle(espLeft, "Team color", false, function(on) state.esp_team_color = on end, 10)
section(espLeft, "Color", 11)
slider(espLeft, "Red", 0, 255, 255, function(v) state.esp_color = Color3.fromRGB(v, state.esp_color.G*255, state.esp_color.B*255) end, 12)
slider(espLeft, "Green", 0, 255, 80, function(v) state.esp_color = Color3.fromRGB(state.esp_color.R*255, v, state.esp_color.B*255) end, 13)
slider(espLeft, "Blue", 0, 255, 80, function(v) state.esp_color = Color3.fromRGB(state.esp_color.R*255, state.esp_color.G*255, v) end, 14)
section(espLeft, "Camera", 20)
toggle(espLeft, "Enable FOV override", false, function(on)
    state.fov_enabled = on
    local cam = Workspace.CurrentCamera
    if cam then cam.FieldOfView = on and state.fov_value or orig_fov end
end, 21)
slider(espLeft, "FOV", 30, 120, 70, function(v)
    state.fov_value = v
    if state.fov_enabled then
        local cam = Workspace.CurrentCamera
        if cam then cam.FieldOfView = v end
    end
end, 22)

section(espRight, "Object ESP", 1)
toggle(espRight, "Enable object ESP", false, function(on)
    state.object_esp_enabled = on
    if not on then update_object_esp() end
end, 2)
local obj_name_box = textbox(espRight, "object name (exact)", 3, "")
obj_name_box:GetPropertyChangedSignal("Text"):Connect(function()
    state.object_name = obj_name_box.Text
end)
slider(espRight, "Object range", 50, 2000, 500, function(v) state.object_range = v end, 4)
toggle(espRight, "Object box", true, function(on) state.object_box = on end, 5)
toggle(espRight, "Object name label", true, function(on) state.object_name_lbl = on end, 6)

-- ===== TELEPORT TAB =====
local tpLeft, tpRight = split_two(pages["Teleport"])
section(tpLeft, "Players", 1)
local playerListFrame = make("Frame", {Size=UDim2.new(1,0,0,0),
    BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y, LayoutOrder=2}, tpLeft)
make("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, playerListFrame)
local function refresh_player_list()
    for _, c in ipairs(playerListFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for i, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            button(playerListFrame, p.Name, COL.panelAlt, function()
                local root, target = get_root(), get_root(p)
                if root and target then root.CFrame = target.CFrame end
            end, i)
        end
    end
end
Players.PlayerAdded:Connect(refresh_player_list)
Players.PlayerRemoving:Connect(refresh_player_list)
refresh_player_list()

section(tpRight, "CFrame warp", 1)
local cfBox = make("TextBox", {
    Size=UDim2.new(1,0,0,80), BackgroundColor3=COL.panel, BorderSizePixel=0,
    TextColor3=COL.text, PlaceholderText="CFrame.new(...) or 3/12 numbers",
    PlaceholderColor3=COL.textDim, Text="", TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top,
    Font=Enum.Font.Code, TextSize=12, ClearTextOnFocus=false, LayoutOrder=2,
}, tpRight)
corner(cfBox, 6)
make("UIPadding", {PaddingLeft=UDim.new(0,8), PaddingRight=UDim.new(0,8),
    PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6)}, cfBox)

local tpStatus = make("TextLabel", {Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
    Text="", TextColor3=COL.ok, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.Gotham, TextSize=12, LayoutOrder=3}, tpRight)
local function set_status(msg, ok)
    tpStatus.Text = msg
    tpStatus.TextColor3 = ok and COL.ok or COL.bad
    task.delay(2.5, function() if tpStatus.Text == msg then tpStatus.Text = "" end end)
end

button(tpRight, "Teleport to CFrame", COL.accent, function()
    local cf = parse_cframe(cfBox.Text)
    if not cf then set_status("couldn't parse cframe", false); return end
    local root = get_root()
    if not root then set_status("no character", false); return end
    root.CFrame = cf
    set_status("teleported", true)
end, 4)

local saveBox = textbox(tpRight, "name this spot...", 5, "")
local savedFrame = make("Frame", {Size=UDim2.new(1,0,0,0), BackgroundTransparency=1,
    AutomaticSize=Enum.AutomaticSize.Y, LayoutOrder=7}, tpRight)
make("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, savedFrame)

local function rebuild_saved()
    for _, c in ipairs(savedFrame:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for i, entry in ipairs(state.saved_spots) do
        local row = make("Frame", {Size=UDim2.new(1,0,0,30),
            BackgroundColor3=COL.panelAlt, BorderSizePixel=0, LayoutOrder=i}, savedFrame)
        corner(row, 5)
        local nb = make("TextButton", {
            Size=UDim2.new(1,-36,1,0), BackgroundTransparency=1,
            Text="  " .. entry.name, TextColor3=COL.text,
            TextXAlignment=Enum.TextXAlignment.Left,
            Font=Enum.Font.Gotham, TextSize=12, AutoButtonColor=false,
        }, row)
        nb.MouseButton1Click:Connect(function()
            local root = get_root()
            if root then root.CFrame = entry.cf; set_status("teleported to " .. entry.name, true) end
        end)
        local del = make("TextButton", {
            Size=UDim2.new(0,28,0,22), Position=UDim2.new(1,-32,0,4),
            BackgroundColor3=COL.danger, BorderSizePixel=0,
            Text="×", TextColor3=Color3.fromRGB(255,220,220),
            Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false,
        }, row)
        corner(del, 4)
        del.MouseButton1Click:Connect(function()
            table.remove(state.saved_spots, i)
            rebuild_saved()
        end)
    end
end

button(tpRight, "Save spot (Named)", COL.panelAlt, function()
    local cf = parse_cframe(cfBox.Text)
    if not cf then set_status("couldn't parse cframe", false); return end
    local name = saveBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then name = "spot " .. (#state.saved_spots + 1) end
    table.insert(state.saved_spots, {name=name, cf=cf})
    saveBox.Text = ""
    rebuild_saved()
    set_status("saved: " .. name, true)
end, 6)

button(tpRight, "Save Current Position", COL.accent, function()
    local root = get_root()
    if root then
        local name = "Position " .. (#state.saved_spots + 1)
        table.insert(state.saved_spots, {name=name, cf=root.CFrame})
        rebuild_saved()
        set_status("saved: " .. name, true)
    else set_status("no character", false) end
end, 8)

button(tpRight, "Clear All Waypoints", COL.danger, function()
    state.saved_spots = {}
    rebuild_saved()
    set_status("cleared all waypoints", true)
end, 9)
rebuild_saved()

-- ===== AIMBOT TAB =====
local aimLeft, aimRight = split_two(pages["Aimbot"])

section(aimLeft, "Aimbot", 1)
toggle(aimLeft, "Enable aimbot", false, function(on)
    state.aimbot_enabled = on
    update_fov_circle()
end, 2)
slider(aimLeft, "FOV (px)", 20, 500, 150, function(v)
    state.aimbot_fov = v
    update_fov_circle()
end, 3)
slider(aimLeft, "Max range", 50, 2000, 500, function(v) state.aimbot_range = v end, 4)
slider(aimLeft, "Smoothness", 0, 1, 0.35, function(v) state.aimbot_smooth = v end, 5)
slider(aimLeft, "Prediction", 0, 0.3, 0.05, function(v) state.aimbot_prediction = v end, 6)
toggle(aimLeft, "Team check", true, function(on) state.aimbot_teamcheck = on end, 7)
toggle(aimLeft, "Visible only", false, function(on) state.aimbot_visible = on end, 8)
toggle(aimLeft, "Triggerbot", false, function(on) state.triggerbot = on end, 9)
toggle(aimLeft, "Instant snap", false, function(on) state.aimbot_snap = on end, 10)

section(aimLeft, "Smart Placement", 11)
toggle(aimLeft, "Aim at visible part", false, function(on) state.aimbot_smart = on end, 12)
make("TextLabel", {
    Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
    Text="Aims at head/torso if visible, else arm/leg",
    TextColor3=COL.textDim, Font=Enum.Font.Gotham, TextSize=10,
    LayoutOrder=13,
}, aimLeft)

section(aimLeft, "Target part", 14)
local headBtn = make("TextButton", {
    Size=UDim2.new(0.5,-4,0,30), BackgroundColor3=COL.accent,
    BorderSizePixel=0, Text="Head", TextColor3=COL.text,
    Font=Enum.Font.GothamBold, TextSize=11, LayoutOrder=15, AutoButtonColor=false,
}, aimLeft)
corner(headBtn, 5)
local hrpBtn = make("TextButton", {
    Size=UDim2.new(0.5,-4,0,30), Position=UDim2.new(0.5,4,0,0),
    BackgroundColor3=COL.panelAlt, BorderSizePixel=0, Text="HumanoidRootPart",
    TextColor3=COL.text, Font=Enum.Font.GothamBold, TextSize=11,
    LayoutOrder=15, AutoButtonColor=false,
}, aimLeft)
corner(hrpBtn, 5)

local function set_part(name)
    state.aimbot_part = name
    tween(headBtn, {BackgroundColor3=name=="Head" and COL.accent or COL.panelAlt}, 0.15)
    tween(hrpBtn, {BackgroundColor3=name=="HumanoidRootPart" and COL.accent or COL.panelAlt}, 0.15)
end
headBtn.MouseButton1Click:Connect(function() set_part("Head") end)
hrpBtn.MouseButton1Click:Connect(function() set_part("HumanoidRootPart") end)

section(aimLeft, "Priority", 16)
local prioRow = make("Frame", {Size=UDim2.new(1,0,0,30), BackgroundTransparency=1, LayoutOrder=17}, aimLeft)
make("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, prioRow)
local prioButtons = {}
for i, name in ipairs({"Crosshair", "Distance", "Health"}) do
    local b = make("TextButton", {
        Size=UDim2.new(1/3,-3,1,0), BackgroundColor3=name=="Crosshair" and COL.accent or COL.panelAlt,
        BorderSizePixel=0, Text=name, TextColor3=COL.text,
        Font=Enum.Font.GothamBold, TextSize=10, LayoutOrder=i, AutoButtonColor=false,
    }, prioRow)
    corner(b, 5)
    prioButtons[name] = b
    b.MouseButton1Click:Connect(function()
        state.aimbot_priority = name
        for n, btn in pairs(prioButtons) do
            tween(btn, {BackgroundColor3=n==name and COL.accent or COL.panelAlt}, 0.15)
        end
    end)
end

section(aimLeft, "Aim Mode", 18)
local modeRow = make("Frame", {Size=UDim2.new(1,0,0,30), BackgroundTransparency=1, LayoutOrder=19}, aimLeft)
make("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, modeRow)
local aimModeButtons = {}
for i, name in ipairs({"Camera", "Mouse"}) do
    local b = make("TextButton", {
        Size=UDim2.new(0.5,-2,1,0), BackgroundColor3=name=="Camera" and COL.accent or COL.panelAlt,
        BorderSizePixel=0, Text=name, TextColor3=COL.text,
        Font=Enum.Font.GothamBold, TextSize=11, LayoutOrder=i, AutoButtonColor=false,
    }, modeRow)
    corner(b, 5)
    aimModeButtons[name] = b
    b.MouseButton1Click:Connect(function()
        state.aimbot_mode = name
        for n, btn in pairs(aimModeButtons) do
            tween(btn, {BackgroundColor3=n==name and COL.accent or COL.panelAlt}, 0.15)
        end
    end)
end

section(aimLeft, "Extra", 20)
toggle(aimLeft, "Hit Markers", false, function(on) state.hit_marker = on end, 21)
toggle(aimLeft, "No Recoil", false, function(on) state.no_recoil = on end, 22)
toggle(aimLeft, "Aim Assist", false, function(on) state.aim_assist = on end, 23)
slider(aimLeft, "Aim Assist Strength", 0.1, 1, 0.3, function(v) state.aim_assist_strength = v end, 24)
toggle(aimLeft, "Bullet Tracers", false, function(on) state.bullet_tracer = on end, 25)

section(aimRight, "Silent Aim", 1)
toggle(aimRight, "Enable Silent Aim", false, function(on)
    state.silent_aim = on
    if on then install_game_hook() end
    update_fov_circle()
end, 2)
toggle(aimRight, "Visible only", true, function(on) state.silent_aim_visible = on end, 3)
toggle(aimRight, "Wall Penetration", false, function(on) state.wall_penetration = on end, 4)
slider(aimRight, "Penetration Depth", 1, 5, 3, function(v) state.wall_penetration_depth = math.floor(v) end, 5)

section(aimRight, "Keybinds", 10)
local keybind_displays = {}
local function update_keybind_label()
    for slot, info in pairs(keybind_displays) do
        info.button.Text = bind_name(keybinds[slot])
    end
end

local function keybind_row(parent, label, slot, order)
    local row = make("Frame", {
        Size=UDim2.new(1,0,0,30), BackgroundColor3=COL.panelAlt,
        BorderSizePixel=0, LayoutOrder=order or 0,
    }, parent)
    corner(row, 5)
    make("TextLabel", {
        Size=UDim2.new(0,110,1,0), Position=UDim2.new(0,10,0,0),
        BackgroundTransparency=1, Text=label,
        TextColor3=COL.textDim, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=12,
    }, row)
    local b = make("TextButton", {
        Size=UDim2.new(1,-164,0,22), Position=UDim2.new(1,-156,0,4),
        BackgroundColor3=COL.panel, BorderSizePixel=0,
        Text=bind_name(keybinds[slot]), TextColor3=COL.text,
        Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false,
    }, row)
    corner(b, 4)
    local xBtn = make("TextButton", {
        Size=UDim2.new(0,22,0,22), Position=UDim2.new(1,-26,0,4),
        BackgroundColor3=COL.danger, BorderSizePixel=0,
        Text="×", TextColor3=Color3.fromRGB(255,220,220),
        Font=Enum.Font.GothamBold, TextSize=14, AutoButtonColor=false,
    }, row)
    corner(xBtn, 4)

    b.MouseButton1Click:Connect(function()
        b.Text = "..."
        local conn
        conn = UserInputService.InputBegan:Connect(function(io, gp)
            if io.UserInputType == Enum.UserInputType.Keyboard then
                if io.KeyCode == Enum.KeyCode.Escape then
                    b.Text = bind_name(keybinds[slot])
                    conn:Disconnect()
                    return
                end
                if io.KeyCode == Enum.KeyCode.CapsLock then return end
                keybinds[slot] = io.KeyCode
            elseif io.UserInputType == Enum.UserInputType.MouseButton1
                or io.UserInputType == Enum.UserInputType.MouseButton2
                or io.UserInputType == Enum.UserInputType.MouseButton3 then
                keybinds[slot] = io.UserInputType
            else
                return
            end
            b.Text = bind_name(keybinds[slot])
            conn:Disconnect()
            update_keybind_label()
        end)
    end)

    xBtn.MouseButton1Click:Connect(function()
        keybinds[slot] = nil
        b.Text = "none"
        update_keybind_label()
    end)

    keybind_displays[slot] = {button=b, x=xBtn}
    return row
end

keybind_row(aimRight, "Aimbot hold", "aimbot", 11)
keybind_row(aimRight, "Fling hold", "fling", 12)
keybind_row(aimRight, "Fly toggle", "fly", 13)
keybind_row(aimRight, "Aim Lock", "aimlock", 14)
keybind_row(aimRight, "Hide GUI", "hide", 15)
update_keybind_label()

section(aimRight, "Object aimbot", 20)
toggle(aimRight, "Enable object aimbot", false, function(on)
    state.object_aimbot_enabled = on
    update_fov_circle()
end, 21)
local obj_aim_name = textbox(aimRight, "object name (exact)", 22, "")
obj_aim_name:GetPropertyChangedSignal("Text"):Connect(function()
    state.object_name = obj_aim_name.Text
end)

-- ===== FLING TAB =====
local flLeft, flRight = split_two(pages["Fling"])
section(flLeft, "Fling target", 1)
local flingListFrame = make("Frame", {Size=UDim2.new(1,0,0,0), BackgroundTransparency=1,
    AutomaticSize=Enum.AutomaticSize.Y, LayoutOrder=2}, flLeft)
make("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}, flingListFrame)

local function stop_fling()
    if fling_conn then fling_conn:Disconnect(); fling_conn = nil end
    if _G._bss_fling_weld then pcall(function() _G._bss_fling_weld:Destroy() end); _G._bss_fling_weld = nil end
    if _G._bss_fling_bav1 then pcall(function() _G._bss_fling_bav1:Destroy() end); _G._bss_fling_bav1 = nil end
    if _G._bss_fling_bav2 then pcall(function() _G._bss_fling_bav2:Destroy() end); _G._bss_fling_bav2 = nil end
    if _G._bss_fling_bv then pcall(function() _G._bss_fling_bv:Destroy() end); _G._bss_fling_bv = nil end
    fling_active = false
    local root = get_root()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then hum.PlatformStand = false end
    if state.fling_return and fling_return_cf then
        local r2 = get_root()
        if r2 then r2.CFrame = fling_return_cf end
    end
    fling_return_cf = nil; fling_target = nil
end

local function start_fling(target_player)
    if fling_active then stop_fling() end
    local root = get_root()
    local target_root = get_root(target_player)
    if not root or not target_root then return end
    fling_target = target_player
    fling_return_cf = root.CFrame
    fling_active = true

    pcall(function() target_root:SetNetworkOwner(player) end)

    root.CFrame = target_root.CFrame

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = root
    weld.Part1 = target_root
    weld.Parent = root
    _G._bss_fling_weld = weld

    local bav1 = Instance.new("BodyAngularVelocity")
    bav1.AngularVelocity = Vector3.new(100000, 100000, 100000)
    bav1.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bav1.Parent = root
    _G._bss_fling_bav1 = bav1

    local bav2 = Instance.new("BodyAngularVelocity")
    bav2.AngularVelocity = Vector3.new(100000, 100000, 100000)
    bav2.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bav2.Parent = target_root
    _G._bss_fling_bav2 = bav2

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(0, 500, 0)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Parent = root
    _G._bss_fling_bv = bv

    fling_conn = RunService.Heartbeat:Connect(function()
        if not fling_active then stop_fling(); return end
        local r = get_root()
        local tr = get_root(target_player)
        if not r or not tr then stop_fling(); return end
        bav1.AngularVelocity = Vector3.new(
            math.random(-100000, 100000),
            math.random(-100000, 100000),
            math.random(-100000, 100000)
        )
        bav2.AngularVelocity = Vector3.new(
            math.random(-100000, 100000),
            math.random(-100000, 100000),
            math.random(-100000, 100000)
        )
        r.AssemblyLinearVelocity = Vector3.new(
            math.random(-1000, 1000),
            math.random(-1000, 1000),
            math.random(-1000, 1000)
        )
    end)

    task.delay(2.5, function()
        if fling_active and fling_target == target_player then stop_fling() end
    end)
end

local function refresh_fling_list()
    for _, c in ipairs(flingListFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for i, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            button(flingListFrame, "Fling " .. p.Name, COL.panelAlt, function() start_fling(p) end, i)
        end
    end
end
Players.PlayerAdded:Connect(refresh_fling_list)
Players.PlayerRemoving:Connect(refresh_fling_list)
refresh_fling_list()

section(flRight, "Options", 1)
toggle(flRight, "Return to start", true, function(on) state.fling_return = on end, 2)
button(flRight, "Stop Fling", COL.danger, function() stop_fling() end, 3)

-- ===== HITBOX TAB =====
local hbLeft, hbRight = split_two(pages["Hitbox"])
section(hbLeft, "Hitbox Expander", 1)

local function remove_hitbox(p)
    if hitbox_expanded[p] then pcall(function() hitbox_expanded[p]:Destroy() end); hitbox_expanded[p] = nil end
end

toggle(hbLeft, "Enabled", false, function(on)
    state.hitbox_enabled = on
    if not on then
        for p, hb in pairs(hitbox_expanded) do if hb then hb:Destroy() end end
        hitbox_expanded = {}
    end
end, 2)

local partRow = make("Frame", {Size=UDim2.new(1,0,0,34), BackgroundColor3=COL.panelAlt, LayoutOrder=3}, hbLeft)
corner(partRow, 5)
make("TextLabel", {Size=UDim2.new(1,-160,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1,
    Text="Part", TextColor3=COL.text, Font=Enum.Font.Gotham, TextSize=12,
    TextXAlignment=Enum.TextXAlignment.Left}, partRow)
local hbHrpBtn = make("TextButton", {
    Size=UDim2.new(0,80,0,24), Position=UDim2.new(1,-160,0.5,-12),
    BackgroundColor3=state.hitbox_part=="HumanoidRootPart" and COL.accent or COL.panel,
    Text="HumanoidRootPart", TextColor3=COL.text, Font=Enum.Font.GothamBold,
    TextSize=10, TextScaled=true, AutoButtonColor=false,
}, partRow)
corner(hbHrpBtn, 4)
local hbHeadBtn = make("TextButton", {
    Size=UDim2.new(0,60,0,24), Position=UDim2.new(1,-75,0.5,-12),
    BackgroundColor3=state.hitbox_part=="Head" and COL.accent or COL.panel,
    Text="Head", TextColor3=COL.text, Font=Enum.Font.GothamBold,
    TextSize=10, AutoButtonColor=false,
}, partRow)
corner(hbHeadBtn, 4)
local function set_hb_part(name)
    state.hitbox_part = name
    tween(hbHrpBtn, {BackgroundColor3=name=="HumanoidRootPart" and COL.accent or COL.panel}, 0.15)
    tween(hbHeadBtn, {BackgroundColor3=name=="Head" and COL.accent or COL.panel}, 0.15)
    for p, hb in pairs(hitbox_expanded) do if hb then hb:Destroy() end end
    hitbox_expanded = {}
end
hbHrpBtn.MouseButton1Click:Connect(function() set_hb_part("HumanoidRootPart") end)
hbHeadBtn.MouseButton1Click:Connect(function() set_hb_part("Head") end)

local lookRow = make("Frame", {Size=UDim2.new(1,0,0,34), BackgroundColor3=COL.panelAlt, LayoutOrder=4}, hbLeft)
corner(lookRow, 5)
make("TextLabel", {Size=UDim2.new(1,-210,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1,
    Text="Hitbox Look", TextColor3=COL.text, Font=Enum.Font.Gotham,
    TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, lookRow)
local lookButtons = {}
for i, name in ipairs({"Box", "Wireframe", "Invisible"}) do
    local b = make("TextButton", {
        Size=UDim2.new(0,60,0,24), Position=UDim2.new(1, -210 + (i-1)*65, 0.5, -12),
        BackgroundColor3=state.hitbox_look==name and COL.accent or COL.panel,
        Text=name, TextColor3=COL.text, Font=Enum.Font.GothamBold,
        TextSize=10, AutoButtonColor=false,
    }, lookRow)
    corner(b, 4)
    lookButtons[name] = b
    b.MouseButton1Click:Connect(function()
        state.hitbox_look = name
        for n, btn in pairs(lookButtons) do
            tween(btn, {BackgroundColor3=n==name and COL.accent or COL.panel}, 0.15)
        end
    end)
end

slider(hbLeft, "Size", 1, 50, 6, function(v)
    state.hitbox_size = v
    for p, hb in pairs(hitbox_expanded) do
        if hb then hb.Size = Vector3.new(v,v,v) end
    end
end, 5)
slider(hbLeft, "Transparency", 0, 1, 0.5, function(v)
    state.hitbox_transparency = v
    for p, hb in pairs(hitbox_expanded) do
        if hb and state.hitbox_look == "Box" then hb.Transparency = v end
    end
end, 6)

local function apply_hitbox_to(p)
    if not state.hitbox_enabled then
        if hitbox_expanded[p] then remove_hitbox(p) end
        return
    end
    local char = p.Character
    if not char then
        if hitbox_expanded[p] then remove_hitbox(p) end
        return
    end
    local part = char:FindFirstChild(state.hitbox_part)
    if not part then
        if hitbox_expanded[p] then remove_hitbox(p) end
        return
    end
    if not hitbox_expanded[p] then
        local hitbox = Instance.new("Part")
        hitbox.Name = "BSS_Hitbox"
        hitbox.Size = Vector3.new(state.hitbox_size, state.hitbox_size, state.hitbox_size)
        hitbox.CanCollide = false
        hitbox.Massless = true
        hitbox.Anchored = true
        hitbox.Color = Color3.fromRGB(0, 255, 255)
        hitbox.Material = Enum.Material.Neon
        hitbox.Transparency = state.hitbox_transparency
        if state.hitbox_look == "Wireframe" then
            hitbox.Transparency = 1
            local sel = Instance.new("SelectionBox")
            sel.Adornee = hitbox
            sel.Color3 = Color3.fromRGB(0, 255, 255)
            sel.LineThickness = 0.05
            sel.Parent = hitbox
        elseif state.hitbox_look == "Invisible" then
            hitbox.Transparency = 1
        end
        hitbox.Parent = Workspace
        hitbox_expanded[p] = hitbox
    end
    local hitbox = hitbox_expanded[p]
    hitbox.Size = Vector3.new(state.hitbox_size, state.hitbox_size, state.hitbox_size)
    hitbox.CFrame = part.CFrame
    if state.hitbox_look == "Box" then
        hitbox.Transparency = state.hitbox_transparency
        local sel = hitbox:FindFirstChildOfClass("SelectionBox")
        if sel then sel:Destroy() end
    elseif state.hitbox_look == "Wireframe" then
        hitbox.Transparency = 1
        if not hitbox:FindFirstChildOfClass("SelectionBox") then
            local sel = Instance.new("SelectionBox")
            sel.Adornee = hitbox
            sel.Color3 = Color3.fromRGB(0, 255, 255)
            sel.LineThickness = 0.05
            sel.Parent = hitbox
        end
    else
        hitbox.Transparency = 1
        local sel = hitbox:FindFirstChildOfClass("SelectionBox")
        if sel then sel:Destroy() end
    end
end

-- ===== EXPLOITS TAB =====
local exLeft, exRight = split_two(pages["Exploits"])
section(exLeft, "Targeted Exploits", 1)
local exTargetBox = textbox(exLeft, "target player name...", 2, "")
button(exLeft, "Invalid Avatar Rig Break", COL.danger, function()
    local targetName = exTargetBox.Text
    if targetName == "" then return end
    local target
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(targetName:lower()) then target = p; break end
    end
    if target and target ~= player then
        local t_hrp = get_root(target)
        local hrp = get_root()
        if t_hrp and hrp then
            hrp.CFrame = t_hrp.CFrame
            local breaker = Instance.new("Part")
            breaker.Size = Vector3.new(10,10,10)
            breaker.Position = t_hrp.Position
            breaker.CanCollide = true
            breaker.Transparency = 1
            breaker.Parent = Workspace
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = breaker; weld.Part1 = t_hrp; weld.Parent = breaker
            local bav = Instance.new("BodyAngularVelocity")
            bav.AngularVelocity = Vector3.new(999999, 999999, 999999)
            bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bav.Parent = breaker
            task.delay(1.5, function() if breaker then breaker:Destroy() end end)
        end
    end
end, 3)

local loop_tp_target = nil
toggle(exLeft, "Loop Teleport to Target", false, function(on)
    if on then
        local targetName = exTargetBox.Text
        if targetName == "" then return end
        local target
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():find(targetName:lower()) then target = p; break end
        end
        if target then
            loop_tp_target = target
            if loop_tp_conn then loop_tp_conn:Disconnect() end
            loop_tp_conn = RunService.Heartbeat:Connect(function()
                local hrp, t_hrp = get_root(), get_root(loop_tp_target)
                if hrp and t_hrp then hrp.CFrame = t_hrp.CFrame * CFrame.new(0,0,2) end
            end)
        end
    else
        if loop_tp_conn then loop_tp_conn:Disconnect(); loop_tp_conn = nil end
        loop_tp_target = nil
    end
end, 4)

section(exLeft, "Rage Visuals", 10)
toggle(exLeft, "X-Ray (Wall Transparency)", false, function(on)
    state.xray_enabled = on
    if on then
        local char_parts = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                for _, desc in ipairs(p.Character:GetDescendants()) do
                    if desc:IsA("BasePart") then char_parts[desc] = true end
                end
            end
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not char_parts[obj] then
                if not xray_originals[obj] then xray_originals[obj] = obj.Transparency end
                if xray_originals[obj] < 0.9 then
                    obj.Transparency = 0.85
                end
            end
        end
    else
        for obj, orig in pairs(xray_originals) do
            if obj and obj.Parent then obj.Transparency = orig end
        end
        xray_originals = {}
    end
end, 11)

local function apply_chams(p)
    if p == player then return end
    local char = p.Character
    if not char then return end
    if chams_highlights[p] and chams_highlights[p].Parent then return end
    local hl = Instance.new("Highlight")
    hl.Name = "BSS_Chams"
    hl.Adornee = char
    hl.FillColor = Color3.fromRGB(255, 40, 90)
    hl.FillTransparency = 0.35
    hl.OutlineColor = Color3.fromRGB(255, 120, 150)
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char
    chams_highlights[p] = hl
end

toggle(exLeft, "Enemy Chams", false, function(on)
    state.chams_enabled = on
    if on then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then apply_chams(p) end
        end
    else
        for p, hl in pairs(chams_highlights) do
            if hl and hl.Parent then pcall(function() hl:Destroy() end) end
        end
        chams_highlights = {}
    end
end, 12)

Players.PlayerAdded:Connect(function(p)
    if state.chams_enabled then
        task.wait(1)
        apply_chams(p)
    end
end)

toggle(exLeft, "Rainbow Character", false, function(on)
    state.rainbow_enabled = on
    if on then
        local char = player.Character
        if char then
            rainbow_originals = {}
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then rainbow_originals[part] = part.Color end
            end
        end
        if not rainbow_task then
            rainbow_task = task.spawn(function()
                local t = 0
                while state.rainbow_enabled do
                    t = t + 0.02
                    local c = Color3.fromHSV((t * 0.3) % 1, 1, 1)
                    local char = player.Character
                    if char then
                        for _, part in ipairs(char:GetDescendants()) do
                            if part:IsA("BasePart") then part.Color = c end
                        end
                    end
                    task.wait(0.05)
                end
                rainbow_task = nil
            end)
        end
    else
        if rainbow_task then task.cancel(rainbow_task); rainbow_task = nil end
        for part, orig in pairs(rainbow_originals) do
            if part and part.Parent then part.Color = orig end
        end
        rainbow_originals = {}
    end
end, 13)

toggle(exLeft, "Forcefield Aura (Enemies)", false, function(on)
    state.forcefield_enabled = on
    if on then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and not hrp:FindFirstChild("BSS_FF") then
                    local ff = Instance.new("ForceField")
                    ff.Name = "BSS_FF"; ff.Visible = true; ff.Parent = hrp
                end
            end
        end
    else
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                for _, desc in ipairs(p.Character:GetDescendants()) do
                    if desc.Name == "BSS_FF" then desc:Destroy() end
                end
            end
        end
    end
end, 14)

section(exRight, "Server Exploits", 1)
button(exRight, "Global Server Fling", COL.danger, function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local t_hrp = get_root(p)
            if t_hrp then
                for i = 1, 15 do
                    local mass = Instance.new("Part")
                    mass.Size = Vector3.new(5,5,5)
                    mass.Position = t_hrp.Position
                    mass.CanCollide = true; mass.Transparency = 1; mass.Parent = Workspace
                    local weld = Instance.new("WeldConstraint")
                    weld.Part0 = mass; weld.Part1 = t_hrp; weld.Parent = mass
                    local bv = Instance.new("BodyVelocity")
                    bv.Velocity = Vector3.new(math.random(-9999, 9999), 9999, math.random(-9999, 9999))
                    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bv.Parent = mass
                    task.delay(1, function() if mass then mass:Destroy() end end)
                end
            end
        end
    end
end, 2)

button(exRight, "Spawn Lag Parts", COL.danger, function()
    local hrp = get_root()
    if hrp then
        for i = 1, 300 do
            local part = Instance.new("Part")
            part.Size = Vector3.new(50,50,50)
            part.Position = hrp.Position + Vector3.new(math.random(-50,50), math.random(10,50), math.random(-50,50))
            part.Anchored = false
            part.CanCollide = true
            part.Transparency = 0.5
            part.Color = Color3.fromRGB(255,0,0)
            part.Parent = Workspace
            task.delay(3, function() part:Destroy() end)
        end
    end
end, 3)

-- ===== FUN TAB =====
local funLeft, funRight = split_two(pages["Fun"])
section(funLeft, "Troll", 1)
local bangTarget = textbox(funLeft, "target player name...", 2, "")
button(funLeft, "Bang Target", COL.panelAlt, function()
    local targetName = bangTarget.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if targetName == "" then notify("enter a target name", COL.bad); return end
    local target
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            if p.Name:lower():find(targetName:lower(), 1, true)
                or p.DisplayName:lower():find(targetName:lower(), 1, true) then
                target = p; break
            end
        end
    end
    if not target then notify("target not found", COL.bad); return end
    local root = get_root()
    local t_root = get_root(target)
    if not root or not t_root then notify("missing character", COL.bad); return end

    if troll_conn then troll_conn:Disconnect(); troll_conn = nil end
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://131094575"
    sound.Volume = 2
    sound.Parent = t_root
    pcall(function() sound:Play() end)
    task.delay(2, function() pcall(function() sound:Destroy() end) end)

    local start_cf = root.CFrame
    local t0 = tick()
    notify("banging " .. target.Name, COL.ok)

    troll_conn = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - t0
        if elapsed > 3 then
            if troll_conn then troll_conn:Disconnect(); troll_conn = nil end
            local r = get_root()
            if r then r.CFrame = start_cf end
            return
        end
        local r = get_root()
        local tr = get_root(target)
        if not r or not tr then
            if troll_conn then troll_conn:Disconnect(); troll_conn = nil end
            local rr = get_root()
            if rr then rr.CFrame = start_cf end
            return
        end
        local phase = elapsed * 20
        local offset = math.sin(phase) * 3
        r.CFrame = tr.CFrame * CFrame.new(offset, 0, 3)
    end)
end, 3)

section(funRight, "Dance", 1)
button(funRight, "Force Dance", COL.accent, function()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then notify("no character", COL.bad); return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then notify("no animator", COL.bad); return end
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://507770818"
    local ok, track_anim = pcall(function() return animator:LoadAnimation(anim) end)
    if ok and track_anim then
        pcall(function()
            track_anim.Priority = Enum.AnimationPriority.Action4
            track_anim.Looped = true
            track_anim:Play()
        end)
        task.delay(5, function() pcall(function() track_anim:Stop() end) end)
        notify("dancing", COL.ok)
    else
        notify("animation failed", COL.bad)
    end
end, 2)

section(funRight, "Mask (Display Name)", 10)
local dispBox = textbox(funRight, "fake display name...", 11, "")
toggle(funRight, "Enable Mask", false, function(on)
    state.mask_enabled = on
    if on then install_game_hook() end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if on and dispBox.Text ~= "" then
            state.mask_display = dispBox.Text
            hum.DisplayName = state.mask_display
            pcall(function() player.DisplayName = state.mask_display end)
            if not hum:FindFirstChild("MaskTag") then
                local tag = Instance.new("BillboardGui")
                tag.Name = "MaskTag"
                tag.Size = UDim2.new(0, 200, 0, 50)
                tag.StudsOffset = Vector3.new(0, 2.5, 0)
                tag.AlwaysOnTop = true
                tag.Parent = hum
                local text = Instance.new("TextLabel")
                text.Size = UDim2.new(1,0,1,0)
                text.BackgroundTransparency = 1
                text.Text = state.mask_display
                text.TextColor3 = Color3.new(1,1,1)
                text.TextStrokeTransparency = 0
                text.Font = Enum.Font.GothamBold
                text.TextSize = 14
                text.Parent = tag
            end
        else
            hum.DisplayName = player.DisplayName
            local tag = hum:FindFirstChild("MaskTag")
            if tag then tag:Destroy() end
        end
    end
end, 12)
make("TextLabel", {
    Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
    Text="Changes above-head AND leaderboard display",
    TextColor3=COL.textDim, Font=Enum.Font.Gotham, TextSize=10,
    LayoutOrder=13,
}, funRight)

section(funRight, "Character", 20)
local uidBox = textbox(funRight, "user id for avatar...", 21, "")
button(funRight, "Load Avatar", COL.accent, function()
    local uid = tonumber(uidBox.Text)
    if not uid then notify("invalid user id", COL.bad); return end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then notify("no character", COL.bad); return end
    local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(uid) end)
    if ok and desc then
        local ok2 = pcall(function() hum:ApplyDescription(desc) end)
        if ok2 then notify("avatar loaded", COL.ok)
        else notify("load failed", COL.bad) end
    else
        notify("could not fetch description", COL.bad)
    end
end, 22)
button(funRight, "Reset Avatar", COL.panelAlt, function()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(player.UserId) end)
        if ok and desc then
            pcall(function() hum:ApplyDescription(desc) end)
            notify("avatar reset", COL.ok)
        end
    end
end, 23)

section(funRight, "Character Color", 24)
local colorBox = textbox(funRight, "r,g,b  (e.g. 255,0,0)", 25, "")
button(funRight, "Apply Color", COL.accent, function()
    local r, g, b = colorBox.Text:match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
    if not r then notify("invalid color", COL.bad); return end
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
    local char = player.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Color = Color3.fromRGB(r, g, b)
            end
        end
        notify("color applied", COL.ok)
    end
end, 26)

-- ===== FLY =====
local function stop_fly()
    if fly_conn then fly_conn:Disconnect(); fly_conn = nil end
    if fly_velocity then fly_velocity:Destroy(); fly_velocity = nil end
    if fly_gyro then fly_gyro:Destroy(); fly_gyro = nil end
end

local function start_fly(on_vehicle)
    stop_fly()
    local root
    if on_vehicle then
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        if seat then
            local vehicle = seat.Parent
            root = vehicle.PrimaryPart or vehicle:FindFirstChild("HumanoidRootPart") or vehicle:FindFirstChild("Base") or seat
            pcall(function() root:SetNetworkOwner(player) end)
        end
    end
    if not root then root = get_root() end
    if not root then return end

    if state.fly_mode == "CFrame" then
        fly_conn = RunService.RenderStepped:Connect(function(dt)
            local r = root
            if on_vehicle then
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                local seat = hum and hum.SeatPart
                if not seat then stop_fly(); return end
                local vehicle = seat.Parent
                r = vehicle.PrimaryPart or vehicle:FindFirstChild("HumanoidRootPart") or vehicle:FindFirstChild("Base") or seat
            else
                r = get_root()
            end
            if not r then stop_fly(); return end
            local move = Vector3.zero
            local cam = camera.CFrame
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
            local speed = state.fly_speed
            if state.safe_fly then speed = math.min(speed, 50) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2.5 end
            if move.Magnitude > 0 then r.CFrame = r.CFrame + move.Unit * speed * dt end
        end)
    else
        fly_velocity = Instance.new("BodyVelocity")
        fly_velocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        fly_velocity.Velocity = Vector3.zero
        fly_velocity.Parent = root
        fly_gyro = Instance.new("BodyGyro")
        fly_gyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        fly_gyro.P = 1000; fly_gyro.D = 50
        fly_gyro.Parent = root
        fly_conn = RunService.RenderStepped:Connect(function()
            local r = root
            if on_vehicle then
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                local seat = hum and hum.SeatPart
                if not seat then stop_fly(); return end
                local vehicle = seat.Parent
                r = vehicle.PrimaryPart or vehicle:FindFirstChild("HumanoidRootPart") or vehicle:FindFirstChild("Base") or seat
            else
                r = get_root()
            end
            if not r then stop_fly(); return end
            fly_gyro.CFrame = camera.CFrame
            local move = Vector3.zero
            local cam = camera.CFrame
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
            local speed = state.fly_speed
            if state.safe_fly then speed = math.min(speed, 50) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2.5 end
            fly_velocity.Velocity = move.Magnitude > 0 and move.Unit * speed or Vector3.zero
        end)
    end
end

local function start_jb_fly()
    stop_fly()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Sit = false end
    task.wait(0.1)
    local root = get_root()
    if not root then return end
    fly_velocity = Instance.new("BodyVelocity")
    fly_velocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    fly_velocity.Velocity = Vector3.zero
    fly_velocity.Parent = root
    fly_gyro = Instance.new("BodyGyro")
    fly_gyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    fly_gyro.P = 1000; fly_gyro.D = 50
    fly_gyro.Parent = root
    fly_conn = RunService.RenderStepped:Connect(function()
        local r = get_root()
        if not r then stop_fly(); return end
        fly_gyro.CFrame = camera.CFrame
        local move = Vector3.zero
        local cam = camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
        local speed = state.fly_speed
        if state.safe_fly then speed = math.min(speed, 50) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2.5 end
        fly_velocity.Velocity = move.Magnitude > 0 and move.Unit * speed or Vector3.zero
    end)
end

-- ===== UTILITY TAB =====
local uLeft, uRight = split_two(pages["Utility"])
section(uLeft, "Movement", 1)
slider(uLeft, "WalkSpeed", 16, 200, 16, function(v)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
    state.walkspeed = v
end, 2)
toggle(uLeft, "Infinite Jump", false, function(on)
    state.inf_jump = on
    if on then
        if _G._bss_inf_jump then _G._bss_inf_jump:Disconnect() end
        _G._bss_inf_jump = UserInputService.JumpRequest:Connect(function()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if _G._bss_inf_jump then _G._bss_inf_jump:Disconnect(); _G._bss_inf_jump = nil end
    end
end, 3)
toggle(uLeft, "Spinbot", false, function(on)
    state.spinbot = on
    if on then
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = false end
        if spin_conn then spin_conn:Disconnect() end
        spin_conn = RunService.RenderStepped:Connect(function(dt)
            if not state.spinbot then return end
            local c = player.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r then
                r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(state.spinbot_speed) * dt, 0)
            end
        end)
    else
        if spin_conn then spin_conn:Disconnect(); spin_conn = nil end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = true end
    end
end, 4)
slider(uLeft, "Spinbot Speed", 10, 500, 50, function(v) state.spinbot_speed = v end, 5)
toggle(uLeft, "Noclip", false, function(on)
    state.noclip = on
    if on then
        if noclip_conn then noclip_conn:Disconnect() end
        noclip_conn = RunService.Stepped:Connect(function()
            local char = player.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                end
            end
        end)
    else
        if noclip_conn then noclip_conn:Disconnect(); noclip_conn = nil end
    end
end, 6)
toggle(uLeft, "CFrame Speed", false, function(on)
    state.cf_speed = on
    if on then
        if cf_speed_conn then cf_speed_conn:Disconnect() end
        cf_speed_conn = RunService.RenderStepped:Connect(function(dt)
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local move = Vector3.zero
                local cam = camera.CFrame
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
                if move.Magnitude > 0 then hrp.CFrame = hrp.CFrame + move.Unit * state.cf_speed_val * dt end
            end
        end)
    else
        if cf_speed_conn then cf_speed_conn:Disconnect(); cf_speed_conn = nil end
    end
end, 7)
slider(uLeft, "CFrame Speed Value", 10, 300, 50, function(v) state.cf_speed_val = v end, 8)
toggle(uLeft, "Float (Q/E)", false, function(on)
    state.float = on
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = get_root()
    if on then
        if hum then hum.PlatformStand = true; hum:ChangeState(Enum.HumanoidStateType.Physics) end
        if root then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FloatBV"; bv.MaxForce = Vector3.new(0, math.huge, 0)
            bv.Velocity = Vector3.zero; bv.Parent = root
        end
        if float_conn then float_conn:Disconnect() end
        float_conn = RunService.RenderStepped:Connect(function()
            local r = get_root()
            local bv = r and r:FindFirstChild("FloatBV")
            if bv then
                local yv = 0
                if UserInputService:IsKeyDown(Enum.KeyCode.Q) then yv = 50 end
                if UserInputService:IsKeyDown(Enum.KeyCode.E) then yv = -50 end
                bv.Velocity = Vector3.new(0, yv, 0)
            end
        end)
    else
        if float_conn then float_conn:Disconnect(); float_conn = nil end
        if hum then hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
        if root then
            local bv = root:FindFirstChild("FloatBV")
            if bv then bv:Destroy() end
        end
    end
end, 9)
toggle(uLeft, "Swim in Air", false, function(on)
    state.swim = on
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if on then
        if hum then hum.PlatformStand = true end
        if swim_conn then swim_conn:Disconnect() end
        swim_conn = RunService.RenderStepped:Connect(function()
            local r = get_root()
            if r then
                local move = Vector3.zero
                local cam = camera.CFrame
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
                r.AssemblyLinearVelocity = move.Magnitude > 0 and move.Unit * 50 or Vector3.zero
            end
        end)
    else
        if swim_conn then swim_conn:Disconnect(); swim_conn = nil end
        if hum then hum.PlatformStand = false end
    end
end, 10)

section(uLeft, "Fly", 20)
toggle(uLeft, "Enable fly", false, function(on)
    state.fly_enabled = on
    if on then start_fly(false) else stop_fly() end
end, 21)
slider(uLeft, "Fly speed", 10, 300, 60, function(v) state.fly_speed = v end, 22)

local modeRow = make("Frame", {Size=UDim2.new(1,0,0,34), BackgroundColor3=COL.panelAlt, LayoutOrder=23}, uLeft)
corner(modeRow, 5)
make("TextLabel", {Size=UDim2.new(1,-150,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1,
    Text="Fly Mode", TextColor3=COL.text, Font=Enum.Font.Gotham, TextSize=12,
    TextXAlignment=Enum.TextXAlignment.Left}, modeRow)
local velBtn = make("TextButton", {
    Size=UDim2.new(0,60,1,-8), Position=UDim2.new(1,-130,0,4),
    BackgroundColor3=state.fly_mode=="Velocity" and COL.accent or COL.panel,
    BorderSizePixel=0, Text="Velocity", TextColor3=COL.text,
    Font=Enum.Font.GothamBold, TextSize=11, AutoButtonColor=false,
}, modeRow)
corner(velBtn, 4)
local cfBtn = make("TextButton", {
    Size=UDim2.new(0,60,1,-8), Position=UDim2.new(1,-66,0,4),
    BackgroundColor3=state.fly_mode=="CFrame" and COL.accent or COL.panel,
    BorderSizePixel=0, Text="CFrame", TextColor3=COL.text,
    Font=Enum.Font.GothamBold, TextSize=11, AutoButtonColor=false,
}, modeRow)
corner(cfBtn, 4)
velBtn.MouseButton1Click:Connect(function()
    state.fly_mode = "Velocity"
    tween(velBtn, {BackgroundColor3=COL.accent}, 0.15)
    tween(cfBtn, {BackgroundColor3=COL.panel}, 0.15)
    if state.fly_enabled then start_fly(false) end
end)
cfBtn.MouseButton1Click:Connect(function()
    state.fly_mode = "CFrame"
    tween(velBtn, {BackgroundColor3=COL.panel}, 0.15)
    tween(cfBtn, {BackgroundColor3=COL.accent}, 0.15)
    if state.fly_enabled then start_fly(false) end
end)

toggle(uLeft, "Enable vehicle fly", false, function(on)
    state.vehiclefly_enabled = on
    if on then start_fly(true) else stop_fly() end
end, 24)
toggle(uLeft, "Jailbreak fly (unsits)", false, function(on)
    state.jb_fly_enabled = on
    if on then start_jb_fly() else stop_fly() end
end, 25)
toggle(uLeft, "Safe Fly (Anti-Kick)", false, function(on) state.safe_fly = on end, 26)
toggle(uLeft, "Vehicle Noclip", false, function(on) state.vehicle_noclip = on end, 27)

section(uRight, "Misc", 1)
toggle(uRight, "Anti-AFK", false, function(on)
    state.anti_afk = on
    if on then
        if _G._bss_afk then _G._bss_afk:Disconnect() end
        _G._bss_afk = player.Idled:Connect(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    else
        if _G._bss_afk then _G._bss_afk:Disconnect(); _G._bss_afk = nil end
    end
end, 2)
toggle(uRight, "Fullbright", false, function(on)
    state.fullbright = on
    if on then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
    else
        Lighting.Brightness = original_lighting.Brightness
        Lighting.ClockTime = original_lighting.ClockTime
        Lighting.GlobalShadows = original_lighting.GlobalShadows
        Lighting.FogEnd = original_lighting.FogEnd
    end
end, 3)
toggle(uRight, "Anti-Fling", false, function(on) state.anti_fling = on end, 4)
toggle(uRight, "Under Map (Immortal)", false, function(on)
    state.under_map = on
    if on then
        if under_map_conn then under_map_conn:Disconnect() end
        under_map_conn = RunService.Heartbeat:Connect(function()
            local r = get_root()
            if r then r.CFrame = CFrame.new(r.Position.X, -500, r.Position.Z) end
        end)
    else
        if under_map_conn then under_map_conn:Disconnect(); under_map_conn = nil end
    end
end, 5)

-- ===== CONFIG TAB =====
local cScroll = scroll_col(pages["Config"])
section(cScroll, "Config", 1)
local configBox = make("TextBox", {
    Size=UDim2.new(1,0,0,140), BackgroundColor3=COL.panel, BorderSizePixel=0,
    TextColor3=COL.text, PlaceholderText="config JSON here",
    PlaceholderColor3=COL.textDim, Text="", TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top,
    Font=Enum.Font.Code, TextSize=11, ClearTextOnFocus=false, LayoutOrder=2,
}, cScroll)
corner(configBox, 6)
make("UIPadding", {PaddingLeft=UDim.new(0,8), PaddingRight=UDim.new(0,8),
    PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6)}, configBox)

local function export_config()
    local data = {}
    for k, v in pairs(state) do
        if typeof(v) == "Color3" then
            data[k] = {r=v.R, g=v.G, b=v.B, __color=true}
        elseif k == "saved_spots" then
            local spots = {}
            for _, spot in ipairs(v) do
                table.insert(spots, {name=spot.name, cf=tostring(spot.cf)})
            end
            data[k] = spots
        else
            data[k] = v
        end
    end
    data.__keybinds = {}
    for slot, bind in pairs(keybinds) do
        if typeof(bind) == "EnumItem" then
            data.__keybinds[slot] = {
                type = bind.EnumType == Enum.KeyCode and "key" or "mouse",
                name = bind.Name,
            }
        end
    end
    return HttpService:JSONEncode(data)
end

local function refresh_all_ui()
    for _, t in ipairs(toggle_instances) do
        local text = t.text
        local key
        if text == "Enable ESP" then key = "esp_enabled"
        elseif text == "Box" and t.parent == espLeft then key = "esp_box"
        elseif text == "Name" and t.parent == espLeft then key = "esp_name"
        elseif text == "Distance" then key = "esp_distance"
        elseif text == "Health Bar" then key = "esp_health"
        elseif text == "Tracers" then key = "esp_tracers"
        elseif text == "Skeleton" then key = "esp_skeleton"
        elseif text == "Team color" then key = "esp_team_color"
        elseif text == "Enable FOV override" then key = "fov_enabled"
        elseif text == "Enable object ESP" then key = "object_esp_enabled"
        elseif text == "Object box" then key = "object_box"
        elseif text == "Object name label" then key = "object_name_lbl"
        elseif text == "Enable aimbot" then key = "aimbot_enabled"
        elseif text == "Team check" then key = "aimbot_teamcheck"
        elseif text == "Visible only" and t.parent == aimLeft then key = "aimbot_visible"
        elseif text == "Triggerbot" then key = "triggerbot"
        elseif text == "Instant snap" then key = "aimbot_snap"
        elseif text == "Aim at visible part" then key = "aimbot_smart"
        elseif text == "Enable Silent Aim" then key = "silent_aim"
        elseif text == "Visible only" and t.parent == aimRight then key = "silent_aim_visible"
        elseif text == "Wall Penetration" then key = "wall_penetration"
        elseif text == "Hit Markers" then key = "hit_marker"
        elseif text == "No Recoil" then key = "no_recoil"
        elseif text == "Aim Assist" then key = "aim_assist"
        elseif text == "Enable object aimbot" then key = "object_aimbot_enabled"
        elseif text == "Return to start" then key = "fling_return"
        elseif text == "Enabled" and t.parent == hbLeft then key = "hitbox_enabled"
        elseif text == "X-Ray (Wall Transparency)" then key = "xray_enabled"
        elseif text == "Enemy Chams" then key = "chams_enabled"
        elseif text == "Rainbow Character" then key = "rainbow_enabled"
        elseif text == "Forcefield Aura (Enemies)" then key = "forcefield_enabled"
        elseif text == "Enable Mask" then key = "mask_enabled"
        elseif text == "Infinite Jump" then key = "inf_jump"
        elseif text == "Spinbot" then key = "spinbot"
        elseif text == "Noclip" then key = "noclip"
        elseif text == "CFrame Speed" then key = "cf_speed"
        elseif text == "Float (Q/E)" then key = "float"
        elseif text == "Swim in Air" then key = "swim"
        elseif text == "Enable fly" then key = "fly_enabled"
        elseif text == "Enable vehicle fly" then key = "vehiclefly_enabled"
        elseif text == "Jailbreak fly (unsits)" then key = "jb_fly_enabled"
        elseif text == "Safe Fly (Anti-Kick)" then key = "safe_fly"
        elseif text == "Vehicle Noclip" then key = "vehicle_noclip"
        elseif text == "Anti-AFK" then key = "anti_afk"
        elseif text == "Fullbright" then key = "fullbright"
        elseif text == "Anti-Fling" then key = "anti_fling"
        elseif text == "Under Map (Immortal)" then key = "under_map"
        end
        if key and state[key] ~= nil then t.set_state(state[key]) end
    end
    for _, s in ipairs(slider_instances) do
        local text = s.text
        local val
        if text == "Max range" and s.parent == espLeft then val = state.esp_range
        elseif text == "FOV" and s.parent == espLeft then val = state.fov_value
        elseif text == "Object range" then val = state.object_range
        elseif text == "Red" then val = state.esp_color.R * 255
        elseif text == "Green" then val = state.esp_color.G * 255
        elseif text == "Blue" then val = state.esp_color.B * 255
        elseif text == "FOV (px)" then val = state.aimbot_fov
        elseif text == "Max range" and s.parent == aimLeft then val = state.aimbot_range
        elseif text == "Smoothness" then val = state.aimbot_smooth
        elseif text == "Prediction" then val = state.aimbot_prediction
        elseif text == "Penetration Depth" then val = state.wall_penetration_depth
        elseif text == "Aim Assist Strength" then val = state.aim_assist_strength
        elseif text == "Size" then val = state.hitbox_size
        elseif text == "Transparency" then val = state.hitbox_transparency
        elseif text == "WalkSpeed" then val = state.walkspeed
        elseif text == "Spinbot Speed" then val = state.spinbot_speed
        elseif text == "CFrame Speed Value" then val = state.cf_speed_val
        elseif text == "Fly speed" then val = state.fly_speed
        end
        if val ~= nil then s.set_val(val) end
    end
    if obj_name_box then obj_name_box.Text = state.object_name end
    if obj_aim_name then obj_aim_name.Text = state.object_name end
    update_keybind_label()
end

local function import_config(code)
    local ok, data = pcall(function() return HttpService:JSONDecode(code) end)
    if not ok then return false end
    for k, v in pairs(data) do
        if k == "saved_spots" and type(v) == "table" then
            state.saved_spots = {}
            for _, spot in ipairs(v) do
                local cf = parse_cframe(spot.cf)
                if cf then table.insert(state.saved_spots, {name=spot.name, cf=cf}) end
            end
        elseif k == "__keybinds" and type(v) == "table" then
            for slot, info in pairs(v) do
                if info.type == "mouse" then
                    keybinds[slot] = Enum.UserInputType[info.name]
                else
                    keybinds[slot] = Enum.KeyCode[info.name]
                end
            end
        elseif type(v) == "table" and v.__color then
            state[k] = Color3.new(v.r, v.g, v.b)
        elseif state[k] ~= nil then
            state[k] = v
        end
    end
    refresh_all_ui()
    local cam = Workspace.CurrentCamera
    if cam then
        if state.fov_enabled then cam.FieldOfView = state.fov_value else cam.FieldOfView = orig_fov end
    end
    update_fov_circle()
    rebuild_saved()
    return true
end

button(cScroll, "Export Config", COL.accent, function()
    configBox.Text = export_config()
    if setclipboard then setclipboard(configBox.Text) end
    notify("config copied to clipboard", COL.ok)
end, 3)
button(cScroll, "Import Config", COL.accent, function()
    if import_config(configBox.Text) then
        notify("config imported", COL.ok)
    else
        notify("invalid config", COL.bad)
    end
end, 4)
button(cScroll, "Copy to Clipboard", COL.panelAlt, function()
    if setclipboard then setclipboard(configBox.Text); notify("copied", COL.ok) end
end, 5)

-- ===== INFO TAB =====
local infoScroll = scroll_col(pages["Info"])
section(infoScroll, "Credits", 1)

local card = make("Frame", {
    Size=UDim2.new(1,0,0,120), BackgroundColor3=COL.panelAlt,
    BorderSizePixel=0, LayoutOrder=2,
}, infoScroll)
corner(card, 8)

local avatar = make("ImageLabel", {
    Size=UDim2.new(0,96,0,96), Position=UDim2.new(0,12,0.5,-48),
    BackgroundColor3=COL.panel, BorderSizePixel=0,
    Image="", ScaleType=Enum.ScaleType.Crop,
}, card)
corner(avatar, 48)

make("TextLabel", {
    Size=UDim2.new(1,-120,0,32), Position=UDim2.new(0,120,0,16),
    BackgroundTransparency=1, Text=player.DisplayName,
    TextColor3=COL.text, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold, TextSize=20,
}, card)

make("TextLabel", {
    Size=UDim2.new(1,-120,0,20), Position=UDim2.new(0,120,0,50),
    BackgroundTransparency=1, Text="@" .. player.Name,
    TextColor3=COL.textDim, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.Gotham, TextSize=13,
}, card)

make("TextLabel", {
    Size=UDim2.new(1,-120,0,20), Position=UDim2.new(0,120,0,74),
    BackgroundTransparency=1, Text="Made by @x6jof",
    TextColor3=COL.accent, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold, TextSize=13,
}, card)

task.spawn(function()
    local ok, url = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
    end)
    if ok and url then
        avatar.Image = url
    end
end)

section(infoScroll, "About", 3)
local aboutCard = make("Frame", {
    Size=UDim2.new(1,0,0,60), BackgroundColor3=COL.panelAlt,
    BorderSizePixel=0, LayoutOrder=4,
}, infoScroll)
corner(aboutCard, 8)

make("TextLabel", {
    Size=UDim2.new(1,-24,0,24), Position=UDim2.new(0,12,0,12),
    BackgroundTransparency=1, Text="BSSToolkit",
    TextColor3=COL.accent, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold, TextSize=15,
}, aboutCard)

make("TextLabel", {
    Size=UDim2.new(1,-24,0,18), Position=UDim2.new(0,12,0,36),
    BackgroundTransparency=1, Text="Author: @x6jof",
    TextColor3=COL.text, TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.Gotham, TextSize=12,
}, aboutCard)

-- ===== SETTINGS TAB =====
local settingsScroll = scroll_col(pages["Settings"])
section(settingsScroll, "Panic", 1)

button(settingsScroll, "PANIC — Disable Everything", COL.danger, function()
    state.esp_enabled = false
    state.esp_tracers = false
    state.esp_skeleton = false
    state.aimbot_enabled = false
    state.silent_aim = false
    state.triggerbot = false
    state.aim_assist = false
    state.aim_lock = false
    state.aimbot_smart = false
    state.bullet_tracer = false
    state.no_recoil = false
    state.hitbox_enabled = false
    state.xray_enabled = false
    state.chams_enabled = false
    state.rainbow_enabled = false
    state.forcefield_enabled = false
    state.noclip = false
    state.spinbot = false
    state.fly_enabled = false
    state.cf_speed = false
    state.float = false
    state.swim = false
    state.inf_jump = false
    state.under_map = false
    state.fov_enabled = false
    state.fling_active = false
    state.vehiclefly_enabled = false
    state.jb_fly_enabled = false

    if noclip_conn then pcall(function() noclip_conn:Disconnect() end); noclip_conn = nil end
    if cf_speed_conn then pcall(function() cf_speed_conn:Disconnect() end); cf_speed_conn = nil end
    if float_conn then pcall(function() float_conn:Disconnect() end); float_conn = nil end
    if swim_conn then pcall(function() swim_conn:Disconnect() end); swim_conn = nil end
    if spin_conn then pcall(function() spin_conn:Disconnect() end); spin_conn = nil end
    if spin_vel then pcall(function() spin_vel:Destroy() end); spin_vel = nil end
    if fly_conn then pcall(function() fly_conn:Disconnect() end); fly_conn = nil end
    if fly_velocity then pcall(function() fly_velocity:Destroy() end); fly_velocity = nil end
    if fly_gyro then pcall(function() fly_gyro:Destroy() end); fly_gyro = nil end
    if under_map_conn then pcall(function() under_map_conn:Disconnect() end); under_map_conn = nil end
    if fling_conn then pcall(function() fling_conn:Disconnect() end); fling_conn = nil end
    if _G._bss_fling_weld then pcall(function() _G._bss_fling_weld:Destroy() end); _G._bss_fling_weld = nil end
    if _G._bss_fling_bav1 then pcall(function() _G._bss_fling_bav1:Destroy() end); _G._bss_fling_bav1 = nil end
    if _G._bss_fling_bav2 then pcall(function() _G._bss_fling_bav2:Destroy() end); _G._bss_fling_bav2 = nil end
    if _G._bss_fling_bv then pcall(function() _G._bss_fling_bv:Destroy() end); _G._bss_fling_bv = nil end
    if _G._bss_inf_jump then pcall(function() _G._bss_inf_jump:Disconnect() end); _G._bss_inf_jump = nil end
    if _G._bss_afk then pcall(function() _G._bss_afk:Disconnect() end); _G._bss_afk = nil end
    if rainbow_task then pcall(function() task.cancel(rainbow_task) end); rainbow_task = nil end

    for obj, orig in pairs(xray_originals) do
        if obj and obj.Parent then pcall(function() obj.Transparency = orig end) end
    end
    xray_originals = {}

    for _, hl in pairs(chams_highlights) do
        if hl and hl.Parent then pcall(function() hl:Destroy() end) end
    end
    chams_highlights = {}

    for _, hb in pairs(hitbox_expanded) do
        if hb then pcall(function() hb:Destroy() end) end
    end
    hitbox_expanded = {}

    for part, orig in pairs(rainbow_originals) do
        if part and part.Parent then pcall(function() part.Color = orig end) end
    end
    rainbow_originals = {}

    local cam = Workspace.CurrentCamera
    if cam then cam.FieldOfView = orig_fov end

    pcall(function()
        Lighting.Brightness = original_lighting.Brightness
        Lighting.ClockTime = original_lighting.ClockTime
        Lighting.GlobalShadows = original_lighting.GlobalShadows
        Lighting.FogEnd = original_lighting.FogEnd
    end)

    local char = player.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function() part.CanCollide = true end)
            end
        end
    end

    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.AutoRotate = true
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end

    local root = get_root()
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            for _, child in ipairs(root:GetChildren()) do
                if child:IsA("BodyMover") then child:Destroy() end
            end
        end)
    end

    for _, t in ipairs(toggle_instances) do
        t.set_state(false)
    end

    update_fov_circle()
    notify("PANIC — all features off", COL.ok)
end, 2)

section(settingsScroll, "Accent Color", 3)
local themeSection = make("Frame", {
    Size=UDim2.new(1,0,0,64), BackgroundColor3=COL.panelAlt,
    BorderSizePixel=0, LayoutOrder=4,
}, settingsScroll)
corner(themeSection, 6)

local swatchHolder = make("Frame", {
    Size=UDim2.new(1,-20,0,32), Position=UDim2.new(0,10,0,16),
    BackgroundTransparency=1,
}, themeSection)
make("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder, VerticalAlignment=Enum.VerticalAlignment.Center}, swatchHolder)

local themes = {
    {name="Blue",   accent=Color3.fromRGB(120,180,255)},
    {name="Purple", accent=Color3.fromRGB(180,120,255)},
    {name="Green",  accent=Color3.fromRGB(120,255,160)},
    {name="Red",    accent=Color3.fromRGB(255,120,120)},
    {name="Orange", accent=Color3.fromRGB(255,160,120)},
    {name="Cyan",   accent=Color3.fromRGB(120,255,255)},
    {name="Pink",   accent=Color3.fromRGB(255,120,200)},
}

local function recolor_accent(new_accent)
    local old_accent = COL.accent
    COL.accent = new_accent
    for _, obj in ipairs(gui:GetDescendants()) do
        pcall(function()
            if obj:IsA("UIStroke") and obj.Color == old_accent then
                obj.Color = new_accent
            end
        end)
        pcall(function()
            if obj:IsA("Frame") and obj.BackgroundColor3 == old_accent then
                obj.BackgroundColor3 = new_accent
            end
        end)
        pcall(function()
            if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and obj.TextColor3 == old_accent then
                obj.TextColor3 = new_accent
            end
        end)
    end
end

for i, theme in ipairs(themes) do
    local swatch = make("TextButton", {
        Size=UDim2.new(0, 26, 0, 26),
        BackgroundColor3=theme.accent,
        BorderSizePixel=0,
        Text="",
        AutoButtonColor=false,
        LayoutOrder=i,
    }, swatchHolder)
    corner(swatch, 13)
    local ring = make("UIStroke", {Color=Color3.new(1,1,1), Thickness=2, Transparency=1}, swatch)
    swatch.MouseEnter:Connect(function()
        tween(ring, {Transparency=0.3}, 0.12)
        tween(swatch, {Size=UDim2.new(0, 30, 0, 30)}, 0.12)
    end)
    swatch.MouseLeave:Connect(function()
        tween(ring, {Transparency=1}, 0.12)
        tween(swatch, {Size=UDim2.new(0, 26, 0, 26)}, 0.12)
    end)
    swatch.MouseButton1Click:Connect(function()
        recolor_accent(theme.accent)
        notify("theme: " .. theme.name, COL.ok)
    end)
end

-- ===== UNIFIED HOOK INSTALLATION =====
-- Installed after all functions are defined.
do
    local mt = getrawmetatable(game)
-- ===== HOOK INSTALLATION (lazy, fast) =====
local _hook_installed = false
local _uim_hook_installed = false
local _cached_target = nil
local _orig_index_ref = nil

local function install_game_hook()
    if _hook_installed then return end
    local mt = getrawmetatable(game)
    if not mt then return end

    -- Restore original if a previous script execution hooked it
    if _orig_index_ref then
        pcall(function()
            setreadonly(mt, false)
            mt.__index = _orig_index_ref
            setreadonly(mt, true)
        end)
    end

    _orig_index_ref = mt.__index
    setreadonly(mt, false)
    mt.__index = newcclosure(function(self, key)
        if not checkcaller() then
            if state.silent_aim then
                if key == "Hit" or key == "HitPosition" or key == "Target" then
                    if self == mouse_obj then
                        local t = _cached_target
                        if t and t.Parent then
                            if key == "Hit" then
                                return CFrame.new(t.Position)
                            elseif key == "HitPosition" then
                                return t.Position
                            elseif key == "Target" then
                                return t
                            end
                        end
                    end
                end
            end
            if state.mask_enabled and state.mask_display ~= "" then
                if key == "DisplayName" and self == player then
                    return state.mask_display
                end
            end
        end
        return _orig_index_ref(self, key)
    end)
    setreadonly(mt, true)
    _hook_installed = true
end

local function install_uim_hook()
    if _uim_hook_installed then return end
    local mt = getrawmetatable(UserInputService)
    if not mt then return end
    local orig_newindex = mt.__newindex
    if not orig_newindex then return end
    setreadonly(mt, false)
    mt.__newindex = newcclosure(function(self, key, value)
        if checkcaller() then
            return orig_newindex(self, key, value)
        end
        if self == UserInputService and key == "MouseBehavior" then
            if gui and gui.Parent and gui.Enabled then
                return
            end
        end
        return orig_newindex(self, key, value)
    end)
    setreadonly(mt, true)
    _uim_hook_installed = true
end

install_uim_hook()
-- Block game from locking mouse while GUI is open
do
    local mt = getrawmetatable(UserInputService)
    if mt then
        local orig_newindex = mt.__newindex
        if orig_newindex then
            setreadonly(mt, false)
            mt.__newindex = newcclosure(function(self, key, value)
                if checkcaller() then
                    return orig_newindex(self, key, value)
                end
                if self == UserInputService and key == "MouseBehavior" then
                    if gui and gui.Parent and gui.Enabled then
                        return
                    end
                end
                return orig_newindex(self, key, value)
            end)
            setreadonly(mt, true)
        end
    end
end

-- ===== KEYBIND HANDLER =====
UserInputService.InputBegan:Connect(function(io, gp)
    if keybinds.hide and is_bind_pressed(keybinds.hide, io) then
        gui.Enabled = not gui.Enabled
        if gui.Enabled then
            pcall(function()
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                UserInputService.MouseIconEnabled = true
            end)
        end
        return
    end
    if gp then return end
    if is_bind_pressed(keybinds.aimbot, io) then key_state.aimbot = true end
    if is_bind_pressed(keybinds.aimlock, io) then key_state.aimlock = true end
    if is_bind_pressed(keybinds.fling, io) then key_state.fling = true end
    if is_bind_pressed(keybinds.fly, io) then
        state.fly_enabled = not state.fly_enabled
        if state.fly_enabled then start_fly(false) else stop_fly() end
    end
end)

UserInputService.InputEnded:Connect(function(io)
    if is_bind_pressed(keybinds.aimbot, io) then key_state.aimbot = false end
    if is_bind_pressed(keybinds.aimlock, io) then key_state.aimlock = false end
    if is_bind_pressed(keybinds.fling, io) then key_state.fling = false end
end)

-- ===== MAIN RENDER LOOP =====
local last_fps_time = tick()
local fps_count = 0
main_render_conn = RunService.RenderStepped:Connect(function(dt)
    update_esp()
    if state.object_esp_enabled then update_object_esp() end
    triggerbot_step()

    if state.silent_aim then
        _cached_target = get_aim_target(true)
    else
        _cached_target = nil
    end

    if state.hitbox_enabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then apply_hitbox_to(p) end
        end
    end

    if state.aim_assist and not key_state.aimbot and not state.aim_lock then
        local target = get_aim_target(true)
        if target then
            local sp, onscreen = camera:WorldToViewportPoint(target.Position)
            if onscreen then
                local vp = camera.ViewportSize
                local dx = (sp.X - vp.X/2) * state.aim_assist_strength
                local dy = (sp.Y - vp.Y/2) * state.aim_assist_strength
                mousemoverel(dx, dy)
            end
        end
    end

    if state.no_recoil then
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.AssemblyAngularVelocity = Vector3.zero end
    end

    fps_count = fps_count + 1
    local now = tick()
    if now - last_fps_time >= 1 then
        fpsLbl.Text = "FPS: " .. fps_count
        fps_count = 0
        last_fps_time = now
    end
end)

-- ===== SEARCH =====
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = searchBox.Text:lower()
    for name, page in pairs(pages) do
        if name == "Config" or name == "Info" or name == "Settings" then continue end
        for _, frame in ipairs(page:GetChildren()) do
            if frame:IsA("Frame") then
                local s = frame:FindFirstChildOfClass("ScrollingFrame")
                if s then
                    for _, child in ipairs(s:GetChildren()) do
                        if child:IsA("Frame") then
                            local lbl = child:FindFirstChildOfClass("TextLabel")
                            if lbl then
                                local match = q == "" or lbl.Text:lower():find(q, 1, true)
                                child.Visible = match
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- ===== INIT =====
switch_tab("ESP")
notify("BSSToolkit loaded", COL.accent)
