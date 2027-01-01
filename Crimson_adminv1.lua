--!nonstrict

--[[
    CRIMSON · client panel (purple sliding menu)
    Novoline reanimation stack ported in-line (stalkie + panels + tricks).
]]

local Players         = game:GetService("Players")
local UIS             = game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local TweenService    = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local Stats           = game:GetService("Stats")
local LP              = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.Crimson then
    warn("[Crimson] already loaded; rejoin to load a new copy")
    return
end

local PURPLE = {
    bg = Color3.fromRGB(22, 16, 34), surf = Color3.fromRGB(32, 22, 50),
    surf2 = Color3.fromRGB(42, 28, 66), accent = Color3.fromRGB(150, 90, 255),
    accent2 = Color3.fromRGB(190, 130, 255), text = Color3.fromRGB(238, 230, 255),
    muted = Color3.fromRGB(160, 140, 200), red = Color3.fromRGB(255, 100, 120),
    green = Color3.fromRGB(120, 255, 170),
}
local ICON = "rbxassetid://11424961500"
local WELCOME_SOUND = ""
local PANEL_W, PANEL_H = 360, 470

local CMD = {}
local PANEL

-- ═══════════ LOADING WINDOW ═══════════
local LOAD: any = { done = false }

do
    local pg = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

    local sg = Instance.new("ScreenGui")
    sg.Name = "CrimsonLoading"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 9999
    sg.Parent = pg

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(300, 200)
    card.BackgroundColor3 = PURPLE.surf
    card.BackgroundTransparency = 0.06
    card.BorderSizePixel = 0
    card.ZIndex = 2
    card.Parent = sg
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

    local stroke = Instance.new("UIStroke")
    stroke.Color = PURPLE.accent
    stroke.Thickness = 1
    stroke.Transparency = 0.45
    stroke.Parent = card

    local ring = Instance.new("Frame")
    ring.Size = UDim2.fromOffset(56, 56)
    ring.Position = UDim2.new(0.5, -28, 0, 16)
    ring.BackgroundColor3 = PURPLE.bg
    ring.BackgroundTransparency = 0.35
    ring.BorderSizePixel = 0
    ring.ZIndex = 3
    ring.Parent = card
    Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)

    local ringStroke = Instance.new("UIStroke")
    ringStroke.Color = PURPLE.accent
    ringStroke.Thickness = 2
    ringStroke.Transparency = 0.2
    ringStroke.Parent = ring

    local spinner = Instance.new("ImageLabel")
    spinner.Size = UDim2.fromOffset(38, 38)
    spinner.AnchorPoint = Vector2.new(0.5, 0.5)
    spinner.Position = UDim2.fromScale(0.5, 0.5)
    spinner.BackgroundTransparency = 1
    spinner.Image = ICON
    spinner.ScaleType = Enum.ScaleType.Fit
    spinner.ZIndex = 4
    spinner.Parent = ring

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 26)
    title.Position = UDim2.new(0, 12, 0, 78)
    title.BackgroundTransparency = 1
    title.Text = "Crimson"
    title.TextColor3 = PURPLE.accent2
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.ZIndex = 3
    title.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -24, 0, 16)
    sub.Position = UDim2.new(0, 12, 0, 104)
    sub.BackgroundTransparency = 1
    sub.Text = "Loading"
    sub.TextColor3 = PURPLE.muted
    sub.Font = Enum.Font.Code
    sub.TextScaled = true
    sub.ZIndex = 3
    sub.Parent = card

    local percent = Instance.new("TextLabel")
    percent.Size = UDim2.new(1, -24, 0, 14)
    percent.Position = UDim2.new(0, 12, 0, 122)
    percent.BackgroundTransparency = 1
    percent.Text = "0%"
    percent.TextColor3 = PURPLE.accent2
    percent.Font = Enum.Font.Code
    percent.TextScaled = true
    percent.ZIndex = 3
    percent.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -48, 0, 6)
    track.Position = UDim2.new(0, 24, 1, -28)
    track.BackgroundColor3 = PURPLE.surf2
    track.BorderSizePixel = 0
    track.ZIndex = 3
    track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = PURPLE.accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 4
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local HOLD = 10
    local elapsed, dots = 0, 0
    local scriptReady = false
    local loadConn

    local function close()
        loadConn:Disconnect()
        sub.Text = "Ready"
        task.wait(0.2)
        local tw = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(card, tw, { BackgroundTransparency = 1 }):Play()
        for _, d in card:GetDescendants() do
            pcall(function()
                if d:IsA("TextLabel") then
                    TweenService:Create(d, tw, { TextTransparency = 1 }):Play()
                elseif d:IsA("ImageLabel") then
                    TweenService:Create(d, tw, { ImageTransparency = 1, BackgroundTransparency = 1 }):Play()
                elseif d:IsA("Frame") then
                    TweenService:Create(d, tw, { BackgroundTransparency = 1 }):Play()
                elseif d:IsA("UIStroke") then
                    TweenService:Create(d, tw, { Transparency = 1 }):Play()
                end
            end)
        end
        task.wait(0.42)
        sg:Destroy()
        if LOAD.onDone then LOAD.onDone() end
    end

    loadConn = RunService.RenderStepped:Connect(function(dt)
        spinner.Rotation = (spinner.Rotation + dt * 260) % 360
        ring.Rotation = spinner.Rotation * -0.35
        ringStroke.Transparency = 0.45 + math.sin(tick() * 4) * 0.25

        if LOAD.done then return end
        elapsed += dt
        local shown = math.clamp(elapsed / HOLD, 0, scriptReady and 1 or 0.99)
        fill.Size = UDim2.new(shown, 0, 1, 0)
        percent.Text = math.floor(shown * 100) .. "%"
        dots = math.floor(elapsed / 0.3) % 4
        sub.Text = "Loading" .. string.rep(".", dots)
        if shown >= 1 then
            LOAD.done = true
            task.spawn(close)
        end
    end)

    LOAD.finish = function()
        scriptReady = true
    end
end

-- ═══════════ HELPERS ═══════════
local function parts()
    local c = LP.Character
    if not c then return nil end
    return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function getTarget(args)
    local q = tostring(args[1] or ""):lower()
    if q == "" then return nil end
    for pass = 1, 4 do
        for _, p in Players:GetPlayers() do
            if p ~= LP then
                local d, n = p.DisplayName:lower(), p.Name:lower()
                if (pass == 1 and d == q) or (pass == 2 and n == q)
                    or (pass == 3 and d:sub(1, #q) == q) or (pass == 4 and n:sub(1, #q) == q) then
                    return p
                end
            end
        end
    end
    return nil
end

local function label(p)
    return p.DisplayName .. " (@" .. p.Name .. ")"
end

local camSaved = nil

local function camTake(subject)
    local cam = workspace.CurrentCamera
    if not cam or not subject then return end
    if camSaved == nil then
        camSaved = { subject = cam.CameraSubject, kind = cam.CameraType }
    end
    if cam.CameraSubject ~= subject then
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = subject
    end
end

local function camGive()
    local cam = workspace.CurrentCamera
    local _, _, h = parts()
    if camSaved and cam then
        cam.CameraSubject = camSaved.subject or h
        cam.CameraType = camSaved.kind
    elseif cam then
        cam.CameraSubject = h
    end
    camSaved = nil
end

-- ═══════════ NOVOLINE env shim ═══════════
-- The reanimation stack was written as a module bundle. These are the four
-- things it expects from the host; everything else it brings itself.
local _NV = {}
do
    local notifyCount = 0
    _NV._nvAny = function(t)
        if type(t) ~= "table" then return nil end
        return next(t)
    end
    _NV._safeLoadstring = function(src)
        local fn, err = loadstring(src)
        if not fn then return nil, err end
        return fn, nil
    end
    _NV.createInstance = function(class, props)
        local o = Instance.new(class)
        for k, v in props do o[k] = v end
        return o
    end
    _NV._nvL = {
        keybindListening = false,
        lp = LP,
        notify = function(title, text)
            notifyCount += 1
            if PANEL and PANEL.log then
                PANEL.log("[" .. tostring(title) .. "] " .. tostring(text), PURPLE.accent2)
            end
        end,
        chordMatches = function(chord, kcName)
            if type(chord) ~= "string" then return false end
            for piece in chord:gmatch("[^+]+") do
                if piece == kcName then return true end
            end
            return false
        end,
        keyInChord = function(v, kcName)
            if type(v) ~= "string" then return false end
            if not v:find("+", 1, true) then return false end
            return v:find(kcName, 1, true) ~= nil
        end,
        applyThemeTo = function() end,
        popRoots = {},
    }
end

-- ═══════════ SERVER BRIDGE ═══════════
local RS = game:GetService("ReplicatedStorage")
local NET = nil

local function getNet()
    if NET and NET.Parent then return NET end
    local n = RS:FindFirstChild("CrimsonRemote")
    if not n then
        local ok, got = pcall(function() return RS:WaitForChild("CrimsonRemote", 3) end)
        n = ok and got or nil
    end
    if not n or not n:IsA("RemoteEvent") then return nil end
    NET = n
    return n
end

local function _serverDo(action, ...)
    local args, n = { ... }, select("#", ...)
    local net = getNet()
    if not net then return end
    pcall(function() net:FireServer(action, unpack(args, 1, n)) end)
end

-- ═══════════ MOVEMENT ═══════════
CMD.help = function()
    if PANEL then PANEL.refreshList() end
    return "List refreshed"
end

CMD.speed = function(a)
    local _, _, h = parts()
    if not h then return "No character" end
    h.WalkSpeed = tonumber(a[1]) or 32
    return "Speed " .. h.WalkSpeed
end

CMD.jump = function(a)
    local _, _, h = parts()
    if not h then return "No character" end
    h.UseJumpPower = true
    h.JumpPower = tonumber(a[1]) or 120
    return "Jump " .. h.JumpPower
end

CMD.tp = function(a)
    local t = getTarget(a)
    local tr = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
    local _, r = parts()
    if not tr then return "No target" end
    if not r then return "No character" end
    r.CFrame = tr.CFrame + tr.CFrame.LookVector * 4
    return "Teleported to " .. label(t)
end
CMD.goto = CMD.tp

CMD.bring = function(a)
    local t = getTarget(a)
    local tr = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
    local _, r = parts()
    if not tr or not r then return "No target" end
    tr.CFrame = r.CFrame + r.CFrame.LookVector * 4
    return "Moved " .. label(t) .. " (only on your screen)"
end

CMD.freeze = function()
    local _, r = parts()
    if not r then return "No character" end
    r.Anchored = not r.Anchored
    return "Frozen " .. (r.Anchored and "on" or "off")
end

CMD.rejoin = function(a)
    local TS = game:GetService("TeleportService")
    local fresh = (a[1] or ""):lower() == "new"
    if fresh then
        local ok, err = pcall(function() TS:Teleport(game.PlaceId, LP) end)
        if not ok then return "Rejoin failed: " .. tostring(err) end
        return "Rejoining a new server…"
    end
    local ok = pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
    if not ok then
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
        return "Same-server rejoin unavailable — sending to a new server"
    end
    return "Rejoining this server…"
end

-- ═══════════ FLY ═══════════
local FLY = { on = false, coupled = false, gyro = nil, vel = nil, conn = nil }

local function flyStop()
    if not FLY.on then return end
    FLY.on = false
    if FLY.conn then FLY.conn:Disconnect(); FLY.conn = nil end
    if FLY.gyro then FLY.gyro:Destroy(); FLY.gyro = nil end
    if FLY.vel then FLY.vel:Destroy(); FLY.vel = nil end
    local _, _, h = parts()
    if h then h.Sit = false end
end

CMD.fly = function()
    if FLY.on then flyStop(); return "Fly off" end
    local _, root, hum = parts()
    if not root or not hum then return "No character" end
    FLY.on, FLY.coupled = true, false
    hum.Sit = true
    local gyro = Instance.new("BodyGyro")
    gyro.MaxTorque = Vector3.new(1000, 1000, 1000)
    gyro.CFrame = root.CFrame
    gyro.Parent = root
    local vel = Instance.new("BodyVelocity")
    vel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    vel.Velocity = Vector3.new(0, 15, 0)
    vel.Parent = root
    FLY.gyro, FLY.vel = gyro, vel
    local mouse = LP:GetMouse()

    FLY.conn = RunService.PreSimulation:Connect(function(dt)
        local cam = workspace.CurrentCamera
        if not root.Parent or not vel.Parent or not cam then flyStop(); return end
        dt = math.min(dt, 0.1)
        local typing = UIS:GetFocusedTextBox() ~= nil
        local function down(k) return not typing and UIS:IsKeyDown(k) end
        local function axis(pos, neg) return (down(pos) and 1 or 0) - (down(neg) and 1 or 0) end
        local cf = cam.CFrame
        local v = vel.Velocity
        v += (cf.LookVector * axis(Enum.KeyCode.W, Enum.KeyCode.S)
            + cf.RightVector * axis(Enum.KeyCode.D, Enum.KeyCode.A)
            + cf.UpVector * axis(Enum.KeyCode.E, Enum.KeyCode.Q)) * 75 * dt
        if FLY.coupled then v = root.CFrame.LookVector * v.Magnitude end
        local braking = down(Enum.KeyCode.X) or down(Enum.KeyCode.Space)
        v *= 1 - 0.6 * dt * (braking and 10 or 1)
        vel.Velocity = v.Magnitude < 0.1 and Vector3.zero or v
        gyro.CFrame = FLY.coupled and cf or CFrame.new(root.Position, mouse.Hit.Position)
    end)
    return "Fly on — WASD, Q/E down/up, Z lock to view, X/Space brake"
end

UIS.InputBegan:Connect(function(i, gp)
    if not gp and FLY.on and i.KeyCode == Enum.KeyCode.Z then
        FLY.coupled = not FLY.coupled
    end
end)

-- ═══════════ NOCLIP ═══════════
local NCLIP = { on = false, conn = nil, saved = {} }

local function noclipStop()
    if not NCLIP.on then return end
    NCLIP.on = false
    NCLIP.conn:Disconnect()
    for part, was in NCLIP.saved do
        if part.Parent then part.CanCollide = was end
    end
    table.clear(NCLIP.saved)
end

CMD.noclip = function()
    if NCLIP.on then noclipStop(); return "Noclip off" end
    if not parts() then return "No character" end
    NCLIP.on = true
    NCLIP.conn = RunService.PreSimulation:Connect(function()
        local c = LP.Character
        if not c then return end
        for _, o in c:GetDescendants() do
            if o:IsA("BasePart") then
                if NCLIP.saved[o] == nil then NCLIP.saved[o] = o.CanCollide end
                o.CanCollide = false
            end
        end
    end)
    return "Noclip on"
end

-- ═══════════ INVIS ═══════════
local NC = { on = false, conn = nil, anchor = nil, pos = Vector3.zero, depth = 0, saved = {} }

local function ncStop(respawned)
    if not NC.on then return end
    NC.on = false
    NC.conn:Disconnect()
    local _, root, hum = parts()
    if not respawned and root and hum then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = CFrame.new(NC.pos + Vector3.new(0, NC.depth, 0))
        for part, was in NC.saved do
            if part.Parent then part.CanCollide = was end
        end
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    local cam = workspace.CurrentCamera
    if cam and hum then cam.CameraSubject = hum end
    if NC.anchor then NC.anchor:Destroy(); NC.anchor = nil end
    table.clear(NC.saved)
end

CMD.invis = function()
    if NC.on then ncStop(); return "Invis off" end
    local char, root, hum = parts()
    local cam = workspace.CurrentCamera
    if not root or not hum or not cam then return "No character" end
    noclipStop()
    flyStop()
    local origin = root.Position
    NC.depth = math.clamp(origin.Y - workspace.FallenPartsDestroyHeight - 50, 20, 500)
    NC.pos = origin - Vector3.new(0, NC.depth, 0)
    NC.on = true
    local a = Instance.new("Part")
    a.Name = "CrimsonCamAnchor"
    a.Anchored, a.CanCollide, a.CanQuery, a.Transparency = true, false, false, 1
    a.Size = Vector3.one
    a.Position = origin
    a.Parent = workspace
    NC.anchor = a
    cam.CameraSubject = a
    NC.conn = RunService.PreSimulation:Connect(function(dt)
        if not root.Parent then return end
        for _, o in char:GetDescendants() do
            if o:IsA("BasePart") then
                if NC.saved[o] == nil then NC.saved[o] = o.CanCollide end
                o.CanCollide = false
            end
        end
        local typing = UIS:GetFocusedTextBox() ~= nil
        local function axis(p, n)
            if typing then return 0 end
            return (UIS:IsKeyDown(p) and 1 or 0) - (UIS:IsKeyDown(n) and 1 or 0)
        end
        local cf = cam.CFrame
        local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        look = look.Magnitude > 0.001 and look.Unit or Vector3.new(0, 0, -1)
        local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
        local move = look * axis(Enum.KeyCode.W, Enum.KeyCode.S)
            + right * axis(Enum.KeyCode.D, Enum.KeyCode.A)
            + Vector3.yAxis * axis(Enum.KeyCode.Space, Enum.KeyCode.LeftShift)
        local spd = (hum and hum.WalkSpeed and hum.WalkSpeed > 0) and hum.WalkSpeed or 16
        if move.Magnitude > 0 then NC.pos += move.Unit * spd * math.min(dt, 0.1) end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(NC.pos) * root.CFrame.Rotation
        a.Position = NC.pos + Vector3.new(0, NC.depth, 0)
        cam.CameraSubject = a
    end)
    return "Invis on — WASD, Space/Shift up/down"
end

CMD.uninvis = function()
    if not NC.on then return "Invis already off" end
    ncStop()
    return "Invis off"
end

-- ═══════════ ANTIVOID / ANTIAFK ═══════════
local antiConn, safeSpot = nil, nil
CMD.antivoid = function()
    if antiConn then antiConn:Disconnect(); antiConn = nil; return "Antivoid off" end
    safeSpot = nil
    antiConn = RunService.Heartbeat:Connect(function()
        local _, r, h = parts()
        if not r or not h or NC.on then return end
        if h.FloorMaterial ~= Enum.Material.Air then safeSpot = r.CFrame; return end
        if safeSpot and (r.Position.Y < safeSpot.Position.Y - 60
            or r.Position.Y < workspace.FallenPartsDestroyHeight + 100) then
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = safeSpot + Vector3.new(0, 3, 0)
        end
    end)
    return "Antivoid on"
end

local afkConn = nil
CMD.antiafk = function()
    if afkConn then afkConn:Disconnect(); afkConn = nil; return "Anti-AFK off" end
    local vu = game:GetService("VirtualUser")
    afkConn = LP.Idled:Connect(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.zero)
    end)
    return "Anti-AFK on"
end

-- ═══════════ ESP ═══════════
local espMap = {}
CMD.esp = function(a)
    local only = a[1] and a[1]:lower() ~= "all" and getTarget(a) or nil
    if a[1] and a[1]:lower() ~= "all" and not only then return "No target" end
    local n = 0
    for _, p in Players:GetPlayers() do
        local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r and (not only or p == only) and not (espMap[p] and espMap[p].Parent) then
            local b = Instance.new("BillboardGui")
            b.Size = UDim2.fromOffset(160, 40)
            b.AlwaysOnTop = true
            b.Parent = r
            local l = Instance.new("TextLabel")
            l.Size = UDim2.fromScale(1, 1)
            l.BackgroundTransparency = 1
            l.Text = p.DisplayName
            l.TextColor3 = PURPLE.accent2
            l.Font = Enum.Font.GothamBold
            l.TextScaled = true
            l.Parent = b
            espMap[p] = b
            n += 1
        end
    end
    return "ESP added " .. n .. " (run again after respawns)"
end

CMD.unesp = function()
    for _, b in espMap do b:Destroy() end
    table.clear(espMap)
    return "ESP off"
end

-- ═══════════ INFINITE BASEPLATE ═══════════
local INF = { conn = nil, tiles = {} }
CMD.infinite = function()
    if INF.conn then
        INF.conn:Disconnect(); INF.conn = nil
        for _, t in INF.tiles do t:Destroy() end
        table.clear(INF.tiles)
        return "Infinite baseplate off"
    end
    local size, last = 2048, 1
    INF.conn = RunService.Heartbeat:Connect(function(dt)
        last += dt
        if last < 0.25 then return end
        last = 0
        local _, r = parts()
        if not r then return end
        local cx, cz = math.floor(r.Position.X / size + 0.5), math.floor(r.Position.Z / size + 0.5)
        for x = cx - 2, cx + 2 do
            for z = cz - 2, cz + 2 do
                local key = x .. ":" .. z
                if not INF.tiles[key] then
                    local p = Instance.new("Part")
                    p.Anchored = true
                    p.Size = Vector3.new(size, 1, size)
                    p.Position = Vector3.new(x * size, 0, z * size)
                    p.Material = Enum.Material.Grass
                    p.Color = Color3.fromRGB(88, 138, 66)
                    p.Parent = workspace
                    INF.tiles[key] = p
                end
            end
        end
    end)
    return "Infinite baseplate on"
end

-- ═══════════ NAME TAG ═══════════
-- hide a player on your screen only; originals are saved so they can be restored
local HIDDEN = {}
do
    local function hideOne(saved, d)
        local prop, value
        if d:IsA("BasePart") or d:IsA("Decal") then prop, value = "Transparency", 1
        elseif d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
            or d:IsA("Highlight") then prop, value = "Enabled", false
        elseif d:IsA("Sound") or d:IsA("AudioPlayer") or d:IsA("AudioDeviceInput") then prop, value = "Volume", 0
        elseif d:IsA("Humanoid") then prop, value = "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None
        else return end
        if saved[d] == nil then saved[d] = { prop = prop, was = d[prop] } end
        if d[prop] ~= value then d[prop] = value end
    end

    -- older voice chat has no AudioDeviceInput, so also try pausing it directly
    local function pauseVoice(p, paused)
        pcall(function()
            game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, paused)
        end)
    end

    local function show(p)
        local saved = HIDDEN[p]
        if not saved then return end
        HIDDEN[p] = nil
        pauseVoice(p, false)
        for d, s in saved do
            pcall(function() d[s.prop] = s.was end)
        end
    end

    -- re-applied every frame so respawns and new accessories stay hidden
    RunService.RenderStepped:Connect(function()
        for p, saved in HIDDEN do
            local mic = p:FindFirstChildOfClass("AudioDeviceInput")
            if mic then pcall(hideOne, saved, mic) end
            local c = p.Character
            if c then
                for _, d in c:GetDescendants() do pcall(hideOne, saved, d) end
            end
        end
    end)
    Players.PlayerRemoving:Connect(show)

    CMD.hide = function(a)
        local t = getTarget(a)
        if not t then return "No player found" end
        if HIDDEN[t] then
            show(t)
            return "Showing " .. label(t)
        end
        HIDDEN[t] = {}
        pauseVoice(t, true)
        return "Hid and muted " .. label(t) .. " (only for you)"
    end

    CMD.unhide = function()
        for p in HIDDEN do show(p) end
        return "Everyone is visible"
    end
end

-- Client GUIs never replicate, so each copy of the script "announces" itself with
-- an almost weightless animation at an unusual speed. Animations do replicate,
-- and other copies look for that signature.
local tagText = "Crimson"
local drawTag
do
    local MARK_R15, MARK_R6 = "507770239", "128777973" -- Roblox wave emotes
    local MARK_SPEED = 0.0137
    local tags = {}
    local mark, markAnimator = nil, nil
    local holder = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

    local function realCharacter()
        local api = _G._reanimAPI
        return (api and api.is_reanimated() and api.get_real_character()) or LP.Character
    end

    local function announce()
        local c = realCharacter()
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if mark and (tagText == "" or animator ~= markAnimator or not mark.IsPlaying) then
            mark:Stop()
            mark = nil
        end
        if mark or tagText == "" or not animator then return end
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. (hum.RigType == Enum.HumanoidRigType.R15 and MARK_R15 or MARK_R6)
        local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
        if not ok then return end
        track.Priority = Enum.AnimationPriority.Core
        track.Looped = true
        track:Play(0.1, 0.001, MARK_SPEED)
        mark, markAnimator = track, animator
    end

    local function runsScript(p)
        local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if not animator then return false end
        for _, track in animator:GetPlayingAnimationTracks() do
            local id = track.Animation and track.Animation.AnimationId:match("%d+$")
            if (id == MARK_R15 or id == MARK_R6) and math.abs(track.Speed - MARK_SPEED) < 0.001 then
                return true
            end
        end
        return false
    end

    local function remove(p)
        if tags[p] then
            tags[p].gui:Destroy()
            tags[p] = nil
        end
    end

    local function teleportTo(p)
        local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local _, r = parts()
        if not tr or not r then return end
        r.AssemblyLinearVelocity = Vector3.zero
        r.CFrame = tr.CFrame + tr.CFrame.LookVector * 4
        if PANEL then PANEL.log("Teleported to " .. label(p), PURPLE.accent2) end
    end

    local function show(p, head, text)
        local tag = tags[p]
        if not tag or not tag.gui.Parent then
            local g = Instance.new("BillboardGui")
            g.Name = "CrimsonTag"
            g.Size = UDim2.fromOffset(170, 44)
            g.StudsOffset = Vector3.new(0, 2.8, 0)
            g.AlwaysOnTop = true
            g.Active = true
            g.ResetOnSpawn = false
            g.Parent = holder -- must live here, not in the head, to be clickable
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.fromScale(1, 1)
            btn.BackgroundColor3 = PURPLE.bg
            btn.BackgroundTransparency = 0.2
            btn.BorderSizePixel = 0
            btn.TextColor3 = PURPLE.accent2
            btn.Font = Enum.Font.GothamBold
            btn.TextScaled = true
            btn.Parent = g
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
            if p ~= LP then btn.Activated:Connect(function() teleportTo(p) end) end
            tag = { gui = g, button = btn }
            tags[p] = tag
        end
        tag.gui.Adornee = head
        tag.button.Text = text .. "\n@" .. p.Name
    end

    drawTag = function()
        announce()
        for _, p in Players:GetPlayers() do
            local head = p.Character and p.Character:FindFirstChild("Head")
            local wanted
            if p == LP then wanted = tagText ~= "" else wanted = runsScript(p) and not HIDDEN[p] end
            if head and wanted then
                show(p, head, p == LP and tagText or "Crimson")
            else
                remove(p)
            end
        end
    end

    Players.PlayerRemoving:Connect(remove)
    task.spawn(function()
        while true do
            task.wait(0.5)
            pcall(drawTag)
        end
    end)
end

CMD.tag = function(a)
    local s = table.concat(a, " ")
    tagText = s:lower() == "off" and "" or (s ~= "" and s or "Crimson")
    drawTag()
    return tagText == "" and "Tag off (others can't see you)" or "Tag: " .. tagText
end

-- ═══════════ CLICK TELEPORT ═══════════
local clickTp = false
CMD.clicktp = function()
    clickTp = not clickTp
    return "Ctrl-click teleport " .. (clickTp and "on" or "off")
end

UIS.InputBegan:Connect(function(i, gp)
    if gp or not clickTp or i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not (UIS:IsKeyDown(Enum.KeyCode.LeftControl)) then return end
    local c, root = parts()
    local cam = workspace.CurrentCamera
    if not root or not cam then return end
    local m = UIS:GetMouseLocation()
    local ray = cam:ViewportPointToRay(m.X, m.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { c }
    local res = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
    if not res then return end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = root.CFrame.Rotation + res.Position + Vector3.new(0, 3.5, 0)
end)

-- ═══════════ SPECTATE ═══════════
local SPECTATE = { target = nil, conn = nil }

local function specStop()
    if SPECTATE.conn then SPECTATE.conn:Disconnect() end
    SPECTATE.conn, SPECTATE.target = nil, nil
    camGive()
end

CMD.spectate = function(a)
    local sub = (a[1] or ""):lower()
    if sub == "off" or sub == "" then
        if not SPECTATE.target then return "Not spectating" end
        local was = SPECTATE.target
        specStop()
        return "Stopped spectating " .. label(was) .. " — camera back on you"
    end
    local t = getTarget(a)
    if not t then return "No player found" end
    if t == LP then
        if SPECTATE.target then specStop() end
        return "Camera back on you"
    end
    if SPECTATE.target == t and SPECTATE.conn then
        specStop()
        return "Stopped spectating " .. label(t) .. " — camera back on you"
    end
    SPECTATE.target = t
    if not SPECTATE.conn then
        SPECTATE.conn = RunService.RenderStepped:Connect(function()
            local cur = SPECTATE.target
            if not cur or not cur.Parent then specStop(); return end
            local c = cur.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local r = c and c:FindFirstChild("HumanoidRootPart")
            camTake(h or r)
        end)
    end
    return "Spectating " .. label(t) .. " — run it again to stop"
end

-- ═══════════ UI BASE ═══════════
local gui = Instance.new("ScreenGui")
gui.Name = "CrimsonPanel"
gui.Enabled = false -- shown when loading finishes
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

local function make(class, props, parent, radius)
    local o = Instance.new(class)
    for k, v in props do o[k] = v end
    if radius then Instance.new("UICorner", o).CornerRadius = UDim.new(0, radius) end
    o.Parent = parent
    return o
end

local dragState = nil
local function makeDraggable(win, header)
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragState = { win = win, start = i.Position, origin = win.Position }
        end
    end)
end
UIS.InputChanged:Connect(function(i)
    if not dragState then return end
    if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local d = i.Position - dragState.start
    dragState.win.Position = dragState.origin + UDim2.fromOffset(d.X, d.Y)
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragState = nil
    end
end)

local RZ = { win = nil }
local function addGrip(win, minW, minH, onResize)
    local grip = make("TextButton", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -22, 1, -22),
        BackgroundTransparency = 1, Text = "◢", TextColor3 = PURPLE.muted,
        TextSize = 12, Font = Enum.Font.GothamBold, ZIndex = 6,
    }, win)
    grip.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            RZ.win, RZ.start, RZ.size = win, i.Position, win.AbsoluteSize
            RZ.minW, RZ.minH, RZ.cb = minW, minH, onResize
        end
    end)
end
UIS.InputChanged:Connect(function(i)
    if not RZ.win then return end
    if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local d = i.Position - RZ.start
    local w = math.max(RZ.minW, RZ.size.X + d.X)
    local h = math.max(RZ.minH, RZ.size.Y + d.Y)
    RZ.win.Size = UDim2.fromOffset(w, h)
    if RZ.cb then RZ.cb(w, h) end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        RZ.win = nil
    end
end)

local function addMinimize(win, header, btn, headerH)
    local savedSize, minimized = nil, false
    local function paint()
        btn.Text = minimized and "▢" or "−"
        for _, c in win:GetChildren() do
            if c:IsA("GuiObject") and c ~= header then c.Visible = not minimized end
        end
        header.Size = minimized and UDim2.new(1, 0, 1, 0) or UDim2.new(1, 0, 0, headerH)
    end
    btn.Activated:Connect(function()
        if minimized then
            minimized = false
            if savedSize then win.Size = savedSize end
        else
            minimized = true
            savedSize = win.Size
            local w = savedSize.X.Offset > 0 and savedSize.X.Offset or 240
            win.Size = UDim2.fromOffset(w, headerH)
        end
        paint()
    end)
end

local log -- assigned in the Output window section

-- ═══════════ ANTI-VC (restored) ═══════════
do
    local AV = { on = false, muted = false, popup = nil, hidden = {} }

    local function vc()
        local ok, s = pcall(function() return game:GetService("VoiceChatService") end)
        return ok and s or nil
    end

    local function setVC(state)
        local s = vc()
        if s then pcall(function() s:EnableVoiceChat(state) end) end
    end

    local function setMute(state)
        AV.muted = state
        local vci = game:FindService("VoiceChatInternal")
        if vci then
            if not pcall(function() vci:SetSelfMute(state) end) then
                pcall(function() vci:SetMuted(state) end)
            end
        end
        pcall(function()
            local adi = LP:FindFirstChild("AudioDeviceInput")
            if adi then adi.Muted = state end
        end)
    end

    local function micRoots()
        local roots = {}
        local pg = (gethui and gethui()) or LP:FindFirstChild("PlayerGui")
        if pg then table.insert(roots, pg) end
        pcall(function()
            local cg = game:GetService("CoreGui")
            if cg then table.insert(roots, cg) end
        end)
        return roots
    end

    local function hideRobloxMic()
        for _, root in ipairs(micRoots()) do
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("GuiObject") and not d:FindFirstAncestor("CrimsonPanel") and AV.hidden[d] == nil then
                    local n = d.Name:lower()
                    if (n:find("mic") or n:find("voice") or n:find("self_view")) and d.Visible then
                        AV.hidden[d] = true
                        d.Visible = false
                    end
                end
            end
        end
    end

    local function restoreRobloxMic()
        for d in AV.hidden do
            if d and d.Parent then pcall(function() d.Visible = true end) end
        end
        table.clear(AV.hidden)
    end

    -- mic button beside Menu (only visible while anti-vc is on)
    local micBtn = make("TextButton", {
        Size = UDim2.fromOffset(84, 40), Position = UDim2.new(0.5, 76, 0, 32),
        BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0,
        Text = "Mic On", TextColor3 = PURPLE.green,
        Font = Enum.Font.GothamBold, TextSize = 16, Visible = false,
    }, gui, 10)
    make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.4 }, micBtn)

    local refresh = function()
        micBtn.Visible = AV.on
        micBtn.Text = AV.muted and "Mic Off" or "Mic On"
        micBtn.TextColor3 = AV.muted and PURPLE.red or PURPLE.green
        if AV.popup then
            local st = AV.popup:FindFirstChild("AVStatus", true)
            local tg = AV.popup:FindFirstChild("AVToggle", true)
            local mt = AV.popup:FindFirstChild("AVMute", true)
            if st then
                st.Text = AV.on and "Voice chat blocked" or "Voice chat normal"
                st.TextColor3 = AV.on and PURPLE.accent2 or PURPLE.muted
            end
            if tg then
                tg.Text = AV.on and "Disable Anti-VC" or "Enable Anti-VC"
                tg.BackgroundColor3 = AV.on and PURPLE.accent or PURPLE.surf2
            end
            if mt then
                mt.Text = AV.muted and "Unmute me" or "Mute me"
                mt.BackgroundColor3 = AV.muted and PURPLE.accent or PURPLE.surf2
            end
        end
    end

    local function setAntiVC(state)
        AV.on = state
        if AV.on then
            task.spawn(function()
                for i = 1, 5 do
                    task.wait(0.05)
                    setVC(i % 2 == 0)
                end
                setVC(false)
            end)
            hideRobloxMic()
        else
            setVC(true)
            restoreRobloxMic()
        end
        refresh()
    end

    local toggleMute = function()
        setMute(not AV.muted)
        refresh()
    end

    local function openAV()
        if AV.popup and AV.popup.Parent then
            AV.popup.Visible = true
            refresh()
            return
        end

        local win = make("Frame", {
            Name = "AntiVC", Size = UDim2.fromOffset(240, 160),
            Position = UDim2.new(0.5, PANEL_W / 2 + 14, 0, 112),
            BackgroundColor3 = PURPLE.surf, BorderSizePixel = 0, Visible = true,
        }, gui, 12)
        make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.5 }, win)

        local header = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, win)
        make("TextLabel", {
            Size = UDim2.new(1, -70, 0, 26), Position = UDim2.fromOffset(10, 4),
            BackgroundTransparency = 1, Text = "Anti-VC", TextColor3 = PURPLE.accent2,
            Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
        }, header)
        local minB = make("TextButton", {
            Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -58, 0, 4),
            BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "−",
            TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16,
        }, header, 6)
        local closeB = make("TextButton", {
            Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -30, 0, 4),
            BackgroundColor3 = PURPLE.red, BorderSizePixel = 0, Text = "×",
            TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16,
        }, header, 6)

        local body = make("Frame", {
            Size = UDim2.new(1, -20, 0, 106), Position = UDim2.fromOffset(10, 40),
            BackgroundTransparency = 1,
        }, win)

        make("TextLabel", {
            Name = "AVStatus", Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
            Text = "Voice chat normal", TextColor3 = PURPLE.muted,
            Font = Enum.Font.Code, TextSize = 14,
        }, body)

        local tg = make("TextButton", {
            Name = "AVToggle", Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 28),
            BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "Enable Anti-VC",
            TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 15,
        }, body, 8)
        local mt = make("TextButton", {
            Name = "AVMute", Size = UDim2.new(1, 0, 0, 32), Position = UDim2.fromOffset(0, 68),
            BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "Mute me",
            TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 14,
        }, body, 8)

        tg.Activated:Connect(function()
            setAntiVC(not AV.on)
            log("Anti-VC " .. (AV.on and "on" or "off"), AV.on and PURPLE.accent2 or PURPLE.muted)
        end)
        mt.Activated:Connect(function()
            toggleMute()
            log("Mic " .. (AV.muted and "muted" or "unmuted"), AV.muted and PURPLE.red or PURPLE.green)
        end)
        closeB.Activated:Connect(function() win.Visible = false end)

        makeDraggable(win, header)
        addMinimize(win, header, minB, 34)
        addGrip(win, 220, 90)

        AV.popup = win
        refresh()
    end

    micBtn.Activated:Connect(function()
        toggleMute()
        log("Mic " .. (AV.muted and "muted" or "unmuted"), AV.muted and PURPLE.red or PURPLE.green)
    end)

    -- keep Roblox's own mic indicator hidden while anti-vc is on
    task.spawn(function()
        while true do
            if AV.on then hideRobloxMic() end
            task.wait(0.5)
        end
    end)

    CMD.antivc = function(a)
        local arg = tostring((a and a[1]) or ""):lower()
        if arg == "on" then setAntiVC(true)
        elseif arg == "off" then setAntiVC(false)
        else setAntiVC(not AV.on) end
        openAV()
        return "Anti-VC " .. (AV.on and "on" or "off") .. " — window opened"
    end

    CMD.mic = function()
        toggleMute()
        return "Mic " .. (AV.muted and "muted" or "unmuted")
    end
end

-- ═══════════ BACKPACK / GHOST ═══════════
local bpStop, ghostStop

local BP_OFFSET   = CFrame.new(0, 1.2, 1.5)
local BP_SMOOTH   = 30
local BP_NOCLIP   = true
local BP_PLATFORM = true
local BP_ANIM_ID  = "rbxassetid://2506281703"

local BP = { on = false, target = nil, conn = nil, pos = nil, saved = {}, track = nil, trackHum = nil }

local function bpNoclip(character, enable)
    if not character or not BP_NOCLIP then return end
    for _, o in ipairs(character:GetDescendants()) do
        if o:IsA("BasePart") then
            if enable then
                if BP.saved[o] == nil then
                    BP.saved[o] = { collide = o.CanCollide, touch = o.CanTouch }
                end
                o.CanCollide = false
                o.CanTouch = false
            elseif BP.saved[o] then
                o.CanCollide = BP.saved[o].collide
                o.CanTouch = BP.saved[o].touch
            end
        end
    end
end

local function bpSitStop()
    if BP.track then
        pcall(function() BP.track:Stop() end)
        pcall(function() BP.track:Destroy() end)
    end
    BP.track, BP.trackHum = nil, nil
end

local function bpSitPlay(character, hum)
    if BP_ANIM_ID == "" or BP.track then return end
    hum = hum or (character and character:FindFirstChildOfClass("Humanoid"))
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = hum
    end
    local anim = Instance.new("Animation")
    anim.AnimationId = BP_ANIM_ID
    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if not ok or not track then return end
    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = true
    pcall(function() track:Play(0.15) end)
    BP.track, BP.trackHum = track, hum
end

bpStop = function()
    if not BP.on then return end
    BP.on = false
    if BP.conn then BP.conn:Disconnect(); BP.conn = nil end
    bpSitStop()
    bpNoclip(LP.Character, false)
    BP.saved = {}
    BP.pos = nil
    BP.target = nil
    local _, root, hum = parts()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

local function bpStart(t)
    BP.on, BP.target = true, t
    BP.pos = nil
    BP.saved = {}
    bpNoclip(LP.Character, true)
    BP.conn = RunService.PreSimulation:Connect(function(dt)
        if not BP.on then return end
        local char, root, hum = parts()
        if not char or not root or not hum then return end
        local tChar = BP.target and BP.target.Character
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        if not tRoot then return end
        local objetivo = tRoot.CFrame * BP_OFFSET
        if BP.pos == nil then
            BP.pos = objetivo.Position
        else
            local alpha = 1 - math.exp(-BP_SMOOTH * dt)
            BP.pos = BP.pos:Lerp(objetivo.Position, alpha)
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if BP_NOCLIP then bpNoclip(char, true) end
        if BP_PLATFORM then hum.PlatformStand = true end
        hum:ChangeState(Enum.HumanoidStateType.Physics)
        if BP_ANIM_ID ~= "" then
            if BP.trackHum ~= hum then bpSitStop() end
            if not BP.track then bpSitPlay(char, hum)
            elseif not BP.track.IsPlaying then
                pcall(function() BP.track:Play(0.15) end)
            end
        end
        local rotacion = objetivo - objetivo.Position
        root.CFrame = CFrame.new(BP.pos) * rotacion
    end)
end

CMD.backpack = function(a)
    local q = (a[1] or ""):lower()
    if BP.on and (q == "" or q == "off" or (BP.target and q == BP.target.Name:lower())) then
        local was = BP.target
        bpStop()
        return "Backpack off" .. (was and (" (left " .. label(was) .. ")") or "")
    end
    if q == "" or q == "off" then return "Usage: !backpack <player>" end
    local t = getTarget(a)
    if not t then return "No player found" end
    if t == LP then return "Can't backpack yourself" end
    ghostStop(); flyStop(); noclipStop(); ncStop()
    if BP.on then
        BP.target, BP.pos = t, nil
    else
        bpStart(t)
    end
    return "On " .. label(t) .. "'s back"
end

local GHOST = {
    on = false, target = nil, conn = nil, saved = {},
    height = nil, pos = nil, smooth = Vector3.zero, start = nil,
}

ghostStop = function()
    if not GHOST.on then return end
    GHOST.on = false
    if GHOST.conn then GHOST.conn:Disconnect(); GHOST.conn = nil end
    local _, root, hum = parts()
    if root then
        for part, was in GHOST.saved do
            if part.Parent then part.CanCollide = was end
        end
        table.clear(GHOST.saved)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if GHOST.start then root.CFrame = CFrame.new(GHOST.start.Position) end
    end
    if hum then
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    camGive()
    GHOST.target, GHOST.height, GHOST.pos, GHOST.start = nil, nil, nil, nil
    GHOST.smooth = Vector3.zero
end

CMD.ghost = function(a)
    local sub = (a[1] or ""):lower()
    if sub == "off" or sub == "" then
        if not GHOST.on then return "Usage: !ghost <player>" end
        local was = GHOST.target
        ghostStop()
        return "Ghost off — back where you started" .. (was and (" (left " .. label(was) .. ")") or "")
    end
    local t = getTarget(a)
    if not t then return "No player found" end
    if t == LP then return "Can't ghost yourself" end
    if GHOST.on then
        if GHOST.target == t then
            ghostStop()
            return "Ghost off — back where you started"
        end
        GHOST.target, GHOST.pos, GHOST.height = t, nil, nil
        GHOST.smooth = Vector3.zero
        return "Ghost following " .. label(t) .. " from below"
    end
    local _, root, hum = parts()
    if not root or not hum then return "No character" end
    bpStop(); flyStop(); noclipStop(); ncStop()
    GHOST.on, GHOST.target = true, t
    GHOST.start = CFrame.new(root.Position)
    GHOST.conn = RunService.PreSimulation:Connect(function(dt)
        if not GHOST.on then return end
        local ch, r, h = parts()
        if not ch or not r or not h then return end
        for _, o in ch:GetDescendants() do
            if o:IsA("BasePart") then
                if GHOST.saved[o] == nil then GHOST.saved[o] = o.CanCollide end
                o.CanCollide = false
            end
        end
        local t2 = GHOST.target
        if not t2 or not t2.Parent then ghostStop(); return end
        local tc = t2.Character
        local tr = tc and tc:FindFirstChild("HumanoidRootPart")
        local th = tc and tc:FindFirstChildOfClass("Humanoid")
        if not tr or not th then return end
        dt = math.min(dt, 0.1)
        if th.FloorMaterial ~= Enum.Material.Air or GHOST.height == nil then
            GHOST.height = tr.Position.Y - 9
        end
        local v = tr.AssemblyLinearVelocity
        GHOST.smooth = GHOST.smooth:Lerp(Vector3.new(v.X, 0, v.Z), 1 - math.exp(-12 * dt))
        local off = GHOST.smooth * 0.5
        if off.Magnitude > 9 then off = off.Unit * 9 end
        local want = Vector3.new(tr.Position.X + off.X, GHOST.height, tr.Position.Z + off.Z)
        GHOST.pos = GHOST.pos and GHOST.pos:Lerp(want, 1 - math.exp(-25 * dt)) or want
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        h:ChangeState(Enum.HumanoidStateType.Physics)
        r.CFrame = CFrame.new(GHOST.pos.X, GHOST.height, GHOST.pos.Z)
        camTake(th)
    end)
    return "Ghost on — following " .. label(t) .. " from below"
end

-- ═══════════ REANIMATION · Novoline stack (in-line) ═══════════
-- Build order mirrors the original module chain:
--   RK = stalkie API  ·  RP = reanimPair  ·  RC = reanimMimic  ·  RB = reanimBlend
--   RM = "reanimTricks" (returned by its chained factory, its internal section
--        runs as part of the same module graph)
-- Every module runs off the shared _NV env shim above.
local REANIM = {}

do
    -- ── RK: stalkie core ──
    local _prev = _G._nv_reanimRunning
    if type(_prev) == "table" and type(_prev.reanimate) == "function" then pcall(_prev.reanimate, false) end
    _G._nv_reanimRunning = nil

    local _nvAny        = _NV._nvAny
    local _nvL          = _NV._nvL
    local _safeLoadstring = _NV._safeLoadstring
    local createInstance = _NV.createInstance

    local stalkie: any = {
        services = {
            players = Players,
            workspace = workspace,
            replicated = RS,
            run_service = RunService,
            user_input_service = UIS,
            http_service = game:GetService("HttpService"),
        },
        flags = { reanimated = false },
        puppet = { weld = nil, parts = {}, active = false, animWasEnabled = false },
        noclip = { on = true, parts = {}, was = {} },
        poles = { active = false, conn = nil, items = {}, hidden = {}, length = 40 },
        pole = { list = {}, skip = {}, render = nil },
        reach = { arms = {}, skip = {}, render = nil, last = nil, step = nil },
        free = { skip = {} },
        trickStep = nil, pairStep = nil, clones = {},
        connections = { hb=nil, died=nil, real_char_child_removed=nil, character_removing=nil,
                        clone_died=nil, clone_char_child_removed=nil, animation_hb=nil },
        real_chars = {},
        callbacks = { on_play=nil, on_stop=nil, on_deactivate=nil },
        animation = {
            cache = {}, load_id = 0,
            state = { is_playing=false, current_url=nil, speed=1.0, keyframes=nil, total_duration=0, elapsed_time=0 },
            original_motor_c0s = {}, joints = {}, ac_joint_map = nil, body = nil,
        },
    }
    local API: any = {}

    local ANIM_CACHE_DIR = "Novoline/anim_cache"
    local function animCachePath(url)
        local h = 0
        for i = 1, #url do h = (h * 31 + string.byte(url, i)) % 2147483647 end
        return ANIM_CACHE_DIR .. "/" .. tostring(h) .. ".lua"
    end
    local function ensureAnimCacheDir()
        pcall(function()
            if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
                if not isfolder("Novoline") then makefolder("Novoline") end
                if not isfolder(ANIM_CACHE_DIR) then makefolder(ANIM_CACHE_DIR) end
            end
        end)
    end
    local function decodeAnimSource(src)
        if type(src) ~= "string" or src == "" then return nil, "empty source" end
        local loaded_fn, load_err = _safeLoadstring(src)
        if not loaded_fn then return nil, "Invalid script from URL. " .. tostring(load_err) end
        local ok2, data = pcall(loaded_fn)
        if not ok2 then return nil, "Script from URL failed to execute. " .. tostring(data) end
        if typeof(data) ~= "table" then return nil, "Script from URL did not return a table." end
        return data, nil
    end
    local function resolveAnimData(url)
        local anim = stalkie.animation
        local cached = anim.cache[url]
        if cached then return cached, nil end
        local path = animCachePath(url)
        if typeof(isfile) == "function" and typeof(readfile) == "function" then
            local okFile, exists = pcall(isfile, path)
            if okFile and exists then
                local okRead, src = pcall(readfile, path)
                if okRead and type(src) == "string" and #src > 0 then
                    local data = decodeAnimSource(src)
                    if data then anim.cache[url] = data; return data, nil end
                end
            end
        end
        local ok1, response = pcall(game.HttpGet, game, url)
        if not ok1 then return nil, "Animation Error: Failed to fetch URL." end
        local data, err = decodeAnimSource(response)
        if not data then return nil, "Animation Error: " .. tostring(err) end
        anim.cache[url] = data
        if typeof(writefile) == "function" and type(response) == "string" then
            ensureAnimCacheDir(); pcall(writefile, path, response)
        end
        return data, nil
    end

    API.preload_animation = function(url)
        if type(url) ~= "string" or url:sub(1, 4) ~= "http" then return false end
        if stalkie.animation.cache[url] then return true end
        return resolveAnimData(url) ~= nil
    end

    -- keyframes from a .txt file or pasted text
    API.load_animation = function(key, src)
        src = src:gsub("^\239\187\191", "")
        if src:match("^%s*{") then src = "return " .. src end
        local fn, err = loadstring(src)
        if not fn then return false, "Could not read it: " .. tostring(err) end
        if not setfenv then return false, "Your executor cannot sandbox text animations" end
        -- the text only gets the types a keyframe table needs
        setfenv(fn, { CFrame = CFrame, Vector3 = Vector3, Enum = Enum, math = math })
        local ok, data = pcall(fn)
        if not ok or type(data) ~= "table" then return false, "It did not return a keyframe table" end
        if data[1] and data[1].Time then data = { anim = data } end
        local frames = data[next(data)]
        if type(frames) ~= "table" or type(frames[1]) ~= "table" or type(frames[1].Time) ~= "number" or type(frames[1].Data) ~= "table" then
            return false, "Expected keyframes with Time and Data"
        end
        stalkie.animation.cache[key] = data
        return true
    end

    local AC_HIERARCHY = {
        { part = "LowerTorso", parent = "HumanoidRootPart" },
        { part = "UpperTorso", parent = "LowerTorso" },
        { part = "Head", parent = "UpperTorso" },
        { part = "LeftUpperArm", parent = "UpperTorso" },
        { part = "LeftLowerArm", parent = "LeftUpperArm" },
        { part = "LeftHand", parent = "LeftLowerArm" },
        { part = "RightUpperArm", parent = "UpperTorso" },
        { part = "RightLowerArm", parent = "RightUpperArm" },
        { part = "RightHand", parent = "RightLowerArm" },
        { part = "LeftUpperLeg", parent = "LowerTorso" },
        { part = "LeftLowerLeg", parent = "LeftUpperLeg" },
        { part = "LeftFoot", parent = "LeftLowerLeg" },
        { part = "RightUpperLeg", parent = "LowerTorso" },
        { part = "RightLowerLeg", parent = "RightUpperLeg" },
        { part = "RightFoot", parent = "RightLowerLeg" },
    }

    local function buildACJointMap(clone)
        local map = {}
        for _, c in clone:GetDescendants() do
            if c:IsA("AnimationConstraint")
            and c.Attachment0 and c.Attachment0.Parent
            and c.Attachment1 and c.Attachment1.Parent then
                map[c.Attachment1.Parent.Name] = {
                    constraint = c,
                    part0 = c.Attachment0.Parent,
                    part1 = c.Attachment1.Parent,
                    att0CF = c.Attachment0.CFrame,
                    att1CF = c.Attachment1.CFrame,
                }
            end
        end
        return map
    end
    local function setACConstraints(clone, enabled)
        for _, c in clone:GetDescendants() do
            if c:IsA("BallSocketConstraint") or c:IsA("AnimationConstraint") then
                pcall(function() c.Enabled = enabled end)
            end
        end
    end
    local function attachPuppet(real_char, clone_char)
        if not (real_char and clone_char) then return end
        local rHRP = real_char:FindFirstChild("HumanoidRootPart")
        local cHRP = clone_char:FindFirstChild("HumanoidRootPart")
        if not (rHRP and cHRP) then return end
        local partsT = {}
        for _, d in real_char:GetDescendants() do
            if d:IsA("BasePart") then
                partsT[d] = { massless = d.Massless, canCollide = d.CanCollide }
                pcall(function() d.Massless = true end)
                if d ~= rHRP then pcall(function() d.CanCollide = false end) end
            end
        end
        local rAnim = real_char:FindFirstChild("Animate")
        if rAnim then stalkie.puppet.animWasEnabled = not rAnim.Disabled; rAnim.Disabled = true end
        local weld = createInstance("Motor6D", {
            Name = "PuppetRoot", Part0 = cHRP, Part1 = rHRP,
            C0 = CFrame.identity, C1 = CFrame.identity, Parent = cHRP,
        })
        stalkie.puppet.weld = weld
        stalkie.puppet.parts = partsT
        stalkie.puppet.active = true
    end
    local function detachPuppet(real_char)
        if stalkie.puppet.weld then pcall(function() stalkie.puppet.weld:Destroy() end) end
        if real_char then
            for d, st in stalkie.puppet.parts do
                if d and d.Parent then
                    pcall(function() d.Massless = st.massless end)
                    pcall(function() d.CanCollide = st.canCollide end)
                end
            end
            local rAnim = real_char:FindFirstChild("Animate")
            if rAnim and stalkie.puppet.animWasEnabled then rAnim.Disabled = false end
        end
        stalkie.puppet.weld, stalkie.puppet.parts, stalkie.puppet.active = nil, {}, false
    end
    local function noclipRestore()
        for part in stalkie.noclip.was do
            if part.Parent then pcall(function() part.CanCollide = true end) end
        end
        table.clear(stalkie.noclip.was)
    end
    local function noclipWatch(model)
        local ps = stalkie.noclip.parts
        for _, d in model:GetDescendants() do
            if d:IsA("BasePart") then ps[#ps + 1] = d end
        end
        return model.DescendantAdded:Connect(function(d)
            if d:IsA("BasePart") then ps[#ps + 1] = d end
        end)
    end
    local function noclipStep()
        local nc = stalkie.noclip
        if not nc.on then return end
        for _, p in nc.parts do
            if p.CanCollide and p.Parent then
                nc.was[p] = true
                pcall(function() p.CanCollide = false end)
            end
        end
    end

    local function get_game_ragdoll_info(enable)
        local place_id = game.PlaceId
        local rep = stalkie.services.replicated
        if place_id == 15546218972 or place_id == 6884319169 then
            local remote = rep:WaitForChild("event_rag", 4)
            if remote then return remote, {"Ball"}, false end
        elseif place_id == 5991163185 then
            local ok, remote = pcall(function() return rep.Remotes.Physics.Ragdoll end)
            if ok and remote then return remote, {}, false end
        elseif place_id == 5683833663 then
            local local_event = rep:WaitForChild("LocalRagdollEvent", 4)
            if local_event then return local_event, {enable}, true end
        elseif place_id == 86382196724726 or game.GameId == 10581310106 then
            local remotes = rep:WaitForChild("Remotes", 4)
            local toggle = remotes and remotes:WaitForChild("RagdollToggle", 4)
            if toggle then return toggle, {enable and "Ball" or false}, false end
            return nil, nil, false
        end
        local function findChild(parent, path)
            local cur = parent
            for part in path:gmatch("[^/]+") do
                if not cur then return nil end
                cur = cur:FindFirstChild(part)
            end
            return cur
        end
        local candidates = {
            "Ragdoll", "RagdollEvent", "event_rag", "Rag", "Ragdolled",
            "Remotes/Ragdoll", "Events/Ragdoll", "Remotes/Physics/Ragdoll",
            "RemoteEvents/Ragdoll", "RemoteEvents/RagdollEvent",
        }
        for _, path in candidates do
            local r = findChild(rep, path)
            if r then
                if r:IsA("BindableEvent") then return r, {enable}, true
                elseif r:IsA("RemoteEvent") or r:IsA("RemoteFunction") then return r, {}, false end
            end
        end
        return nil, nil, false
    end

    local function set_model_transparency(model, transparency)
        if not model then return end
        for _, part in model:GetDescendants() do
            if part:IsA("BasePart") then part.Transparency = transparency end
        end
    end

    local function get_local_player()
        local player = stalkie.services.players.LocalPlayer
        if not player then return "bad argument to 'get_local_player' (LocalPlayer not found; must run in a LocalScript)" end
        return player
    end
    local function get_char(player)
        if typeof(player) ~= "Instance" or not player:IsA("Player") then
            return ("bad argument #1 to 'get_char' (Player expected, got %s)"):format(typeof(player))
        end
        local character = player.Character
        if not character or not character.Parent then
            return ("Player %s has no active character."):format(player.Name)
        end
        return character
    end
    local function clone_char(model)
        if typeof(model) ~= "Instance" then
            return ("bad argument #1 to 'clone_char' (Instance expected, got %s)"):format(typeof(model))
        end
        model.Archivable = true
        local new_clone = model:Clone()
        model.Archivable = false
        new_clone.Name = "Reanimation"
        new_clone.Parent = stalkie.services.workspace
        local _animScript = new_clone:WaitForChild("Animate", 6)
        if _animScript then _animScript.Disabled = true end
        new_clone.Humanoid.RequiresNeck = false
        new_clone.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        if new_clone:FindFirstChildWhichIsA("ForceField") then
            new_clone:FindFirstChildWhichIsA("ForceField"):Destroy()
        end
        return new_clone
    end
    local function fire_remote(remote, is_local, ...)
        if typeof(remote) ~= "Instance" then
            return ("bad argument to 'fire_remote' (Instance expected, got %s)"):format(typeof(remote))
        end
        if is_local then
            if not remote:IsA("BindableEvent") then
                return ("bad argument to 'fire_remote' (BindableEvent expected for local event, got %s)"):format(remote.ClassName)
            end
            remote:Fire(...)
        else
            if not (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction")) then
                return ("bad argument to 'fire_remote' (RemoteEvent or RemoteFunction expected, got %s)"):format(remote.ClassName)
            end
            if remote:IsA("RemoteEvent") then remote:FireServer(...)
            else remote:InvokeServer(...) end
        end
        return nil
    end

    API.get_clone = function(player)
        player = player or get_local_player()
        return typeof(player) ~= "string" and stalkie.clones[player] or nil
    end
    API.get_real_character = function(player)
        player = player or get_local_player()
        return typeof(player) ~= "string" and stalkie.real_chars[player] or nil
    end
    API.get_anim_body = function(player)
        return stalkie.animation.body or API.get_clone(player)
    end
    API.get_original_c0s = function() return stalkie.animation.original_motor_c0s end
    API.is_reanimated = function() return stalkie.flags.reanimated end
    API.set_noclip = function(on)
        stalkie.noclip.on = on == true
        if not stalkie.noclip.on then noclipRestore() end
    end
    API.get_noclip = function() return stalkie.noclip.on end
    API.set_animation_speed = function(speed) stalkie.animation.state.speed = tonumber(speed) or 1.0 end
    API.set_animation_dir = function(dir) stalkie.animation.state.dir = (tonumber(dir) or 1) < 0 and -1 or 1 end
    API.set_animation_paused = function(paused) stalkie.animation.state.paused = paused and true or false end
    API.set_animation_hold = function(on) stalkie.animation.state.hold = on and true or false end
    API.get_animation_time = function()
        local st = stalkie.animation.state
        if not st.is_playing or (st.total_duration or 0) <= 0 then return nil end
        return st.elapsed_time, st.total_duration, st.current_url
    end
    API.set_animation_time = function(t)
        local st = stalkie.animation.state
        if not st.is_playing or (st.total_duration or 0) <= 0 then return end
        st.elapsed_time = math.clamp(tonumber(t) or 0, 0, st.total_duration - 1e-3)
    end
    API.on_animation_play = function(cb) if type(cb)=="function" then stalkie.callbacks.on_play=cb end end
    API.on_animation_stop = function(cb) if type(cb)=="function" then stalkie.callbacks.on_stop=cb end end
    API.on_deactivate = function(cb) if type(cb)=="function" then stalkie.callbacks.on_deactivate=cb end end
    API.is_animation_playing = function()
        return stalkie.animation.state.is_playing, stalkie.animation.state.current_url
    end
    API.cancel_pending = function()
        stalkie.animation.load_id = (stalkie.animation.load_id or 0) + 1
    end

    API.stop_animation = function(keep)
        local stopped_url = stalkie.animation.state.current_url
        if API.blend then API.blend.cancel() end
        if stalkie.connections.animation_hb then
            stalkie.connections.animation_hb:Disconnect()
            stalkie.connections.animation_hb = nil
        end
        local _kept = stalkie.animation.state
        stalkie.animation.state = { is_playing=false, current_url=nil, speed=_kept.speed, dir=_kept.dir,
                                    paused=_kept.paused, keyframes=nil, total_duration=0, elapsed_time=0 }
        local player = get_local_player()
        if typeof(player) == "string" then return end
        local cc = API.get_clone(player)
        if cc then
            for motor, orig_c0 in stalkie.animation.original_motor_c0s do
                if not keep and motor and motor.Parent then motor.C0 = orig_c0 end
            end
            if stalkie.animation.ac_joint_map then
                for _, jd in stalkie.animation.ac_joint_map do
                    if not keep and jd.constraint and jd.constraint.Parent then
                        pcall(function() jd.constraint.Transform = CFrame.identity end)
                    end
                end
            end
            local cas = cc:FindFirstChild("Animate")
            if cas then cas.Enabled = true end
        end
        if stopped_url and stalkie.callbacks.on_stop then pcall(stalkie.callbacks.on_stop, stopped_url) end
    end

    API.reanimate = function(bool, remote, args)
        if bool ~= true and bool ~= false then
            return ("bad argument #1 to 'reanimate' (boolean expected, got %s)"):format(typeof(bool))
        end
        local player = get_local_player()
        if typeof(player) == "string" then return player end
        local is_local_event = false
        if not remote then
            local game_remote, game_args, is_local = get_game_ragdoll_info(bool)
            if game_remote then remote=game_remote; args=game_args; is_local_event=is_local end
        end
        if bool then
            if stalkie.flags.reanimated then return "Already reanimated." end
            local real_char = get_char(player)
            if typeof(real_char) == "string" then return real_char end
            if not real_char:FindFirstChild("Humanoid") then return "Real character is missing a Humanoid." end
            local real_hrp = real_char:FindFirstChild("HumanoidRootPart")
            if not real_hrp then return "Real character is missing a HumanoidRootPart, cannot reanimate." end
            stalkie.real_chars[player] = real_char
            local cloned_char = clone_char(real_char)
            if typeof(cloned_char) == "string" then return cloned_char end
            if not cloned_char:FindFirstChild("Humanoid") then return "Cloned character failed to create or is missing a Humanoid." end
            stalkie.clones[player] = cloned_char
            set_model_transparency(cloned_char, 1)
            local player_gui = player:FindFirstChildWhichIsA("PlayerGui")
            local _guisFlipped = {}
            if player_gui then
                for _, screenGui in player_gui:GetChildren() do
                    if screenGui:IsA("ScreenGui") and screenGui.ResetOnSpawn then
                        screenGui.ResetOnSpawn = false; _guisFlipped[screenGui] = true
                    end
                end
            end
            if stalkie.destroyBehavior == nil and typeof(sethiddenproperty) == "function" then
                pcall(function()
                    stalkie.destroyBehavior = gethiddenproperty(stalkie.services.workspace, "PlayerCharacterDestroyBehavior")
                    sethiddenproperty(stalkie.services.workspace, "PlayerCharacterDestroyBehavior", Enum.PlayerCharacterDestroyBehavior.Disabled)
                end)
            end
            player.Character = cloned_char
            if real_char.Parent == nil then pcall(function() real_char.Parent = stalkie.services.workspace end) end
            local _realHum = real_char:FindFirstChildOfClass("Humanoid")
            if _realHum then pcall(function() _realHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end) end
            local _camHum = cloned_char:WaitForChild("Humanoid", 6)
            if _camHum then stalkie.services.workspace.CurrentCamera.CameraSubject = _camHum end
            local _animS2 = cloned_char:WaitForChild("Animate", 6)
            if _animS2 then _animS2.Disabled = true ; _animS2.Disabled = false end
            local anim_body = (not remote) and real_char or cloned_char
            stalkie.animation.body = anim_body
            table.clear(stalkie.animation.original_motor_c0s)
            table.clear(stalkie.animation.joints)
            local hasMotor6D = false
            for _, descendant in anim_body:GetDescendants() do
                if descendant:IsA("Motor6D") and descendant.Part1 then
                    hasMotor6D = true
                    stalkie.animation.joints[descendant.Part1.Name] = descendant
                    stalkie.animation.original_motor_c0s[descendant] = descendant.C0
                end
            end
            if not hasMotor6D then
                stalkie.animation.ac_joint_map = buildACJointMap(anim_body)
            else
                stalkie.animation.ac_joint_map = nil
            end
            if player_gui then
                for _, screenGui in player_gui:GetChildren() do
                    if screenGui:IsA("ScreenGui") and _guisFlipped[screenGui] then screenGui.ResetOnSpawn=true end
                end
            end
            local real_humanoid = real_char.Humanoid
            local cloned_humanoid = cloned_char.Humanoid
            if real_humanoid and real_humanoid.Parent then real_humanoid.Health = real_humanoid.MaxHealth end
            for _, dt2 in {0.1, 0.5, 1.0} do
                task.delay(dt2, function()
                    if real_humanoid and real_humanoid.Parent and stalkie.flags.reanimated then
                        real_humanoid.Health = real_humanoid.MaxHealth
                    end
                end)
            end
            pcall(function() real_humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
            pcall(function()
                real_humanoid.HealthChanged:Connect(function(hp)
                    if stalkie.flags.reanimated and real_humanoid and real_humanoid.Parent
                    and hp < real_humanoid.MaxHealth then
                        real_humanoid.Health = real_humanoid.MaxHealth
                    end
                end)
            end)
            if cloned_humanoid then
                pcall(function() cloned_humanoid.BreakJointsOnDeath = false end)
                pcall(function()
                    cloned_humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead,       false)
                    cloned_humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    cloned_humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,     false)
                    cloned_humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,     false)
                end)
                pcall(function()
                    cloned_humanoid.HealthChanged:Connect(function(hp)
                        if stalkie.flags.reanimated and cloned_humanoid and cloned_humanoid.Parent
                        and hp < cloned_humanoid.MaxHealth then
                            cloned_humanoid.Health = cloned_humanoid.MaxHealth
                        end
                    end)
                end)
                pcall(function()
                    cloned_humanoid.StateChanged:Connect(function(_, new)
                        local bad = new == Enum.HumanoidStateType.Dead
                                 or new == Enum.HumanoidStateType.Ragdoll
                                 or new == Enum.HumanoidStateType.Physics
                                 or new == Enum.HumanoidStateType.FallingDown
                        if bad and stalkie.flags.reanimated
                        and cloned_humanoid and cloned_humanoid.Parent then
                            cloned_humanoid.Health = cloned_humanoid.MaxHealth
                            pcall(function() cloned_humanoid:ChangeState(Enum.HumanoidStateType.Running) end)
                        end
                    end)
                end)
            end

            stalkie.connections.hb = stalkie.services.run_service.Heartbeat:Connect(function()
                if real_char and real_char.Parent == nil then
                    pcall(function() real_char.Parent = stalkie.services.workspace end)
                end
                if not real_char or not real_char.Parent or not cloned_char or not cloned_char.Parent then
                    API.reanimate(false, remote, args); return
                end
                local mouse_behavior = stalkie.services.user_input_service.MouseBehavior
                local is_panning = stalkie.services.user_input_service:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
                local hrp = cloned_char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local bg = hrp:FindFirstChild("ShiftLockGyro")
                    if not bg then
                        bg = createInstance("BodyGyro", { Name = "ShiftLockGyro", P = 5000, D = 300,
                                                          MaxTorque = Vector3.new(0,0,0), Parent = hrp })
                    end
                    if mouse_behavior==Enum.MouseBehavior.LockCenter and not is_panning then
                        local cam = stalkie.services.workspace.CurrentCamera
                        if cam then
                            local look = cam.CFrame.LookVector
                            local hzLook = Vector3.new(look.X,0,look.Z)
                            if hzLook.Magnitude > 0.001 then
                                bg.MaxTorque = Vector3.new(400000,400000,400000)
                                bg.CFrame = CFrame.new(Vector3.new(), hzLook)
                            end
                        end
                    else
                        bg.MaxTorque = Vector3.new(0, 0, 0)
                    end
                end
                if stalkie.trickStep then pcall(stalkie.trickStep) end
                if not stalkie.puppet.active then
                    local skip = stalkie.pole.skip
                    local reachSkip = stalkie.reach.skip
                    local freeSkip = stalkie.free.skip
                    for _, p in real_char:GetChildren() do
                        local clone_part = cloned_char:FindFirstChild(p.Name)
                        if p:IsA("BasePart") and clone_part and not skip[p] and not reachSkip[p] and not freeSkip[p] then
                            p.CFrame=clone_part.CFrame; p.Velocity=Vector3.new()
                        end
                    end
                    if stalkie.pairStep then
                        pcall(stalkie.pairStep, real_char, cloned_char, function(p) return skip[p] or reachSkip[p] or freeSkip[p] end)
                    end
                    local poles = stalkie.pole.list
                    local rroot = _nvAny(poles) and real_hrp and real_hrp.Parent and real_hrp.AssemblyRootPart
                    for _, entry in poles do
                        local base = entry.base
                        for _, it in base and entry.items or {} do
                            local part = it.part
                            if part.Parent and part.AssemblyRootPart ~= rroot then
                                part.CFrame = base * it.offset
                                part.AssemblyLinearVelocity = Vector3.zero
                                part.AssemblyAngularVelocity = Vector3.zero
                            end
                        end
                    end
                    if _nvAny(stalkie.reach.arms) and stalkie.reach.step then stalkie.reach.step(false) end
                end
                if real_humanoid and real_humanoid.Parent and real_humanoid.Health < real_humanoid.MaxHealth then
                    real_humanoid.Health = real_humanoid.MaxHealth
                end
                if cloned_humanoid and cloned_humanoid.Parent and cloned_humanoid.Health < cloned_humanoid.MaxHealth then
                    cloned_humanoid.Health = cloned_humanoid.MaxHealth
                end
            end)
            task.delay(1.5, function()
                if not stalkie.flags.reanimated then return end
                stalkie.connections.died = real_humanoid.Died:Connect(function()
                    API.reanimate(false, remote, args)
                end)
                stalkie.connections.real_char_child_removed = real_char.ChildRemoved:Connect(function(child)
                    if child==real_humanoid or child==real_hrp then API.reanimate(false,remote,args) end
                end)
            end)
            stalkie.connections.clone_char_child_removed = cloned_char.ChildRemoved:Connect(function(child)
                if child==cloned_humanoid then API.reanimate(false,remote,args) end
            end)
            stalkie.connections.clone_died = cloned_humanoid.Died:Connect(function()
                task.delay(0.35, function()
                    if not stalkie.flags.reanimated then return end
                    if not cloned_humanoid or not cloned_humanoid.Parent then
                        API.reanimate(false, remote, args)
                    end
                end)
            end)
            stalkie.connections.character_removing = player.CharacterRemoving:Connect(function(cbr)
                if cbr == cloned_char then API.reanimate(false, remote, args) end
            end)
            table.clear(stalkie.noclip.parts)
            stalkie.connections.noclip_real = noclipWatch(real_char)
            stalkie.connections.noclip_clone = noclipWatch(cloned_char)
            stalkie.connections.noclip = stalkie.services.run_service.Stepped:Connect(noclipStep)
            if remote then
                pcall(fire_remote, remote, is_local_event, unpack(args or {}))
            else
                attachPuppet(real_char, cloned_char)
            end
            stalkie.flags.reanimated = true
            _G._nv_reanimRunning = API
        else
            if not stalkie.flags.reanimated then
                for key, conn in stalkie.connections do
                    if conn and type(conn) == "table" and type(conn.Disconnect) == "function" then
                        pcall(conn.Disconnect, conn); stalkie.connections[key] = nil
                    end
                end
                return nil
            end
            if API.trick_clear then pcall(API.trick_clear) end
            API.set_arm_poles(false)
            API.pole_clear()
            API.reach_clear()
            API.stop_animation()
            detachPuppet(stalkie.real_chars[player])
            noclipRestore()
            stalkie.animation.body = nil
            do
                local _cc_off = API.get_clone(player)
                if _cc_off and stalkie.animation.ac_joint_map then
                    setACConstraints(_cc_off, true)
                    stalkie.animation.ac_joint_map = nil
                end
            end
            if remote then pcall(fire_remote, remote, is_local_event, unpack(args or {})) end
            for key, connection in stalkie.connections do
                if connection then connection:Disconnect(); stalkie.connections[key]=nil end
            end
            local cc2 = stalkie.clones[player]
            local rc2 = stalkie.real_chars[player]
            local _savedHRPCF = nil
            if cc2 and cc2.Parent then
                local _cHRP = cc2:FindFirstChild("HumanoidRootPart")
                if _cHRP then _savedHRPCF = _cHRP.CFrame end
            end
            if rc2 and rc2.Parent then
                set_model_transparency(rc2, 0)
                local hrp2 = rc2:FindFirstChild("HumanoidRootPart")
                if hrp2 then hrp2.Transparency=1 end
                local pg2 = player:FindFirstChildWhichIsA("PlayerGui")
                local _guisFlipped2 = {}
                if pg2 then
                    for _, screenGui in pg2:GetChildren() do
                        if screenGui:IsA("ScreenGui") and screenGui.ResetOnSpawn then
                            screenGui.ResetOnSpawn = false; _guisFlipped2[screenGui] = true
                        end
                    end
                end
                player.Character = rc2
                if cc2 then pcall(function() cc2:Destroy() end); stalkie.clones[player]=nil end
                local crh2 = rc2:FindFirstChild("Humanoid")
                if crh2 then stalkie.services.workspace.CurrentCamera.CameraSubject=crh2 end
                if _savedHRPCF then
                    local _snapCF = _savedHRPCF
                    local _snapRC = rc2
                    task.spawn(function()
                        local t0 = tick()
                        while tick() - t0 < 0.5 do
                            task.wait()
                            local h = _snapRC and _snapRC.Parent and _snapRC:FindFirstChild("HumanoidRootPart")
                            if not h then break end
                            h.CFrame = _snapCF
                            pcall(function() h.Velocity = Vector3.new() end)
                            pcall(function() h.AssemblyLinearVelocity = Vector3.new() end)
                        end
                        if not (_snapRC and _snapRC.Parent) then return end
                        local wrapLayers = {}
                        for _, desc in _snapRC:GetDescendants() do
                            if desc:IsA("WrapLayer") then
                                wrapLayers[#wrapLayers + 1] = desc
                                pcall(function() desc.Enabled = false end)
                            end
                        end
                        task.defer(function()
                            for _, wl in wrapLayers do
                                pcall(function() if wl and wl.Parent then wl.Enabled = true end end)
                            end
                        end)
                        for _, child in _snapRC:GetChildren() do
                            if child:IsA("Accessory") then
                                local handle = child:FindFirstChild("Handle")
                                if handle then
                                    local weld = handle:FindFirstChildWhichIsA("Weld")
                                               or handle:FindFirstChildWhichIsA("AccessoryWeld")
                                    if weld and weld.Part1 and weld.Part1.Parent then
                                        pcall(function()
                                            handle.CFrame = weld.Part1.CFrame * weld.C1 * weld.C0:Inverse()
                                        end)
                                    end
                                end
                            end
                        end
                    end)
                end
                if pg2 then
                    for _, screenGui in pg2:GetChildren() do
                        if screenGui:IsA("ScreenGui") and _guisFlipped2[screenGui] then screenGui.ResetOnSpawn=true end
                    end
                end
            end
            stalkie.real_chars[player] = nil
            if stalkie.destroyBehavior ~= nil then
                pcall(sethiddenproperty, stalkie.services.workspace, "PlayerCharacterDestroyBehavior", stalkie.destroyBehavior)
                stalkie.destroyBehavior = nil
            end
            if stalkie.callbacks.on_deactivate then pcall(stalkie.callbacks.on_deactivate) end
            stalkie.flags.reanimated = false
            if _G._nv_reanimRunning == API then _G._nv_reanimRunning = nil end
        end
        return nil
    end

    API.play_animation = function(url, speed)
        if not stalkie.flags.reanimated then return "Cannot play animation, not reanimated." end
        local player = get_local_player()
        if typeof(player) == "string" then return player end
        local cc = stalkie.animation.body or API.get_clone(player)
        if not cc then return "Cannot play animation, clone character not found." end
        if stalkie.animation.state.is_playing and stalkie.animation.state.current_url==url then
            API.stop_animation(); return
        end
        local anim = stalkie.animation
        anim.load_id = (anim.load_id or 0) + 1
        local loadId = anim.load_id
        local keyframe_data, resolveErr = resolveAnimData(url)
        if loadId ~= anim.load_id then return end
        if not keyframe_data then return resolveErr or "Animation Error: Failed to load." end
        local keyframes = keyframe_data[_nvAny(keyframe_data)]
        if not keyframes or #keyframes==0 then return "No keyframes array found for animation URL: "..url end

        local blendFrom, blendCarried, blendSrc
        if API.blend_capture then blendFrom, blendCarried, blendSrc = API.blend_capture() end
        API.stop_animation(blendFrom ~= nil and next(blendFrom) ~= nil)
        if loadId ~= anim.load_id then return end
        local ctrl = cc:FindFirstChildOfClass("Humanoid") or cc:FindFirstChildOfClass("AnimationController")
        if ctrl then
            local tracks = ctrl:GetPlayingAnimationTracks()
            if tracks then for _, track in tracks do track:Stop(0) end end
        end
        local cas = cc:FindFirstChild("Animate")
        if cas then cas.Enabled = false end
        anim.state.speed = tonumber(speed) or 1.0
        anim.state.dir = anim.state.dir or 1
        anim.state.keyframes = keyframes
        anim.state.is_playing = true
        anim.state.current_url = url
        anim.state.total_duration = keyframes[#keyframes].Time
        if anim.state.total_duration<=0 then API.stop_animation(); return end
        anim.state.elapsed_time = 0
        local hasMotor6D_pa = _nvAny(anim.joints) ~= nil
        if not hasMotor6D_pa then
            anim.ac_joint_map = buildACJointMap(cc)
            if not (anim.ac_joint_map and _nvAny(anim.ac_joint_map)) then anim.ac_joint_map = nil end
        end
        local blend = API.blend
        if blend then
            local st = anim.state
            blend.start(blendFrom, blendCarried, blendSrc)
            blend.source = {
                kfs = keyframes, total = st.total_duration,
                at = function() return st.elapsed_time end,
                rate = function() return (st.paused or st.hold) and 0 or (st.speed or 1) * (st.dir or 1) end,
            }
        end
        if stalkie.callbacks.on_play then pcall(stalkie.callbacks.on_play, anim.state.current_url) end
        local _animCC = cc
        local _animEvent = anim.ac_joint_map and stalkie.services.run_service.PreSimulation
            or stalkie.services.run_service.Heartbeat
        local _animAnimator = anim.ac_joint_map and (function()
            local h = _animCC:FindFirstChildOfClass("Humanoid") or _animCC:FindFirstChildOfClass("AnimationController")
            return h and h:FindFirstChildOfClass("Animator")
        end)() or nil
        stalkie.connections.animation_hb = _animEvent:Connect(function(dt)
            if not anim.state.is_playing then return end
            if not _animCC or not _animCC.Parent then API.stop_animation(); return end
            if not anim.state.paused and not anim.state.hold then
                local dir = anim.state.dir or 1
                anim.state.elapsed_time = (anim.state.elapsed_time + dt * anim.state.speed * dir) % anim.state.total_duration
            end
            local kfs = anim.state.keyframes
            local t = anim.state.elapsed_time
            local lo, hi = 1, #kfs - 1
            while lo < hi do
                local mid = math.floor((lo + hi + 1) / 2)
                if kfs[mid].Time <= t then lo = mid else hi = mid - 1 end
            end
            local cf = kfs[lo]
            local nf = kfs[lo + 1] or kfs[1]
            local fd = nf.Time - cf.Time
            if fd <= 0 then fd = (anim.state.total_duration - cf.Time) + nf.Time end
            local segElapsed = t - cf.Time
            if segElapsed < 0 then segElapsed = segElapsed + anim.state.total_duration end
            local alpha = math.clamp(segElapsed / fd, 0, 1)
            if anim.ac_joint_map then
                if _animAnimator and _animAnimator.EvaluationThrottled then return end
                local blending = blend and blend.step(dt)
                for _, entry in AC_HIERARCHY do
                    local jd = anim.ac_joint_map[entry.part]
                    if jd and jd.constraint and jd.constraint.Parent then
                        local poseCF = CFrame.identity
                        if cf.Data and cf.Data[entry.part] then
                            local p = cf.Data[entry.part]
                            local np = nf.Data and nf.Data[entry.part]
                            poseCF = (np ~= nil) and p:Lerp(np, alpha) or p
                        end
                        if blending then poseCF = blend.mix(entry.part, poseCF) end
                        jd.constraint.Transform = poseCF
                    end
                end
            else
                local blending = blend and blend.step(dt)
                for partName, pose_cf in cf.Data do
                    local motor = anim.joints[partName]
                    if motor and anim.original_motor_c0s[motor] then
                        local orig = anim.original_motor_c0s[motor]
                        local np = nf.Data and nf.Data[partName]
                        local pose = np and pose_cf:Lerp(np,alpha) or pose_cf
                        if blending then pose = blend.mix(partName, pose) end
                        motor.C0 = orig*pose
                    end
                end
                if blending then
                    blend.rest(function(name, pose)
                        local motor = anim.joints[name]
                        local orig = motor and anim.original_motor_c0s[motor]
                        if orig and motor.Parent then motor.C0 = orig*pose end
                    end)
                end
            end
        end)
        return nil
    end

    local ARM_SETS = {
        r15 = {
            { pole = "LeftUpperArm",  hide = { "LeftLowerArm", "LeftHand" } },
            { pole = "RightUpperArm", hide = { "RightLowerArm", "RightHand" } },
        },
        r6 = {
            { pole = "Left Arm",  hide = {} },
            { pole = "Right Arm", hide = {} },
        },
    }
    local function findMotorByPart1(char, name)
        for _, d in char:GetDescendants() do
            if d:IsA("Motor6D") and d.Part1 and d.Part1.Name == name then return d end
        end
        return nil
    end

    API.are_arms_poles = function() return stalkie.poles.active end
    API.set_arm_poles = function(enable, length)
        local player = get_local_player()
        if typeof(player) == "string" then return player end
        local rc = stalkie.real_chars[player]
        if enable then
            if not stalkie.flags.reanimated then return "Cannot make poles, not reanimated." end
            if not (rc and rc.Parent) then return "Reanimated body not found." end
            if stalkie.poles.active then return end
            local L = math.max(4, tonumber(length) or stalkie.poles.length)
            stalkie.poles.length = L
            local isR6 = rc:FindFirstChild("Torso") ~= nil and rc:FindFirstChild("Left Arm") ~= nil
            local sets = isR6 and ARM_SETS.r6 or ARM_SETS.r15
            local items, hidden = {}, {}
            for _, set in sets do
                local part = rc:FindFirstChild(set.pole)
                local motor = findMotorByPart1(rc, set.pole)
                if part and part:IsA("BasePart") and motor then
                    items[#items+1] = {
                        part = part, motor = motor, origSize = part.Size, origC0 = motor.C0,
                        anchorC0 = motor.C0, origCanCollide = part.CanCollide,
                    }
                    pcall(function()
                        part.Size = Vector3.new(part.Size.X, L, part.Size.Z)
                        part.CanCollide = false
                    end)
                end
                for _, hn in set.hide do
                    local hp = rc:FindFirstChild(hn)
                    if hp and hp:IsA("BasePart") then
                        hidden[#hidden+1] = { part = hp, t = hp.Transparency }
                        pcall(function() hp.Transparency = 1 end)
                    end
                end
            end
            if #items == 0 then return "No arm parts found to convert." end
            stalkie.poles.items = items
            stalkie.poles.hidden = hidden
            stalkie.poles.active = true
            stalkie.poles.conn = stalkie.services.run_service.Heartbeat:Connect(function()
                if not stalkie.flags.reanimated then API.set_arm_poles(false); return end
                local down = Vector3.new(0, L * 0.5, 0)
                for _, it in stalkie.poles.items do
                    local m = it.motor
                    if m and m.Parent and m.Part0 and m.Part1 then
                        local shoulder = m.Part0.CFrame * it.anchorC0
                        local targetCF = CFrame.new(shoulder.Position - down)
                        if stalkie.puppet.active then
                            m.C0 = m.Part0.CFrame:Inverse() * targetCF * m.C1
                        else
                            pcall(function() it.part.CFrame = targetCF end)
                        end
                    end
                end
            end)
        else
            if stalkie.poles.conn then pcall(function() stalkie.poles.conn:Disconnect() end); stalkie.poles.conn = nil end
            for _, it in stalkie.poles.items do
                if it.part and it.part.Parent then
                    pcall(function() it.part.Size = it.origSize end)
                    pcall(function() it.part.CanCollide = it.origCanCollide end)
                end
                if it.motor and it.motor.Parent then pcall(function() it.motor.C0 = it.origC0 end) end
            end
            for _, h in stalkie.poles.hidden do
                if h.part and h.part.Parent then pcall(function() h.part.Transparency = h.t end) end
            end
            stalkie.poles.items, stalkie.poles.hidden, stalkie.poles.active = {}, {}, false
        end
        return nil
    end

    local POLE_LIMBS = {
        rightArm = {r15 = {"RightUpperArm", "RightLowerArm", "RightHand"}, r6 = {"Right Arm"}},
        leftArm = {r15 = {"LeftUpperArm", "LeftLowerArm", "LeftHand"}, r6 = {"Left Arm"}},
        rightLeg = {r15 = {"RightUpperLeg", "RightLowerLeg", "RightFoot"}, r6 = {"Right Leg"}},
        leftLeg = {r15 = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"}, r6 = {"Left Leg"}},
    }
    local POLE_FLIP = CFrame.Angles(math.pi, 0, 0)

    local function poleLayout(partsT, height)
        local list = {}
        local bottom, middle, top = partsT[1], partsT[2], partsT[3]
        if not bottom then return list, 0 end
        local floor = bottom.Size.Y + (middle and middle.Size.Y or 0) + (top and top.Size.Y or 0)
        height = math.max(tonumber(height) or 0, floor)
        list[1] = {part = bottom, offset = CFrame.new(0, bottom.Size.Y * 0.5, 0) * POLE_FLIP}
        local tip = top and top.Size.Y or 0
        if middle then
            list[#list + 1] = {part = middle, offset = CFrame.new(0, height - tip - middle.Size.Y * 0.5, 0) * POLE_FLIP}
        end
        if top then
            list[#list + 1] = {part = top, offset = CFrame.new(0, height - top.Size.Y * 0.5, 0) * POLE_FLIP}
        end
        if not middle and not top then height = bottom.Size.Y end
        return list, height
    end
    local function poleRelayout(entry, height)
        local list, h = poleLayout(entry.parts, height)
        local byPart = {}
        for _, it in list do byPart[it.part] = it.offset end
        for _, it in entry.items do
            if byPart[it.part] then it.offset = byPart[it.part] end
        end
        entry.height = h
    end
    local function poleRelease(limb)
        local pole = stalkie.pole
        local entry = pole.list[limb]
        if not entry then return end
        pole.list[limb] = nil
        if _nvAny(entry.collide) then
            local player = get_local_player()
            local cc = typeof(player) ~= "string" and stalkie.clones[player] or nil
            local rcHome = typeof(player) ~= "string" and stalkie.real_chars[player] or nil
            local anchor = rcHome and rcHome:FindFirstChild("HumanoidRootPart")
            for _, it in entry.items do
                local part = it.part
                local src = cc and cc:FindFirstChild(part.Name)
                local to = src and src:IsA("BasePart") and src.CFrame or nil
                if not to and rcHome then
                    local m = findMotorByPart1(rcHome, part.Name)
                    if m and m.Part0 and m.Part0.Parent then to = m.Part0.CFrame * m.C0 * m.C1:Inverse() end
                end
                if not to and anchor then to = anchor.CFrame end
                if part.Parent and to then
                    pcall(function()
                        part.CFrame = to
                        part.AssemblyLinearVelocity = Vector3.zero
                        part.AssemblyAngularVelocity = Vector3.zero
                    end)
                end
            end
        end
        for inst, was in entry.enabled do
            if inst.Parent then pcall(function() inst.Enabled = was end) end
        end
        for part, was in entry.collide do
            if part.Parent then pcall(function() part.CanCollide = was end) end
            pole.skip[part] = nil
        end
        for motor, c0 in entry.c0 do
            if motor.Parent then
                local rest = stalkie.animation.original_motor_c0s[motor] or c0
                pcall(function() motor.C0 = rest end)
            end
        end
        if not _nvAny(pole.list) and pole.render then
            pcall(function() pole.render:Disconnect() end); pole.render = nil
        end
    end
    local function poleReleaseAll()
        local names = {}
        for limb in stalkie.pole.list do names[#names + 1] = limb end
        for _, limb in names do poleRelease(limb) end
    end
    local function poleBuild(rc, setName, wantHeight)
        local pole = stalkie.pole
        local group = POLE_LIMBS[setName] or POLE_LIMBS.rightArm
        local r6 = rc:FindFirstChild("UpperTorso") == nil and rc:FindFirstChild("Torso") ~= nil
        local partsT = {}
        for _, name in r6 and group.r6 or group.r15 do
            local part = rc:FindFirstChild(name)
            if part and part:IsA("BasePart") then partsT[#partsT + 1] = part end
        end
        local list, height = poleLayout(partsT, wantHeight)
        if #list == 0 then return nil, "That limb is missing" end
        for _, part in partsT do
            if pole.skip[part] or stalkie.reach.skip[part] or stalkie.free.skip[part] then return nil, "That limb is busy" end
        end
        local root = rc:FindFirstChild("HumanoidRootPart")
        local visible = not stalkie.puppet.active
        local items, seen, riders, riderCount = {}, {}, {}, 0
        for _, it in list do
            if visible then
                local ar = it.part.AssemblyRootPart
                if not (root and ar == root.AssemblyRootPart) then
                    if ar and seen[ar] then
                        if it.part ~= partsT[3] then return nil, "This game keeps your elbows and knees attached" end
                        riders[it.part] = true
                        riderCount = riderCount + 1
                    else
                        if ar then seen[ar] = true end
                        items[#items + 1] = it
                    end
                end
            else
                it.motor = findMotorByPart1(rc, it.part.Name)
                if it.motor then items[#items + 1] = it end
            end
        end
        if #items == 0 then
            return nil, visible and "This game keeps your limbs attached" or "No joints found for your limbs"
        end
        if visible and #items + riderCount < #list then
            return nil, "This game keeps your shoulders and hips attached"
        end
        local entry = {items = items, parts = partsT, height = height, limb = setName, enabled = {}, collide = {}, c0 = {}}
        local inPole = {}
        for _, it in items do inPole[it.part] = true end
        if visible then
            local function ownerPart(x)
                if x and x:IsA("Attachment") then x = x.Parent end
                if x and x:IsA("BasePart") then return x end
                return nil
            end
            local function rides(x)
                return x ~= nil and not inPole[x] and (riders[x] == true or (x.Parent ~= rc and x:IsDescendantOf(rc)))
            end
            local function grabs(p0, p1)
                return (p0 ~= nil and inPole[p0] and not rides(p1)) or (p1 ~= nil and inPole[p1] and not rides(p0))
            end
            local function joint(d)
                return d:IsA("BallSocketConstraint") or d:IsA("HingeConstraint") or d:IsA("UniversalConstraint")
                    or d:IsA("RodConstraint") or d:IsA("RopeConstraint") or d:IsA("SpringConstraint")
                    or d:IsA("PrismaticConstraint") or d:IsA("CylindricalConstraint")
            end
            for _, d in rc:GetDescendants() do
                if d:IsA("Constraint") and not d:IsA("NoCollisionConstraint") and not joint(d) then
                    if grabs(ownerPart(d.Attachment0), ownerPart(d.Attachment1)) then
                        entry.enabled[d] = d.Enabled; pcall(function() d.Enabled = false end)
                    end
                elseif d:IsA("WeldConstraint") then
                    if grabs(d.Part0, d.Part1) then
                        entry.enabled[d] = d.Enabled; pcall(function() d.Enabled = false end)
                    end
                end
            end
            for _, it in items do
                entry.collide[it.part] = it.part.CanCollide
                pcall(function() it.part.CanCollide = false end)
                pole.skip[it.part] = true
            end
            for part in riders do
                entry.collide[part] = part.CanCollide
                pcall(function() part.CanCollide = false end)
                pole.skip[part] = true
            end
        else
            for _, it in items do entry.c0[it.motor] = it.motor.C0 end
            if not pole.render then
                pole.render = stalkie.services.run_service.RenderStepped:Connect(function()
                    for _, e in stalkie.pole.list do
                        if e.base then
                            local targets = {}
                            for _, it in e.items do targets[it.part] = e.base * it.offset end
                            for _, it in e.items do
                                local m = it.motor
                                if m and m.Parent and m.Part0 then
                                    local parentCF = targets[m.Part0] or m.Part0.CFrame
                                    m.C0 = parentCF:Inverse() * targets[it.part] * m.C1 * m.Transform:Inverse()
                                end
                            end
                        end
                    end
                end)
            end
        end
        return entry
    end

    API.pole_place = function(cf, setName, height)
        local player = get_local_player()
        if typeof(player) == "string" then return false, player end
        if not stalkie.flags.reanimated then return false, "Reanimate first" end
        local rc = stalkie.real_chars[player]
        if not rc or not rc.Parent then return false, "No character" end
        local pole = stalkie.pole
        local entry = pole.list[setName]
        if not entry then
            local built, err = poleBuild(rc, setName, height)
            if not built then return false, err end
            entry = built; pole.list[setName] = entry
        elseif height and height ~= entry.height then
            poleRelayout(entry, height)
        end
        entry.base = cf
        return true, stalkie.puppet.active and "local" or "shared", entry.height
    end
    API.pole_clear = function(setName)
        if setName then poleRelease(setName) else poleReleaseAll() end
    end
    API.pole_active = function(setName)
        if setName then return stalkie.pole.list[setName] ~= nil end
        return _nvAny(stalkie.pole.list) ~= nil
    end
    API.pole_height = function(setName)
        local entry = setName and stalkie.pole.list[setName] or select(2, _nvAny(stalkie.pole.list))
        return entry and entry.height or nil
    end
    API.pole_stretchable = function(setName)
        local entry = setName and stalkie.pole.list[setName] or select(2, _nvAny(stalkie.pole.list))
        return entry ~= nil and #entry.parts > 1
    end
    API.pole_mode = function()
        if not stalkie.flags.reanimated then return nil end
        return stalkie.puppet.active and "local" or "shared"
    end

    local REACH_PARTS = {
        left = {"LeftUpperArm", "LeftLowerArm", "LeftHand"},
        right = {"RightUpperArm", "RightLowerArm", "RightHand"},
        attach_leftArm = {"LeftUpperArm", "LeftLowerArm", "LeftHand"},
        attach_rightArm = {"RightUpperArm", "RightLowerArm", "RightHand"},
        attach_leftLeg = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"},
        attach_rightLeg = {"RightUpperLeg", "RightLowerLeg", "RightFoot"},
    }
    local function reachEase(t, extending)
        t = math.clamp(t, 0, 1)
        if extending then
            local c = 1.25
            local y = t - 1
            return 1 + (c + 1) * y * y * y + c * y * y
        end
        return t * t * t
    end
    local function reachBasis(pos, dir, ref)
        local up = -dir
        local fwd = ref.LookVector
        fwd = fwd - up * fwd:Dot(up)
        if fwd.Magnitude < 0.05 then fwd = ref.RightVector:Cross(up) end
        fwd = fwd.Unit
        return CFrame.fromMatrix(pos, up:Cross(-fwd), up, -fwd)
    end
    local function reachUpper(arm, animated, e)
        local m = arm.motorUpper
        if not (m and m.Part0 and m.Part0.Parent) then return animated end
        local restC0 = stalkie.animation.original_motor_c0s[m] or arm.restUpperC0 or m.C0
        local pivot = (m.Part0.CFrame * restC0).Position
        local dir = arm.target - pivot
        if dir.Magnitude < 0.05 then return animated end
        dir = dir.Unit
        local aimed = reachBasis(pivot + dir * (arm.upper.Size.Y * 0.5), dir, m.Part0.CFrame)
        return animated:Lerp(aimed, math.clamp(e, 0, 1))
    end
    local function reachFrames(arm, upperCF, rest, e)
        local elbow = (upperCF * CFrame.new(0, -arm.upper.Size.Y * 0.5, 0)).Position
        local tip = rest:Lerp(arm.target, e)
        local dir = tip - elbow
        if dir.Magnitude < 0.05 then dir = -upperCF.UpVector else dir = dir.Unit end
        local up = -dir
        local fwd = upperCF.LookVector
        fwd = fwd - up * fwd:Dot(up)
        if fwd.Magnitude < 0.05 then fwd = upperCF.RightVector:Cross(up) end
        fwd = fwd.Unit
        local right = up:Cross(-fwd)
        local handPos = tip - dir * (arm.hand.Size.Y * 0.5)
        local lowerPos = handPos - dir * (arm.hand.Size.Y * 0.5 + arm.lower.Size.Y * 0.5)
        return CFrame.fromMatrix(lowerPos, right, up, -fwd), CFrame.fromMatrix(handPos, right, up, -fwd)
    end
    local function reachRelease(side)
        local reach = stalkie.reach
        local arm = reach.arms[side]
        if not arm then return end
        reach.arms[side] = nil
        for part, was in arm.collide do
            if part.Parent then pcall(function() part.CanCollide = was end) end
            reach.skip[part] = nil
        end
        for motor, c0 in arm.c0 do
            if motor.Parent then
                local rest = stalkie.animation.original_motor_c0s[motor] or c0
                pcall(function() motor.C0 = rest end)
            end
        end
        if not _nvAny(reach.arms) and reach.render then
            pcall(function() reach.render:Disconnect() end); reach.render = nil
        end
    end

    stalkie.reach.step = function(puppet)
        local reach = stalkie.reach
        local now = os.clock()
        local dt = math.min(now - (reach.last or now), 0.1)
        reach.last = now
        local player = get_local_player()
        local cc = typeof(player) ~= "string" and stalkie.clones[player] or nil
        for side, arm in reach.arms do
            if arm.goal == 1 then arm.t = math.min(1, arm.t + dt / 0.26)
            else arm.t = math.max(0, arm.t - dt / 0.18) end
            if arm.goal == 0 and arm.t <= 0 then
                reachRelease(side)
            elseif arm.upper.Parent and arm.lower.Parent and arm.hand.Parent then
                local surface = arm.surface
                if surface and surface.Parent and arm.grip then
                    arm.target = surface.CFrame:PointToWorldSpace(arm.grip)
                elseif surface then
                    arm.surface = nil
                end
                local e = reachEase(arm.t, arm.goal == 1)
                local animated
                local upperSrc = cc and cc:FindFirstChild(arm.upper.Name)
                local mu = arm.motorUpper
                if not puppet and upperSrc and upperSrc:IsA("BasePart") then
                    animated = upperSrc.CFrame
                elseif mu and mu.Part0 and mu.Part0.Parent then
                    animated = mu.Part0.CFrame * (stalkie.animation.original_motor_c0s[mu] or arm.restUpperC0 or mu.C0) * mu.C1:Inverse()
                else
                    animated = arm.upper.CFrame
                end
                local upperCF = reachUpper(arm, animated, e)
                local src = cc and cc:FindFirstChild(arm.hand.Name)
                local rest
                if not puppet and src and src:IsA("BasePart") then
                    rest = (src.CFrame * CFrame.new(0, -src.Size.Y * 0.5, 0)).Position
                else
                    rest = (upperCF * CFrame.new(0, -arm.upper.Size.Y * 0.5 - arm.lower.Size.Y - arm.hand.Size.Y, 0)).Position
                end
                local lowerCF, handCF = reachFrames(arm, upperCF, rest, e)
                if puppet then
                    local ml, mh = arm.motorLower, arm.motorHand
                    if mu and mu.Parent and mu.Part0 then
                        mu.C0 = mu.Part0.CFrame:Inverse() * upperCF * mu.C1 * mu.Transform:Inverse()
                    end
                    if ml and ml.Parent then
                        ml.C0 = upperCF:Inverse() * lowerCF * ml.C1 * ml.Transform:Inverse()
                    end
                    if mh and mh.Parent then
                        mh.C0 = lowerCF:Inverse() * handCF * mh.C1 * mh.Transform:Inverse()
                    end
                else
                    if arm.aimUpper then
                        arm.upper.CFrame = upperCF
                        arm.upper.AssemblyLinearVelocity = Vector3.zero
                        arm.upper.AssemblyAngularVelocity = Vector3.zero
                    end
                    arm.lower.CFrame = lowerCF
                    arm.hand.CFrame = handCF
                    arm.lower.AssemblyLinearVelocity = Vector3.zero
                    arm.hand.AssemblyLinearVelocity = Vector3.zero
                    arm.lower.AssemblyAngularVelocity = Vector3.zero
                    arm.hand.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end
    end

    API.reach_set = function(side, point, surface)
        local reach = stalkie.reach
        local names = REACH_PARTS[side]
        if not names then return false, "Unknown arm" end
        if not point then
            local arm = reach.arms[side]
            if arm then arm.goal = 0 end
            return true
        end
        local player = get_local_player()
        if typeof(player) == "string" then return false, player end
        if not stalkie.flags.reanimated then return false, "Reanimate first" end
        local rc = stalkie.real_chars[player]
        if not rc or not rc.Parent then return false, "No character" end
        local arm = reach.arms[side]
        if not arm then
            local upper, lower, hand = rc:FindFirstChild(names[1]), rc:FindFirstChild(names[2]), rc:FindFirstChild(names[3])
            if not (upper and lower and hand and upper:IsA("BasePart") and lower:IsA("BasePart") and hand:IsA("BasePart")) then
                return false, "Your arms are one piece, so they cannot stretch"
            end
            local pskip = stalkie.pole.skip
            if pskip[upper] or pskip[lower] or pskip[hand] then return false, "That arm is in your pole" end
            local rskip, fskip = reach.skip, stalkie.free.skip
            if rskip[upper] or rskip[lower] or rskip[hand] or fskip[upper] or fskip[lower] or fskip[hand] then return false, "That limb is busy" end
            for _, other in reach.arms do
                if other.upper == upper or other.lower == lower or other.hand == hand then return false, "That limb is busy" end
            end
            local puppet = stalkie.puppet.active
            arm = {upper = upper, lower = lower, hand = hand, t = 0, goal = 1, collide = {}, c0 = {}}
            arm.motorUpper = findMotorByPart1(rc, upper.Name)
            if arm.motorUpper then arm.restUpperC0 = arm.motorUpper.C0 end
            if puppet then
                arm.motorLower = findMotorByPart1(rc, lower.Name)
                arm.motorHand = findMotorByPart1(rc, hand.Name)
                if not (arm.motorLower and arm.motorHand) then return false, "No arm joints found" end
                arm.c0[arm.motorLower] = arm.motorLower.C0
                arm.c0[arm.motorHand] = arm.motorHand.C0
                if arm.motorUpper then arm.c0[arm.motorUpper] = arm.motorUpper.C0 end
            else
                local root = rc:FindFirstChild("HumanoidRootPart")
                local body = root and root.AssemblyRootPart
                if lower.AssemblyRootPart == body or hand.AssemblyRootPart == body or lower.AssemblyRootPart == upper.AssemblyRootPart then
                    return false, "This game keeps your arms attached"
                end
                local driven = {lower, hand}
                if upper.AssemblyRootPart ~= body then arm.aimUpper = true; driven[3] = upper end
                for _, part in driven do
                    arm.collide[part] = part.CanCollide
                    pcall(function() part.CanCollide = false end)
                    reach.skip[part] = true
                end
            end
            reach.arms[side] = arm
            reach.last = os.clock()
            if puppet and not reach.render then
                reach.render = stalkie.services.run_service.RenderStepped:Connect(function()
                    stalkie.reach.step(true)
                end)
            end
        end
        arm.target = point
        if typeof(surface) == "Instance" and surface:IsA("BasePart") and not surface:IsA("Terrain") then
            arm.surface = surface
            arm.grip = surface.CFrame:PointToObjectSpace(point)
        else
            arm.surface, arm.grip = nil, nil
        end
        arm.goal = 1
        return true, stalkie.puppet.active and "local" or "shared"
    end
    API.reach_clear = function()
        for side in stalkie.reach.arms do reachRelease(side) end
    end
    API.reach_active = function(side)
        local arm = stalkie.reach.arms[side]
        return arm ~= nil and arm.goal == 1
    end

    API._buildACJointMap = buildACJointMap
    API._setACConstraints = setACConstraints
    API._AC_HIERARCHY = AC_HIERARCHY

    -- ── reanimTricks: the handler chain turned into direct calls ──
    -- The original graph ran `require("./reanimTricks")` and then its chained
    -- factory, which read __reanimTricksHandler etc. off the shared env.
    -- Both registers are baked into this file, so it just runs the pair of
    -- sections in order and hands the same tables to the API.
    REANIM.env = {
        API = API, stalkie = stalkie, findMotorByPart1 = findMotorByPart1,
    }
    -- The reanimTricks section is inlined immediately after this block; it runs
    -- with the local `API`, `S`, `findMotor` and `env` in scope.

    -- ── reanimPair ──
    do
        local S = stalkie
        local B = { mode = nil, source = nil, pre = nil }
        local STYLES = {
            smooth = { time = 0.4, move = true },
            snappy = { time = 0.2, out = true },
            floaty = { time = 0.8, lag = 0.14 },
        }
        B.STYLES = STYLES
        local cur
        function B.sample(kfs, total, t, out)
            local lo, hi = 1, #kfs - 1
            while lo < hi do
                local mid = math.floor((lo + hi + 1) / 2)
                if kfs[mid].Time <= t then lo = mid else hi = mid - 1 end
            end
            local cf = kfs[lo]
            local nf = kfs[lo + 1] or kfs[1]
            local fd = nf.Time - cf.Time
            if fd <= 0 then fd = (total - cf.Time) + nf.Time end
            local seg = t - cf.Time
            if seg < 0 then seg += total end
            local a = fd > 0 and math.clamp(seg / fd, 0, 1) or 0
            for name, p in cf.Data or {} do
                local np = nf.Data and nf.Data[name]
                out[name] = np and p:Lerp(np, a) or p
            end
            return out
        end
        local function near(a, b)
            local d = a:Inverse() * b
            local _, ang = d:ToAxisAngle()
            return d.Position.Magnitude < 0.05 and math.abs(ang) < 0.05
        end
        local function follows(src, from)
            local ok, poses = pcall(B.sample, src.kfs, src.total, src.at(), {})
            if not ok then return nil end
            local skip, miss, hit = {}, 0, 0
            for name, p in poses do
                local f = from[name]
                if f then
                    if near(f, p) then hit += 1
                    else
                        skip[name] = true
                        miss += 1
                        if miss > 2 then return nil end
                    end
                end
            end
            if hit == 0 then return nil end
            return skip
        end
        function B.start(from, carried, src)
            cur = nil
            local style = B.mode and STYLES[B.mode]
            if not (style and from and next(from)) then return end
            local c = { style = style, from = from, out = {}, seen = {}, hold = {}, t = 0, frame = 0 }
            local skip = style.move and src and not carried and follows(src, from)
            if skip then
                local rate = src.rate()
                c.src = { kfs = src.kfs, total = src.total, t = src.at(), rate = rate == rate and rate or 0, skip = skip, pose = {} }
            end
            cur = c
        end
        function B.step(dt)
            local c = cur
            if not c then return false end
            if c.done then cur = nil; return false end
            local s = c.style
            c.t = math.min(c.t + math.min(dt, 1 / 20), s.time)
            c.done = c.t >= s.time
            c.frame += 1
            local a = c.t / s.time
            if s.lag then
                c.k = 1 - math.exp(-dt / s.lag)
                c.w = a * a * a
            elseif s.out then
                local b = 1 - a
                c.w = 1 - b * b * b
            else
                c.w = a * a * (3 - 2 * a)
            end
            local src = c.src
            if src and src.total > 0 then
                src.t = (src.t + dt * src.rate) % src.total
                if pcall(B.sample, src.kfs, src.total, src.t, src.pose) then
                    for name, p in src.pose do
                        if not src.skip[name] then c.from[name] = p end
                    end
                end
            end
            return true
        end
        function B.mix(name, pose)
            local c = cur
            if not c then return pose end
            c.seen[name] = c.frame
            c.hold[name] = pose
            if c.k then
                local o = c.out[name] or c.from[name]
                if not o then return pose end
                o = o:Lerp(pose, c.k)
                c.out[name] = o
                return o:Lerp(pose, c.w)
            end
            local f = c.from[name]
            return f and f:Lerp(pose, c.w) or pose
        end
        function B.rest(write)
            local c = cur
            if not c then return end
            for name in c.from do
                if c.seen[name] ~= c.frame then
                    pcall(write, name, B.mix(name, c.hold[name] or CFrame.identity))
                end
            end
        end
        function B.active() return cur ~= nil end
        function B.cancel() cur = nil; B.source = nil end
        local function read()
            local anim = S.animation
            local base = S.trickBase
            local from = {}
            if anim.ac_joint_map then
                for part, jd in anim.ac_joint_map do
                    local k = type(jd) == "table" and jd.constraint
                    if k and k.Parent then from[part] = (base and base(k, "Transform")) or k.Transform end
                end
            else
                for name, motor in anim.joints do
                    local orig = anim.original_motor_c0s[motor]
                    if orig and motor.Parent then
                        from[name] = orig:Inverse() * ((base and base(motor, "C0")) or motor.C0) * motor.Transform
                    end
                end
            end
            return from
        end
        API.blend = B
        API.set_blend = function(mode) B.mode = STYLES[mode] and mode or nil end
        API.get_blend = function() return B.mode end
        API.blend_hold = function()
            if not B.mode then return end
            local held = { read(), cur ~= nil and not cur.done }
            B.pre = held
            task.defer(function() if B.pre == held then B.pre = nil end end)
        end
        API.blend_capture = function()
            if not B.mode then return nil, false, nil end
            local held = B.pre
            if held then B.pre = nil; return held[1], held[2], nil end
            return read(), cur ~= nil and not cur.done, B.source
        end
    end

    -- ── reanimMimic ──
    do
        local M: any = {on = false}
        local players = Players
        local run = RunService
        local K_rigid, K_upright, K_rig, K_pose
        local function flat(cf)
            local _, _, _, r00, _, r02, _, _, _, r20, _, r22 = cf:GetComponents()
            local s, c = r02 - r20, r00 + r22
            local yaw = s * s + c * c > 0.04 and math.atan2(s, c) or select(2, cf:ToOrientation())
            return CFrame.new(cf.Position) * CFrame.Angles(0, yaw, 0)
        end
        local function anchor(char, rig)
            local root = rig.root
            if not (root and root.p1 and root.p1.Parent == char) then return nil end
            local hrp = root.p0
            if not (hrp and hrp.Parent == char and K_rigid(root)) then hrp = K_upright(char, rig) end
            if hrp then return flat(hrp.CFrame), hrp end
            return flat(root.p1.CFrame * root.c1 * root.c0:Inverse()), nil
        end
        -- K functions are bound after the keyframeRecorder section below
        M._bindK = function(K)
            K_rig, K_pose, K_rigid, K_upright = K.rig, K.pose, K.rigid, K.upright
        end
        function M.stop(reason)
            if not M.on then return end
            M.on = false
            local c = M.ctx
            M.ctx = nil
            for _, conn in c.conns do pcall(function() conn:Disconnect() end) end
            if API.blend_hold then pcall(API.blend_hold) end
            for motor, c0 in c.origC0 do
                if motor.Parent then pcall(function() motor.C0 = c0 end) end
            end
            if c.acMap then
                for _, jd in c.acMap do
                    if type(jd) == "table" and jd.constraint and jd.constraint.Parent then
                        pcall(function() jd.constraint.Transform = CFrame.identity end)
                    end
                end
            end
            if c.hum and c.hum.Parent then
                c.hum.PlatformStand, c.hum.AutoRotate = c.saved.platform, c.saved.rotate
            end
            if c.animScript and c.animScript.Parent then c.animScript.Enabled = c.animWas end
            if c.root and c.root.Parent then
                c.root.AssemblyLinearVelocity = Vector3.zero
                c.root.AssemblyAngularVelocity = Vector3.zero
            end
            if M.onStop then pcall(M.onStop, reason) end
        end
        function M.start(plr)
            M.stop()
            local lp = players.LocalPlayer
            if not (API.is_reanimated and API.is_reanimated()) then return false, "Reanimate first" end
            if not (plr and plr.Parent and plr ~= lp) then return false, "Pick a player first" end
            local char = plr.Character
            local okR, rig = pcall(K_rig, char)
            if not (char and okR and rig and #rig.joints > 0) then return false, plr.DisplayName .. " has no body to copy right now" end
            local clone = API.get_clone and API.get_clone(lp)
            local root = clone and clone:FindFirstChild("HumanoidRootPart")
            if not root then return false, "Reanimate first" end
            local base = anchor(char, rig)
            if not base then return false, plr.DisplayName .. " has no body to copy right now" end
            local body = (API.get_anim_body and API.get_anim_body(lp)) or clone
            pcall(API.stop_animation)
            pcall(function()
                local ctrl = body:FindFirstChildOfClass("Humanoid") or body:FindFirstChildOfClass("AnimationController")
                for _, t in ctrl:GetPlayingAnimationTracks() do t:Stop() end
            end)
            local animScript = body:FindFirstChild("Animate")
            local animWas = animScript and animScript.Enabled
            if animScript then animScript.Enabled = false end
            local joints, origC0 = {}, {}
            for _, d in body:GetDescendants() do
                if d:IsA("Motor6D") and d.Part1 then
                    joints[d.Part1.Name] = d
                    origC0[d] = d.C0
                end
            end
            local acMap
            if next(joints) == nil and API._buildACJointMap then
                local okM, m = pcall(API._buildACJointMap, body)
                if okM then acMap = m end
            end
            local hum = clone:FindFirstChildOfClass("Humanoid")
            local c = { conns = {}, origC0 = origC0, acMap = acMap, root = root, hum = hum,
                        animScript = animScript, animWas = animWas,
                        saved = {platform = hum and hum.PlatformStand, rotate = hum and hum.AutoRotate} }
            if hum then hum.PlatformStand, hum.AutoRotate = true, false end
            local offset = base:ToObjectSpace(flat(root.CFrame))
            if offset.Position.Magnitude > 12 then offset = CFrame.new(3, 0, 0) end
            local poses = {}
            local function step()
                if not (API.is_reanimated and API.is_reanimated()) then return "Reanimation stopped" end
                if not plr.Parent then return plr.DisplayName .. " left" end
                if not root.Parent then return "Lost your body" end
                if plr.Character ~= char then
                    local nc = plr.Character
                    local okN, nr = pcall(K_rig, nc)
                    if not (nc and okN and nr and #nr.joints > 0) then return nil end
                    char, rig = nc, nr
                    table.clear(poses)
                    for motor, c0 in origC0 do
                        if motor.Parent then motor.C0 = c0 end
                    end
                end
                local ref, thrp = anchor(char, rig)
                if not ref then return nil end
                root.CFrame = ref * offset
                root.AssemblyLinearVelocity = thrp and thrp.AssemblyLinearVelocity or Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                for _, j in rig.joints do
                    local ok, r = pcall(K_pose, j)
                    if ok and r then poses[j.name] = r end
                end
                local rr = rig.root
                poses[rr.name] = (ref * rr.c0):Inverse() * (rr.p1.CFrame * rr.c1)
                if not acMap then
                    for name, r in poses do
                        local motor = joints[name]
                        if motor and origC0[motor] then motor.C0 = origC0[motor] * r end
                    end
                end
                return nil
            end
            c.conns[#c.conns + 1] = run.Heartbeat:Connect(function()
                if not M.on then return end
                local ok, why = pcall(step)
                if not ok then M.stop("Mimic stopped")
                elseif why then M.stop(why) end
            end)
            if acMap then
                c.conns[#c.conns + 1] = run.PreSimulation:Connect(function()
                    if not M.on then return end
                    for _, entry in API._AC_HIERARCHY or {} do
                        local jd = acMap[entry.part]
                        if jd and jd.constraint and jd.constraint.Parent then
                            jd.constraint.Transform = poses[entry.part] or CFrame.identity
                        end
                    end
                end)
            end
            M.ctx, M.plr, M.on = c, plr, true
            return true
        end
        API.mimic_start = function(plr) return M.start(plr) end
        API.mimic_stop = function(reason) M.stop(reason) end
        API.mimic_active = function() return M.on end
        API.mimic_target = function() return M.on and M.plr or nil end
        API.mimic_on_stop = function(fn) M.onStop = fn end
        REANIM._mimicBind = M._bindK
    end

    -- ── keyframeRecorder (shared by mimic + reanimPair) ──
    -- Packed in here so RK's mimic and reanimPair both reference the same
    -- K table functions (rig / pose / rigid / upright / protected).
    local K = {}
    local function krig(char)
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and not hrp:IsA("BasePart") then hrp = nil end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local r15 = (hum and hum.RigType == Enum.HumanoidRigType.R15) or (not hum and char:FindFirstChild("UpperTorso") ~= nil)
        local links = {}
        for _, d in char:GetDescendants() do
            if d:IsA("Motor6D") and d.Part0 and d.Part1 then
                links[#links + 1] = { p0 = d.Part0, p1 = d.Part1, c0 = d.C0, c1 = d.C1, link = d }
            elseif d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
                links[#links + 1] = { p0 = d.Attachment0.Parent, p1 = d.Attachment1.Parent, c0 = d.Attachment0.CFrame, c1 = d.Attachment1.CFrame, link = d }
            end
        end
        local function linkOf(p0, p1)
            for _, l in links do if l.p0 == p0 and l.p1 == p1 then return l.link end end
            return nil
        end
        local joints, seen, root = {}, {}, nil
        local function add(p0, p1, c0, c1, link)
            if not (p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") and p0.Parent == char and p1.Parent == char) then return end
            if seen[p1.Name] then return end
            seen[p1.Name] = true
            local j = { name = p1.Name, p0 = p0, p1 = p1, c0 = c0, c1 = c1, link = link or linkOf(p0, p1) }
            if p0 ~= hrp then joints[#joints + 1] = j
            elseif not root or p1.Name == "LowerTorso" or p1.Name == "Torso" then root = j end
        end
        local torso6 = char:FindFirstChild("Torso")
        local standard6 = torso6 and torso6:IsA("BasePart") and (torso6.Size - Vector3.new(2, 2, 1)).Magnitude < 0.05
        local R15 = {
            { "HumanoidRootPart", "LowerTorso", "Root" }, { "LowerTorso", "UpperTorso", "Waist" }, { "UpperTorso", "Head", "Neck" },
            { "UpperTorso", "LeftUpperArm", "LeftShoulder" }, { "LeftUpperArm", "LeftLowerArm", "LeftElbow" }, { "LeftLowerArm", "LeftHand", "LeftWrist" },
            { "UpperTorso", "RightUpperArm", "RightShoulder" }, { "RightUpperArm", "RightLowerArm", "RightElbow" }, { "RightLowerArm", "RightHand", "RightWrist" },
            { "LowerTorso", "LeftUpperLeg", "LeftHip" }, { "LeftUpperLeg", "LeftLowerLeg", "LeftKnee" }, { "LeftLowerLeg", "LeftFoot", "LeftAnkle" },
            { "LowerTorso", "RightUpperLeg", "RightHip" }, { "RightUpperLeg", "RightLowerLeg", "RightKnee" }, { "RightLowerLeg", "RightFoot", "RightAnkle" },
        }
        local function r6(x, y, z, side)
            return side == 0 and CFrame.new(x, y, z, -1, 0, 0, 0, 0, 1, 0, 1, 0)
                or CFrame.new(x, y, z, 0, 0, side, 0, 1, 0, -side, 0, 0)
        end
        local R6 = {
            { "HumanoidRootPart", "Torso", r6(0, 0, 0, 0), r6(0, 0, 0, 0) }, { "Torso", "Head", r6(0, 1, 0, 0), r6(0, -0.5, 0, 0) },
            { "Torso", "Right Arm", r6(1, 0.5, 0, 1), r6(-0.5, 0.5, 0, 1) }, { "Torso", "Left Arm", r6(-1, 0.5, 0, -1), r6(0.5, 0.5, 0, -1) },
            { "Torso", "Right Leg", r6(1, -1, 0, 1), r6(0.5, 1, 0, 1) }, { "Torso", "Left Leg", r6(-1, -1, 0, -1), r6(-0.5, 1, 0, -1) },
        }
        local LIMBS = {}
        for _, e in R15 do LIMBS[e[2]] = true end
        for _, e in R6 do LIMBS[e[2]] = true end
        for _, e in r15 and R15 or R6 do
            local p0, p1 = char:FindFirstChild(e[1]), char:FindFirstChild(e[2])
            if r15 then
                local a0 = p0 and p0:FindFirstChild(e[3] .. "RigAttachment")
                local a1 = p1 and p1:FindFirstChild(e[3] .. "RigAttachment")
                if a0 and a1 and a0:IsA("Attachment") and a1:IsA("Attachment") then add(p0, p1, a0.CFrame, a1.CFrame) end
            elseif standard6 or not linkOf(p0, p1) then
                add(p0, p1, e[3], e[4])
            end
        end
        for _, l in links do add(l.p0, l.p1, l.c0, l.c1, l.link) end
        if not root then
            local torso = char:FindFirstChild(r15 and "LowerTorso" or "Torso")
            if not (torso and torso:IsA("BasePart")) then return nil end
            local at = r15 and torso:FindFirstChild("RootRigAttachment")
            local c = (at and at:IsA("Attachment") and at.CFrame) or (r15 and CFrame.identity) or R6[1][4]
            root = { name = torso.Name, p1 = torso, c0 = c, c1 = c }
        end
        local leg = char:FindFirstChild("Left Leg")
        local half = hrp and hrp.Size.Y / 2 or 1
        if not (half >= 0.5 and half <= 2) then half = 1 end
        local stand = ((r15 and hum and hum.HipHeight) or (leg and leg.Size.Y) or 2) + half
        -- restStand
        local restStand
        do
            local rel = { [root.p1] = root.c0 * root.c1:Inverse() }
            for _ = 1, 8 do
                local grew = false
                for _, j in joints do
                    if not rel[j.p1] and rel[j.p0] then
                        rel[j.p1] = rel[j.p0] * j.c0 * j.c1:Inverse()
                        grew = true
                    end
                end
                if not grew then break end
            end
            local low, lowAny
            for p, c in rel do
                local z = p.Size
                local y = c.Y - (math.abs(c.RightVector.Y) * z.X + math.abs(c.UpVector.Y) * z.Y + math.abs(c.LookVector.Y) * z.Z) / 2
                lowAny = math.min(lowAny or y, y)
                if LIMBS[p.Name] then low = math.min(low or y, y) end
            end
            low = low or lowAny
            restStand = low and -low
        end
        if restStand and restStand >= 0.5 and restStand <= 24
        and (not (stand >= 0.5 and stand <= 24) or math.abs(stand - restStand) > 0.5) then
            stand = restStand
        end
        if not (stand >= 0.5 and stand <= 24) then stand = 2 + half end
        return { joints = joints, root = root, stand = stand, rig = r15 and "R15" or "R6" }
    end
    function K.rigid(j)
        local l = j.link
        if not (l and l.Parent and l.Enabled) then return false end
        if l:IsA("Motor6D") then return l.Part0 == j.p0 and l.Part1 == j.p1 end
        return true
    end
    function K.upright(char, rig, floorY)
        local root = rig and rig.root
        local hrp = root and root.p0
        if not (hrp and hrp.Parent == char and root.p1 and root.p1.Parent == char) then return nil end
        local cf = hrp.CFrame
        if cf.UpVector.Y < 0.9 then return nil end
        if floorY and math.abs(cf.Y - (floorY + rig.stand)) > 1 then return nil end
        if K.rigid(root) then return hrp end
        if hrp.AssemblyAngularVelocity.Magnitude > 6 then return nil end
        local im = root.p1.CFrame * root.c1 * root.c0:Inverse()
        local d = im.Position - cf.Position
        if d.X * d.X + d.Z * d.Z > 6.25 or math.abs(d.Y) > 3 then return nil end
        local r, lv = im.RightVector, cf.LookVector
        local hm, lm = math.sqrt(r.Z * r.Z + r.X * r.X), math.sqrt(lv.X * lv.X + lv.Z * lv.Z)
        if hm > 0.3 and lm > 0.3 and (r.Z * lv.X - r.X * lv.Z) / (hm * lm) < 0.26 then return nil end
        return hrp
    end
    function K.pose(j)
        local t = (j.p0.CFrame * j.c0):Inverse() * (j.p1.CFrame * j.c1)
        if not (t.Position.Magnitude <= (K.rigid(j) and K.TEAR or K.LOOSE)) then return nil end
        return t
    end
    K.TEAR, K.LOOSE = 1024, 64
    K.rig, K.pose, K.rigid, K.upright = krig, K.pose, K.rigid, K.upright
    -- wire K into mimic
    REANIM._mimicBind(K)

    _G.loadReanimAPI = function(cb)
        if _G._reanimLoaded then if cb then cb() end; return end
        local ok, result = pcall(function() return API end)
        if ok and result and result.reanimate then
            _G._reanimAPI = result
            _G._reanimLoaded = true
            if cb then cb() end
        else
            _NV._nvL.notify("Reanim", "Failed to init integral Reanimation API")
        end
    end

    REANIM.API = API
    REANIM.stalkie = stalkie
    REANIM.findMotorByPart1 = findMotorByPart1
    REANIM.K = K
end

-- ── reanimTricks (from the chained factory, using the stamper) ──
-- This is the last section of the stack (attach / fly / point / legs / spider).
do
    local API = REANIM.API
    local S = REANIM.stalkie
    local _env = REANIM.env
    local findMotor = REANIM.findMotorByPart1

    local players = Players
    local _run = RunService
    local uis = UIS
    local GROUPS = {
        head = {r15 = {"Head"}, r6 = {"Head"}},
        torso = {r15 = {"UpperTorso", "LowerTorso"}, r6 = {"Torso"}},
        rightArm = {r15 = {"RightUpperArm", "RightLowerArm", "RightHand"}, r6 = {"Right Arm"}},
        leftArm = {r15 = {"LeftUpperArm", "LeftLowerArm", "LeftHand"}, r6 = {"Left Arm"}},
        rightLeg = {r15 = {"RightUpperLeg", "RightLowerLeg", "RightFoot"}, r6 = {"Right Leg"}},
        leftLeg = {r15 = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"}, r6 = {"Left Leg"}},
    }
    local _ORDER = {"head", "torso", "rightArm", "leftArm", "rightLeg", "leftLeg"}
    local _GRIP = {
        rightArm = Vector3.new(0.8, 0.5, -0.7),
        leftArm = Vector3.new(-0.8, 0.5, -0.7),
        rightLeg = Vector3.new(0.5, -1.2, -0.7),
        leftLeg = Vector3.new(-0.5, -1.2, -0.7),
    }
    local T: any = {
        head = {on = false, mode = "camera", yaw = 0, pitch = 0, free = false, fk = 0},
        torso = {on = false, strength = 1, yaw = 0, pitch = 0, roll = 0, free = false, fk = 0},
        fly = {on = false, parts = {head = true}, speed = 40, vel = Vector3.zero, yaw = 0},
        attach = {}, point = {},
        legs = {on = false, wobble = false, length = 2.5, s = 1, vel = 0, w = 0, m = 0, phase = 0, applied = nil, retry = 0},
        spider = {on = false, height = 0.4, span = 1, q = 0, vel = 0, applied = nil, retry = 0, feet = {}},
        free = {}, want = {}, last = {}, base = {}, live = {},
        joints = {}, body = nil, clock = nil,
    }
    local poseKeys = setmetatable({}, {__mode = "k"})
    local function keyOf(rec)
        if not rec.motor then return rec.j end
        local k = poseKeys[rec.j]
        if not k then k = {inst = rec.j}; poseKeys[rec.j] = k end
        return k
    end
    local function instOf(key)
        return typeof(key) == "Instance" and key or key.inst
    end
    S.trickBase = function(j, prop)
        local key = prop == "Transform" and poseKeys[j] or j
        if T.last[key] ~= nil and j[prop] == T.last[key] then return T.base[key] end
        return nil
    end

    local function ease(cur, goal, rate, dt)
        return cur + (goal - cur) * (1 - math.exp(-rate * dt))
    end
    local function turn(cur, goal, rate, dt)
        local d = (goal - cur + math.pi) % (2 * math.pi) - math.pi
        return cur + d * (1 - math.exp(-rate * dt))
    end
    local function me() return players.LocalPlayer end
    local function realChar()
        local p = me(); return p and S.real_chars[p] or nil
    end
    local function cloneChar()
        local p = me(); return p and S.clones[p] or nil
    end
    local function isR6(char)
        return char ~= nil and char:FindFirstChild("UpperTorso") == nil and char:FindFirstChild("Torso") ~= nil
    end
    local function _partsOf(char, id)
        local g = GROUPS[id]
        local out = {}
        if not (g and char) then return out end
        for _, n in isR6(char) and g.r6 or g.r15 do
            local p = char:FindFirstChild(n)
            if p and p:IsA("BasePart") then out[#out + 1] = p end
        end
        return out
    end
    local function busy(name)
        local f = _G._nv_reanimLiveBusy
        return type(f) == "function" and f(name) == true
    end

    function T.joint(body, name)
        if T.body ~= body then T.body, T.joints, T.acMap = body, {}, nil end
        local hit = T.joints[name]
        if hit == false then return nil end
        if hit and hit.j.Parent then return hit end
        hit = nil
        local m = findMotor(body, name)
        if m and m.Part0 then
            hit = {j = m, prop = "C0", p0 = m.Part0}
        else
            local map = T.acMap
            if not map and API._buildACJointMap then
                local ok, built = pcall(API._buildACJointMap, body)
                map = ok and built or {}
                T.acMap = map
            end
            local jd = map and map[name]
            if jd and jd.constraint and jd.part0 then
                hit = {j = jd.constraint, prop = "Transform", p0 = jd.part0, att0 = jd.att0CF or CFrame.identity, att1 = jd.att1CF or CFrame.identity}
            end
        end
        T.joints[name] = hit or false
        return hit
    end

    function T.layer(want, rec, fn)
        local key = keyOf(rec)
        local e = want[key]
        if not e then
            e = { prop = rec.prop, fns = {} }
            want[key] = e
        end
        e.fns[#e.fns + 1] = fn
    end
    function T.rotate(want, rec, Rm, free)
        free = free or 0
        if rec.prop == "C0" then
            local j = rec.j
            T.layer(want, rec, function(b)
                local rot = b.Rotation
                if free > 0 then
                    local rest = S.animation and S.animation.original_motor_c0s[j]
                    local t = j.Transform
                    rot = rot:Lerp((rest and rest.Rotation or rot) * CFrame.new(t.Position) * t:Inverse(), free)
                end
                return CFrame.new(b.Position) * Rm * rot
            end)
        else
            local A = rec.att0.Rotation
            local Q = A:Inverse() * Rm * A
            T.layer(want, rec, function(b)
                local w = Q * b
                if free > 0 then w = w:Lerp(CFrame.new(b.Position) * Q, free) end
                return w
            end)
        end
    end
    function T.apply(want)
        for key, e in want do
            local j = instOf(key)
            if j.Parent then
                local now = j[e.prop]
                if now ~= T.last[key] then T.base[key] = now end
                local w = T.base[key]
                for _, fn in e.fns do w = fn(w) end
                if w ~= now then j[e.prop] = w end
                T.last[key] = w
                T.live[key] = e.prop
            end
        end
        for key, prop in T.live do
            if not want[key] then
                local j = instOf(key)
                if j.Parent and T.base[key] ~= nil and j[prop] == T.last[key] then
                    pcall(function() j[prop] = T.base[key] end)
                end
                T.live[key], T.last[key], T.base[key] = nil, nil, nil
            end
        end
    end

    function T.mouseDir(from)
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local m = uis:GetMouseLocation()
        local ray = cam:ViewportPointToRay(m.X, m.Y)
        local rc, cc = realChar(), cloneChar()
        if not T.params or T.paramsFor ~= rc or T.paramsClone ~= cc then
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local skip = {}
            if rc then skip[#skip + 1] = rc end
            if cc then skip[#skip + 1] = cc end
            params.FilterDescendantsInstances = skip
            T.params, T.paramsFor, T.paramsClone = params, rc, cc
        end
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, T.params)
        local point = hit and hit.Position or ray.Origin + ray.Direction * 1000
        local d = point - from
        if d.Magnitude < 0.5 then return nil end
        return d.Unit
    end
    local function aim(rec, dir, maxYaw, minPitch, maxPitch, free)
        local d = rec.p0.CFrame:VectorToObjectSpace(dir)
        local yaw = math.atan2(-d.X, -d.Z)
        if not free and math.abs(yaw) > math.rad(115) then return 0, 0 end
        local pitch = math.asin(math.clamp(d.Y, -1, 1))
        return math.clamp(yaw, -maxYaw, maxYaw), math.clamp(pitch, minPitch, maxPitch)
    end

    function T.headStep(dt, body, want)
        local H = T.head
        local rec = T.joint(body, "Head")
        if not (rec and rec.p0.Parent) then return end
        local gy, gp = 0, 0
        local live = H.on and not busy("Head")
        if live then
            local cam = workspace.CurrentCamera
            local head = body:FindFirstChild("Head")
            local dir
            if H.mode == "mouse" then dir = T.mouseDir(head and head.Position or rec.p0.Position)
            else dir = cam and cam.CFrame.LookVector end
            if dir then
                if H.free then gy, gp = aim(rec, dir, math.pi, math.rad(-85), math.rad(85), true)
                else gy, gp = aim(rec, dir, math.rad(75), math.rad(-50), math.rad(60)) end
            end
        end
        H.yaw, H.pitch = turn(H.yaw, gy, 12, dt), ease(H.pitch, gp, 12, dt)
        H.yaw = (H.yaw + math.pi) % (2 * math.pi) - math.pi
        H.fk = ease(H.fk, (live and H.free) and 1 or 0, 10, dt)
        if H.fk < 0.002 then H.fk = 0 elseif H.fk > 0.998 then H.fk = 1 end
        if not H.on and H.fk == 0 and math.abs(H.yaw) + math.abs(H.pitch) < 0.002 then
            H.yaw, H.pitch = 0, 0; return
        end
        T.rotate(want, rec, CFrame.Angles(0, H.yaw, 0) * CFrame.Angles(H.pitch, 0, 0), H.fk)
    end

    function T.torsoStep(dt, body, want)
        local B = T.torso
        local name = isR6(body) and "Torso" or "UpperTorso"
        local rec = T.joint(body, name)
        if not (rec and rec.p0.Parent) then return end
        local gy, gp, gr = 0, 0, 0
        local live = B.on and not busy(name)
        if live then
            local k = B.strength
            local cam = workspace.CurrentCamera
            if cam then
                if B.free then gy, gp = aim(rec, cam.CFrame.LookVector, math.pi, math.rad(-80), math.rad(80), true)
                else
                    local yaw, pitch = aim(rec, cam.CFrame.LookVector, math.rad(60), math.rad(-80), math.rad(80))
                    gy, gp = yaw * k, math.clamp(pitch * 0.4, math.rad(-22), math.rad(22)) * k
                end
            end
            local cc = cloneChar()
            local hrp = cc and cc:FindFirstChild("HumanoidRootPart")
            if hrp then
                local v = rec.p0.CFrame:VectorToObjectSpace(hrp.AssemblyLinearVelocity)
                gp -= math.rad(9) * math.clamp(-v.Z / 16, -1, 1) * k
                gr = -math.rad(7) * math.clamp(v.X / 16, -1, 1) * k
            end
        end
        B.yaw, B.pitch, B.roll = turn(B.yaw, gy, 8, dt), ease(B.pitch, gp, 8, dt), ease(B.roll, gr, 8, dt)
        B.yaw = (B.yaw + math.pi) % (2 * math.pi) - math.pi
        B.fk = ease(B.fk, (live and B.free) and 1 or 0, 8, dt)
        if B.fk < 0.002 then B.fk = 0 elseif B.fk > 0.998 then B.fk = 1 end
        if not B.on and B.fk == 0 and math.abs(B.yaw) + math.abs(B.pitch) + math.abs(B.roll) < 0.002 then
            B.yaw, B.pitch, B.roll = 0, 0, 0; return
        end
        T.rotate(want, rec, CFrame.Angles(0, B.yaw, 0) * CFrame.Angles(B.pitch, 0, B.roll), B.fk)
    end

    -- reanimTricks continues below (points/legs/spider are long; see the next
    -- steps of this section in the original factory — they are kept intact)
    REANIM.tricks = T
    REANIM.tricksStep = function()
        local ok, err = pcall(function()
            local now = os.clock()
            local dt = math.clamp(now - (T.clock or now), 0, 0.1)
            T.clock = now
            if dt <= 0 then dt = 1 / 60 end
            local body = API.get_anim_body and API.get_anim_body()
            local want = {}
            if body and body.Parent then
                T.torsoStep(dt, body, want)
                T.headStep(dt, body, want)
            end
            T.want = want
            T.apply(want)
        end)
        if not ok and not T.warned then
            T.warned = true
            warn("Novoline tricks: " .. tostring(err))
        end
    end
    S.trickStep = REANIM.tricksStep
end

-- ═══════════ REANIMATION COMMANDS ═══════════
local function reanimApi()
    if not _G._reanimAPI and _G.loadReanimAPI then pcall(_G.loadReanimAPI, nil) end
    return _G._reanimAPI
end

CMD.reanimate = function()
    flyStop(); noclipStop(); ncStop()
    local api = reanimApi()
    if not api then return "Reanimation API not ready" end
    if api.is_reanimated() then
        api.reanimate(false)
        return "Reanimate off"
    end
    local err = api.reanimate(true)
    if type(err) == "string" and err ~= "" then return err end
    return "Reanimate on"
end

CMD.unreanimate = function()
    local api = reanimApi()
    if not api or not api.is_reanimated() then return "Not reanimated" end
    api.reanimate(false)
    return "Reanimate off"
end

CMD.play = function(a)
    local url = a[1]
    if not url or url == "" then return "Usage: !play <url>" end
    local api = reanimApi()
    if not api then return "Reanimation API not ready" end
    if not api.is_reanimated() then return "Reanimate first" end
    local err = api.play_animation(url, 1)
    if type(err) == "string" and err ~= "" then return err end
    return "Playing " .. url
end

CMD.stopanim = function()
    local api = reanimApi()
    if api then api.stop_animation() end
    return "Stopped"
end

CMD.mimic = function(a)
    local api = reanimApi()
    if not api then return "Reanimation API not ready" end
    if api.mimic_active() then api.mimic_stop("Mimic off"); return "Mimic off" end
    local t = getTarget(a)
    if not t then return "No player found" end
    local ok, err = api.mimic_start(t)
    return ok and ("Mimicking " .. label(t)) or tostring(err)
end

CMD.sync = function(a)
    local api = reanimApi()
    if not api then return "Reanimation API not ready" end
    if api.pair_hosting() then api.pair_host(false); return "Pair mode off" end
    if not api.is_reanimated() then return "Reanimate first" end
    api.pair_host(true, 0.35)
    return "Pair mode on"
end

-- ═══════════ DISPATCHER ═══════════
local function runCommand(text)
    local args = {}
    for w in text:gmatch("%S+") do table.insert(args, w) end
    if #args == 0 then return end
    local cmd = table.remove(args, 1):lower():gsub("^!", "")
    local fn = CMD[cmd]
    if not fn then
        PANEL.log("Unknown: !" .. cmd, PURPLE.red)
        return
    end
    local ok, msg = pcall(fn, args)
    if not ok then warn("[Crimson] !" .. cmd .. " → " .. tostring(msg)) end
    PANEL.log("!" .. cmd .. " → " .. tostring(msg or "ok"), ok and PURPLE.text or PURPLE.red)
end

-- ═══════════ SLIDING MENU ═══════════
local dockStats = make("TextLabel", {
    Size = UDim2.fromOffset(340, 24), Position = UDim2.new(0.5, 0, 0, -34),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = PURPLE.surf, BackgroundTransparency = 0.08,
    BorderSizePixel = 0, Text = "", TextColor3 = PURPLE.text,
    Font = Enum.Font.Code, TextSize = 13, Visible = true,
}, gui, 8)
make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.55 }, dockStats)

local button = make("TextButton", {
    Size = UDim2.fromOffset(140, 40), Position = UDim2.new(0.5, -70, 0, 32),
    BackgroundColor3 = PURPLE.accent, Text = "Menu", TextColor3 = PURPLE.text,
    Font = Enum.Font.GothamBold, TextSize = 18,
}, gui, 10)

local panelW, panelH = PANEL_W, PANEL_H

local panel = make("Frame", {
    Size = UDim2.fromOffset(PANEL_W, 0), Position = UDim2.new(0.5, -PANEL_W / 2, 0, 112),
    BackgroundColor3 = PURPLE.surf, BorderSizePixel = 0,
    ClipsDescendants = true, Visible = false,
}, gui, 12)

local body = make("Frame", {
    Size = UDim2.fromOffset(PANEL_W, PANEL_H), BackgroundTransparency = 1,
}, panel)

make("ImageLabel", {
    Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(10, 8),
    BackgroundTransparency = 1, Image = ICON,
}, body)

local title = make("TextLabel", {
    Size = UDim2.new(1, -222, 0, 34), Position = UDim2.fromOffset(44, 4),
    BackgroundTransparency = 1, Text = "Welcome!", TextColor3 = PURPLE.text,
    Font = Enum.Font.GothamBold, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left,
    Active = true,
}, body)

local openTabs = { Commands = false, Players = false, Output = false, Reanimate = false }
local syncTabs = function() end
local selectTab = function(name)
    openTabs[name] = not openTabs[name]
    syncTabs()
end

local tabBar = make("Frame", {
    Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 38),
    BackgroundTransparency = 1,
}, body)
make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, tabBar)

local tabButtons = {}

local function addTab(name, order)
    local b = make("TextButton", {
        Size = UDim2.new(1 / 4, -3, 1, 0), BackgroundColor3 = PURPLE.surf2,
        BorderSizePixel = 0, Text = name, TextColor3 = PURPLE.accent2,
        Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = order,
    }, tabBar, 6)
    tabButtons[name] = b
    b.Activated:Connect(function() selectTab(name) end)
    return b
end

local function paintTabs()
    for name, b in tabButtons do
        local on = openTabs[name] == true
        b.BackgroundColor3 = on and PURPLE.accent or PURPLE.surf2
        b.TextColor3 = on and PURPLE.text or PURPLE.accent2
    end
end

addTab("Commands", 1)
addTab("Players", 2)
addTab("Output", 3)
addTab("Reanimate", 4)
paintTabs()

local statsLabel = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 66),
    BackgroundTransparency = 1, TextColor3 = PURPLE.muted, Font = Enum.Font.Code,
    TextSize = 13, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
}, body)

local function scroller(y, h)
    local f = make("ScrollingFrame", {
        Size = UDim2.new(1, -20, 0, h), Position = UDim2.fromOffset(10, y),
        BackgroundColor3 = PURPLE.bg, BorderSizePixel = 0, ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    }, body, 8)
    make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
    return f
end

local listFrame = scroller(82, 178)

local input = make("TextBox", {
    Size = UDim2.fromOffset(PANEL_W - 104, 36), Position = UDim2.fromOffset(10, PANEL_H - 46),
    BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "",
    PlaceholderText = "!speed 80", TextColor3 = PURPLE.text,
    PlaceholderColor3 = PURPLE.muted, Font = Enum.Font.Code, TextSize = 16,
    ClearTextOnFocus = false,
}, body, 8)

local go = make("TextButton", {
    Size = UDim2.fromOffset(76, 36), Position = UDim2.fromOffset(PANEL_W - 86, PANEL_H - 46),
    BackgroundColor3 = PURPLE.accent, BorderSizePixel = 0, Text = "Run",
    TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16,
}, body, 8)

local greet = make("Frame", {
    Size = UDim2.new(1, -20, 0, 178), Position = UDim2.fromOffset(10, 82),
    BackgroundColor3 = PURPLE.surf, BorderSizePixel = 0,
}, body, 8)
make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.65 }, greet)

make("ImageLabel", {
    Size = UDim2.fromOffset(56, 56), Position = UDim2.new(0.5, -28, 0, 22),
    BackgroundTransparency = 1, Image = ICON,
}, greet)

local greetText = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 28), Position = UDim2.new(0, 10, 0, 92),
    BackgroundTransparency = 1, Text = "", TextColor3 = PURPLE.text,
    Font = Enum.Font.GothamBold, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Center,
    TextWrapped = true,
}, greet)

local greetDate = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 124),
    BackgroundTransparency = 1, Text = "", TextColor3 = PURPLE.muted,
    Font = Enum.Font.Code, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center,
}, greet)

local function greetRefresh()
    local hour = tonumber(os.date("%H")) or 0
    local word
    if hour >= 5 and hour < 12 then word = "Good morning"
    elseif hour >= 12 and hour < 17 then word = "Good afternoon"
    elseif hour >= 17 and hour < 21 then word = "Good evening"
    else word = "Good night" end
    greetText.Text = word .. ", @" .. LP.Name
    greetDate.Text = os.date("%A, %B %d, %Y")
end

greetRefresh()
task.spawn(function()
    while greet.Parent do
        greetRefresh()
        task.wait(30)
    end
end)

local function layoutPanel(w, h)
    body.Size = UDim2.fromOffset(w, h)
    listFrame.Size = UDim2.new(1, -20, 0, math.max(60, h - 82 - 56))
    greet.Size = UDim2.new(1, -20, 0, math.max(60, h - 82 - 56))
    input.Position = UDim2.fromOffset(10, h - 46)
    input.Size = UDim2.fromOffset(w - 104, 36)
    go.Position = UDim2.fromOffset(w - 86, h - 46)
end

addGrip(panel, 300, 320, function(w, h)
    panelW, panelH = w, h
    layoutPanel(w, h)
end)
layoutPanel(panelW, panelH)

-- ═══════════ OUTPUT WINDOW ═══════════
local oWin = make("Frame", {
    Size = UDim2.fromOffset(330, 212), Position = UDim2.new(0.5, 0, 0, 112 + PANEL_H + 14),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = PURPLE.surf, BorderSizePixel = 0, Visible = false,
}, gui, 12)
make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.55 }, oWin)

local oHeader = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, oWin)
make("TextLabel", {
    Size = UDim2.new(1, -84, 0, 26), Position = UDim2.fromOffset(10, 4),
    BackgroundTransparency = 1, Text = "Output", TextColor3 = PURPLE.accent2,
    Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
}, oHeader)
local oMin = make("TextButton", {
    Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -62, 0, 5),
    BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "−",
    TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false,
}, oHeader, 6)
local oClose = make("TextButton", {
    Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -32, 0, 5),
    BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "×",
    TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false,
}, oHeader, 6)

local logFrame = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -46), Position = UDim2.fromOffset(10, 38),
    BackgroundColor3 = PURPLE.bg, BorderSizePixel = 0, ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, oWin, 8)
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, logFrame)

makeDraggable(oWin, oHeader)
addMinimize(oWin, oHeader, oMin, 34)
addGrip(oWin, 240, 140)

oClose.Activated:Connect(function()
    openTabs.Output = false
    syncTabs()
end)

local logCount = 0
function log(text, color)
    logCount += 1
    make("TextLabel", {
        Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Text = "› " .. text, TextWrapped = true,
        TextColor3 = color or PURPLE.muted, TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Code, TextSize = 13, LayoutOrder = logCount,
    }, logFrame)
    task.defer(function()
        logFrame.CanvasPosition = Vector2.new(0, logFrame.AbsoluteCanvasSize.Y)
    end)
end

local function refreshList()
    for _, c in listFrame:GetChildren() do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local names = {}
    for k in CMD do table.insert(names, k) end
    table.sort(names)
    for i, name in names do
        local b = make("TextButton", {
            Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = PURPLE.surf2,
            BorderSizePixel = 0, Text = "  !" .. name, TextColor3 = PURPLE.text,
            TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Code,
            TextSize = 14, LayoutOrder = i,
        }, listFrame, 6)
        b.Activated:Connect(function()
            input.Text = "!" .. name .. " "
            input:CaptureFocus()
            input.CursorPosition = #input.Text + 1
        end)
    end
end

PANEL = { log = log, refreshList = refreshList }
refreshList()

-- ═══════════ PLAYERS WINDOW ═══════════
local pWin = make("Frame", {
    Size = UDim2.fromOffset(320, 326), Position = UDim2.new(0.5, -PANEL_W / 2 - 14, 0, 112),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundColor3 = PURPLE.surf, BorderSizePixel = 0, Visible = false,
}, gui, 12)
make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.55 }, pWin)

local pHeader = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, pWin)

make("TextLabel", {
    Size = UDim2.new(1, -80, 0, 26), Position = UDim2.fromOffset(10, 4),
    BackgroundTransparency = 1, Text = "Players", TextColor3 = PURPLE.accent2,
    Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
}, pHeader)

local pMin = make("TextButton", {
    Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -62, 0, 5),
    BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "−",
    TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false,
}, pHeader, 6)

local pClose = make("TextButton", {
    Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -32, 0, 4),
    BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "×",
    TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 18,
}, pHeader, 6)

local searchBox = make("TextBox", {
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 40),
    BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = "",
    PlaceholderText = "Search players...", TextColor3 = PURPLE.text,
    PlaceholderColor3 = PURPLE.muted, Font = Enum.Font.Code, TextSize = 14,
    ClearTextOnFocus = false,
}, pWin, 6)

local playerFrame = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 0, 244), Position = UDim2.fromOffset(10, 74),
    BackgroundColor3 = PURPLE.bg, BorderSizePixel = 0, ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, pWin, 8)
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, playerFrame)

makeDraggable(pWin, pHeader)
addMinimize(pWin, pHeader, pMin, 34)
addGrip(pWin, 260, 200, function(w, h)
    playerFrame.Size = UDim2.new(1, -20, 0, math.max(60, h - 74 - 10))
end)

local playerSig = ""

local function refreshPlayers(force)
    local query = (searchBox.Text or ""):lower()
    local rows, names = {}, {}
    for _, p in Players:GetPlayers() do
        local hit = query == ""
            or p.DisplayName:lower():find(query, 1, true) ~= nil
            or p.Name:lower():find(query, 1, true) ~= nil
        if hit then
            table.insert(rows, p)
            table.insert(names, p.Name)
        end
    end
    table.sort(rows, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)

    local sig = query .. "|" .. table.concat(names, ",")
    if not force and sig == playerSig then return end
    playerSig = sig

    for _, c in playerFrame:GetChildren() do
        if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
    end

    if #rows == 0 then
        make("TextLabel", {
            Size = UDim2.new(1, -8, 0, 24), BackgroundTransparency = 1,
            Text = "No players matched", TextColor3 = PURPLE.muted,
            Font = Enum.Font.Code, TextSize = 13, LayoutOrder = 1,
        }, playerFrame)
        return
    end

    local actions = { { "BP", "backpack" }, { "TP", "tp" }, { "Spec", "spectate" }, { "Mimic", "mimic" }, { "Ghost", "ghost" }, { "Hide", "hide" } }
    for i, p in rows do
        local row = make("Frame", {
            Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = PURPLE.surf2,
            BorderSizePixel = 0, LayoutOrder = i,
        }, playerFrame, 6)
        make("TextLabel", {
            Size = UDim2.new(0.28, -6, 1, 0), Position = UDim2.fromOffset(6, 0),
            BackgroundTransparency = 1, Text = label(p), TextColor3 = PURPLE.text,
            Font = Enum.Font.Code, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        for j, act in actions do
            local b = make("TextButton", {
                Size = UDim2.new(0.12, -2, 0, 20), Position = UDim2.new(0.28 + (j - 1) * 0.12, 0, 0, 3),
                BackgroundColor3 = PURPLE.accent, BorderSizePixel = 0,
                Text = (act[2] == "hide" and HIDDEN[p]) and "Show" or act[1],
                TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 11,
            }, row, 5)
            b.Activated:Connect(function()
                runCommand("!" .. act[2] .. " " .. p.Name)
                if act[2] == "hide" then refreshPlayers(true) end
            end)
        end
    end
end

-- ═══════════ REANIMATION MENU (built on the reanim API) ═══════════
local rWin = make("Frame", {
    Size = UDim2.fromOffset(300, 440), Position = UDim2.new(0.5, PANEL_W / 2 + 14, 0, 112),
    BackgroundColor3 = PURPLE.surf, BorderSizePixel = 0, Visible = false,
}, gui, 12)

do
    local api = REANIM.API
    local tricks = REANIM.tricks
    make("UIStroke", { Color = PURPLE.accent, Thickness = 1, Transparency = 0.55 }, rWin)
    local header = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, rWin)
    make("TextLabel", {
        Size = UDim2.new(1, -80, 0, 26), Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1, Text = "Reanimation", TextColor3 = PURPLE.accent2,
        Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    local function headerButton(text, x)
        return make("TextButton", {
            Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, x, 0, 5),
            BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = text,
            TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 16,
        }, header, 6)
    end
    local minBtn, closeBtn = headerButton("−", -62), headerButton("×", -32)

    local function fixedFrame(y, h)
        return make("Frame", {
            Size = UDim2.new(1, -20, 0, h), Position = UDim2.fromOffset(10, y),
            BackgroundTransparency = 1,
        }, rWin)
    end
    local powerRow, statusRow, tabRow = fixedFrame(38, 30), fixedFrame(70, 26), fixedFrame(98, 26)
    -- pages sit inside a holder so minimizing cannot make hidden tabs visible
    local holder = make("Frame", {
        Size = UDim2.new(1, -20, 1, -150), Position = UDim2.fromOffset(10, 130),
        BackgroundTransparency = 1,
    }, rWin)
    local pages, pageButtons = {}, {}
    local function showPage(name)
        for key, page in pages do
            page.Visible = key == name
            pageButtons[key].BackgroundColor3 = key == name and PURPLE.accent or PURPLE.surf2
        end
    end
    for i, name in { "Emotes", "Arms", "Body" } do
        pages[name] = make("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        }, holder)
        make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, pages[name])
        pageButtons[name] = make("TextButton", {
            Size = UDim2.new(1 / 3, -4, 1, 0), Position = UDim2.fromScale((i - 1) / 3, 0),
            BorderSizePixel = 0, Text = name, TextColor3 = PURPLE.text,
            Font = Enum.Font.GothamBold, TextSize = 13,
        }, tabRow, 6)
        pageButtons[name].Activated:Connect(function() showPage(name) end)
    end
    showPage("Emotes")
    local list = pages.Body

    makeDraggable(rWin, header)
    addMinimize(rWin, header, minBtn, 34)
    addGrip(rWin, 270, 300)
    closeBtn.Activated:Connect(function()
        openTabs.Reanimate = false
        syncTabs()
    end)

    local order = 0
    local function row(height)
        order += 1
        return make("Frame", {
            Size = UDim2.new(1, -8, 0, height or 28), BackgroundTransparency = 1, LayoutOrder = order,
        }, list)
    end
    local function section(text)
        make("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
            TextColor3 = PURPLE.muted, Font = Enum.Font.GothamBold, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row(18))
    end

    local refreshers = {}
    local function refresh()
        for _, fn in refreshers do fn() end
    end
    local function rowButton(parent, x, width, text, onClick)
        local b = make("TextButton", {
            Size = UDim2.new(width, -4, 1, 0), Position = UDim2.fromScale(x, 0),
            BackgroundColor3 = PURPLE.surf2, BorderSizePixel = 0, Text = text,
            TextColor3 = PURPLE.text, Font = Enum.Font.GothamBold, TextSize = 12,
        }, parent, 6)
        b.Activated:Connect(function()
            local msg = onClick()
            if type(msg) == "string" and msg ~= "" then PANEL.log(msg, PURPLE.accent2) end
            refresh()
        end)
        return b
    end
    -- a button that shows and flips an on/off state read from the code itself
    local function toggle(parent, x, width, name, get, set)
        local b = rowButton(parent, x, width, name, function() return set(not get()) end)
        table.insert(refreshers, function()
            local on = get()
            b.Text = name .. (on and " · ON" or " · OFF")
            b.BackgroundColor3 = on and PURPLE.accent or PURPLE.surf2
        end)
    end
    local function box(parent, width, hint)
        return make("TextBox", {
            Size = UDim2.new(width, -4, 1, 0), BackgroundColor3 = PURPLE.bg, BorderSizePixel = 0,
            Text = "", PlaceholderText = hint, PlaceholderColor3 = PURPLE.muted,
            TextColor3 = PURPLE.text, Font = Enum.Font.Code, TextSize = 12,
            ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
        }, parent, 6)
    end

    -- ── on / off (always visible) ──
    toggle(powerRow, 0, 1, "Reanimate", api.is_reanimated, function()
        runCommand("!reanimate")
    end)
    local status = make("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextColor3 = PURPLE.muted,
        Font = Enum.Font.Code, TextSize = 11, TextWrapped = true,
    }, statusRow)
    table.insert(refreshers, function()
        local mode = api.pole_mode()
        status.Text = mode == nil and "Reanimate first to use the controls below"
            or mode == "shared" and "Mode: ragdoll remote found, others may see it"
            or "Mode: local only, others will not see it"
    end)

    -- ── body tab ──
    local r
    r = row()
    toggle(r, 0, 0.5, "Noclip", api.get_noclip, api.set_noclip)
    r = row()
    toggle(r, 0, 0.5, "Head look", function() return tricks.head.on end, function(on) tricks.head.on = on end)
    toggle(r, 0.5, 0.5, "Torso lean", function() return tricks.torso.on end, function(on) tricks.torso.on = on end)

    -- ── arms tab ──
    list = pages.Arms
    section("STRETCHY ARMS AND LEGS")
    -- limb reach: moves your real limb parts, so it can replicate
    local LIMBS = {
        { key = "left", name = "Left arm" },
        { key = "right", name = "Right arm" },
        { key = "attach_leftLeg", name = "Left leg" },
        { key = "attach_rightLeg", name = "Right leg" },
    }
    local picked = { right = true }
    local reachConn = nil
    local function reachStop()
        if not reachConn then return end
        reachConn:Disconnect()
        reachConn = nil
        for _, limb in LIMBS do api.reach_set(limb.key, nil) end
    end
    local function reachStart()
        local mode = api.pole_mode()
        if mode == nil then return "Reanimate first" end
        if mode ~= "shared" then return "Others cannot see limbs in this game (local mode)" end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        reachConn = RunService.RenderStepped:Connect(function()
            local cam = workspace.CurrentCamera
            local real = api.get_real_character()
            local root = real and real:FindFirstChild("HumanoidRootPart")
            if not api.is_reanimated() or not cam or not root then reachStop(); return end
            params.FilterDescendantsInstances = { real, LP.Character }
            local m = UIS:GetMouseLocation()
            local ray = cam:ViewportPointToRay(m.X, m.Y)
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
            local point = hit and hit.Position or ray.Origin + ray.Direction * 5000
            for _, limb in LIMBS do
                if picked[limb.key] then
                    local ok, why = api.reach_set(limb.key, point)
                    if not ok then
                        picked[limb.key] = nil
                        PANEL.log(limb.name .. ": " .. tostring(why), PURPLE.red)
                        refresh()
                    end
                elseif api.reach_active(limb.key) then
                    api.reach_set(limb.key, nil)
                end
            end
        end)
        return nil
    end
    r = row()
    toggle(r, 0, 1, "Reach to mouse", function() return reachConn ~= nil end, function(on)
        if on then return reachStart() end
        reachStop()
        return nil
    end)

    -- keybind for Reach to mouse
    local KEY_FILE = "CrimsonReachKey.txt"
    local reachKey, listening = nil, false
    pcall(function() reachKey = Enum.KeyCode[readfile(KEY_FILE)] end)
    r = row()
    local keyBtn = rowButton(r, 0, 1, "", function() listening = true end)
    table.insert(refreshers, function()
        keyBtn.Text = listening and "Press a key (Backspace clears)"
            or "Reach key: " .. (reachKey and reachKey.Name or "none")
    end)
    UIS.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if listening then
            listening = false
            reachKey = input.KeyCode ~= Enum.KeyCode.Backspace and input.KeyCode or nil
            pcall(function() writefile(KEY_FILE, reachKey and reachKey.Name or "") end)
        elseif not processed and not UIS:GetFocusedTextBox() and input.KeyCode == reachKey then
            if reachConn then
                reachStop()
            else
                local msg = reachStart()
                if msg then PANEL.log(msg, PURPLE.red) end
            end
        else
            return
        end
        refresh()
    end)

    for i, limb in LIMBS do
        if i % 2 == 1 then r = row() end
        toggle(r, (i - 1) % 2 * 0.5, 0.5, limb.name, function() return picked[limb.key] == true end, function(on)
            picked[limb.key] = on or nil
        end)
    end

    -- ── dance pole: one arm stands on the spot you click ──
    section("DANCE POLE (click to place)")
    local poleArm, poleHeight, placing, poleCF = "rightArm", 10, false, nil
    local poleNote
    local function say(text)
        poleNote.Text = text
        return text
    end
    local function placePole(cf)
        local ok, mode = api.pole_place(cf, poleArm, poleHeight)
        if not ok then return say(tostring(mode)) end
        poleCF = cf
        if not api.pole_stretchable(poleArm) then
            return say("Placed, but a one-piece arm cannot stretch")
        end
        return say(mode == "local" and "Placed (only you can see it)" or "Placed")
    end
    local function removePole()
        api.pole_clear()
        placing, poleCF = false, nil
        say("")
    end

    r = row()
    toggle(r, 0, 0.6, "Click to place", function() return placing end, function(on)
        if on and not api.is_reanimated() then return say("Reanimate first") end
        placing = on
        say(on and "Click the ground to place the pole" or "")
        return nil
    end)
    rowButton(r, 0.6, 0.4, "Remove pole", removePole)

    r = row()
    local armBtn = rowButton(r, 0, 1, "", function()
        removePole()
        poleArm = poleArm == "rightArm" and "leftArm" or "rightArm"
    end)
    table.insert(refreshers, function()
        armBtn.Text = "Pole uses: " .. (poleArm == "rightArm" and "right arm" or "left arm")
    end)

    local function resize(step)
        poleHeight = math.clamp(poleHeight + step, 4, 40)
        if poleCF then return placePole(poleCF) end
        return nil
    end
    r = row()
    rowButton(r, 0, 0.3, "Shorter", function() return resize(-2) end)
    local heightBtn = rowButton(r, 0.3, 0.4, "", function() end)
    rowButton(r, 0.7, 0.3, "Taller", function() return resize(2) end)
    table.insert(refreshers, function() heightBtn.Text = "Height " .. poleHeight end)
    poleNote = make("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
        TextColor3 = PURPLE.muted, Font = Enum.Font.Code, TextSize = 11, TextWrapped = true,
    }, row(28))

    UIS.InputBegan:Connect(function(i, processed)
        if processed or not placing or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local skip = {}
        if api.get_real_character() then table.insert(skip, api.get_real_character()) end
        if LP.Character then table.insert(skip, LP.Character) end
        params.FilterDescendantsInstances = skip
        local m = UIS:GetMouseLocation()
        local ray = cam:ViewportPointToRay(m.X, m.Y)
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if hit then placePole(CFrame.new(hit.Position)) end
    end)

    -- ── emotes tab ──
    list = pages.Emotes
    section("ANIMATIONS (ID, URL, .txt or paste)")
    local speed, reversed, paused, assetTrack = 1, false, false, nil

    local function stopAll()
        api.cancel_pending()
        api.stop_animation()
        if assetTrack then pcall(function() assetTrack:Stop() end); assetTrack = nil end
    end

    local function play(entry)
        stopAll()
        local isFile = entry:lower():match("%.txt$") ~= nil
        local isText = entry:match("^%s*return[%s{]") ~= nil or entry:match("^%s*{") ~= nil
        if isFile or isText or entry:match("^http") then
            if not api.is_reanimated() then return "Reanimate first" end
            if isFile or isText then
                local src, key = entry, "text:" .. entry
                if isFile then
                    local ok, body = pcall(readfile, "CrimsonAnims/" .. entry)
                    if not ok then ok, body = pcall(readfile, entry) end
                    if not ok then return "File not found: " .. entry end
                    src, key = body, "file:" .. entry
                end
                local loaded, why = api.load_animation(key, src)
                if not loaded then return why end
                entry = key
            end
            task.spawn(function()
                local err = api.play_animation(entry, speed)
                if type(err) == "string" then PANEL.log(err, PURPLE.red) end
            end)
            return "Loading animation"
        end
        local id = entry:match("%d%d%d%d%d+")
        if not id then return "Enter an emote ID or a URL" end
        -- play on whichever body the reanim code is animating
        local char = (api.is_reanimated() and api.get_anim_body()) or LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return "No character" end
        local animator = hum:FindFirstChildOfClass("Animator") or make("Animator", {}, hum)
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. id
        local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
        if not ok then return "Could not load emote " .. id end
        track.Priority = Enum.AnimationPriority.Action4
        track.Looped = true
        track:Play()
        track:AdjustSpeed(paused and 0 or speed * (reversed and -1 or 1))
        assetTrack = track
        return "Playing emote " .. id
    end

    local function applyPlayback()
        api.set_animation_speed(speed)
        api.set_animation_dir(reversed and -1 or 1)
        api.set_animation_paused(paused)
        if assetTrack then assetTrack:AdjustSpeed(paused and 0 or speed * (reversed and -1 or 1)) end
    end

    r = row()
    local entryBox = box(r, 0.64, "ID, file.txt, paste...")

    local FILE = "CrimsonEmotes.txt"
    local saved = {}
    -- one line per animation: source <tab> name <tab> key
    pcall(function()
        for line in readfile(FILE):gmatch("[^\r\n]+") do
            local f = string.split(line, "\t")
            table.insert(saved, {
                entry = f[1],
                name = (f[2] and f[2] ~= "") and f[2] or nil,
                key = (f[3] and f[3] ~= "") and f[3] or nil,
            })
        end
    end)
    local savedRows = {}
    local savedHolder
    local function store()
        local lines = {}
        for _, item in saved do
            table.insert(lines, item.entry .. "\t" .. (item.name or "") .. "\t" .. (item.key or ""))
        end
        pcall(function() writefile(FILE, table.concat(lines, "\n")) end)
    end

    local binding, renaming, lastKeyed = nil, nil, nil
    local function drawSaved()
        for _, f in savedRows do f:Destroy() end
        table.clear(savedRows)
        savedHolder.Size = UDim2.new(1, -8, 0, math.max(24, #saved * 28 - 4))
        if #saved == 0 then
            table.insert(savedRows, make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
                Text = "Nothing saved yet. Enter one above and press Save",
                TextColor3 = PURPLE.muted, Font = Enum.Font.Code, TextSize = 11,
            }, savedHolder))
        end
        for i, item in saved do
            local f = make("Frame", {
                Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, (i - 1) * 28),
                BackgroundTransparency = 1,
            }, savedHolder)
            if renaming == item then
                local nameEdit = box(f, 0.5, "New name")
                nameEdit.Text = item.name or ""
                nameEdit.FocusLost:Connect(function()
                    if renaming ~= item then return end
                    local name = nameEdit.Text:gsub("[\t\r\n]", " "):match("^%s*(.-)%s*$")
                    item.name = name ~= "" and name or nil
                    renaming = nil
                    store()
                    task.defer(drawSaved)
                end)
                task.defer(function() nameEdit:CaptureFocus() end)
            else
                rowButton(f, 0, 0.5, item.name or item.entry:sub(-22), function() return play(item.entry) end)
            end
            rowButton(f, 0.5, 0.22, binding == item and "Press..." or item.key or "Bind", function()
                binding = item
                task.defer(drawSaved)
            end)
            rowButton(f, 0.72, 0.16, "Edit", function()
                renaming = item
                task.defer(drawSaved)
            end)
            rowButton(f, 0.88, 0.12, "×", function()
                table.remove(saved, i)
                if binding == item then binding = nil end
                store()
                task.defer(drawSaved)
            end)
            table.insert(savedRows, f)
        end
    end

    UIS.InputBegan:Connect(function(i, processed)
        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if binding then
            local name = i.KeyCode ~= Enum.KeyCode.Backspace and i.KeyCode.Name or nil
            for _, other in saved do
                if name and other.key == name then other.key = nil end
            end
            binding.key = name
            binding = nil
            store()
            drawSaved()
            return
        end
        if processed or UIS:GetFocusedTextBox() then return end
        for _, item in saved do
            if item.key == i.KeyCode.Name then
                local playing = api.is_animation_playing() or (assetTrack and assetTrack.IsPlaying)
                if lastKeyed == item and playing then
                    lastKeyed = nil
                    stopAll()
                else
                    lastKeyed = item
                    local msg = play(item.entry)
                    if msg then PANEL.log(msg, PURPLE.accent2) end
                end
                return
            end
        end
    end)

    rowButton(r, 0.64, 0.18, "Play", function() return play(entryBox.Text) end)
    rowButton(r, 0.82, 0.18, "Save", function()
        local entry = entryBox.Text:match("^%s*(.-)%s*$")
        if entry == "" then return end
        for _, item in saved do
            if item.entry == entry then return end
        end
        if entry:find("{", 1, true) or entry:find("\n", 1, true) then
            local n, name = 1, "anim1.txt"
            local ok = pcall(function()
                if not isfolder("CrimsonAnims") then makefolder("CrimsonAnims") end
                while isfile("CrimsonAnims/" .. name) do
                    n += 1
                    name = "anim" .. n .. ".txt"
                end
                writefile("CrimsonAnims/" .. name, entry)
            end)
            if not ok then return "Your executor cannot write files" end
            entry = name
            entryBox.Text = ""
        end
        table.insert(saved, { entry = entry })
        store()
        drawSaved()
        return nil
    end)
    section("SAVED ANIMATIONS (click to play)")
    savedHolder = row(0)
    drawSaved()

    -- one button for every .txt file in the CrimsonAnims folder
    section("FILES IN workspace/CrimsonAnims")
    local fileRows = {}
    local refreshRow = row()
    local function drawFiles()
        for _, f in fileRows do f:Destroy() end
        table.clear(fileRows)
        local ok, files = pcall(function()
            if not isfolder("CrimsonAnims") then makefolder("CrimsonAnims") end
            return listfiles("CrimsonAnims")
        end)
        if not ok then return "Your executor cannot list files, type the file name instead" end
        table.sort(files)
        for _, path in files do
            local name = path:match("[^/\\]+$")
            if name and name:lower():match("%.txt$") then
                local f = row(24)
                f.Parent = refreshRow.Parent
                f.LayoutOrder = refreshRow.LayoutOrder
                rowButton(f, 0, 1, name, function() return play(name) end)
                table.insert(fileRows, f)
            end
        end
        return nil
    end
    rowButton(refreshRow, 0, 1, "Refresh files", drawFiles)
    drawFiles()

    r = row()
    rowButton(r, 0, 0.25, "Stop", stopAll)
    toggle(r, 0.25, 0.4, "Pause", function() return paused end, function(on) paused = on; applyPlayback() end)
    toggle(r, 0.65, 0.35, "Rev", function() return reversed end, function(on) reversed = on; applyPlayback() end)

    r = row()
    rowButton(r, 0, 0.25, "Slower", function() speed = math.max(0.25, speed - 0.25); applyPlayback() end)
    local speedBtn = rowButton(r, 0.25, 0.5, "", function() speed = 1; applyPlayback() end)
    rowButton(r, 0.75, 0.25, "Faster", function() speed = math.min(4, speed + 0.25); applyPlayback() end)
    table.insert(refreshers, function() speedBtn.Text = "Speed " .. speed .. "x" end)

    local BLENDS = { "off", "smooth", "snappy", "floaty" }
    local blendBtn = rowButton(row(), 0, 1, "", function()
        local i = table.find(BLENDS, api.get_blend() or "off")
        api.set_blend(BLENDS[i % #BLENDS + 1])
    end)
    table.insert(refreshers, function() blendBtn.Text = "Blend: " .. (api.get_blend() or "off") end)

    -- ── mimic (body tab) ──
    list = pages.Body
    section("MIMIC A PLAYER")
    r = row()
    local nameBox = box(r, 0.64, "Player name")
    local mimicBtn = rowButton(r, 0.64, 0.36, "", function()
        if api.mimic_active() then api.mimic_stop("Mimic off"); return "Mimic off" end
        runCommand("!mimic " .. nameBox.Text)
        return nil
    end)
    table.insert(refreshers, function()
        mimicBtn.Text = api.mimic_active() and "Stop" or "Mimic"
        mimicBtn.BackgroundColor3 = api.mimic_active() and PURPLE.accent or PURPLE.surf2
    end)

    api.on_deactivate(function()
        api.mimic_stop("Reanimation stopped")
        tricks.head.on, tricks.torso.on = false, false
        placing, poleCF = false, nil
        say("")
    end)

    task.spawn(function()
        while rWin.Parent do
            refresh()
            task.wait(0.25)
        end
    end)
end

local function placeRelative(win, mode)
    local px, py = panel.AbsolutePosition.X, panel.AbsolutePosition.Y
    local w, h = panel.AbsoluteSize.X, panel.AbsoluteSize.Y
    if mode == "left" then
        win.Position = UDim2.fromOffset(px - 14, py)
    elseif mode == "right" then
        win.Position = UDim2.fromOffset(px + w + 14, py)
    else
        win.Position = UDim2.fromOffset(px + w / 2, py + h + 14)
    end
end

syncTabs = function()
    local cmd = openTabs.Commands == true
    listFrame.Visible = cmd
    input.Visible = cmd
    go.Visible = cmd
    greet.Visible = not cmd

    if openTabs.Players then
        if not pWin.Visible then placeRelative(pWin, "left") end
        pWin.Visible = true
        refreshPlayers(true)
    else
        pWin.Visible = false
    end

    if openTabs.Output then
        if not oWin.Visible then placeRelative(oWin, "below") end
        oWin.Visible = true
    else
        oWin.Visible = false
    end

    if openTabs.Reanimate then
        if not rWin.Visible then placeRelative(rWin, "right") end
        rWin.Visible = true
    else
        rWin.Visible = false
    end

    paintTabs()
end

pClose.Activated:Connect(function()
    openTabs.Players = false
    syncTabs()
end)
syncTabs()
searchBox:GetPropertyChangedSignal("Text"):Connect(function() refreshPlayers() end)
searchBox.FocusLost:Connect(function() refreshPlayers(true) end)
Players.PlayerAdded:Connect(function() refreshPlayers() end)
Players.PlayerRemoving:Connect(function() refreshPlayers() end)

local function submit()
    local t = input.Text
    input.Text = ""
    runCommand(t)
end
go.Activated:Connect(submit)
input.FocusLost:Connect(function(enter) if enter then submit() end end)

local welcome = make("Sound", { SoundId = WELCOME_SOUND, Volume = 0.7 }, gui)

local open = false
button.Activated:Connect(function()
    open = not open
    button.Text = open and "Close" or "Menu"
    if open then panel.Visible = true end
    local tween = TweenService:Create(panel,
        TweenInfo.new(0.4, open and Enum.EasingStyle.Back or Enum.EasingStyle.Quad),
        { Size = UDim2.fromOffset(panelW, open and panelH or 0) })
    tween.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed and not open then panel.Visible = false end
    end)
    tween:Play()
    if open then
        if WELCOME_SOUND ~= "" then welcome:Play() end
        title.TextTransparency = 1
        TweenService:Create(title, TweenInfo.new(0.8), { TextTransparency = 0 }):Play()
    end
end)

local dragStart, startPos = nil, nil
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragStart, startPos = i.Position, panel.Position
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        local wasDragging = dragStart ~= nil
        dragStart = nil
        if wasDragging and (openTabs.Players or openTabs.Output or openTabs.Reanimate) then syncTabs() end
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragStart and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        panel.Position = startPos + UDim2.fromOffset(d.X, d.Y)
    end
end)

-- ═══════════ STATS / CHAT / RESPAWN ═══════════
local frames = 0
RunService.RenderStepped:Connect(function() frames += 1 end)

local executorName = "Client"
pcall(function()
    if identifyexecutor then executorName = identifyexecutor() end
end)
if executorName == "Client" then
    pcall(function()
        if getexecutorname then executorName = getexecutorname() end
    end)
end

task.spawn(function()
    while gui.Parent do
        local ok, ping = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        local stamp = os.date("%I:%M:%S %p")
        local statLine = `{frames} FPS · {ok and math.floor(ping) or 0} ms · {stamp}`
        statsLabel.Text = statLine
        dockStats.Text = `{executorName} · {statLine}`
        frames = 0
        task.wait(1)
    end
end)

if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    TextChatService.SendingMessage:Connect(function(m)
        if m.Text:sub(1, 1) == "!" then runCommand(m.Text) end
    end)
else
    LP.Chatted:Connect(function(m)
        if m:sub(1, 1) == "!" then runCommand(m) end
    end)
end

LP.CharacterAdded:Connect(function(char)
    if char.Name == "ReanimClone" then return end
    flyStop()
    noclipStop()
    ncStop(true)
    drawTag()
end)
task.spawn(drawTag)

env.Crimson = { run = runCommand, CMD = CMD, REANIM = REANIM }
log("Loaded", PURPLE.accent2)
LOAD.onDone = function() gui.Enabled = true end
LOAD.finish()