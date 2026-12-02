local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- ===== LOADING SCREEN =====
local loadingGui = Instance.new("ScreenGui")
loadingGui.Name = "BSSToolkitLoading"
loadingGui.ResetOnSpawn = false
loadingGui.Parent = CoreGui

local loadingFrame = Instance.new("Frame")
loadingFrame.Size = UDim2.new(1, 0, 1, 0)
loadingFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
loadingFrame.BorderSizePixel = 0
loadingFrame.Parent = loadingGui

local loadingTitle = Instance.new("TextLabel")
loadingTitle.Size = UDim2.new(0, 400, 0, 50)
loadingTitle.Position = UDim2.new(0.5, -200, 0.4, -25)
loadingTitle.BackgroundTransparency = 1
loadingTitle.Text = "BSSToolkit"
loadingTitle.TextColor3 = Color3.fromRGB(90, 170, 255)
loadingTitle.TextScaled = true
loadingTitle.Font = Enum.Font.GothamBlack
loadingTitle.Parent = loadingFrame

local loadingSub = Instance.new("TextLabel")
loadingSub.Size = UDim2.new(0, 400, 0, 30)
loadingSub.Position = UDim2.new(0.5, -200, 0.5, -15)
loadingSub.BackgroundTransparency = 1
loadingSub.Text = "Loading..."
loadingSub.TextColor3 = Color3.fromRGB(140, 140, 165)
loadingSub.TextScaled = true
loadingSub.Font = Enum.Font.Gotham
loadingSub.Parent = loadingFrame

local loadingBar = Instance.new("Frame")
loadingBar.Size = UDim2.new(0, 300, 0, 4)
loadingBar.Position = UDim2.new(0.5, -150, 0.55, -2)
loadingBar.BackgroundColor3 = Color3.fromRGB(30, 30, 44)
loadingBar.BorderSizePixel = 0
loadingBar.Parent = loadingFrame

local loadingBarFill = Instance.new("Frame")
loadingBarFill.Size = UDim2.new(0, 0, 1, 0)
loadingBarFill.BackgroundColor3 = Color3.fromRGB(90, 170, 255)
loadingBarFill.BorderSizePixel = 0
loadingBarFill.Parent = loadingBar

task.spawn(function()
    for i = 0, 100, 2 do
        loadingBarFill.Size = UDim2.new(i / 100, 0, 1, 0)
        task.wait(0.01)
    end
end)

-- ===== SERVICES & CONSTANTS =====
local camera = Workspace.CurrentCamera
local orig_fov = camera.FieldOfView

local COL_BG = Color3.fromRGB(14, 14, 20)
local COL_PANEL = Color3.fromRGB(22, 22, 32)
local COL_PANEL_ALT = Color3.fromRGB(30, 30, 44)
local COL_PANEL_HOVER = Color3.fromRGB(42, 42, 60)
local COL_STROKE = Color3.fromRGB(55, 55, 80)
local COL_TEXT = Color3.fromRGB(235, 235, 250)
local COL_TEXT_DIM = Color3.fromRGB(140, 140, 165)
local COL_ACCENT = Color3.fromRGB(90, 170, 255)
local COL_ACCENT_GLOW = Color3.fromRGB(120, 200, 255)
local COL_OK = Color3.fromRGB(120, 220, 160)
local COL_BAD = Color3.fromRGB(255, 120, 130)
local COL_DANGER = Color3.fromRGB(220, 70, 90)
local COL_DANGER_HOVER = Color3.fromRGB(255, 90, 110)

local top_conns = {}
local hit_sound_conns = {}

local function track(c)
    table.insert(top_conns, c)
    return c
end

local function tween(inst, props, time, style, dir)
    local ti = TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    local t = TweenService:Create(inst, ti, props)
    t:Play()
    return t
end

local function lighten(c, amt)
    amt = amt or 25
    return Color3.fromRGB(
        math.min(255, c.R * 255 + amt),
        math.min(255, c.G * 255 + amt),
        math.min(255, c.B * 255 + amt)
    )
end

-- ===== STATE =====
local state = {
    esp_enabled = false, esp_box = true, esp_name = true, esp_distance = true, esp_tracers = false, esp_skeleton = false, esp_color = Color3.fromRGB(255, 80, 80), esp_team_color = false, esp_range = 500,
    fov_enabled = false, fov_value = 70, saved_spots = {}, aimbot_enabled = false, aimbot_fov = 150, aimbot_smooth = 0.35, aimbot_part = "Head", aimbot_teamcheck = true, aimbot_range = 500, aimbot_prediction = 0.05, aimbot_snap = false,
    silent_aim = false, silent_aim_visible = true, wall_penetration = false, wall_penetration_depth = 3,
    triggerbot = false, hit_sound = false, fling_return = true, use_walkfling = false, hitbox_enabled = false, hitbox_part = "HumanoidRootPart", hitbox_look = "Box", hitbox_size = 6, hitbox_transparency = 0.5,
    object_name = "", object_esp_enabled = false, object_aimbot_enabled = false, object_box = true, object_name_lbl = true, object_range = 500, fly_enabled = false, fly_speed = 60, fly_mode = "Velocity",
    vehiclefly_enabled = false, vehicle_noclip = false, jb_fly_enabled = false, spinbot = false, spinbot_speed = 50, mask_enabled = false, mask_display = "", noclip = false, cf_speed = false, cf_speed_val = 50,
    anti_afk = false, fullbright = false, click_tp = false, anti_fling = false, float = false, swim = false, under_map = false, auto_farm = false, safe_fly = false, mm2_auto_shoot = false, mm2_auto_grab = false, grabbing_gun = false,
    rapid_fire = false, rapid_fire_delay = 0.1,
    xray_enabled = false, chams_enabled = false, rainbow_enabled = false, forcefield_enabled = false,
    aim_lock = false, aim_lock_key = Enum.KeyCode.Q,
    bullet_tracer = false, bullet_tracer_color = Color3.fromRGB(255, 200, 50),
    hit_marker = false,
    no_recoil = false,
    aim_assist = false, aim_assist_strength = 0.3,
}

local keybinds = {
    aimbot = {input = Enum.UserInputType.Keyboard, key = Enum.KeyCode.E},
    fling = {input = Enum.UserInputType.Keyboard, key = Enum.KeyCode.F},
    hide = {input = Enum.UserInputType.Keyboard, key = Enum.KeyCode.RightShift},
    fly = {input = Enum.UserInputType.Keyboard, key = Enum.KeyCode.G},
    aimlock = {input = Enum.UserInputType.Keyboard, key = Enum.KeyCode.Q},
}

local key_state = {aimbot = false, fling = false, fly = false, aimlock = false}
local fling_active = false
local fling_target = nil
local fling_return_cf = nil
local fling_conn = nil
local fly_conn = nil
local fly_velocity = nil
local fly_gyro = nil
local hitbox_expanded = {}
local obj_esp_objs = {}
local troll_conn = nil
local spin_vel = nil
local noclip_conn = nil
local cf_speed_conn = nil
local anti_afk_conn = nil
local anti_fling_conn = nil
local float_conn = nil
local swim_conn = nil
local vehicle_noclip_conn = nil
local under_map_conn = nil
local auto_farm_conn = nil
local rapid_fire_task = nil
local main_render_conn = nil
local loop_tp_conn = nil
local xray_originals = {}
local chams_highlights = {}
local rainbow_task = nil
local rainbow_originals = {}
local tracer_objs = {}
local hitmarker_objs = {}
local last_hit_time = 0

local orig_lighting = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd,
}

local is_mm2 = game.PlaceId == 142823291

-- Cleanup old instances
local old = CoreGui:FindFirstChild("BSSToolkit")
if old then old:Destroy() end
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj.Name == "BSS_Hitbox" and obj:IsA("BasePart") then
        obj:Destroy()
    end
end

-- Cleanup globals
if _G._bss_fling_conn then _G._bss_fling_conn:Disconnect(); _G._bss_fling_conn = nil end
if _G._bss_fling_weld then pcall(function() _G._bss_fling_weld:Destroy() end); _G._bss_fling_weld = nil end
if _G._bss_fling_bav then pcall(function() _G._bss_fling_bav:Destroy() end); _G._bss_fling_bav = nil end
if _G._bss_inf_jump then _G._bss_inf_jump:Disconnect(); _G._bss_inf_jump = nil end
if _G._bss_fly_conn then _G._bss_fly_conn:Disconnect(); _G._bss_fly_conn = nil end
if _G._bss_fly_vel then pcall(function() _G._bss_fly_vel:Destroy() end); _G._bss_fly_vel = nil end
if _G._bss_fly_gyro then pcall(function() _G._bss_fly_gyro:Destroy() end); _G._bss_fly_gyro = nil end
if _G._bss_aim_debug_lbl then pcall(function() _G._bss_aim_debug_lbl:Destroy() end); _G._bss_aim_debug_lbl = nil end

-- ===== HELPER FUNCTIONS =====
local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(inst, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 6)}, inst)
    return inst
end

local function stroke(inst, color, thickness, transparency)
    make("UIStroke", {Color = color or COL_STROKE, Thickness = thickness or 1, Transparency = transparency or 0}, inst)
    return inst
end

local function get_root(p)
    p = p or player
    local char = p.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function parse_cframe(text)
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    local inner = text:match("CFrame%.new%s*%((.*)%)%s*$") or text
    local nums = {}
    for n in inner:gmatch("-?%d+%.?%d*[eE]?[-+]?%d*") do
        local v = tonumber(n)
        if v then table.insert(nums, v) end
    end
    if #nums == 3 then return CFrame.new(nums[1], nums[2], nums[3]) end
    if #nums == 12 then return CFrame.new(table.unpack(nums)) end
    return nil
end

local function same_team(a, b)
    if not a.Team or not b.Team then return false end
    return a.Team == b.Team
end

local function player_in_game(p)
    local char = p.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return false end
    if hum.Health <= 0 then return false end
    return true
end

local function play_hit_sound()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://88129661374739"
    s.Volume = 0.6
    s.Parent = camera
    s:Play()
    task.delay(1, function() s:Destroy() end)
end

local function monitor_health(p)
    if p == player then return end
    if hit_sound_conns[p] then hit_sound_conns[p]:Disconnect() end
    local function bind_char(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then
            hit_sound_conns[p] = hum.HealthChanged:Connect(function(newHealth)
                if state.hit_sound and newHealth < hum.MaxHealth then
                    play_hit_sound()
                    if state.hit_marker then show_hitmarker() end
                end
            end)
        end
    end
    if p.Character then bind_char(p.Character) end
    track(p.CharacterAdded:Connect(bind_char))
end

track(Players.PlayerAdded:Connect(monitor_health))
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then monitor_health(p) end
end

-- ===== SILENT AIM =====
local function cast_ray(origin, direction, range)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {player.Character}
    params.IgnoreWater = true
    local result = workspace:Raycast(origin, direction * range, params)
    return result
end

local function can_penetrate(origin, target_pos, depth)
    if not state.wall_penetration then return true end
    local direction = (target_pos - origin).Unit
    local distance = (target_pos - origin).Magnitude
    local ray = cast_ray(origin, direction, distance)
    if not ray then return true end
    local hit_part = ray.Instance
    if not hit_part then return true end
    if hit_part:IsA("BasePart") and not hit_part.CanCollide then return true end
    local pen_count = 0
    local current_origin = origin
    for i = 1, depth do
        local result = workspace:Raycast(current_origin, direction * 100, RaycastParams.new())
        if result then
            pen_count = pen_count + 1
            current_origin = result.Position + direction * 0.1
        else
            break
        end
    end
    return pen_count <= depth
end

local function get_silent_aim_target()
    if not state.silent_aim then return nil end
    local cam = camera
    local origin = cam.CFrame.Position
    local direction = cam.CFrame.LookVector
    local best_target, best_angle = nil, state.aimbot_fov
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and not (state.aimbot_teamcheck and same_team(player, p)) and player_in_game(p) then
            local char = p.Character
            if char then
                local part = char:FindFirstChild(state.aimbot_part)
                if part then
                    local pos = part.Position
                    local dist = (pos - origin).Magnitude
                    if dist <= state.aimbot_range then
                        local to_target = (pos - origin).Unit
                        local angle = math.deg(math.acos(math.clamp(direction:Dot(to_target), -1, 1)))
                        if angle < best_angle then
                            if can_penetrate(origin, pos, state.wall_penetration_depth) then
                                best_angle = angle
                                best_target = part
                            end
                        end
                    end
                end
            end
        end
    end
    return best_target
end

-- ===== BULLET TRACERS =====
local function show_tracer(start_pos, end_pos)
    if not state.bullet_tracer then return end
    local tracer = Instance.new("Part")
    tracer.Name = "BSS_Tracer"
    tracer.Size = Vector3.new(0.1, 0.1, (start_pos - end_pos).Magnitude)
    tracer.CFrame = CFrame.new(start_pos, end_pos) * CFrame.new(0, 0, -(start_pos - end_pos).Magnitude / 2)
    tracer.Anchored = true
    tracer.CanCollide = false
    tracer.Transparency = 0.3
    tracer.Color = state.bullet_tracer_color
    tracer.Material = Enum.Material.Neon
    tracer.Parent = workspace
    
    task.delay(0.1, function()
        tracer:Destroy()
    end)
end

-- ===== HITMARKERS =====
local function show_hitmarker()
    if not state.hit_marker then return end
    local marker = Instance.new("Frame")
    marker.Size = UDim2.new(0, 20, 0, 20)
    marker.Position = UDim2.new(0.5, -10, 0.5, -10)
    marker.BackgroundTransparency = 1
    marker.ZIndex = 999
    marker.Parent = gui
    
    for i = 1, 4 do
        local line = Instance.new("Frame")
        line.Size = UDim2.new(0, 8, 0, 2)
        line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        line.BorderSizePixel = 0
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Rotation = 45 + (i - 1) * 90
        line.Position = UDim2.new(0.5, 0, 0.5, 0)
        line.Parent = marker
    end
    
    task.delay(0.15, function()
        marker:Destroy()
    end)
end

-- ===== NO RECOIL =====
local function apply_no_recoil()
    if not state.no_recoil then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

-- ===== FULL CLEANUP =====
local function full_cleanup()
    pcall(function() RunService:UnbindFromRenderStep("BSSToolkitAim") end)
    if main_render_conn then main_render_conn:Disconnect(); main_render_conn = nil end
    if fling_conn then fling_conn:Disconnect(); fling_conn = nil end
    if fly_conn then fly_conn:Disconnect(); fly_conn = nil end
    if troll_conn then troll_conn:Disconnect(); troll_conn = nil end
    if noclip_conn then noclip_conn:Disconnect(); noclip_conn = nil end
    if cf_speed_conn then cf_speed_conn:Disconnect(); cf_speed_conn = nil end
    if anti_afk_conn then anti_afk_conn:Disconnect(); anti_afk_conn = nil end
    if anti_fling_conn then anti_fling_conn:Disconnect(); anti_fling_conn = nil end
    if float_conn then float_conn:Disconnect(); float_conn = nil end
    if swim_conn then swim_conn:Disconnect(); swim_conn = nil end
    if vehicle_noclip_conn then vehicle_noclip_conn:Disconnect(); vehicle_noclip_conn = nil end
    if under_map_conn then under_map_conn:Disconnect(); under_map_conn = nil end
    if auto_farm_conn then pcall(function() task.cancel(auto_farm_conn) end); auto_farm_conn = nil end
    if rapid_fire_task then pcall(function() task.cancel(rapid_fire_task) end); rapid_fire_task = nil end
    if loop_tp_conn then loop_tp_conn:Disconnect(); loop_tp_conn = nil end
    if rainbow_task then pcall(function() task.cancel(rainbow_task) end); rainbow_task = nil end
    for obj, orig in pairs(xray_originals) do
        if obj and obj.Parent then obj.Transparency = orig end
    end
    xray_originals = {}
    for p, hl in pairs(chams_highlights) do
        if hl and hl.Parent then pcall(function() hl:Destroy() end) end
    end
    chams_highlights = {}
    for part, orig in pairs(rainbow_originals) do
        if part and part.Parent then part.Color = orig end
    end
    rainbow_originals = {}
    for _, conn in pairs(hit_sound_conns) do conn:Disconnect() end
    hit_sound_conns = {}
    if spin_vel then spin_vel:Destroy(); spin_vel = nil end
    if fly_velocity then fly_velocity:Destroy(); fly_velocity = nil end
    if fly_gyro then fly_gyro:Destroy(); fly_gyro = nil end
    if _G._bss_fling_weld then pcall(function() _G._bss_fling_weld:Destroy() end); _G._bss_fling_weld = nil end
    if _G._bss_inf_jump then _G._bss_inf_jump:Disconnect(); _G._bss_inf_jump = nil end
    camera.FieldOfView = orig_fov
    Lighting.Brightness = orig_lighting.Brightness
    Lighting.ClockTime = orig_lighting.ClockTime
    Lighting.GlobalShadows = orig_lighting.GlobalShadows
    Lighting.FogEnd = orig_lighting.FogEnd
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.AutoRotate = true
        hum.PlatformStand = false
        hum.WalkSpeed = 16
    end
    local root = get_root()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        local bv = root:FindFirstChild("FloatBV")
        if bv then bv:Destroy() end
    end
    for _, hb in pairs(hitbox_expanded) do if hb then hb:Destroy() end end
    hitbox_expanded = {}
    for _, o in pairs(esp_objects or {}) do if o and o.root then o.root:Destroy() end end
    for _, o in pairs(obj_esp_objs) do if o.frame then o.frame:Destroy() end end
    obj_esp_objs = {}
    if _G._bss_aim_debug_lbl then pcall(function() _G._bss_aim_debug_lbl:Destroy() end); _G._bss_aim_debug_lbl = nil end
    for _, c in ipairs(top_conns) do pcall(function() c:Disconnect() end) end
    top_conns = {}
    key_state.aimbot = false
    key_state.fling = false
    key_state.fly = false
    key_state.aimlock = false
    fling_active = false
end

-- ===== GUI SETUP =====
local gui = make("ScreenGui", {Name = "BSSToolkit", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true}, CoreGui)
local shadow = make("Frame", {Size = UDim2.new(0, 660, 0, 560), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 3, 0.5, 5), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0}, gui)
corner(shadow, 12)
local main = make("Frame", {Size = UDim2.new(0, 660, 0, 560), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = COL_BG, BorderSizePixel = 0, Active = false, ClipsDescendants = true}, gui)
corner(main, 10)
stroke(main, COL_STROKE, 1.5)
local main_scale = make("UIScale", {Scale = 0.85}, main)
tween(main_scale, {Scale = 1}, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local titleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = COL_PANEL, BorderSizePixel = 0}, main)
corner(titleBar, 10)
make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = COL_ACCENT, BorderSizePixel = 0, BackgroundTransparency = 0.4}, titleBar)
local titleText = make("TextLabel", {Size = UDim2.new(1, -140, 1, 0), Position = UDim2.new(0, 16, 0, 0), BackgroundTransparency = 1, Text = "BSSToolkit Enhanced", TextColor3 = COL_TEXT, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 15}, titleBar)
make("UIStroke", {Color = COL_ACCENT, Thickness = 1, Transparency = 0.7}, titleText)
local keybindLabel = make("TextLabel", {Size = UDim2.new(0, 130, 1, 0), Position = UDim2.new(1, -170, 0, 0), BackgroundTransparency = 1, Text = "", TextColor3 = COL_TEXT_DIM, TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.Code, TextSize = 10}, titleBar)

local closeBtn = make("TextButton", {Size = UDim2.new(0, 28, 0, 22), Position = UDim2.new(1, -36, 0, 8), BackgroundColor3 = COL_DANGER, BorderSizePixel = 0, Text = "x", TextColor3 = Color3.fromRGB(255, 220, 220), Font = Enum.Font.GothamBold, TextSize = 13}, titleBar)
corner(closeBtn, 5)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, {BackgroundColor3 = COL_DANGER_HOVER}, 0.12) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, {BackgroundColor3 = COL_DANGER}, 0.12) end)
closeBtn.MouseButton1Click:Connect(function()
    tween(main_scale, {Scale = 0.85}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    tween(shadow, {BackgroundTransparency = 1}, 0.15)
    task.delay(0.15, function()
        full_cleanup()
        gui:Destroy()
        loadingGui:Destroy()
    end)
end)

-- Dragging
local dragging = false
local drag_start = nil
local drag_start_pos = nil
titleBar.InputBegan:Connect(function(io)
    if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        drag_start = io.Position
        drag_start_pos = main.Position
        io:CaptureFocus()
    end
end)
track(UserInputService.InputChanged:Connect(function(io)
    if not dragging then return end
    if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then
        local delta = io.Position - drag_start
        local newPos = UDim2.new(drag_start_pos.X.Scale, drag_start_pos.X.Offset + delta.X, drag_start_pos.Y.Scale, drag_start_pos.Y.Offset + delta.Y)
        main.Position = newPos
        shadow.Position = UDim2.new(newPos.X.Scale, newPos.X.Offset + 3, newPos.Y.Scale, newPos.Y.Offset + 5)
    end
end))
track(UserInputService.InputEnded:Connect(function(io)
    if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))

-- Tabs
local tabs = {"ESP", "Teleport", "Aimbot", "Fling", "Hitbox", "Exploits", "Fun", "Utility"}
if is_mm2 then table.insert(tabs, "MM2") end
local tabBar = make("Frame", {Size = UDim2.new(1, -20, 0, 34), Position = UDim2.new(0, 10, 0, 38), BackgroundColor3 = COL_BG, BorderSizePixel = 0}, main)
make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}, tabBar)
local tabButtons = {}
local tabPages = {}
for i, name in ipairs(tabs) do
    local btn = make("TextButton", {Size = UDim2.new(1 / #tabs, -4, 1, -6), Position = UDim2.new(0, 0, 0, 3), BackgroundColor3 = COL_PANEL_ALT, BorderSizePixel = 0, Text = name, TextColor3 = COL_TEXT_DIM, Font = Enum.Font.GothamBold, TextSize = 11, LayoutOrder = i, AutoButtonColor = false}, tabBar)
    corner(btn, 6)
    tabButtons[name] = btn
    local page = make("Frame", {Size = UDim2.new(1, -24, 1, -96), Position = UDim2.new(0, 12, 0, 82), BackgroundTransparency = 1, Visible = false}, main)
    tabPages[name] = page
    btn.MouseEnter:Connect(function()
        if not page.Visible then tween(btn, {BackgroundColor3 = COL_PANEL_HOVER}, 0.12) end
    end)
    btn.MouseLeave:Connect(function()
        if not page.Visible then tween(btn, {BackgroundColor3 = COL_PANEL_ALT}, 0.12) end
    end)
end
local function switch_tab(name)
    for n, btn in pairs(tabButtons) do
        local active = (n == name)
        tween(btn, {BackgroundColor3 = active and COL_ACCENT or COL_PANEL_ALT}, 0.18)
        tween(btn, {TextColor3 = active and Color3.fromRGB(255, 255, 255) or COL_TEXT_DIM}, 0.18)
        tabPages[n].Visible = active
    end
end
for n, btn in pairs(tabButtons) do btn.MouseButton1Click:Connect(function() switch_tab(n) end) end
switch_tab("ESP")

-- ===== UI HELPER FUNCTIONS =====
local function section(parent, text, order)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order or 0}, parent)
    local bar = make("Frame", {Size = UDim2.new(0, 3, 0, 14), Position = UDim2.new(0, 0, 0.5, -7), BackgroundColor3 = COL_ACCENT, BorderSizePixel = 0}, row)
    corner(bar, 2)
    make("TextLabel", {Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = text, TextColor3 = COL_TEXT, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextSize = 12}, row)
    return row
end

-- Track toggle instances for config refresh
local toggle_instances = {}

local function toggle(parent, text, initial, callback, order)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = COL_PANEL_ALT, BorderSizePixel = 0, LayoutOrder = order or 0}, parent)
    corner(row, 6)
    make("TextLabel", {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = text, TextColor3 = COL_TEXT, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 12}, row)
    local track_ui = make("Frame", {Size = UDim2.new(0, 36, 0, 18), Position = UDim2.new(1, -46, 0.5, -9), BackgroundColor3 = initial and COL_ACCENT or COL_PANEL, BorderSizePixel = 0}, row)
    corner(track_ui, 9)
    stroke(track_ui, COL_STROKE, 1)
    local knob = make("Frame", {Size = UDim2.new(0, 14, 0, 14), Position = initial and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = COL_TEXT, BorderSizePixel = 0}, track_ui)
    corner(knob, 7)
    local state_on = initial
    local hit = make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, row)
    hit.MouseEnter:Connect(function() tween(row, {BackgroundColor3 = COL_PANEL_HOVER}, 0.12) end)
    hit.MouseLeave:Connect(function() tween(row, {BackgroundColor3 = COL_PANEL_ALT}, 0.12) end)
    hit.MouseButton1Click:Connect(function()
        state_on = not state_on
        tween(track_ui, {BackgroundColor3 = state_on and COL_ACCENT or COL_PANEL}, 0.2)
        tween(knob, {Position = state_on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}, 0.2, Enum.EasingStyle.Quad)
        callback(state_on)
    end)
    -- Store reference for config refresh
    table.insert(toggle_instances, {
        text = text, parent = parent, track = track_ui, knob = knob,
        get_state = function() return state_on end,
        set_state = function(v)
            state_on = v
            track_ui.BackgroundColor3 = v and COL_ACCENT or COL_PANEL
            knob.Position = v and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        end
    })
    return row
end

-- Track slider instances for config refresh
local slider_instances = {}

local function slider(parent, text, minv, maxv, initial, callback, order)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = COL_PANEL_ALT, BorderSizePixel = 0, LayoutOrder = order or 0}, parent)
    corner(row, 6)
    local label = make("TextLabel", {Size = UDim2.new(1, -20, 0, 18), Position = UDim2.new(0, 12, 0, 5), BackgroundTransparency = 1, Text = text .. "  (" .. string.format("%.2f", initial) .. ")", TextColor3 = COL_TEXT, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 12}, row)
    local track_ui = make("Frame", {Size = UDim2.new(1, -24, 0, 4), Position = UDim2.new(0, 12, 0, 32), BackgroundColor3 = COL_PANEL, BorderSizePixel = 0}, row)
    corner(track_ui, 2)
    local fill = make("Frame", {Size = UDim2.new((initial - minv) / (maxv - minv), 0, 1, 0), BackgroundColor3 = COL_ACCENT, BorderSizePixel = 0}, track_ui)
    corner(fill, 2)
    local thumb = make("Frame", {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new((initial - minv) / (maxv - minv), -7, 0.5, -7), BackgroundColor3 = COL_TEXT, BorderSizePixel = 0}, track_ui)
    corner(thumb, 7)
    local thumb_stroke = make("UIStroke", {Color = COL_ACCENT, Thickness = 1.5, Transparency = 0.5}, thumb)
    local grabbing = false
    local current_val = initial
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
            tween(thumb_stroke, {Transparency = 0}, 0.12)
            tween(thumb, {Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(thumb.Position.X.Scale, -8, 0.5, -8)}, 0.12)
            io:CaptureFocus()
        end
    end)
    track(UserInputService.InputChanged:Connect(function(io)
        if grabbing and io.UserInputType == Enum.UserInputType.MouseMovement then
            set_from_x(io.Position.X)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then
            grabbing = false
            tween(thumb_stroke, {Transparency = 0.5}, 0.12)
            tween(thumb, {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(thumb.Position.X.Scale, -7, 0.5, -7)}, 0.12)
        end
    end))
    -- Store reference for config refresh
    table.insert(slider_instances, {
        text = text, parent = parent, fill = fill, thumb = thumb, label = label,
        minv = minv, maxv = maxv,
        set_val = function(val)
            current_val = val
            local rel = (val - minv) / (maxv - minv)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            thumb.Position = UDim2.new(rel, -7, 0.5, -7)
            label.Text = text .. "  (" .. string.format("%.2f", val) .. ")"
        end
    })
    return row
end

local function button(parent, text, color, callback, order)
    local base = color or COL_PANEL_ALT
    local hover = lighten(base, 22)
    local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = base, BorderSizePixel = 0, Text = text, TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 12, LayoutOrder = order or 0, AutoButtonColor = false}, parent)
    corner(b, 6)
    b.MouseEnter:Connect(function() tween(b, {BackgroundColor3 = hover}, 0.12) end)
    b.MouseLeave:Connect(function() tween(b, {BackgroundColor3 = base}, 0.12) end)
    b.MouseButton1Click:Connect(function()
        tween(b, {BackgroundColor3 = lighten(base, 45)}, 0.05)
        task.delay(0.08, function() tween(b, {BackgroundColor3 = hover}, 0.12) end)
        callback()
    end)
    return b
end

local function textbox(parent, placeholder, order, initial)
    local t = make("TextBox", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = COL_PANEL, BorderSizePixel = 0, TextColor3 = COL_TEXT, PlaceholderText = placeholder, PlaceholderColor3 = COL_TEXT_DIM, Text = initial or "", Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, LayoutOrder = order or 0}, parent)
    corner(t, 6)
    local s = make("UIStroke", {Color = COL_STROKE, Thickness = 1, Transparency = 0.3}, t)
    t.Focused:Connect(function() tween(s, {Color = COL_ACCENT, Transparency = 0}, 0.15) end)
    t.FocusLost:Connect(function() tween(s, {Color = COL_STROKE, Transparency = 0.3}, 0.15) end)
    return t
end

local function scroll_col(parent)
    local s = make("ScrollingFrame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarImageColor3 = COL_ACCENT}, parent)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, s)
    return s
end

local function split_two(parent)
    local left = make("Frame", {Size = UDim2.new(0.5, -6, 1, 0), BackgroundTransparency = 1}, parent)
    local ls = scroll_col(left)
    local right = make("Frame", {Size = UDim2.new(0.5, -6, 1, 0), Position = UDim2.new(0.5, 6, 0, 0), BackgroundTransparency = 1}, parent)
    local rs = scroll_col(right)
    return ls, rs
end

-- Draw holder
local draw_holder = make("Frame", {Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1, Active = false, ClipsDescendants = false}, gui)
local fovCircle = make("Frame", {Size = UDim2.new(0, state.aimbot_fov * 2, 0, state.aimbot_fov * 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 5}, draw_holder)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, fovCircle)
make("UIStroke", {Color = COL_ACCENT, Thickness = 1.5, Transparency = 0.35}, fovCircle)

local function update_fov_circle()
    local d = state.aimbot_fov * 2
    fovCircle.Size = UDim2.new(0, d, 0, d)
    fovCircle.Visible = state.aimbot_enabled or state.object_aimbot_enabled or state.silent_aim
end
update_fov_circle()

-- ===== ESP =====
local esp_objects = {}
local function make_esp_for(p)
    local frame = make("Frame", {BackgroundTransparency = 1, Visible = false}, draw_holder)
    local box = make("Frame", {BackgroundTransparency = 1, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5)}, frame)
    local box_stroke = make("UIStroke", {Color = state.esp_color, Thickness = 1}, box)
    local nameLbl = make("TextLabel", {BackgroundTransparency = 1, TextColor3 = state.esp_color, Font = Enum.Font.GothamBold, TextSize = 12, TextStrokeTransparency = 0.4, AnchorPoint = Vector2.new(0.5, 0.5)}, frame)
    local distLbl = make("TextLabel", {BackgroundTransparency = 1, TextColor3 = state.esp_color, Font = Enum.Font.Gotham, TextSize = 11, TextStrokeTransparency = 0.4, AnchorPoint = Vector2.new(0.5, 0.5)}, frame)
    local tracer = make("Frame", {BackgroundColor3 = state.esp_color, BorderSizePixel = 0, Visible = false, AnchorPoint = Vector2.new(0, 0.5)}, frame)
    local skel = {}
    for i = 1, 16 do
        skel[i] = make("Frame", {BackgroundColor3 = Color3.fromRGB(200, 200, 210), BorderSizePixel = 0, Visible = false, AnchorPoint = Vector2.new(0, 0.5)}, frame)
    end
    esp_objects[p] = {root = frame, box = box, box_stroke = box_stroke, name = nameLbl, dist = distLbl, tracer = tracer, skel = skel}
end

local function remove_esp_for(p)
    local o = esp_objects[p]
    if o and o.root then o.root:Destroy() end
    esp_objects[p] = nil
end

local function char_bounds(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local cam = Workspace.CurrentCamera
    local sp, onscreen = cam:WorldToViewportPoint(hrp.Position)
    if not onscreen or sp.Z <= 0 then return nil end
    local dist = (cam.CFrame.Position - hrp.Position).Magnitude
    local h = 1200 / math.max(dist, 1)
    local w = h * 0.6
    return Vector2.new(sp.X, sp.Y), w, h, dist
end

local SKEL_R6 = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}
local SKEL_R15 = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"}, {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"}, {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"}, {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}

local function draw_skeleton(o, char)
    local pairs_list = char:FindFirstChild("UpperTorso") and SKEL_R15 or SKEL_R6
    local idx = 0
    for _, pair in ipairs(pairs_list) do
        local a = char:FindFirstChild(pair[1])
        local b = char:FindFirstChild(pair[2])
        if a and b then
            local cam = Workspace.CurrentCamera
            local sp_a, on_a = cam:WorldToViewportPoint(a.Position)
            local sp_b, on_b = cam:WorldToViewportPoint(b.Position)
            if on_a and on_b then
                idx = idx + 1
                local line = o.skel[idx]
                if line then
                    local pa = Vector2.new(sp_a.X, sp_a.Y)
                    local pb = Vector2.new(sp_b.X, sp_b.Y)
                    local delta = pb - pa
                    local length = delta.Magnitude
                    line.Visible = true
                    line.Size = UDim2.new(0, length, 0, 1)
                    line.Position = UDim2.new(0, pa.X, 0, pa.Y)
                    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                end
            end
        end
    end
    for i = idx + 1, #o.skel do o.skel[i].Visible = false end
end

local function update_esp()
    for p, _ in pairs(esp_objects) do
        if not p.Parent or not p.Character then remove_esp_for(p) end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            if not esp_objects[p] then make_esp_for(p) end
            local o = esp_objects[p]
            local char = p.Character
            local use_color = state.esp_color
            if state.esp_team_color and p.Team then
                use_color = p.Team.TeamColor.Color
            end
            o.box_stroke.Color = use_color
            o.name.TextColor3 = use_color
            o.dist.TextColor3 = use_color
            o.tracer.BackgroundColor3 = use_color
            if state.esp_enabled and char and player_in_game(p) then
                local pos, w, h, dist = char_bounds(char)
                if pos and dist and dist <= state.esp_range then
                    o.root.Visible = true
                    if state.esp_box then
                        o.box.Visible = true
                        o.box.Size = UDim2.new(0, w, 0, h)
                        o.box.Position = UDim2.new(0, pos.X, 0, pos.Y)
                    else o.box.Visible = false end
                    if state.esp_name then
                        o.name.Visible = true
                        o.name.Text = p.Name
                        o.name.Size = UDim2.new(0, 200, 0, 14)
                        o.name.Position = UDim2.new(0, pos.X, 0, pos.Y - h/2 - 10)
                    else o.name.Visible = false end
                    if state.esp_distance then
                        o.dist.Visible = true
                        o.dist.Text = string.format("%d studs", dist)
                        o.dist.Size = UDim2.new(0, 200, 0, 12)
                        o.dist.Position = UDim2.new(0, pos.X, 0, pos.Y + h/2 + 10)
                    else o.dist.Visible = false end
                    if state.esp_tracers then
                        o.tracer.Visible = true
                        local vp = camera.ViewportSize
                        local startV = Vector2.new(vp.X/2, vp.Y)
                        local endV = Vector2.new(pos.X, pos.Y + h/2)
                        local delta = endV - startV
                        local length = delta.Magnitude
                        o.tracer.Size = UDim2.new(0, length, 0, 1)
                        o.tracer.Position = UDim2.new(0, startV.X, 0, startV.Y)
                        o.tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                    else o.tracer.Visible = false end
                    if state.esp_skeleton then
                        draw_skeleton(o, char)
                    else
                        for _, line in ipairs(o.skel) do line.Visible = false end
                    end
                else
                    o.root.Visible = false
                end
            else
                o.root.Visible = false
            end
        end
    end
end

-- Object ESP
local function update_object_esp()
    for _, o in pairs(obj_esp_objs) do
        if o.frame then o.frame:Destroy() end
    end
    obj_esp_objs = {}
    
    if not state.object_esp_enabled or state.object_name == "" then return end
    
    local cam = camera
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == state.object_name and obj:IsA("BasePart") then
            local dist = (cam.CFrame.Position - obj.Position).Magnitude
            if dist <= state.object_range then
                local sp, onscreen = cam:WorldToViewportPoint(obj.Position)
                if onscreen and sp.Z > 0 then
                    local frame = make("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, sp.X, 0, sp.Y)}, draw_holder)
                    if state.object_box then
                        local box = make("Frame", {Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(-0.5, 0, -0.5, 0), BackgroundTransparency = 1}, frame)
                        make("UIStroke", {Color = COL_ACCENT, Thickness = 1}, box)
                    end
                    if state.object_name_lbl then
                        make("TextLabel", {Size = UDim2.new(0, 200, 0, 14), Position = UDim2.new(-0.5, 0, 0.5, 5), BackgroundTransparency = 1, Text = obj.Name, TextColor3 = COL_ACCENT, Font = Enum.Font.GothamBold, TextSize = 11}, frame)
                    end
                    obj_esp_objs[obj] = {frame = frame}
                end
            end
        end
    end
end

local function clear_object_esp()
    for _, o in pairs(obj_esp_objs) do
        if o.frame then o.frame:Destroy() end
    end
    obj_esp_objs = {}
end

-- ===== BUILD UI =====
local espLeft, espRight = split_two(tabPages["ESP"])
section(espLeft, "Player ESP", 1)
toggle(espLeft, "Enable ESP", false, function(on) state.esp_enabled = on end, 2)
toggle(espLeft, "Box", true, function(on) state.esp_box = on end, 3)
toggle(espLeft, "Name", true, function(on) state.esp_name = on end, 4)
toggle(espLeft, "Distance", true, function(on) state.esp_distance = on end, 5)
toggle(espLeft, "Tracers", false, function(on) state.esp_tracers = on end, 6)
toggle(espLeft, "Skeleton", false, function(on) state.esp_skeleton = on end, 7)
slider(espLeft, "Max range", 50, 2000, 500, function(v) state.esp_range = v end, 8)
toggle(espLeft, "Team color", false, function(on) state.esp_team_color = on end, 9)
section(espLeft, "Color", 10)
slider(espLeft, "Red", 0, 255, 255, function(v) state.esp_color = Color3.fromRGB(v, state.esp_color.G * 255, state.esp_color.B * 255) end, 11)
slider(espLeft, "Green", 0, 255, 80, function(v) state.esp_color = Color3.fromRGB(state.esp_color.R * 255, v, state.esp_color.B * 255) end, 12)
slider(espLeft, "Blue", 0, 255, 80, function(v) state.esp_color = Color3.fromRGB(state.esp_color.R * 255, state.esp_color.G * 255, v) end, 13)
section(espLeft, "Camera", 20)
toggle(espLeft, "Enable FOV override", false, function(on) state.fov_enabled = on end, 21)
slider(espLeft, "FOV", 30, 120, 70, function(v) state.fov_value = v end, 22)
section(espRight, "Object ESP", 1)
toggle(espRight, "Enable object ESP", false, function(on)
    state.object_esp_enabled = on
    if not on then clear_object_esp() end
end, 2)
local obj_name_box = textbox(espRight, "object name (exact match)", 3, "")
obj_name_box:GetPropertyChangedSignal("Text"):Connect(function()
    state.object_name = obj_name_box.Text
end)
slider(espRight, "Object range", 50, 2000, 500, function(v) state.object_range = v end, 4)
toggle(espRight, "Object box", true, function(on) state.object_box = on end, 5)
toggle(espRight, "Object name label", true, function(on) state.object_name_lbl = on end, 6)

local tpLeft, tpRight = split_two(tabPages["Teleport"])
section(tpLeft, "Players", 1)
local playerListFrame = make("Frame", {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2}, tpLeft)
make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, playerListFrame)
local function refresh_player_list()
    for _, c in ipairs(playerListFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for i, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            button(playerListFrame, p.Name, COL_PANEL_ALT, function()
                local root, target = get_root(), get_root(p)
                if root and target then root.CFrame = target.CFrame end
            end, i)
        end
    end
end
track(Players.PlayerAdded:Connect(refresh_player_list))
track(Players.PlayerRemoving:Connect(refresh_player_list))
refresh_player_list()
section(tpRight, "CFrame warp", 1)
local cfBox = make("TextBox", {Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = COL_PANEL, BorderSizePixel = 0, TextColor3 = COL_TEXT, PlaceholderText = "CFrame.new(...) or 3/12 numbers", PlaceholderColor3 = COL_TEXT_DIM, Text = "", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.Code, TextSize = 12, ClearTextOnFocus = false, LayoutOrder = 2}, tpRight)
corner(cfBox, 6)
make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, cfBox)
local tpStatus = make("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", TextColor3 = COL_OK, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 12, LayoutOrder = 3}, tpRight)
local function set_status(msg, ok)
    tpStatus.Text = msg
    tpStatus.TextColor3 = ok and COL_OK or COL_BAD
    task.delay(2.5, function() if tpStatus.Text == msg then tpStatus.Text = "" end end)
end
button(tpRight, "Teleport to CFrame", COL_ACCENT, function()
    local cf = parse_cframe(cfBox.Text)
    if not cf then set_status("couldn't parse cframe", false); return end
    local root = get_root()
    if not root then set_status("no character", false); return end
    root.CFrame = cf
    set_status("teleported", true)
end, 4)
local saveBox = textbox(tpRight, "name this spot...", 5, "")
local savedFrame = make("Frame", {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 7}, tpRight)
make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, savedFrame)
local function rebuild_saved()
    for _, c in ipairs(savedFrame:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for i, entry in ipairs(state.saved_spots) do
        local row = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = COL_PANEL_ALT, BorderSizePixel = 0, LayoutOrder = i}, savedFrame)
        corner(row, 5)
        local nb = make("TextButton", {Size = UDim2.new(1, -36, 1, 0), BackgroundTransparency = 1, Text = "  " .. entry.name, TextColor3 = COL_TEXT, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 12, AutoButtonColor = false}, row)
        nb.MouseButton1Click:Connect(function()
            local root = get_root()
            if root then root.CFrame = entry.cf; set_status("teleported to " .. entry.name, true) end
        end)
        local del = make("TextButton", {Size = UDim2.new(0, 28, 0, 22), Position = UDim2.new(1, -32, 0, 4), BackgroundColor3 = COL_DANGER, BorderSizePixel = 0, Text = "x", TextColor3 = Color3.fromRGB(255, 220, 220), Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false}, row)
        corner(del, 4)
        del.MouseEnter:Connect(function() tween(del, {BackgroundColor3 = COL_DANGER_HOVER}, 0.12) end)
        del.MouseLeave:Connect(function() tween(del, {BackgroundColor3 = COL_DANGER}, 0.12) end)
        del.MouseButton1Click:Connect(function()
            table.remove(state.saved_spots, i)
            rebuild_saved()
        end)
    end
end
button(tpRight, "Save spot (Named)", COL_PANEL_ALT, function()
    local cf = parse_cframe(cfBox.Text)
    if not cf then set_status("couldn't parse cframe", false); return end
    local name = saveBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then name = "spot " .. (#state.saved_spots + 1) end
    table.insert(state.saved_spots, {name = name, cf = cf})
    saveBox.Text = ""
    rebuild_saved()
    set_status("saved: " .. name, true)
end, 6)
section(tpRight, "Auto-Waypoints", 8)
button(tpRight, "Save Current Position", COL_ACCENT, function()
    local root = get_root()
    if root then
        local name = "Position " .. (#state.saved_spots + 1)
        table.insert(state.saved_spots, {name = name, cf = root.CFrame})
        rebuild_saved()
        set_status("saved: " .. name, true)
    else set_status("no character", false) end
end, 9)
button(tpRight, "Clear All Waypoints", COL_DANGER, function()
    state.saved_spots = {}
    rebuild_saved()
    set_status("cleared all waypoints", true)
end, 10)
rebuild_saved()

-- ===== AIMBOT TAB (Enhanced) =====
local aimLeft, aimRight = split_two(tabPages["Aimbot"])
section(aimLeft, "Player aimbot", 1)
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
toggle(aimLeft, "Triggerbot", false, function(on) state.triggerbot = on end, 8)
toggle(aimLeft, "Instant Snap (Lock-on)", false, function(on) state.aimbot_snap = on end, 9)

section(aimLeft, "Target part", 10)
toggle(aimLeft, "Head", true, function(on) state.aimbot_part = "Head" end, 11)
toggle(aimLeft, "HumanoidRootPart", false, function(on) state.aimbot_part = "HumanoidRootPart" end, 12)

section(aimLeft, "Silent Aim", 20)
toggle(aimLeft, "Enable Silent Aim", false, function(on)
    state.silent_aim = on
    update_fov_circle()
end, 21)
toggle(aimLeft, "Visible Only", true, function(on) state.silent_aim_visible = on end, 22)
toggle(aimLeft, "Wall Penetration", false, function(on) state.wall_penetration = on end, 23)
slider(aimLeft, "Penetration Depth", 1, 5, 3, function(v) state.wall_penetration_depth = math.floor(v) end, 24)

section(aimLeft, "Extra Features", 30)
toggle(aimLeft, "Bullet Tracers", false, function(on) state.bullet_tracer = on end, 31)
toggle(aimLeft, "Hit Markers", false, function(on) state.hit_marker = on end, 32)
toggle(aimLeft, "No Recoil", false, function(on) state.no_recoil = on end, 33)
toggle(aimLeft, "Aim Assist", false, function(on) state.aim_assist = on end, 34)
slider(aimLeft, "Aim Assist Strength", 0.1, 1, 0.3, function(v) state.aim_assist_strength = v end, 35)

section(aimLeft, "Rapid Fire", 40)
toggle(aimLeft, "Rapid Fire (Remote)", false, function(on)
    state.rapid_fire = on
    if on and not rapid_fire_task then
        rapid_fire_task = task.spawn(function()
            local rs = ReplicatedStorage
            local remotes = rs:WaitForChild("Remotes", 5)
            local replication = remotes and remotes:WaitForChild("Replication", 5)
            local fighter = replication and replication:WaitForChild("Fighter", 5)
            local shoot_remote = fighter and fighter:WaitForChild("UseItem", 5)
            while state.rapid_fire do
                task.wait(state.rapid_fire_delay)
                local char = player.Character
                local tool = char and char:FindFirstChildOfClass("Tool")
                if tool and shoot_remote then
                    pcall(function()
                        shoot_remote:FireServer(tool)
                    end)
                end
            end
            rapid_fire_task = nil
        end)
    end
end, 41)
slider(aimLeft, "Rapid Fire Delay", 0.01, 0.5, 0.1, function(v) state.rapid_fire_delay = v end, 42)

section(aimRight, "Keybinds", 1)
local keybindButtons = {}
local function bind_label(b)
    local bind = keybinds[b]
    if bind.input == Enum.UserInputType.Keyboard then
        return bind.key.Name
    else
        return bind.input.Name
    end
end
local function keybind_button(parent, label, slot, order)
    local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = COL_PANEL_ALT, BorderSizePixel = 0, Text = label .. ":  " .. bind_label(slot), TextColor3 = COL_TEXT, Font = Enum.Font.Gotham, TextSize = 12, LayoutOrder = order or 0, AutoButtonColor = false}, parent)
    corner(b, 5)
    keybindButtons[slot] = b
    b.MouseEnter:Connect(function() tween(b, {BackgroundColor3 = COL_PANEL_HOVER}, 0.12) end)
    b.MouseLeave:Connect(function() tween(b, {BackgroundColor3 = COL_PANEL_ALT}, 0.12) end)
    b.MouseButton1Click:Connect(function()
        b.Text = label .. ":  ..."
        local conn
        conn = UserInputService.InputBegan:Connect(function(io, gp)
            if gp then return end
            if io.UserInputType == Enum.UserInputType.Keyboard then
                keybinds[slot] = {input = Enum.UserInputType.Keyboard, key = io.KeyCode}
                b.Text = label .. ":  " .. io.KeyCode.Name
                conn:Disconnect(); update_keybind_label()
            elseif io.UserInputType.Name:find("MouseButton") then
                keybinds[slot] = {input = io.UserInputType, key = io.KeyCode}
                b.Text = label .. ":  " .. io.UserInputType.Name
                conn:Disconnect(); update_keybind_label()
            end
        end)
    end)
    return b
end
function update_keybind_label()
    keybindLabel.Text = "aim:" .. bind_label("aimbot") .. "  fling:" .. bind_label("fling")
end
keybind_button(aimRight, "Aimbot hold", "aimbot", 2)
keybind_button(aimRight, "Fling hold", "fling", 3)
keybind_button(aimRight, "Fly toggle", "fly", 4)
keybind_button(aimRight, "Aim Lock", "aimlock", 5)
update_keybind_label()

section(aimRight, "Object aimbot", 10)
toggle(aimRight, "Enable object aimbot", false, function(on)
    state.object_aimbot_enabled = on
    update_fov_circle()
end, 11)
local obj_aim_name = textbox(aimRight, "object name (exact match)", 12, "")
obj_aim_name:GetPropertyChangedSignal("Text"):Connect(function()
    state.object_name = obj_aim_name.Text
end)

-- ===== TARGET FUNCTIONS =====
local function nearest_target()
    local cam = camera
    local best, best_dist = nil, state.aimbot_fov
    local my_pos = get_root() and get_root().Position or Vector3.zero
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and not (state.aimbot_teamcheck and same_team(player, p)) and player_in_game(p) then
            local char = p.Character
            if char then
                local part = char:FindFirstChild(state.aimbot_part)
                if part then
                    local world_dist = (part.Position - my_pos).Magnitude
                    if world_dist <= state.aimbot_range then
                        local sp, onscreen = cam:WorldToViewportPoint(part.Position)
                        if onscreen and sp.Z > 0 then
                            local vp = cam.ViewportSize
                            local center = Vector2.new(vp.X/2, vp.Y/2)
                            local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if d < best_dist then best_dist = d; best = part end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function nearest_object()
    local cam = camera
    if state.object_name == "" then return nil end
    local best, best_dist = nil, state.aimbot_fov
    local my_pos = get_root() and get_root().Position or Vector3.zero
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == state.object_name and obj:IsA("BasePart") then
            local world_dist = (obj.Position - my_pos).Magnitude
            if world_dist <= state.object_range then
                local sp, onscreen = cam:WorldToViewportPoint(obj.Position)
                if onscreen and sp.Z > 0 then
                    local vp = cam.ViewportSize
                    local center = Vector2.new(vp.X/2, vp.Y/2)
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < best_dist then best_dist = d; best = obj end
                end
            end
        end
    end
    return best
end

local dbg_lbl = _G._bss_aim_debug_lbl
local function dbg(msg)
    if not dbg_lbl or not dbg_lbl.Parent then
        local pg = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui")
        dbg_lbl = Instance.new("TextLabel")
        dbg_lbl.Name = "BSSToolkitAimDebug"
        dbg_lbl.Size = UDim2.new(0, 540, 0, 22)
        dbg_lbl.Position = UDim2.new(0, 10, 0, 10)
        dbg_lbl.BackgroundColor3 = Color3.new(0, 0, 0)
        dbg_lbl.BackgroundTransparency = 0.35
        dbg_lbl.TextColor3 = Color3.new(0, 1, 0)
        dbg_lbl.Font = Enum.Font.Code
        dbg_lbl.TextSize = 13
        dbg_lbl.TextXAlignment = Enum.TextXAlignment.Left
        dbg_lbl.BorderSizePixel = 0
        dbg_lbl.ZIndex = 999
        dbg_lbl.Parent = pg
        _G._bss_aim_debug_lbl = dbg_lbl
    end
    dbg_lbl.Text = msg
end

-- ===== MAIN AIM LOOP (FIXED - rotates character properly) =====
RunService:BindToRenderStep("BSSToolkitAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local cam = camera
    if not gui.Parent then return end
    if state.fov_enabled then cam.FieldOfView = state.fov_value end
    
    -- No recoil
    if state.no_recoil then apply_no_recoil() end
    
    -- Aim assist (passive)
    if state.aim_assist and not key_state.aimbot and not key_state.aimlock then
        local mouse = player:GetMouse()
        if mouse then
            local target = nearest_target()
            if target then
                local sp, onscreen = cam:WorldToViewportPoint(target.Position)
                if onscreen then
                    local vp = cam.ViewportSize
                    local dx = (sp.X - vp.X * 0.5) * state.aim_assist_strength
                    local dy = (sp.Y - vp.Y * 0.5) * state.aim_assist_strength
                    if type(mousemoverel) == "function" then
                        mousemoverel(dx, dy)
                    end
                end
            end
        end
    end
    
    -- Silent aim (always active when enabled)
    if state.silent_aim then
        local target = get_silent_aim_target()
        if target then
            local origin = cam.CFrame.Position
            local target_pos = target.Position
            if state.bullet_tracer then
                show_tracer(origin, target_pos)
            end
            local char = player.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool and state.triggerbot then
                pcall(function()
                    local rs = ReplicatedStorage
                    local remotes = rs:FindFirstChild("Remotes")
                    if remotes then
                        local replication = remotes:FindFirstChild("Replication")
                        if replication then
                            local fighter = replication:FindFirstChild("Fighter")
                            if fighter then
                                local shoot = fighter:FindFirstChild("UseItem")
                                if shoot then
                                    shoot:FireServer(tool)
                                end
                            end
                        end
                    end
                end)
            end
        end
    end
    
    if not key_state.aimbot and not key_state.aimlock then
        if dbg_lbl and dbg_lbl.Parent and dbg_lbl.Text ~= "" then dbg_lbl.Text = "" end
        return
    end
    
    local target
    if state.aimbot_enabled or key_state.aimlock then target = nearest_target() end
    if not target and state.object_aimbot_enabled then target = nearest_object() end
    if not target then
        dbg("[aim] no target")
        return
    end
    
    local aim_pos = target.Position
    if target.Parent and target.Parent:IsA("Model") then
        local hrp = target.Parent:FindFirstChild("HumanoidRootPart")
        if hrp then aim_pos = aim_pos + hrp.AssemblyLinearVelocity * state.aimbot_prediction end
    end
    
    local sp, onscreen = cam:WorldToViewportPoint(aim_pos)
    if not onscreen or sp.Z <= 0 then
        dbg("[aim] target offscreen Z=" .. string.format("%.1f", sp.Z))
        return
    end
    
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    
    if state.aimbot_snap or key_state.aimlock then
        dbg("[aim] Instant Snap Lock-on")
        local cam_pos = cam.CFrame.Position
        local target_cf = CFrame.lookAt(cam_pos, aim_pos)
        cam.CFrame = target_cf
        -- Rotate character to face target (this makes the gun follow)
        if hrp then
            local look = Vector3.new(aim_pos.X, hrp.Position.Y, aim_pos.Z)
            local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
            hrp.CFrame = CFrame.lookAt(hrp.Position, look)
            if torso then
                -- Rotate torso to face target
                local torsoLook = Vector3.new(aim_pos.X, torso.Position.Y, aim_pos.Z)
                torso.CFrame = CFrame.lookAt(torso.Position, torsoLook)
            end
            if hum then hum.AutoRotate = true end
        end
    else
        -- Smooth aim - use camera rotation AND character rotation
        local cam_pos = cam.CFrame.Position
        local target_cf = CFrame.lookAt(cam_pos, aim_pos)
        
        if state.aimbot_smooth <= 0.01 then
            cam.CFrame = target_cf
        else
            local alpha = 1 - (0.001 ^ (dt * 60))
            local lerp_amount = alpha * (1 - state.aimbot_smooth * 0.7)
            cam.CFrame = cam.CFrame:Lerp(target_cf, lerp_amount)
        end
        
        -- Rotate character to face target so gun follows
        if hrp then
            local look = Vector3.new(aim_pos.X, hrp.Position.Y, aim_pos.Z)
            hrp.CFrame = CFrame.lookAt(hrp.Position, look)
            local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
            if torso then
                local torsoLook = Vector3.new(aim_pos.X, torso.Position.Y, aim_pos.Z)
                torso.CFrame = CFrame.lookAt(torso.Position, torsoLook)
            end
            if hum then hum.AutoRotate = true end
        end
    end
end)

local function triggerbot_step()
    if not state.triggerbot then return end
    local mouse = player:GetMouse()
    if mouse.Target then
        local target_p = Players:GetPlayerFromCharacter(mouse.Target.Parent)
        if not target_p and mouse.Target.Name == "BSS_Hitbox" then
            for p, hb in pairs(hitbox_expanded) do
                if hb == mouse.Target then target_p = p; break end
            end
        end
        if target_p and target_p ~= player and player_in_game(target_p) then
            if not (state.aimbot_teamcheck and same_team(player, target_p)) then
                local vim = game:GetService("VirtualInputManager")
                vim:SendMouseButtonEvent(camera.ViewportSize.X/2, camera.ViewportSize.Y/2, 0, true, game, 0)
                vim:SendMouseButtonEvent(camera.ViewportSize.X/2, camera.ViewportSize.Y/2, 0, false, game, 0)
            end
        end
    end
end

-- ===== FLING =====
local flLeft, flRight = split_two(tabPages["Fling"])
section(flLeft, "Fling target", 1)
local flingListFrame = make("Frame", {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2}, flLeft)
make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, flingListFrame)
local function stop_fling()
    if fling_conn then fling_conn:Disconnect(); fling_conn = nil end
    if _G._bss_fling_weld then pcall(function() _G._bss_fling_weld:Destroy() end); _G._bss_fling_weld = nil end
    fling_active = false
    local root = get_root()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if root then root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero end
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
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not target_root or not hum then return end
    fling_target = target_player
    fling_return_cf = root.CFrame
    fling_active = true
    pcall(function() target_root:SetNetworkOwner(player) end)
    root.CFrame = target_root.CFrame * CFrame.new(0, 0, 2)
    task.wait(0.15)
    if state.use_walkfling then hum.PlatformStand = true end
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = target_root; weld.Part1 = root; weld.Parent = target_root
    _G._bss_fling_weld = weld
    local t = 0
    fling_conn = RunService.Heartbeat:Connect(function(dt)
        t = t + dt
        local r = get_root(); local tr = get_root(target_player)
        if not r or not tr or not fling_active then stop_fling(); return end
        if state.use_walkfling then
            local speed = 1000000; local direction = tr.CFrame.LookVector
            r.AssemblyLinearVelocity = direction * speed
            r.AssemblyAngularVelocity = Vector3.new(0, 50000, 0)
        else
            r.CFrame = tr.CFrame * CFrame.Angles(0, t * 2000, 0)
        end
    end)
    task.delay(2.5, function() if fling_active and fling_target == target_player then stop_fling() end end)
end
local function refresh_fling_list()
    for _, c in ipairs(flingListFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    for i, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            button(flingListFrame, "Fling " .. p.Name, COL_PANEL_ALT, function() start_fling(p) end, i)
        end
    end
end
track(Players.PlayerAdded:Connect(refresh_fling_list))
track(Players.PlayerRemoving:Connect(refresh_fling_list))
refresh_fling_list()
section(flRight, "Options", 1)
toggle(flRight, "Return to start after fling", true, function(on) state.fling_return = on end, 2)
toggle(flRight, "Walkfling method", false, function(on) state.use_walkfling = on end, 3)
button(flRight, "Stop fling", COL_DANGER, function() stop_fling() end, 4)

-- ===== HITBOX (FIXED) =====
local hbLeft, hbRight = split_two(tabPages["Hitbox"])
section(hbLeft, "Hitbox Expander", 1)
local function remove_hitbox(p)
    if hitbox_expanded[p] then hitbox_expanded[p]:Destroy(); hitbox_expanded[p] = nil end
end
toggle(hbLeft, "Enabled", false, function(on)
    state.hitbox_enabled = on
    if not on then
        for p, hb in pairs(hitbox_expanded) do
            if hb then hb:Destroy() end
        end
        hitbox_expanded = {}
    end
end, 2)
local partRow = make("Frame", {Size = UDim2.new(1,0,0,34), BackgroundColor3 = COL_PANEL_ALT, LayoutOrder = 3}, hbLeft)
corner(partRow, 5)
make("TextLabel", {Size = UDim2.new(1,-160,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "Part", TextColor3 = COL_TEXT, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, partRow)
local hrpBtn = make("TextButton", {Size = UDim2.new(0, 80, 0, 24), Position = UDim2.new(1, -160, 0.5, -12), BackgroundColor3 = state.hitbox_part == "HumanoidRootPart" and COL_ACCENT or COL_PANEL, Text = "HumanoidRootPart", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 10, TextScaled = true, AutoButtonColor = false}, partRow)
corner(hrpBtn, 4)
local headBtn = make("TextButton", {Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -75, 0.5, -12), BackgroundColor3 = state.hitbox_part == "Head" and COL_ACCENT or COL_PANEL, Text = "Head", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false}, partRow)
corner(headBtn, 4)
hrpBtn.MouseButton1Click:Connect(function()
    state.hitbox_part = "HumanoidRootPart"
    tween(hrpBtn, {BackgroundColor3 = COL_ACCENT}, 0.15)
    tween(headBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    for p, hb in pairs(hitbox_expanded) do
        if hb then hb:Destroy() end
    end
    hitbox_expanded = {}
end)
headBtn.MouseButton1Click:Connect(function()
    state.hitbox_part = "Head"
    tween(hrpBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    tween(headBtn, {BackgroundColor3 = COL_ACCENT}, 0.15)
    for p, hb in pairs(hitbox_expanded) do
        if hb then hb:Destroy() end
    end
    hitbox_expanded = {}
end)
local lookRow = make("Frame", {Size = UDim2.new(1,0,0,34), BackgroundColor3 = COL_PANEL_ALT, LayoutOrder = 4}, hbLeft)
corner(lookRow, 5)
make("TextLabel", {Size = UDim2.new(1,-210,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "Hitbox Look", TextColor3 = COL_TEXT, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, lookRow)
local boxBtn = make("TextButton", {Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -210, 0.5, -12), BackgroundColor3 = state.hitbox_look == "Box" and COL_ACCENT or COL_PANEL, Text = "Box", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false}, lookRow)
corner(boxBtn, 4)
local wireBtn = make("TextButton", {Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -145, 0.5, -12), BackgroundColor3 = state.hitbox_look == "Wireframe" and COL_ACCENT or COL_PANEL, Text = "Wireframe", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false}, lookRow)
corner(wireBtn, 4)
local invBtn = make("TextButton", {Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -80, 0.5, -12), BackgroundColor3 = state.hitbox_look == "Invisible" and COL_ACCENT or COL_PANEL, Text = "Invisible", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false}, lookRow)
corner(invBtn, 4)
boxBtn.MouseButton1Click:Connect(function()
    state.hitbox_look = "Box"
    tween(boxBtn, {BackgroundColor3 = COL_ACCENT}, 0.15)
    tween(wireBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    tween(invBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
end)
wireBtn.MouseButton1Click:Connect(function()
    state.hitbox_look = "Wireframe"
    tween(boxBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    tween(wireBtn, {BackgroundColor3 = COL_ACCENT}, 0.15)
    tween(invBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
end)
invBtn.MouseButton1Click:Connect(function()
    state.hitbox_look = "Invisible"
    tween(boxBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    tween(wireBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    tween(invBtn, {BackgroundColor3 = COL_ACCENT}, 0.15)
end)
slider(hbLeft, "Size", 1, 50, 6, function(v)
    state.hitbox_size = v
    for p, hb in pairs(hitbox_expanded) do
        if hb then hb.Size = Vector3.new(v, v, v) end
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
        hitbox.Material = Enum.Material.ForceField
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
track(Players.PlayerRemoving:Connect(function(p) remove_hitbox(p) end))

-- ===== EXPLOITS =====
local exLeft, exRight = split_two(tabPages["Exploits"])
section(exLeft, "Targeted Exploits", 1)
local exTargetBox = textbox(exLeft, "target player name...", 2, "")
button(exLeft, "Invalid Avatar Rig Break", COL_DANGER, function()
    local targetName = exTargetBox.Text
    if targetName == "" then return end
    local target = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(targetName:lower()) then target = p break end
    end
    if target and target ~= player then
        local t_char = target.Character
        local t_hrp = t_char and t_char:FindFirstChild("HumanoidRootPart")
        local hrp = get_root()
        if t_hrp and hrp then
            hrp.CFrame = t_hrp.CFrame
            local breaker = Instance.new("Part")
            breaker.Size = Vector3.new(10, 10, 10)
            breaker.Position = t_hrp.Position
            breaker.CanCollide = true
            breaker.Transparency = 1
            breaker.Massless = false
            breaker.Parent = Workspace
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = breaker
            weld.Part1 = t_hrp
            weld.Parent = breaker
            local bav = Instance.new("BodyAngularVelocity")
            bav.AngularVelocity = Vector3.new(999999, 999999, 999999)
            bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bav.Parent = breaker
            task.delay(1.5, function()
                if breaker then breaker:Destroy() end
            end)
        end
    end
end, 3)
local loop_tp_target = nil
toggle(exLeft, "Loop Teleport to Target", false, function(on)
    if on then
        local targetName = exTargetBox.Text
        if targetName == "" then return end
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():find(targetName:lower()) then target = p break end
        end
        if target then
            loop_tp_target = target
            if loop_tp_conn then loop_tp_conn:Disconnect() end
            loop_tp_conn = RunService.Heartbeat:Connect(function()
                local hrp = get_root()
                local t_hrp = get_root(loop_tp_target)
                if hrp and t_hrp then
                    hrp.CFrame = t_hrp.CFrame * CFrame.new(0, 0, 2)
                end
            end)
        end
    else
        if loop_tp_conn then loop_tp_conn:Disconnect(); loop_tp_conn = nil end
        loop_tp_target = nil
    end
end, 4)
section(exLeft, "Rage Visuals", 10)
toggle(exLeft, "Wall Transparency (X-Ray)", false, function(on)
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
                if not xray_originals[obj] then
                    xray_originals[obj] = obj.Transparency
                end
                obj.Transparency = 0.85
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
toggle(exLeft, "Enemy Chams (Through Walls)", false, function(on)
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
toggle(exLeft, "Rainbow Character", false, function(on)
    state.rainbow_enabled = on
    if on then
        local char = player.Character
        if char then
            rainbow_originals = {}
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    rainbow_originals[part] = part.Color
                end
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
                            if part:IsA("BasePart") then
                                part.Color = c
                            end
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
                    ff.Name = "BSS_FF"
                    ff.Visible = true
                    ff.Parent = hrp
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
button(exRight, "Global Server Fling (Mass Parts)", COL_DANGER, function()
    local hrp = get_root()
    if not hrp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local t_hrp = get_root(p)
            if t_hrp then
                for i = 1, 15 do
                    local mass = Instance.new("Part")
                    mass.Size = Vector3.new(5, 5, 5)
                    mass.Position = t_hrp.Position
                    mass.CanCollide = true
                    mass.Transparency = 1
                    mass.Massless = false
                    mass.Parent = Workspace
                    local weld = Instance.new("WeldConstraint")
                    weld.Part0 = mass
                    weld.Part1 = t_hrp
                    weld.Parent = mass
                    local bv = Instance.new("BodyVelocity")
                    bv.Velocity = Vector3.new(math.random(-9999, 9999), 9999, math.random(-9999, 9999))
                    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bv.Parent = mass
                    task.delay(1, function()
                        if mass then mass:Destroy() end
                    end)
                end
            end
        end
    end
end, 2)
button(exRight, "Spawn Lag Parts (Crash Server)", COL_DANGER, function()
    local char = player.Character
    local hrp = get_root()
    if hrp then
        for i = 1, 300 do
            local part = Instance.new("Part")
            part.Size = Vector3.new(50, 50, 50)
            part.Position = hrp.Position + Vector3.new(math.random(-50, 50), math.random(10, 50), math.random(-50, 50))
            part.Anchored = false
            part.CanCollide = true
            part.Transparency = 0.5
            part.Color = Color3.fromRGB(255, 0, 0)
            part.Parent = Workspace
            task.delay(3, function() part:Destroy() end)
        end
    end
end, 3)
button(exRight, "Kick All (Requires Server Executor)", COL_DANGER, function()
    print("[BSS] This requires a server-side executor.")
end, 4)

-- ===== FUN =====
local funLeft, funRight = split_two(tabPages["Fun"])
section(funLeft, "Troll", 1)
local bangTarget = textbox(funLeft, "target player name...", 2, "")
button(funLeft, "Bang Target (Back n Forth)", COL_PANEL_ALT, function()
    local targetName = bangTarget.Text
    if targetName == "" then return end
    local target = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(targetName:lower()) then target = p break end
    end
    if target then
        local char = player.Character
        local t_char = target.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local t_root = t_char and t_char:FindFirstChild("HumanoidRootPart")
        if root and t_root then
            if troll_conn then troll_conn:Disconnect() end
            local sound = Instance.new("Sound")
            sound.SoundId = "rbxassetid://131094575"
            sound.Volume = 2
            sound.Parent = t_root
            sound:Play()
            task.delay(2, function() sound:Destroy() end)
            local start_cf = root.CFrame
            troll_conn = RunService.RenderStepped:Connect(function()
                local r = get_root()
                local tr = get_root(target)
                if not r or not tr then
                    if troll_conn then troll_conn:Disconnect(); troll_conn = nil end
                    if get_root() then get_root().CFrame = start_cf end
                    return
                end
                local t = tick()
                local bang = math.sin(t * 20) * 3
                r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) * CFrame.new(0, 0, bang)
            end)
            task.delay(3, function()
                if troll_conn then troll_conn:Disconnect(); troll_conn = nil end
                local r = get_root()
                if r then r.CFrame = start_cf end
            end)
        end
    end
end, 3)
section(funRight, "Dance", 1)
button(funRight, "Force Dance", COL_ACCENT, function()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://507770818"
            local track_anim = animator:LoadAnimation(anim)
            track_anim:Play()
            task.delay(5, function() track_anim:Stop() end)
        end
    end
end, 2)
section(funRight, "Mask (Display Name)", 10)
local dispBox = textbox(funRight, "fake display name...", 11, "")
toggle(funRight, "Enable Mask", false, function(on)
    state.mask_enabled = on
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if on and dispBox.Text ~= "" then
            state.mask_display = dispBox.Text
            hum.DisplayName = state.mask_display
            if not hum:FindFirstChild("MaskTag") then
                local tag = Instance.new("BillboardGui")
                tag.Name = "MaskTag"
                tag.Size = UDim2.new(0, 200, 0, 50)
                tag.StudsOffset = Vector3.new(0, 2.5, 0)
                tag.AlwaysOnTop = true
                tag.Parent = hum
                local text = Instance.new("TextLabel")
                text.Size = UDim2.new(1, 0, 1, 0)
                text.BackgroundTransparency = 1
                text.Text = state.mask_display
                text.TextColor3 = Color3.new(1, 1, 1)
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

-- ===== FLY FUNCTIONS =====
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
            if state.fly_mode == "CFrame" then
                for _, part in ipairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.Anchored = false
                    elseif part:IsA("BodyPosition") or part:IsA("BodyVelocity") or part:IsA("BodyGyro") or part:IsA("BodyForce") or part:IsA("AlignPosition") or part:IsA("AlignOrientation") then
                        part:Destroy()
                    end
                end
            end
            pcall(function() root:SetNetworkOwner(player) end)
        end
    end
    if not root then root = get_root() end
    if not root then return end
    if state.fly_mode == "CFrame" then
        fly_conn = RunService.RenderStepped:Connect(function(dt)
            local r = root
            if on_vehicle then
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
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
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
            local speed = state.fly_speed
            if state.safe_fly then speed = math.min(speed, 50) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2.5 end
            if move.Magnitude > 0 then
                r.CFrame = r.CFrame + (move.Unit * speed * dt)
            end
        end)
    else
        fly_velocity = Instance.new("BodyVelocity")
        fly_velocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        fly_velocity.Velocity = Vector3.zero
        fly_velocity.Parent = root
        fly_gyro = Instance.new("BodyGyro")
        fly_gyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        fly_gyro.P = 1000
        fly_gyro.D = 50
        fly_gyro.Parent = root
        fly_conn = RunService.RenderStepped:Connect(function()
            local r = root
            if on_vehicle then
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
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
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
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
    fly_gyro.P = 1000
    fly_gyro.D = 50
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
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
        local speed = state.fly_speed
        if state.safe_fly then speed = math.min(speed, 50) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2.5 end
        fly_velocity.Velocity = move.Magnitude > 0 and move.Unit * speed or Vector3.zero
    end)
end

-- ===== CONFIG (FIXED - saves keybinds and refreshes UI) =====
local function export_config()
    local data = {}
    -- Export main state
    for k, v in pairs(state) do
        if typeof(v) == "Color3" then
            data[k] = {r = v.R, g = v.G, b = v.B, __color = true}
        elseif k == "saved_spots" then
            local spots = {}
            for _, spot in ipairs(v) do
                table.insert(spots, {
                    name = spot.name,
                    cf = tostring(spot.cf)
                })
            end
            data[k] = spots
        else
            data[k] = v
        end
    end
    
    -- Export keybinds
    data["__keybinds"] = {}
    for slot, bind in pairs(keybinds) do
        data["__keybinds"][slot] = {
            input = tostring(bind.input),
            key = tostring(bind.key)
        }
    end
    
    return HttpService:JSONEncode(data)
end

-- UI refresh function to apply imported settings to the UI
local function refresh_all_ui()
    -- Update all toggles based on their stored references
    for _, t in ipairs(toggle_instances) do
        local text = t.text
        local state_key = nil
        
        -- Map toggle text to state key
        if text == "Enable ESP" then state_key = "esp_enabled"
        elseif text == "Box" and t.parent == espLeft then state_key = "esp_box"
        elseif text == "Name" and t.parent == espLeft then state_key = "esp_name"
        elseif text == "Distance" and t.parent == espLeft then state_key = "esp_distance"
        elseif text == "Tracers" then state_key = "esp_tracers"
        elseif text == "Skeleton" then state_key = "esp_skeleton"
        elseif text == "Team color" then state_key = "esp_team_color"
        elseif text == "Enable FOV override" then state_key = "fov_enabled"
        elseif text == "Enable object ESP" then state_key = "object_esp_enabled"
        elseif text == "Object box" then state_key = "object_box"
        elseif text == "Object name label" then state_key = "object_name_lbl"
        elseif text == "Enable aimbot" then state_key = "aimbot_enabled"
        elseif text == "Team check" then state_key = "aimbot_teamcheck"
        elseif text == "Triggerbot" then state_key = "triggerbot"
        elseif text == "Instant Snap (Lock-on)" then state_key = "aimbot_snap"
        elseif text == "Enable Silent Aim" then state_key = "silent_aim"
        elseif text == "Visible Only" then state_key = "silent_aim_visible"
        elseif text == "Wall Penetration" then state_key = "wall_penetration"
        elseif text == "Bullet Tracers" then state_key = "bullet_tracer"
        elseif text == "Hit Markers" then state_key = "hit_marker"
        elseif text == "No Recoil" then state_key = "no_recoil"
        elseif text == "Aim Assist" then state_key = "aim_assist"
        elseif text == "Rapid Fire (Remote)" then state_key = "rapid_fire"
        elseif text == "Enable object aimbot" then state_key = "object_aimbot_enabled"
        elseif text == "Return to start after fling" then state_key = "fling_return"
        elseif text == "Walkfling method" then state_key = "use_walkfling"
        elseif text == "Enabled" and t.parent == hbLeft then state_key = "hitbox_enabled"
        elseif text == "Wall Transparency (X-Ray)" then state_key = "xray_enabled"
        elseif text == "Enemy Chams (Through Walls)" then state_key = "chams_enabled"
        elseif text == "Rainbow Character" then state_key = "rainbow_enabled"
        elseif text == "Forcefield Aura (Enemies)" then state_key = "forcefield_enabled"
        elseif text == "Enable Mask" then state_key = "mask_enabled"
        elseif text == "Infinite Jump" then state_key = "inf_jump"
        elseif text == "Spinbot" then state_key = "spinbot"
        elseif text == "Noclip" then state_key = "noclip"
        elseif text == "CFrame Speed" then state_key = "cf_speed"
        elseif text == "Float (Q/E to move)" then state_key = "float"
        elseif text == "Swim in Air" then state_key = "swim"
        elseif text == "Enable fly" then state_key = "fly_enabled"
        elseif text == "Enable vehicle fly" then state_key = "vehiclefly_enabled"
        elseif text == "Jailbreak fly (unsits)" then state_key = "jb_fly_enabled"
        elseif text == "Vehicle Noclip" then state_key = "vehicle_noclip"
        elseif text == "Under Map (Immortal)" then state_key = "under_map"
        elseif text == "Safe Fly (Anti-Kick)" then state_key = "safe_fly"
        elseif text == "Auto Farm Coins" then state_key = "auto_farm"
        elseif text == "Hit Sounds" then state_key = "hit_sound"
        elseif text == "Anti-AFK" then state_key = "anti_afk"
        elseif text == "Fullbright" then state_key = "fullbright"
        elseif text == "Click Teleport (L-Alt + Click)" then state_key = "click_tp"
        elseif text == "Anti-Fling" then state_key = "anti_fling"
        end
        
        if state_key and state[state_key] ~= nil then
            t.set_state(state[state_key])
        end
    end
    
    -- Update sliders
    for _, s in ipairs(slider_instances) do
        local text = s.text
        local val = nil
        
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
        elseif text == "Rapid Fire Delay" then val = state.rapid_fire_delay
        elseif text == "Size" then val = state.hitbox_size
        elseif text == "Transparency" then val = state.hitbox_transparency
        elseif text == "WalkSpeed" then val = state.walkspeed or 16
        elseif text == "Spinbot Speed" then val = state.spinbot_speed
        elseif text == "CFrame Speed Value" then val = state.cf_speed_val
        elseif text == "Fly speed" then val = state.fly_speed
        end
        
        if val ~= nil then
            s.set_val(val)
        end
    end
    
    -- Update textboxes
    if obj_name_box then obj_name_box.Text = state.object_name end
    if obj_aim_name then obj_aim_name.Text = state.object_name end
    
    -- Update keybind display
    update_keybind_label()
end

local function import_config(code)
    local ok, data = pcall(function() return HttpService:JSONDecode(code) end)
    if not ok then return false end
    
    -- Import main state
    for k, v in pairs(data) do
        if k == "saved_spots" and type(v) == "table" then
            state.saved_spots = {}
            for _, spot in ipairs(v) do
                local cf = parse_cframe(spot.cf)
                if cf then
                    table.insert(state.saved_spots, {name = spot.name, cf = cf})
                end
            end
        elseif k == "__keybinds" and type(v) == "table" then
            -- Handle keybinds separately
            for slot, bind in pairs(v) do
                if keybinds[slot] then
                    -- Parse input type
                    local inputName = bind.input:gsub("Enum.UserInputType.", "")
                    local keyName = bind.key:gsub("Enum.KeyCode.", "")
                    local inputType = Enum.UserInputType[inputName]
                    local keyCode = Enum.KeyCode[keyName]
                    if inputType and keyCode then
                        keybinds[slot] = {input = inputType, key = keyCode}
                    end
                end
            end
        elseif type(v) == "table" and v.__color then
            state[k] = Color3.new(v.r, v.g, v.b)
        elseif state[k] ~= nil then
            state[k] = v
        end
    end
    
    -- Apply imported settings to UI
    refresh_all_ui()
    
    -- Apply settings that need immediate action
    if state.fov_enabled then camera.FieldOfView = state.fov_value end
    update_fov_circle()
    rebuild_saved()
    
    -- Rebuild keybind labels
    update_keybind_label()
    
    return true
end

-- ===== UTILITY =====
local uScroll = scroll_col(tabPages["Utility"])
section(uScroll, "Movement", 1)
slider(uScroll, "WalkSpeed", 16, 200, 16, function(v)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
    state.walkspeed = v
end, 2)
toggle(uScroll, "Infinite Jump", false, function(on)
    if on then
        local conn
        conn = UserInputService.JumpRequest:Connect(function()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        _G._bss_inf_jump = conn
    else
        if _G._bss_inf_jump then _G._bss_inf_jump:Disconnect(); _G._bss_inf_jump = nil end
    end
end, 3)
toggle(uScroll, "Spinbot", false, function(on)
    state.spinbot = on
    if on then
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.AutoRotate = false end
            spin_vel = Instance.new("BodyAngularVelocity")
            spin_vel.AngularVelocity = Vector3.new(0, state.spinbot_speed, 0)
            spin_vel.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            spin_vel.P = 1000
            spin_vel.Parent = hrp
        end
    else
        if spin_vel then spin_vel:Destroy(); spin_vel = nil end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = true end
    end
end, 4)
slider(uScroll, "Spinbot Speed", 10, 500, 50, function(v)
    state.spinbot_speed = v
    if spin_vel then spin_vel.AngularVelocity = Vector3.new(0, state.spinbot_speed, 0) end
end, 5)
toggle(uScroll, "Noclip", false, function(on)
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
toggle(uScroll, "CFrame Speed", false, function(on)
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
                if move.Magnitude > 0 then hrp.CFrame = hrp.CFrame + move.Unit * (state.cf_speed_val * dt) end
            end
        end)
    else
        if cf_speed_conn then cf_speed_conn:Disconnect(); cf_speed_conn = nil end
    end
end, 7)
slider(uScroll, "CFrame Speed Value", 10, 300, 50, function(v) state.cf_speed_val = v end, 8)
toggle(uScroll, "Float (Q/E to move)", false, function(on)
    state.float = on
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = get_root()
    if on then
        if hum then hum.PlatformStand = true; hum:ChangeState(Enum.HumanoidStateType.Physics) end
        if root then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FloatBV"; bv.MaxForce = Vector3.new(0, math.huge, 0); bv.Velocity = Vector3.zero; bv.Parent = root
        end
        if float_conn then float_conn:Disconnect() end
        float_conn = RunService.RenderStepped:Connect(function()
            local r = get_root()
            local bv = r and r:FindFirstChild("FloatBV")
            if bv then
                local y_vel = 0
                if UserInputService:IsKeyDown(Enum.KeyCode.Q) then y_vel = 50 end
                if UserInputService:IsKeyDown(Enum.KeyCode.E) then y_vel = -50 end
                bv.Velocity = Vector3.new(0, y_vel, 0)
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
toggle(uScroll, "Swim in Air", false, function(on)
    state.swim = on
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if on then
        if hum then hum.PlatformStand = true end
        if swim_conn then swim_conn:Disconnect() end
        swim_conn = RunService.RenderStepped:Connect(function(dt)
            local r = get_root()
            if r then
                local move = Vector3.zero
                local cam = camera.CFrame
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
                r.AssemblyLinearVelocity = move.Magnitude > 0 and move.Unit * 50 or Vector3.new(0,0,0)
            end
        end)
    else
        if swim_conn then swim_conn:Disconnect(); swim_conn = nil end
        if hum then hum.PlatformStand = false end
    end
end, 10)
section(uScroll, "Fly", 20)
toggle(uScroll, "Enable fly", false, function(on)
    state.fly_enabled = on
    if on then start_fly(false) else stop_fly() end
end, 21)
slider(uScroll, "Fly speed", 10, 300, 60, function(v) state.fly_speed = v end, 22)
local modeRow = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = COL_PANEL_ALT, LayoutOrder = 23}, uScroll)
corner(modeRow, 5)
make("TextLabel", {Size = UDim2.new(1, -150, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = "Fly Mode", TextColor3 = COL_TEXT, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, modeRow)
local velBtn = make("TextButton", {Size = UDim2.new(0, 60, 1, -8), Position = UDim2.new(1, -130, 0, 4), BackgroundColor3 = state.fly_mode == "Velocity" and COL_ACCENT or COL_PANEL, BorderSizePixel = 0, Text = "Velocity", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false}, modeRow)
corner(velBtn, 4)
local cfBtn = make("TextButton", {Size = UDim2.new(0, 60, 1, -8), Position = UDim2.new(1, -66, 0, 4), BackgroundColor3 = state.fly_mode == "CFrame" and COL_ACCENT or COL_PANEL, BorderSizePixel = 0, Text = "CFrame", TextColor3 = COL_TEXT, Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false}, modeRow)
corner(cfBtn, 4)
velBtn.MouseButton1Click:Connect(function()
    state.fly_mode = "Velocity"; tween(velBtn, {BackgroundColor3 = COL_ACCENT}, 0.15); tween(cfBtn, {BackgroundColor3 = COL_PANEL}, 0.15)
    if state.fly_enabled then start_fly(false) end
    if state.vehiclefly_enabled then start_fly(true) end
end)
cfBtn.MouseButton1Click:Connect(function()
    state.fly_mode = "CFrame"; tween(velBtn, {BackgroundColor3 = COL_PANEL}, 0.15); tween(cfBtn, {BackgroundColor3 = COL_ACCENT}, 0.15)
    if state.fly_enabled then start_fly(false) end
    if state.vehiclefly_enabled then start_fly(true) end
end)
toggle(uScroll, "Enable vehicle fly", false, function(on)
    state.vehiclefly_enabled = on
    if on then start_fly(true) else stop_fly() end
end, 24)
toggle(uScroll, "Jailbreak fly (unsits)", false, function(on)
    state.jb_fly_enabled = on
    if on then start_jb_fly() else stop_fly() end
end, 25)
toggle(uScroll, "Vehicle Noclip", false, function(on)
    state.vehicle_noclip = on
    if on then
        if vehicle_noclip_conn then vehicle_noclip_conn:Disconnect() end
        vehicle_noclip_conn = RunService.Stepped:Connect(function()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local seat = hum and hum.SeatPart
            if seat then
                local vehicle = seat.Parent
                for _, part in ipairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                end
            end
        end)
    else
        if vehicle_noclip_conn then vehicle_noclip_conn:Disconnect(); vehicle_noclip_conn = nil end
    end
end, 26)
section(uScroll, "Farm & Bypass", 30)
toggle(uScroll, "Under Map (Immortal)", false, function(on)
    state.under_map = on
    if on then
        if under_map_conn then under_map_conn:Disconnect() end
        under_map_conn = RunService.RenderStepped:Connect(function()
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hrp.Position.Y > -50 then
                    hrp.CFrame = CFrame.new(hrp.Position.X, -50, hrp.Position.Z)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                end
            end
        end)
    else
        if under_map_conn then under_map_conn:Disconnect(); under_map_conn = nil end
    end
end, 31)
toggle(uScroll, "Safe Fly (Anti-Kick)", false, function(on) state.safe_fly = on end, 32)
toggle(uScroll, "Auto Farm Coins", false, function(on)
    state.auto_farm = on
    if on then
        if auto_farm_conn then task.cancel(auto_farm_conn) end
        auto_farm_conn = task.spawn(function()
            while state.auto_farm do
                task.wait(0.1)
                if Workspace:FindFirstChild("Lobby") or Workspace:FindFirstChild("LobbySpawn") then task.wait(1); continue end
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local best_coin = nil
                    local best_dist = math.huge
                    for _, obj in ipairs(Workspace:GetDescendants()) do
                        if (obj.Name == "Coin_server" or obj.Name == "Candy") and obj:IsA("BasePart") then
                            local dist = (obj.Position - hrp.Position).Magnitude
                            if dist < best_dist then best_dist = dist; best_coin = obj end
                        end
                    end
                    if best_coin then
                        local target_cf = CFrame.new(best_coin.Position + Vector3.new(0, 3, 0))
                        for i = 1, 15 do
                            if not state.auto_farm then break end
                            hrp.CFrame = hrp.CFrame:Lerp(target_cf, 0.2)
                            task.wait(0.05)
                        end
                        task.wait(0.2)
                    end
                end
            end
        end)
    else
        if auto_farm_conn then task.cancel(auto_farm_conn); auto_farm_conn = nil end
    end
end, 33)
section(uScroll, "Misc", 40)
toggle(uScroll, "Hit Sounds", false, function(on) state.hit_sound = on end, 41)
toggle(uScroll, "Anti-AFK", false, function(on)
    state.anti_afk = on
    if on then
        if anti_afk_conn then anti_afk_conn:Disconnect() end
        anti_afk_conn = player.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    else
        if anti_afk_conn then anti_afk_conn:Disconnect(); anti_afk_conn = nil end
    end
end, 42)
toggle(uScroll, "Fullbright", false, function(on)
    state.fullbright = on
    if on then
        Lighting.Brightness = 2; Lighting.ClockTime = 12; Lighting.GlobalShadows = false; Lighting.FogEnd = 100000
    else
        Lighting.Brightness = orig_lighting.Brightness; Lighting.ClockTime = orig_lighting.ClockTime; Lighting.GlobalShadows = orig_lighting.GlobalShadows; Lighting.FogEnd = orig_lighting.FogEnd
    end
end, 43)
toggle(uScroll, "Click Teleport (L-Alt + Click)", false, function(on) state.click_tp = on end, 44)
toggle(uScroll, "Anti-Fling", false, function(on)
    state.anti_fling = on
    if on then
        if anti_fling_conn then anti_fling_conn:Disconnect() end
        anti_fling_conn = RunService.Heartbeat:Connect(function()
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            for _, child in ipairs(hrp:GetChildren()) do
                if child:IsA("WeldConstraint") or child:IsA("Weld") then
                    local part0 = child.Part0; local part1 = child.Part1
                    if (part0 and part0.Parent ~= char and part0.Parent ~= nil) or (part1 and part1.Parent ~= char and part1.Parent ~= nil) then child:Destroy() end
                end
            end
            local vel = hrp.AssemblyLinearVelocity
            if vel.Magnitude > 100 then hrp.AssemblyLinearVelocity = Vector3.zero end
            local ang_vel = hrp.AssemblyAngularVelocity
            if ang_vel.Magnitude > 50 then hrp.AssemblyAngularVelocity = Vector3.zero end
        end)
    else
        if anti_fling_conn then anti_fling_conn:Disconnect(); anti_fling_conn = nil end
    end
end, 45)
section(uScroll, "Config", 50)
local configOut = make("TextBox", {Size = UDim2.new(1, 0, 0, 60), BackgroundColor3 = COL_PANEL, BorderSizePixel = 0, TextColor3 = COL_TEXT, PlaceholderText = "config code appears here...", PlaceholderColor3 = COL_TEXT_DIM, Text = "", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.Code, TextSize = 10, ClearTextOnFocus = false, LayoutOrder = 51}, uScroll)
corner(configOut, 6)
button(uScroll, "Export config", COL_ACCENT, function()
    local code = export_config()
    configOut.Text = code
    if setclipboard then setclipboard(code) end
end, 52)
local configIn = textbox(uScroll, "paste config code here...", 53, "")
button(uScroll, "Import config", COL_PANEL_ALT, function()
    local ok = import_config(configIn.Text)
    if ok then 
        configOut.Text = "imported. settings applied."
        refresh_all_ui()
    else 
        configOut.Text = "import failed" 
    end
end, 54)
section(uScroll, "Character", 60)
button(uScroll, "Reset character", COL_PANEL_ALT, function()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health = 0 end
end, 61)
button(uScroll, "Rejoin server", COL_DANGER, function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, player)
end, 62)

-- ===== MM2 =====
if is_mm2 then
    local mm2Left, mm2Right = split_two(tabPages["MM2"])
    section(mm2Left, "Info", 1)
    local infoLabel = make("TextLabel", {Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, Text = "Scanning...", TextColor3 = COL_TEXT, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2}, mm2Left)
    task.spawn(function()
        while true do
            task.wait(1)
            if tabPages["MM2"] and tabPages["MM2"].Visible and tabPages["MM2"].Parent then
                local murderer = "None"; local sheriff = "None"
                for _, p in ipairs(Players:GetPlayers()) do
                    local backpack = p:FindFirstChild("Backpack")
                    if backpack then
                        for _, tool in ipairs(backpack:GetChildren()) do
                            if tool.Name == "Knife" then murderer = p.Name end
                            if tool.Name == "Gun" then sheriff = p.Name end
                        end
                    end
                end
                infoLabel.Text = "Murderer: " .. murderer .. "\nSheriff: " .. sheriff
            end
        end
    end)
    toggle(mm2Left, "Auto Shoot Murderer (Sheriff)", false, function(on) state.mm2_auto_shoot = on end, 3)
    toggle(mm2Left, "Auto Grab Gun (Innocent)", false, function(on) state.mm2_auto_grab = on end, 4)
end

-- ===== INPUT HANDLING =====
track(UserInputService.InputBegan:Connect(function(io, gp)
    if gp then return end
    if state.click_tp and io.KeyCode == Enum.KeyCode.LeftAlt and io.UserInputType == Enum.UserInputType.Keyboard then
        local mouse = player:GetMouse()
        if mouse.Target then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) end
        end
    end
    local aim_bind = keybinds.aimbot; local fling_bind = keybinds.fling; local fly_bind = keybinds.fly; local hide_bind = keybinds.hide; local aimlock_bind = keybinds.aimlock
    if io.UserInputType == aim_bind.input and (io.KeyCode == aim_bind.key or aim_bind.input ~= Enum.UserInputType.Keyboard) then
        key_state.aimbot = true
    elseif io.UserInputType == fling_bind.input and (io.KeyCode == fling_bind.key or fling_bind.input ~= Enum.UserInputType.Keyboard) then
        key_state.fling = true
        local tgt = nearest_target()
        if not tgt and state.object_aimbot_enabled then
            local obj = nearest_object()
            if obj then local tp = Players:GetPlayerFromCharacter(obj.Parent); if tp then start_fling(tp) end end
        elseif tgt then
            local tp = Players:GetPlayerFromCharacter(tgt.Parent); if tp then start_fling(tp) end
        end
    elseif io.UserInputType == fly_bind.input and (io.KeyCode == fly_bind.key or fly_bind.input ~= Enum.UserInputType.Keyboard) then
        key_state.fly = not key_state.fly
        if key_state.fly then start_fly(false) else stop_fly() end
    elseif io.UserInputType == hide_bind.input and (io.KeyCode == hide_bind.key or hide_bind.input ~= Enum.UserInputType.Keyboard) then
        main.Visible = not main.Visible
        shadow.Visible = main.Visible
    elseif io.UserInputType == aimlock_bind.input and (io.KeyCode == aimlock_bind.key or aimlock_bind.input ~= Enum.UserInputType.Keyboard) then
        key_state.aimlock = true
    end
end))
track(UserInputService.InputEnded:Connect(function(io)
    local aim_bind = keybinds.aimbot; local fling_bind = keybinds.fling; local aimlock_bind = keybinds.aimlock
    if io.UserInputType == aim_bind.input and (io.KeyCode == aim_bind.key or aim_bind.input ~= Enum.UserInputType.Keyboard) then key_state.aimbot = false end
    if io.UserInputType == fling_bind.input and (io.KeyCode == fling_bind.key or fling_bind.input ~= Enum.UserInputType.Keyboard) then key_state.fling = false end
    if io.UserInputType == aimlock_bind.input and (io.KeyCode == aimlock_bind.key or aimlock_bind.input ~= Enum.UserInputType.Keyboard) then key_state.aimlock = false end
end))
track(UserInputService.WindowFocusReleased:Connect(function()
    key_state.aimbot = false
    key_state.fling = false
    key_state.fly = false
    key_state.aimlock = false
end))

-- ===== MAIN LOOP =====
main_render_conn = RunService.Heartbeat:Connect(function(dt)
    pcall(function()
        camera = Workspace.CurrentCamera
        if not gui.Parent then return end
        
        if state.chams_enabled then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player then apply_chams(p) end
            end
        end
        
        if state.forcefield_enabled then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and not hrp:FindFirstChild("BSS_FF") then
                        local ff = Instance.new("ForceField")
                        ff.Name = "BSS_FF"
                        ff.Visible = true
                        ff.Parent = hrp
                    end
                end
            end
        end
        
        update_esp()
        update_object_esp()
        triggerbot_step()
        
        if state.hitbox_enabled then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player then
                    apply_hitbox_to(p)
                end
            end
        else
            for p, hb in pairs(hitbox_expanded) do
                if hb then hb:Destroy() end
            end
            hitbox_expanded = {}
        end
        
        if state.mm2_auto_shoot and is_mm2 then
            local char = player.Character
            local backpack = player:FindFirstChild("Backpack")
            local hasGun = false
            if backpack then for _, tool in ipairs(backpack:GetChildren()) do if tool.Name == "Gun" then hasGun = true end end end
            if hasGun then
                local murderer_char = nil
                for _, p in ipairs(Players:GetPlayers()) do
                    local b = p:FindFirstChild("Backpack")
                    if b then for _, t in ipairs(b:GetChildren()) do if t.Name == "Knife" then murderer_char = p.Character end end end
                end
                if murderer_char then
                    local hrp = murderer_char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        camera.CFrame = CFrame.lookAt(camera.CFrame.Position, hrp.Position)
                        local tool = char and char:FindFirstChildOfClass("Tool")
                        if tool then pcall(function() tool:Activate() end) end
                    end
                end
            end
        end
        if state.mm2_auto_grab and is_mm2 and not state.grabbing_gun then
            local backpack = player:FindFirstChild("Backpack")
            local gunInBackpack = backpack and backpack:FindFirstChild("Gun")
            if gunInBackpack then
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and not char:FindFirstChild("Gun") then hum:EquipTool(gunInBackpack) end
            else
                local droppedGun = Workspace:FindFirstChild("Gun")
                if droppedGun then
                    local char = player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        state.grabbing_gun = true
                        local original_cf = hrp.CFrame
                        local target_part = droppedGun:IsA("BasePart") and droppedGun or droppedGun:FindFirstChildWhichIsA("BasePart")
                        if target_part then
                            hrp.CFrame = target_part.CFrame
                            task.wait(0.2)
                            local newGun = backpack and backpack:FindFirstChild("Gun")
                            if newGun then local hum = char:FindFirstChildOfClass("Humanoid"); if hum then hum:EquipTool(newGun) end end
                            hrp.CFrame = original_cf
                        end
                        state.grabbing_gun = false
                    end
                end
            end
        end
    end)
end)

-- ===== FINISH LOADING =====
task.wait(1)
loadingBarFill.Size = UDim2.new(1, 0, 1, 0)
loadingSub.Text = "Loaded!"
task.wait(0.5)

tween(loadingFrame, {BackgroundTransparency = 1}, 0.5)
task.delay(0.5, function()
    loadingGui:Destroy()
end)
