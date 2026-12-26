-- ╔══════════════════════════════════════════════╗
-- ║  GOD FX v6.3 | Dashboard horizontal          ║
-- ║  Efectos · Color · Enfoque · Zoom · Cámara   ║
-- ║  Chroma B/W · Minimizable · Mobile Friendly  ║
-- ╚══════════════════════════════════════════════╝

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local Lighting     = game:GetService("Lighting")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if _G.GodFX_Cleanup then pcall(_G.GodFX_Cleanup) end

local conns = {}
local function bind(c) table.insert(conns, c); return c end

-- ──────────────────────────────────────────
--  PANTALLA DE CARGA
-- ──────────────────────────────────────────
local LOAD = { shown = 0, target = 0, done = false }

do
    for _, g in ipairs(playerGui:GetChildren()) do
        if g.Name == "GodFX_Loading" then g:Destroy() end
    end
    local oldBlur = Lighting:FindFirstChild("GodLoadBlur")
    if oldBlur then oldBlur:Destroy() end

    local WHITE = Color3.fromRGB(255, 255, 255)
    local BLACK = Color3.fromRGB(12, 12, 12)

    local function nointeract(f)
        pcall(function() f.Interactable = false end)
        return f
    end

    local function rounded(p, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r)
        c.Parent = p
        return c
    end

    local grads = {}
    local function chromaGrad(parent, soft)
        local g = Instance.new("UIGradient")
        if soft then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0,   Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 120)),
                ColorSequenceKeypoint.new(1,   Color3.fromRGB(255, 255, 255)),
            })
        else
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0,    Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.25, Color3.fromRGB(130, 130, 130)),
                ColorSequenceKeypoint.new(0.5,  Color3.fromRGB(10, 10, 10)),
                ColorSequenceKeypoint.new(0.75, Color3.fromRGB(130, 130, 130)),
                ColorSequenceKeypoint.new(1,    Color3.fromRGB(255, 255, 255)),
            })
        end
        g.Parent = parent
        table.insert(grads, g)
        return g
    end

    local function chromaStrokeL(parent, thickness)
        local s = Instance.new("UIStroke")
        s.Thickness = thickness
        s.Color = WHITE
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = parent
        chromaGrad(s, false)
        return s
    end

    local function label(parent, str, size, color, font, align)
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Text = str
        t.TextSize = size
        t.TextColor3 = color
        t.Font = font
        t.TextXAlignment = align
        nointeract(t)
        t.Parent = parent
        return t
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "GodFX_Loading"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100
    gui.Parent = playerGui
    LOAD.gui = gui

    local blur = Instance.new("BlurEffect")
    blur.Name = "GodLoadBlur"
    blur.Size = 0
    blur.Parent = Lighting
    LOAD.blur = blur
    TweenService:Create(blur, TweenInfo.new(0.4), { Size = 18 }):Play()

    local dim = Instance.new("Frame")
    dim.Size = UDim2.new(1, 0, 1, 0)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 1
    dim.BorderSizePixel = 0
    dim.Parent = gui
    nointeract(dim)
    TweenService:Create(dim, TweenInfo.new(0.4), { BackgroundTransparency = 0.45 }):Play()

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 400)
    local base = math.clamp((vp.Y - 20) / 140, 0.6, 1)

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.new(0.5, 0, 0.5, 0)
    card.Size = UDim2.fromOffset(280, 140)
    card.BackgroundColor3 = BLACK
    card.BorderSizePixel = 0
    card.Parent = gui
    nointeract(card)
    rounded(card, 18)
    chromaStrokeL(card, 2.5)

    local cardScale = Instance.new("UIScale")
    cardScale.Scale = base * 0.85
    cardScale.Parent = card
    TweenService:Create(cardScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = base }):Play()

    -- Logo "G"
    local logo = Instance.new("Frame")
    logo.AnchorPoint = Vector2.new(0.5, 0)
    logo.Position = UDim2.new(0.5, 0, 0, 14)
    logo.Size = UDim2.fromOffset(40, 40)
    logo.BackgroundColor3 = BLACK
    logo.BorderSizePixel = 0
    logo.Parent = card
    nointeract(logo)
    rounded(logo, 12)
    chromaStrokeL(logo, 2)

    local logoG = label(logo, "G", 24, WHITE, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
    logoG.Size = UDim2.new(1, 0, 1, 0)
    chromaGrad(logoG, true)

    -- Título
    local title = label(card, "GOD FX", 17, WHITE, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    title.Position = UDim2.new(0, 0, 0, 62)
    title.Size = UDim2.new(1, 0, 0, 22)
    chromaGrad(title, true)

    -- Estado y porcentaje
    local status = label(card, "Iniciando...", 11, Color3.fromRGB(160, 160, 160), Enum.Font.Gotham, Enum.TextXAlignment.Left)
    status.Position = UDim2.new(0, 20, 0, 92)
    status.Size = UDim2.new(1, -90, 0, 14)

    local pct = label(card, "0%", 11, WHITE, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
    pct.AnchorPoint = Vector2.new(1, 0)
    pct.Position = UDim2.new(1, -20, 0, 92)
    pct.Size = UDim2.fromOffset(50, 14)

    -- Barra de progreso
    local track = Instance.new("Frame")
    track.Position = UDim2.new(0, 20, 0, 116)
    track.Size = UDim2.new(1, -40, 0, 6)
    track.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    track.BorderSizePixel = 0
    track.Parent = card
    nointeract(track)
    rounded(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = WHITE
    fill.BorderSizePixel = 0
    fill.Parent = track
    nointeract(fill)
    rounded(fill, 3)
    chromaGrad(fill, true)

    -- Animación (solo avanza mientras el script cede frames con LOAD.step)
    local ang = 0
    LOAD.conn = RunService.Heartbeat:Connect(function(dt)
        ang = (ang + dt * 120) % 360
        for _, g in ipairs(grads) do g.Rotation = ang end
        LOAD.shown += (LOAD.target - LOAD.shown) * math.min(1, dt * 7)
        fill.Size = UDim2.new(math.clamp(LOAD.shown / 100, 0, 1), 0, 1, 0)
        pct.Text = math.floor(LOAD.shown + 0.5) .. "%"
    end)

    -- Avanza la barra y cede un frame para que se dibuje
    function LOAD.step(p, msg)
        if LOAD.done then return end
        if p > LOAD.target then LOAD.target = p end
        if msg then status.Text = msg end
        task.wait()
    end

    -- Completa la barra, desvanece la pantalla y revela el UI
    function LOAD.finish()
        if LOAD.done then return end
        LOAD.done = true
        LOAD.target = 100
        task.spawn(function()
            local t0 = os.clock()
            while LOAD.shown < 98.5 and os.clock() - t0 < 0.8 do task.wait() end
            status.Text = "Listo"
            task.wait(0.15)

            if LOAD.onDone then pcall(LOAD.onDone) end

            local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(blur, ti, { Size = 0 }):Play()
            TweenService:Create(dim, ti, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(cardScale, ti, { Scale = base * 1.06 }):Play()
            TweenService:Create(card, ti, { BackgroundTransparency = 1 }):Play()
            for _, d in ipairs(card:GetDescendants()) do
                local goal
                if d:IsA("UIStroke") then
                    goal = { Transparency = 1 }
                elseif d:IsA("TextLabel") then
                    goal = { TextTransparency = 1 }
                elseif d:IsA("GuiObject") then
                    goal = { BackgroundTransparency = 1 }
                end
                if goal then TweenService:Create(d, ti, goal):Play() end
            end

            task.wait(0.45)
            if LOAD.conn then LOAD.conn:Disconnect() end
            pcall(function() blur:Destroy() end)
            pcall(function() gui:Destroy() end)
        end)
    end

    -- Seguro: si algo falla, la pantalla de carga nunca se queda pegada
    task.delay(30, function() LOAD.finish() end)
end

LOAD.step(4, "Iniciando...")

-- Ejecuta una sección aislada: si falla, el resto del UI sigue cargando
local errors = {}
local function safe(name, fn)
    local ok, err = pcall(fn)
    if not ok then
        table.insert(errors, name)
        warn("[GOD FX] error en " .. name .. ": " .. tostring(err))
    end
end

-- ──────────────────────────────────────────
--  ESTADO
-- ──────────────────────────────────────────
local S = {
    motion = { on = false, mode = "full", intensity = 50, smooth = 50, max = 20,
               radial = 60, lines = 50, vignette = 35, twist = 60, fov = 8, thresh = 14 },
    blur   = { on = false, size = 12 },
    dof    = { on = false, auto = true, offset = 0, focus = 30, radius = 20, near = 0.3, far = 0.5 },
    zoom   = { on = false, amount = 3, smooth = 60, floating = true, hold = false, active = false },
    cam    = { on = false, rot = 55, follow = 20, blur = 25 },
    pos    = { mode = "default" },   -- default | head | torso
    color  = { on = false, bright = 0, contrast = 0, sat = 0, temp = 0, tint = Color3.new(1, 1, 1) },
    bloom  = { on = false, intensity = 0.5, size = 24, threshold = 1.5 },
    rays   = { on = false, intensity = 0.25, spread = 1, src = "auto", ownSun = false },
    atmo   = { on = false, density = 0.3, haze = 0, glare = 0, color = "orig" },
    light  = { on = false, time = Lighting.ClockTime, exposure = Lighting.ExposureCompensation },
}

-- ──────────────────────────────────────────
--  PROPIEDADES PROTEGIDAS (Roblox las restringe; se intenta con el ejecutor)
-- ──────────────────────────────────────────
local function propGet(inst, name)
    local ok, v = pcall(function() return inst[name] end)
    if ok then return v end
    if typeof(gethiddenproperty) == "function" then
        local ok2, v2 = pcall(gethiddenproperty, inst, name)
        if ok2 then return v2 end
    end
    return nil
end

local function propSet(inst, name, value)
    local ok = pcall(function() inst[name] = value end)
    if not ok and typeof(sethiddenproperty) == "function" then
        ok = pcall(sethiddenproperty, inst, name, value)
    end
    if not ok then return false end
    local now = propGet(inst, name)
    return now == nil or now == value
end

-- Detecta el sistema de luz actual (Unified Lighting o Technology clásico)
local function detectLighting()
    local ls = propGet(Lighting, "LightingStyle")
    local pr = propGet(Lighting, "PrioritizeLightingQuality")
    local tc = propGet(Lighting, "Technology")
    local style = (typeof(ls) == "EnumItem") and ls.Name or nil
    local tech  = (typeof(tc) == "EnumItem") and tc.Name or nil
    local label
    if style and pr ~= nil then
        if style == "Realistic" then
            label = pr and "Future" or "Realistic ligero"
        elseif style == "Soft" then
            label = pr and "ShadowMap" or "Voxel"
        end
    end
    if not label and tech then label = tech end
    return {
        style = style,
        prio  = (type(pr) == "boolean") and pr or nil,
        tech  = tech,
        label = label or "desconocido",
        known = label ~= nil,
    }
end

-- ──────────────────────────────────────────
--  EFECTOS (Lighting)
-- ──────────────────────────────────────────
local function mk(class, name)
    local old = Lighting:FindFirstChild(name)
    if old then old:Destroy() end
    local e = Instance.new(class)
    e.Name = name
    e.Parent = Lighting
    return e
end

LOAD.step(12, "Preparando efectos...")
local blurFx   = mk("BlurEffect", "GodBlur");        blurFx.Size = 0;   blurFx.Enabled = false
local motionFx = mk("BlurEffect", "GodMotionBlur");  motionFx.Size = 0; motionFx.Enabled = false
local smoothFx = mk("BlurEffect", "GodSmoothBlur");  smoothFx.Size = 0; smoothFx.Enabled = false
local dofFx    = mk("DepthOfFieldEffect", "GodDOF"); dofFx.Enabled = false
local ccFx     = mk("ColorCorrectionEffect", "GodColor"); ccFx.Enabled = false
local bloomFx  = mk("BloomEffect", "GodBloom");      bloomFx.Enabled = false
local raysFx   = mk("SunRaysEffect", "GodSunRays");  raysFx.Enabled = false

local function applyBlur()
    blurFx.Enabled = S.blur.on
    blurFx.Size    = S.blur.on and S.blur.size or 0
end

local function applyDoF()
    dofFx.Enabled       = S.dof.on
    dofFx.InFocusRadius = S.dof.radius
    dofFx.NearIntensity = S.dof.near
    dofFx.FarIntensity  = S.dof.far
    if not S.dof.auto then dofFx.FocusDistance = S.dof.focus end
end

local function applyColor()
    local t    = S.color.temp / 100
    local warm = math.max(t, 0)
    local cool = math.max(-t, 0)
    local r = 1 - 0.20 * cool
    local g = 1 - 0.08 * math.abs(t)
    local b = 1 - 0.20 * warm
    local base = S.color.tint
    ccFx.Enabled    = S.color.on
    ccFx.Brightness = S.color.bright
    ccFx.Contrast   = S.color.contrast
    ccFx.Saturation = S.color.sat
    ccFx.TintColor  = Color3.new(base.R * r, base.G * g, base.B * b)
end

local function applyBloom()
    bloomFx.Enabled   = S.bloom.on
    bloomFx.Intensity = S.bloom.intensity
    bloomFx.Size      = S.bloom.size
    bloomFx.Threshold = S.bloom.threshold
end

-- Rayos de luz: efecto nativo (el Enabled lo decide updateRays)
local function applyRays()
    raysFx.Intensity = S.rays.intensity
    raysFx.Spread    = S.rays.spread
    if not S.rays.on then raysFx.Enabled = false end
end

-- ── Atmósfera (usa la del juego si existe y la restaura al apagar) ──
local applyAtmo, atmoRelease
do
    local ATMO_COLORS = {
        gray   = Color3.fromRGB(190, 190, 190),
        blue   = Color3.fromRGB(150, 185, 230),
        warm   = Color3.fromRGB(235, 185, 130),
        purple = Color3.fromRGB(170, 120, 220),
    }
    local atmo, atmoOwned, atmoOrig

    local function acquire()
        if atmo and atmo.Parent then return atmo end
        local ex = Lighting:FindFirstChildOfClass("Atmosphere")
        if ex then
            atmo, atmoOwned = ex, false
            atmoOrig = { Density = ex.Density, Haze = ex.Haze, Glare = ex.Glare, Color = ex.Color }
        else
            atmo = Instance.new("Atmosphere")
            atmo.Name = "GodAtmosphere"
            atmo.Parent = Lighting
            atmoOwned, atmoOrig = true, nil
        end
        return atmo
    end

    atmoRelease = function()
        if not atmo then return end
        if atmoOwned then
            atmo:Destroy()
        elseif atmoOrig and atmo.Parent then
            for k, v in pairs(atmoOrig) do pcall(function() atmo[k] = v end) end
        end
        atmo, atmoOrig = nil, nil
    end

    applyAtmo = function()
        if S.atmo.on then
            local a = acquire()
            a.Density = S.atmo.density
            a.Haze    = S.atmo.haze
            a.Glare   = S.atmo.glare
            local col = ATMO_COLORS[S.atmo.color]
            if col then a.Color = col elseif atmoOrig then a.Color = atmoOrig.Color end
        else
            atmoRelease()
        end
    end
end

-- ── Hora del día + exposición ──
local lightOrig
local function setLight(on)
    if on then
        if not lightOrig then
            lightOrig = { time = Lighting.ClockTime, exp = Lighting.ExposureCompensation }
        end
        S.light.on = true
    else
        S.light.on = false
        if lightOrig then
            Lighting.ClockTime = lightOrig.time
            Lighting.ExposureCompensation = lightOrig.exp
            lightOrig = nil
        end
    end
end

-- ── Sistema de luz (Unified Lighting / Technology) ──
local SYS = {}
do
    local orig, touched = nil, {}

    local function capture()
        if orig then return end
        orig = {
            LightingStyle             = propGet(Lighting, "LightingStyle"),
            PrioritizeLightingQuality = propGet(Lighting, "PrioritizeLightingQuality"),
            Technology                = propGet(Lighting, "Technology"),
        }
    end

    function SYS.apply(props)
        capture()
        local ok = true
        for name, value in pairs(props) do
            touched[name] = true
            if not propSet(Lighting, name, value) then ok = false end
        end
        return ok
    end

    function SYS.restore(names)
        if not orig then return true end
        local list = names
        if not list then
            list = {}
            for n in pairs(touched) do table.insert(list, n) end
        end
        local ok = true
        for _, name in ipairs(list) do
            local v = orig[name]
            if v ~= nil and touched[name] then
                if not propSet(Lighting, name, v) then ok = false end
                touched[name] = nil
            end
        end
        return ok
    end
end

-- ──────────────────────────────────────────
--  CÁMARA
-- ──────────────────────────────────────────
LOAD.step(28, "Cargando cámara...")
local zoomAlpha, baseFOV, zooming = 0, 70, false
local camS = { rot = nil, focus = nil, raw = nil, out = nil }
local fx   = {
    look = nil, pos = nil, cf = nil, mSize = 0, sSize = 0, dof = nil,
    vN = 0, rN = 0, yawN = 0, pitchN = 0,      -- factores de movimiento (0..1)
    kick = 0, kickApplied = 0,                 -- impulso de FOV
}

-- Suavizado con ataque rápido y caída ajustable
local function ease(cur, tgt, dt, rel)
    return cur + (tgt - cur) * (1 - math.exp(-dt * (tgt > cur and 20 or rel)))
end
local posActive = false
local updateRays   -- se define en la sección de rayos
local updateMB     -- capas de motion blur (se define más abajo)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

for _, n in ipairs({ "GodFXZoom", "GodFXPre", "GodFXPost" }) do
    pcall(function() RunService:UnbindFromRenderStep(n) end)
end

local function getHumanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function desiredSubject()
    local char = player.Character
    local hum  = getHumanoid()
    if not char or not hum then return nil end
    if S.pos.mode == "head" then
        return char:FindFirstChild("Head") or hum
    elseif S.pos.mode == "torso" then
        return char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
            or char:FindFirstChild("HumanoidRootPart")
            or hum
    end
    return hum
end

RunService:BindToRenderStep("GodFXPre", Enum.RenderPriority.Camera.Value - 1, function()
    local cam = workspace.CurrentCamera
    if not cam then return end

    if S.pos.mode ~= "default" then
        local sub = desiredSubject()
        if sub and cam.CameraSubject ~= sub then cam.CameraSubject = sub end
        posActive = true
    elseif posActive then
        posActive = false
        local hum = getHumanoid()
        if hum then cam.CameraSubject = hum end
    end

    if camS.out and camS.raw and cam.CFrame == camS.out then
        cam.CFrame = camS.raw
    end
end)

local function computeFocus(cam)
    local char   = player.Character
    local head   = char and char:FindFirstChild("Head")
    local origin = cam.CFrame.Position

    rayParams.FilterDescendantsInstances = { char }
    local r       = workspace:Raycast(origin, cam.CFrame.LookVector * 500, rayParams)
    local rayDist = r and (r.Position - origin).Magnitude or 300

    local dist = rayDist
    if head then
        local hd = (head.Position - origin).Magnitude
        if hd >= 1.5 then dist = hd end
    end
    dist = dist + (rayDist - dist) * zoomAlpha

    return math.max(dist + S.dof.offset, 0.5)
end

RunService:BindToRenderStep("GodFXPost", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    dt = math.clamp(dt, 1/240, 0.1)

    -- 0) HORA DEL DÍA / EXPOSICIÓN
    if S.light.on then
        Lighting.ClockTime = S.light.time
        Lighting.ExposureCompensation = S.light.exposure
    end

    -- 1) SUAVIZADO DE CÁMARA
    if S.cam.on and cam.CameraType ~= Enum.CameraType.Scriptable then
        local raw    = cam.CFrame
        local rawRot = raw - raw.Position

        local pivot = cam.Focus.Position
        local toF   = pivot - raw.Position
        if toF.Magnitude > 120 or (toF.Magnitude > 0.05 and toF.Unit:Dot(raw.LookVector) < 0.5) then
            pivot = raw.Position
        end

        if not camS.rot then camS.rot, camS.focus = rawRot, pivot end

        local rotRate = 120 * (5 / 120) ^ (S.cam.rot / 100)
        camS.rot = camS.rot:Lerp(rawRot, 1 - math.exp(-dt * rotRate))

        if S.cam.follow > 0 and (camS.focus - pivot).Magnitude < 60 then
            local fRate = 90 * (6 / 90) ^ (S.cam.follow / 100)
            camS.focus = camS.focus:Lerp(pivot, 1 - math.exp(-dt * fRate))
        else
            camS.focus = pivot
        end

        local rel   = raw.Position - pivot
        local delta = camS.rot * rawRot:Inverse()
        cam.CFrame  = CFrame.new(camS.focus + delta * rel) * camS.rot
        camS.raw, camS.out = raw, cam.CFrame
    else
        camS.rot, camS.focus, camS.raw, camS.out = nil, nil, nil, nil
    end

    -- 1.5) MEDICIÓN DE MOVIMIENTO (cámara ya suavizada) para el Motion Blur
    local cf     = cam.CFrame
    local M      = S.motion
    local master = M.intensity / 50
    local spdM, yawM, pitchM = 0, 0, 0
    if fx.cf then
        spdM = (cf.Position - fx.cf.Position).Magnitude / dt
        local lv = fx.cf:VectorToObjectSpace(cf.LookVector)
        yawM   = math.atan2(lv.X, -lv.Z) / dt
        pitchM = math.asin(math.clamp(lv.Y, -1, 1)) / dt
    end
    if spdM > 600 then spdM = 0 end   -- teletransporte: se ignora
    local angM = math.sqrt(yawM * yawM + pitchM * pitchM)

    local useSpeed = M.on and (M.mode == "full" or M.mode == "speed")
    local useRot   = M.on and (M.mode == "full" or M.mode == "rot")
    local relRate  = 14 - M.smooth * 0.11
    fx.vN     = ease(fx.vN,     useSpeed and math.clamp((spdM - M.thresh) / 100, 0, 1) or 0, dt, relRate)
    fx.rN     = ease(fx.rN,     useRot and math.clamp(angM / 4, 0, 1) or 0, dt, relRate)
    fx.yawN   = ease(fx.yawN,   useRot and math.clamp(math.abs(yawM) / 4, 0, 1) or 0, dt, relRate)
    fx.pitchN = ease(fx.pitchN, useRot and math.clamp(math.abs(pitchM) / 4, 0, 1) or 0, dt, relRate)

    -- 2) ZOOM (+ impulso de FOV del Motion Blur)
    local want = (S.zoom.on and S.zoom.active) and 1 or 0
    zoomAlpha += (want - zoomAlpha) * (1 - math.exp(-dt * (24 - S.zoom.smooth * 0.2)))
    if not zooming then baseFOV = cam.FieldOfView - fx.kickApplied end
    local kickT = (M.on and M.fov > 0) and (M.fov * fx.vN * math.min(master, 2)) or 0
    fx.kick += (kickT * (1 - zoomAlpha) - fx.kick) * (1 - math.exp(-dt * 6))
    if want == 0 and zoomAlpha < 0.002 then
        zoomAlpha = 0
        zooming = false
        cam.FieldOfView = baseFOV + fx.kick
    else
        zooming = true
        local half   = math.rad(baseFOV / 2)
        local target = math.deg(2 * math.atan(math.tan(half) / S.zoom.amount))
        cam.FieldOfView = baseFOV + (target - baseFOV) * zoomAlpha + fx.kick
    end
    fx.kickApplied = fx.kick

    -- 3) DEPTH OF FIELD AUTOMÁTICO
    if S.dof.on and S.dof.auto then
        local target = computeFocus(cam)
        if not fx.dof then fx.dof = target end
        fx.dof += (target - fx.dof) * (1 - math.exp(-dt * 8))
        dofFx.FocusDistance = fx.dof
    else
        fx.dof = nil
    end

    -- 4) MOTION BLUR: desenfoque global + capas de borde, y desenfoque de giro de cámara
    local look = cf.LookVector
    if M.on then
        local t
        if M.mode == "classic" then
            t = math.clamp((angM * 3 + spdM * 0.08) * master, 0, M.max)
        else
            t = math.clamp((fx.rN * 0.9 + fx.vN * 0.6) * M.max * master, 0, M.max)
        end
        fx.mSize += (t - fx.mSize) * (1 - math.exp(-dt * (22 - M.smooth * 0.2)))
        motionFx.Enabled = true
        motionFx.Size    = fx.mSize
    else
        fx.mSize = 0
        motionFx.Enabled = false
    end

    if S.cam.on and S.cam.blur > 0 then
        local t = math.clamp(angM * 0.6 * (S.cam.blur / 50), 0, 6)
        fx.sSize += (t - fx.sSize) * (1 - math.exp(-dt * 18))
        smoothFx.Size    = fx.sSize
        smoothFx.Enabled = fx.sSize > 0.2
    else
        fx.sSize = 0
        smoothFx.Enabled = false
    end

    if updateMB then
        local velDir = (fx.cf and spdM > 1) and (cf.Position - fx.cf.Position).Unit or nil
        local okM, errM = pcall(updateMB, dt, cam, velDir)
        if not okM then
            updateMB = nil
            warn("[GOD FX] capas de motion blur desactivadas por un error: " .. tostring(errM))
        end
    end

    fx.cf = cf
    fx.look, fx.pos = look, cf.Position

    -- 5) RAYOS DE LUZ (sol / luna)
    if updateRays then
        local okR, errR = pcall(updateRays, dt, cam)
        if not okR then
            updateRays = nil
            warn("[GOD FX] rayos desactivados por un error: " .. tostring(errR))
        end
    end
end)

-- ──────────────────────────────────────────
--  GUI BASE
-- ──────────────────────────────────────────
LOAD.step(42, "Construyendo interfaz...")
for _, g in ipairs(playerGui:GetChildren()) do
    if g.Name == "GodFX_UI" or g.Name == "GodFX_Rays" or g.Name == "GodFX_MB" then g:Destroy() end
end

local sg = Instance.new("ScreenGui")
sg.Name           = "GodFX_UI"
sg.ResetOnSpawn   = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.DisplayOrder   = 50
sg.Parent         = playerGui

local C = {
    BG    = Color3.fromRGB(12, 12, 12),
    PANEL = Color3.fromRGB(22, 22, 22),
    WHITE = Color3.fromRGB(255, 255, 255),
    SUB   = Color3.fromRGB(160, 160, 160),
    DIM   = Color3.fromRGB(95, 95, 95),
    OFF   = Color3.fromRGB(50, 50, 50),
}

local orderN = 0
local function ord() orderN += 1; return orderN end

local function corner(p, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = p; return c
end

local function pad(p, n)
    local u = Instance.new("UIPadding")
    u.PaddingTop, u.PaddingBottom = UDim.new(0, n), UDim.new(0, n)
    u.PaddingLeft, u.PaddingRight = UDim.new(0, n), UDim.new(0, n)
    u.Parent = p
end

-- Elemento decorativo: no captura toques
local function deco(f)
    pcall(function() f.Interactable = false end)
    return f
end

local function text(parent, str, size, color, font, align)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = str
    t.TextSize = size
    t.TextColor3 = color or C.WHITE
    t.Font = font or Enum.Font.Gotham
    t.TextXAlignment = align or Enum.TextXAlignment.Left
    t.TextTruncate = Enum.TextTruncate.AtEnd
    deco(t)
    t.Parent = parent
    return t
end

local function screenSize()
    local v = sg.AbsoluteSize
    if v.X < 2 or v.Y < 2 then
        v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 400)
    end
    return v
end

-- ── Chroma ──
local chromaList = {}

local function chromaStroke(parent, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 2
    s.Color = C.WHITE
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,    Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(0.25, Color3.fromRGB(130,130,130)),
        ColorSequenceKeypoint.new(0.5,  Color3.fromRGB(10,10,10)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(130,130,130)),
        ColorSequenceKeypoint.new(1,    Color3.fromRGB(255,255,255)),
    })
    g.Parent = s
    table.insert(chromaList, g)
    return s
end

local function chromaText(label)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90,90,90)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(255,255,255)),
    })
    g.Parent = label
    table.insert(chromaList, g)
end

local function chromaFill(frame)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140,140,140)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(255,255,255)),
    })
    g.Parent = frame
    table.insert(chromaList, g)
end

local glowG

do
    local ang, t = 0, 0
    bind(RunService.Heartbeat:Connect(function(dt)
        ang = (ang + dt * 90) % 360
        t += dt
        for _, g in ipairs(chromaList) do g.Rotation = ang end
        if glowG then glowG.Rotation = 45 + math.sin(t * 0.8) * 22 end
    end))
end

-- ──────────────────────────────────────────
--  RAYOS DE LUZ PROPIOS (sol y luna) — capa bajo el HUD del juego
-- ──────────────────────────────────────────
local RAY = {}   -- RAY.gui (pantalla) y RAY.status (etiqueta de la tarjeta)
LOAD.step(54, "Cargando rayos de luz...")

safe("rayos", function()
    local rayGui = Instance.new("ScreenGui")
    rayGui.Name           = "GodFX_Rays"
    rayGui.ResetOnSpawn   = false
    rayGui.IgnoreGuiInset = true
    rayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    rayGui.DisplayOrder   = -10
    rayGui.Parent         = playerGui
    RAY.gui = rayGui

    local rayLayer = Instance.new("Frame")
    rayLayer.Size = UDim2.new(1, 0, 1, 0)
    rayLayer.BackgroundTransparency = 1
    rayLayer.ClipsDescendants = true
    rayLayer.Visible = false
    rayLayer.Parent = rayGui
    deco(rayLayer)

    local SUN_COL  = Color3.fromRGB(255, 236, 190)
    local MOON_COL = Color3.fromRGB(190, 215, 255)
    local rayItems, rayCores = {}, {}

    local rng = Random.new(11)
    local N = 16
    for i = 1, N do
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0, 0.5)
        f.BackgroundColor3 = SUN_COL
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        f.Parent = rayLayer
        deco(f)
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = f
        table.insert(rayItems, {
            f = f,
            angle = (i - 1) * (360 / N) + rng:NextNumber(-8, 8),
            len   = rng:NextNumber(0.55, 1),
            width = rng:NextNumber(5, 20),
            alpha = rng:NextNumber(0.25, 0.55),
            speed = rng:NextNumber(0.2, 0.6),
            phase = rng:NextNumber(0, 6.28),
            sway  = rng:NextNumber(2, 7),
        })
    end
    for _, cfg in ipairs({ { 60, 0.5 }, { 140, 0.22 }, { 280, 0.1 } }) do
        local c = Instance.new("Frame")
        c.AnchorPoint = Vector2.new(0.5, 0.5)
        c.Size = UDim2.fromOffset(cfg[1], cfg[1])
        c.BackgroundColor3 = SUN_COL
        c.BackgroundTransparency = 1
        c.BorderSizePixel = 0
        c.Parent = rayLayer
        corner(c, cfg[1] / 2)
        deco(c)
        table.insert(rayCores, { f = c, k = cfg[2] })
    end

    local own = { vis = 0, occl = 0, t = 0, acc = 1, col = SUN_COL }

    local function updateRayStatus(src, isDay, useNative)
        if not RAY.status then return end
        local sky = Lighting:FindFirstChildOfClass("Sky")
        local skyTxt = "sin Sky propio"
        if sky then
            skyTxt = sky.CelestialBodiesShown and "Sky con sol y luna" or "Sky sin sol ni luna"
        end
        local d = detectLighting()
        local txt = string.format("%s (%s) · %s · %s",
            src == "sun" and "Sol" or "Luna",
            isDay and "día" or "noche",
            useNative and "efecto nativo" or "rayos propios",
            skyTxt)
        if d.known then txt = txt .. " · luz: " .. d.label end
        if d.tech == "Compatibility" or d.tech == "Legacy" then
            txt = txt .. " · este sistema limita los efectos"
        end
        RAY.status.Text = txt
    end

    updateRays = function(dt, cam)
        local ok1, sd = pcall(Lighting.GetSunDirection, Lighting)
        local ok2, md = pcall(Lighting.GetMoonDirection, Lighting)
        local sunDir  = ok1 and sd or Vector3.new(0, 1, 0)
        local moonDir = ok2 and md or -sunDir
        local isDay   = sunDir.Y > 0

        local src = S.rays.src
        if src == "auto" then src = isDay and "sun" or "moon" end
        local dir = (src == "sun") and sunDir or moonDir

        local useNative = S.rays.on and src == "sun" and not S.rays.ownSun
        raysFx.Enabled = useNative
        local useOwn = S.rays.on and not useNative

        own.acc += dt
        if own.acc >= 0.5 then
            own.acc = 0
            updateRayStatus(src, isDay, useNative)
        end

        local target, px, py = 0, 0, 0
        if useOwn then
            local v = cam:WorldToViewportPoint(cam.CFrame.Position + dir * 1000)
            if v.Z > 0 then
                px, py = v.X, v.Y
                local scr = screenSize()
                local dx = math.max(-px, 0, px - scr.X)
                local dy = math.max(-py, 0, py - scr.Y)
                local edge    = 1 - math.clamp(math.sqrt(dx * dx + dy * dy) / 350, 0, 1)
                local horizon = math.clamp((dir.Y + 0.03) * 6, 0, 1)

                rayParams.FilterDescendantsInstances = { player.Character }
                local hit = workspace:Raycast(cam.CFrame.Position, dir * 3000, rayParams)
                local blocked = 0
                if hit and hit.Instance then
                    local inst = hit.Instance
                    if not inst:IsA("BasePart") or inst.Transparency < 0.9 then blocked = 1 end
                end
                own.occl += (blocked - own.occl) * (1 - math.exp(-dt * 6))

                target = math.clamp(S.rays.intensity * 3, 0, 1) * edge * horizon * (1 - 0.85 * own.occl)
            end
        end

        own.vis += (target - own.vis) * (1 - math.exp(-dt * 8))
        if own.vis < 0.005 then
            rayLayer.Visible = false
            return
        end
        rayLayer.Visible = true

        local col = (src == "sun") and SUN_COL or MOON_COL
        if own.col ~= col then
            own.col = col
            for _, r in ipairs(rayItems) do r.f.BackgroundColor3 = col end
            for _, c in ipairs(rayCores) do c.f.BackgroundColor3 = col end
        end

        local scr  = screenSize()
        local len0 = (0.3 + 0.7 * S.rays.spread) * math.max(scr.X, scr.Y)
        own.t += dt
        for _, r in ipairs(rayItems) do
            r.f.Position = UDim2.fromOffset(px, py)
            r.f.Rotation = r.angle + math.sin(own.t * r.speed + r.phase) * r.sway + own.t * 1.5
            r.f.Size = UDim2.fromOffset(len0 * r.len, r.width)
            r.f.BackgroundTransparency = 1 - own.vis * r.alpha
        end
        for _, c in ipairs(rayCores) do
            c.f.Position = UDim2.fromOffset(px, py)
            c.f.BackgroundTransparency = 1 - own.vis * c.k
        end
    end
end)

-- ──────────────────────────────────────────
--  MOTION BLUR: capas de borde (radial, líneas, viñeta y giro)
-- ──────────────────────────────────────────
local MBL = {}

safe("motion blur (capas)", function()
    local gui = Instance.new("ScreenGui")
    gui.Name           = "GodFX_MB"
    gui.ResetOnSpawn   = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder   = -9
    gui.Parent         = playerGui
    MBL.gui = gui

    local rng   = Random.new(23)
    local WHITE = Color3.fromRGB(255, 255, 255)
    local BLACK = Color3.fromRGB(0, 0, 0)

    local function newLayer()
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 1, 0)
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        f.Visible = false
        f.Parent = gui
        deco(f)
        return f
    end

    -- 1) Radial: estrías que salen del punto de fuga y se ven sobre todo en los bordes
    local radial = newLayer()
    local foe = Instance.new("Frame")
    foe.Size = UDim2.fromOffset(0, 0)
    foe.BackgroundTransparency = 1
    foe.BorderSizePixel = 0
    foe.Parent = radial
    deco(foe)

    local soft, thin = {}, {}
    local function streaks(list, n, wMin, wMax, aMin, aMax, lMin)
        for i = 1, n do
            local f = Instance.new("Frame")
            f.AnchorPoint = Vector2.new(0, 0.5)
            f.BackgroundColor3 = WHITE
            f.BackgroundTransparency = 1
            f.BorderSizePixel = 0
            f.Rotation = (i - 1) * (360 / n) + rng:NextNumber(-6, 6)
            f.Parent = foe
            deco(f)
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0.5, 0)
            c.Parent = f
            local g = Instance.new("UIGradient")
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0,    1),
                NumberSequenceKeypoint.new(0.28, 1),
                NumberSequenceKeypoint.new(0.62, 0.72),
                NumberSequenceKeypoint.new(1,    0.3),
            })
            g.Parent = f
            table.insert(list, {
                f = f,
                w   = rng:NextNumber(wMin, wMax),
                a   = rng:NextNumber(aMin, aMax),
                len = rng:NextNumber(lMin, 1),
                sp  = rng:NextNumber(2, 7),
                ph  = rng:NextNumber(0, 6.28),
            })
        end
    end
    streaks(soft, 16, 26, 70, 0.10, 0.22, 0.7)   -- estelas anchas y suaves
    streaks(thin, 22, 2, 7, 0.35, 0.80, 0.6)     -- líneas finas de velocidad

    -- 2) Viñeta en los cuatro bordes
    local vigLayer = newLayer()
    local vig = {}
    local function edge(anchor, pos, size, rot)
        local f = Instance.new("Frame")
        f.AnchorPoint = anchor
        f.Position = pos
        f.Size = size
        f.BackgroundColor3 = BLACK
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        f.Parent = vigLayer
        deco(f)
        local g = Instance.new("UIGradient")
        g.Rotation = rot
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = f
        table.insert(vig, f)
    end
    edge(Vector2.new(0, 0.5), UDim2.new(0, 0, 0.5, 0), UDim2.new(0.28, 0, 1, 0), 0)
    edge(Vector2.new(1, 0.5), UDim2.new(1, 0, 0.5, 0), UDim2.new(0.28, 0, 1, 0), 180)
    edge(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 0), UDim2.new(1, 0, 0.4, 0), 90)
    edge(Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, 0), UDim2.new(1, 0, 0.4, 0), 270)

    -- 3) Estiramiento direccional al girar (horizontal = giro lateral, vertical = arriba/abajo)
    local smearLayer = newLayer()
    local barsH, barsV = {}, {}
    local function bar(list, horizontal)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BackgroundColor3 = WHITE
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        if horizontal then
            f.Size = UDim2.new(1.1, 0, 0, rng:NextNumber(3, 14))
        else
            f.Size = UDim2.new(0, rng:NextNumber(3, 14), 1.1, 0)
        end
        f.Parent = smearLayer
        deco(f)
        local g = Instance.new("UIGradient")
        g.Rotation = horizontal and 0 or 90
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0,   0.35),
            NumberSequenceKeypoint.new(0.3, 1),
            NumberSequenceKeypoint.new(0.7, 1),
            NumberSequenceKeypoint.new(1,   0.35),
        })
        g.Parent = f
        table.insert(list, {
            f = f,
            p  = rng:NextNumber(0.03, 0.97),
            ph = rng:NextNumber(0, 6.28),
            sp = rng:NextNumber(0.6, 2.2),
            a  = rng:NextNumber(0.3, 0.8),
        })
    end
    for _ = 1, 10 do bar(barsH, true) end
    for _ = 1, 8  do bar(barsV, false) end

    -- Tamaños de las estrías según la pantalla
    local lastScr
    local function layout(scr)
        lastScr = scr
        local len0 = math.max(scr.X, scr.Y) * 0.95
        for _, st in ipairs(soft) do st.f.Size = UDim2.fromOffset(len0 * st.len, st.w) end
        for _, st in ipairs(thin) do st.f.Size = UDim2.fromOffset(len0 * st.len, st.w) end
    end

    local t, foeX, foeY = 0, nil, nil

    updateMB = function(dt, cam, velDir)
        local M      = S.motion
        local on     = M.on
        local master = M.intensity / 50
        local vN, rN = fx.vN, fx.rN

        local radA = on and math.clamp(vN * (M.radial / 100) * master, 0, 1) or 0
        local linA = on and math.clamp(vN * (M.lines / 100) * master, 0, 1) or 0
        local vigA = on and math.clamp(math.max(vN, rN * 0.6) * (M.vignette / 100) * master, 0, 1) or 0
        local twH  = on and math.clamp(fx.yawN   * (M.twist / 100) * master, 0, 1) or 0
        local twV  = on and math.clamp(fx.pitchN * (M.twist / 100) * master, 0, 1) or 0

        local showRad   = radA > 0.01 or linA > 0.01
        local showVig   = vigA > 0.01
        local showSmear = twH > 0.01 or twV > 0.01
        radial.Visible     = showRad
        vigLayer.Visible   = showVig
        smearLayer.Visible = showSmear
        if not (showRad or showVig or showSmear) then return end

        t += dt
        local scr = screenSize()
        if scr ~= lastScr then layout(scr) end

        if showRad then
            -- El punto de fuga sigue hacia donde te mueves
            local cx, cy = scr.X / 2, scr.Y / 2
            local tx, ty = cx, cy
            if velDir and vN > 0.02 then
                local v = cam:WorldToViewportPoint(cam.CFrame.Position + velDir * 500)
                if v.Z > 0 then
                    tx = math.clamp(v.X, cx - scr.X * 0.3, cx + scr.X * 0.3)
                    ty = math.clamp(v.Y, cy - scr.Y * 0.3, cy + scr.Y * 0.3)
                end
            end
            if not foeX then foeX, foeY = cx, cy end
            local k = 1 - math.exp(-dt * 8)
            foeX += (tx - foeX) * k
            foeY += (ty - foeY) * k
            foe.Position = UDim2.fromOffset(foeX, foeY)

            for _, st in ipairs(soft) do
                st.f.BackgroundTransparency = 1 - radA * st.a * (0.75 + 0.25 * math.sin(t * st.sp + st.ph))
            end
            for _, st in ipairs(thin) do
                st.f.BackgroundTransparency = 1 - linA * st.a * (0.6 + 0.4 * math.sin(t * st.sp + st.ph))
            end
        end

        if showVig then
            local tr = 1 - vigA * 0.75
            for _, f in ipairs(vig) do f.BackgroundTransparency = tr end
        end

        if showSmear then
            for _, b in ipairs(barsH) do
                b.f.Position = UDim2.new(0.5, 0, b.p + math.sin(t * b.sp + b.ph) * 0.03, 0)
                b.f.BackgroundTransparency = 1 - twH * b.a * 0.55
            end
            for _, b in ipairs(barsV) do
                b.f.Position = UDim2.new(b.p + math.sin(t * b.sp + b.ph) * 0.03, 0, 0.5, 0)
                b.f.BackgroundTransparency = 1 - twV * b.a * 0.55
            end
        end
    end
end)

-- ──────────────────────────────────────────
--  ARRASTRE
-- ──────────────────────────────────────────
local drags, sliders = {}, {}
local scrolls = {}
local holdInput, refreshZoomBtn

local function setScrolls(enabled)
    for _, s in ipairs(scrolls) do s.ScrollingEnabled = enabled end
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1
end

local function isMoveOf(tracked, input)
    if tracked == input then return true end
    return tracked.UserInputType == Enum.UserInputType.MouseButton1
       and input.UserInputType == Enum.UserInputType.MouseMovement
end

local function isEndOf(tracked, input)
    if tracked == input then return true end
    return tracked.UserInputType == Enum.UserInputType.MouseButton1
       and input.UserInputType == Enum.UserInputType.MouseButton1
end

local function extent(f)
    local s = f:GetAttribute("BaseScale") or 1
    return f.Size.X.Offset * s, f.Size.Y.Offset * s
end

local function clampXY(f, x, y)
    local vs   = screenSize()
    local w, h = extent(f)
    return math.clamp(x, 0, math.max(vs.X - w, 0)),
           math.clamp(y, 0, math.max(vs.Y - h, 0))
end

local function beginDrag(target, input, cb)
    table.insert(drags, {
        input = input, target = target, cb = cb or {}, moved = false,
        sx = input.Position.X, sy = input.Position.Y,
        ox = target.Position.X.Offset, oy = target.Position.Y.Offset,
    })
end

local function dragHandle(target, handle, cb)
    bind(handle.InputBegan:Connect(function(input)
        if isPress(input) then beginDrag(target, input, cb) end
    end))
end

bind(UIS.InputChanged:Connect(function(input)
    for _, d in ipairs(drags) do
        if isMoveOf(d.input, input) then
            local dx, dy = input.Position.X - d.sx, input.Position.Y - d.sy
            if not d.moved and (dx * dx + dy * dy) > 36 then d.moved = true end
            if d.moved then
                local x, y = clampXY(d.target, d.ox + dx, d.oy + dy)
                d.target.Position = UDim2.fromOffset(x, y)
            end
        end
    end
    for _, s in ipairs(sliders) do
        if isMoveOf(s.input, input) then s.update(input.Position.X) end
    end
end))

bind(UIS.InputEnded:Connect(function(input)
    for i = #drags, 1, -1 do
        local d = drags[i]
        if isEndOf(d.input, input) then
            table.remove(drags, i)
            if d.cb.onTap and not d.moved then d.cb.onTap() end
        end
    end
    for i = #sliders, 1, -1 do
        if isEndOf(sliders[i].input, input) then table.remove(sliders, i) end
    end
    if #sliders == 0 then setScrolls(true) end

    if holdInput and isEndOf(holdInput, input) then
        holdInput = nil
        if S.zoom.hold then
            S.zoom.active = false
            if refreshZoomBtn then refreshZoomBtn() end
        end
    end
end))

-- ──────────────────────────────────────────
--  VENTANA PRINCIPAL (horizontal)
-- ──────────────────────────────────────────
LOAD.step(64, "Creando ventana...")
local SB_W, TOP_H    = 128, 46
local MAIN_W, MAIN_H = 540, 300
local vp0       = screenSize()
local baseScale = math.clamp(math.min((vp0.Y - 20) / MAIN_H, (vp0.X - 20) / MAIN_W), 0.55, 1)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(MAIN_W, MAIN_H)
main.BackgroundColor3 = C.BG
main.BorderSizePixel = 0
main.ClipsDescendants = true
main:SetAttribute("BaseScale", baseScale)
main.Visible = false   -- se muestra al terminar la carga
main.Parent = sg
corner(main, 18)
chromaStroke(main, 2.5)
local mainScale = Instance.new("UIScale", main)
mainScale.Scale = baseScale
LOAD.onDone = function() main.Visible = true end   -- respaldo; se redefine al final

do
    local w, h = extent(main)
    local x, y = clampXY(main, (vp0.X - w) / 2, (vp0.Y - h) / 2)
    main.Position = UDim2.fromOffset(x, y)
end

local pageTitle, pageSub, ver

-- Brillo de esquina + divisor
do
    local glow = Instance.new("Frame")
    glow.Size = UDim2.fromOffset(300, 220)
    glow.BackgroundColor3 = C.WHITE
    glow.BorderSizePixel = 0
    glow.ZIndex = 0
    glow.Parent = main
    corner(glow, 18)
    deco(glow)
    glowG = Instance.new("UIGradient")
    glowG.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,   0.78),
        NumberSequenceKeypoint.new(0.6, 0.95),
        NumberSequenceKeypoint.new(1,   1),
    })
    glowG.Rotation = 45
    glowG.Parent = glow

    local div = Instance.new("Frame")
    div.Position = UDim2.new(0, SB_W, 0, 12)
    div.Size = UDim2.new(0, 1, 1, -24)
    div.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
    div.BorderSizePixel = 0
    div.Parent = main
    deco(div)
end

-- Logo (zona de arrastre)
do
    local logoArea = Instance.new("Frame")
    logoArea.Size = UDim2.fromOffset(SB_W, TOP_H)
    logoArea.BackgroundTransparency = 1
    logoArea.Parent = main

    local logoSq = Instance.new("Frame")
    logoSq.Size = UDim2.fromOffset(28, 28)
    logoSq.Position = UDim2.fromOffset(12, 9)
    logoSq.BackgroundColor3 = C.BG
    logoSq.BorderSizePixel = 0
    logoSq.Parent = logoArea
    corner(logoSq, 8)
    chromaStroke(logoSq, 2)
    deco(logoSq)

    local logoG = text(logoSq, "G", 16, C.WHITE, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
    logoG.Size = UDim2.new(1, 0, 1, 0)
    chromaText(logoG)

    local logoTxt = text(logoArea, "GOD FX", 13, C.WHITE, Enum.Font.GothamBold)
    logoTxt.Position = UDim2.fromOffset(48, 0)
    logoTxt.Size = UDim2.new(1, -52, 1, 0)
    chromaText(logoTxt)

    dragHandle(main, logoArea)
end

-- Barra superior (título + zona de arrastre)
do
    local topBar = Instance.new("Frame")
    topBar.Position = UDim2.fromOffset(SB_W + 1, 0)
    topBar.Size = UDim2.new(1, -(SB_W + 1 + 50), 0, TOP_H)
    topBar.BackgroundTransparency = 1
    topBar.Parent = main

    pageTitle = text(topBar, "", 17, C.WHITE, Enum.Font.GothamBold)
    pageTitle.Position = UDim2.fromOffset(14, 5)
    pageTitle.Size = UDim2.new(1, -14, 0, 22)
    chromaText(pageTitle)

    pageSub = text(topBar, "", 11, C.SUB)
    pageSub.Position = UDim2.fromOffset(14, 27)
    pageSub.Size = UDim2.new(1, -14, 0, 14)

    dragHandle(main, topBar)
end

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(32, 26)
minBtn.Position = UDim2.new(1, -44, 0, 10)
minBtn.BackgroundColor3 = C.PANEL
minBtn.AutoButtonColor = false
minBtn.Text = "—"
minBtn.TextColor3 = C.WHITE
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Parent = main
corner(minBtn, 9)

-- Pie del menú (zona de arrastre)
do
    local sbFoot = Instance.new("Frame")
    sbFoot.Position = UDim2.new(0, 0, 1, -60)
    sbFoot.Size = UDim2.fromOffset(SB_W, 60)
    sbFoot.BackgroundTransparency = 1
    sbFoot.Parent = main

    local fpill = Instance.new("Frame")
    fpill.Size = UDim2.fromOffset(36, 4)
    fpill.AnchorPoint = Vector2.new(0.5, 0.5)
    fpill.Position = UDim2.new(0.5, 0, 0.5, -8)
    fpill.BackgroundColor3 = C.DIM
    fpill.BorderSizePixel = 0
    fpill.Parent = sbFoot
    corner(fpill, 2)
    deco(fpill)

    ver = text(sbFoot, "v6.3 · arrastra aquí", 10, C.DIM, Enum.Font.Gotham, Enum.TextXAlignment.Center)
    ver.Position = UDim2.new(0, 0, 0.5, 2)
    ver.Size = UDim2.new(1, 0, 0, 14)

    dragHandle(main, sbFoot)
end

-- Menú lateral y contenido
local nav = Instance.new("Frame")
nav.Position = UDim2.fromOffset(8, TOP_H + 8)
nav.Size = UDim2.new(0, SB_W - 16, 0, 0)
nav.AutomaticSize = Enum.AutomaticSize.Y
nav.BackgroundTransparency = 1
nav.Parent = main
do
    local nl = Instance.new("UIListLayout")
    nl.Padding = UDim.new(0, 4)
    nl.SortOrder = Enum.SortOrder.LayoutOrder
    nl.Parent = nav
end

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(SB_W + 1, TOP_H)
content.Size = UDim2.new(1, -(SB_W + 1), 1, -TOP_H)
content.BackgroundTransparency = 1
content.Parent = main

-- ──────────────────────────────────────────
--  PÁGINAS
-- ──────────────────────────────────────────
local pages, currentPage = {}, nil
local refreshDots, selectPage

local function newPage(id, label, sub)
    local sc = Instance.new("ScrollingFrame")
    sc.Size = UDim2.new(1, -20, 1, -8)
    sc.Position = UDim2.fromOffset(10, 0)
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 3
    sc.ScrollBarImageColor3 = C.SUB
    sc.CanvasSize = UDim2.new()
    sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sc.ScrollingDirection = Enum.ScrollingDirection.Y
    sc.Visible = false
    sc.Parent = content
    table.insert(scrolls, sc)

    local up = Instance.new("UIPadding")
    up.PaddingBottom = UDim.new(0, 12)
    up.PaddingRight  = UDim.new(0, 6)
    up.Parent = sc

    local cols = Instance.new("Frame")
    cols.Size = UDim2.new(1, 0, 0, 0)
    cols.AutomaticSize = Enum.AutomaticSize.Y
    cols.BackgroundTransparency = 1
    cols.Parent = sc
    local cl = Instance.new("UIListLayout")
    cl.FillDirection = Enum.FillDirection.Horizontal
    cl.Padding = UDim.new(0, 10)
    cl.SortOrder = Enum.SortOrder.LayoutOrder
    cl.VerticalAlignment = Enum.VerticalAlignment.Top
    cl.Parent = cols

    local function mkCol(o)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0.5, -5, 0, 0)
        f.AutomaticSize = Enum.AutomaticSize.Y
        f.BackgroundTransparency = 1
        f.LayoutOrder = o
        f.Parent = cols
        local l = Instance.new("UIListLayout")
        l.Padding = UDim.new(0, 10)
        l.SortOrder = Enum.SortOrder.LayoutOrder
        l.Parent = f
        return f
    end
    local left, right = mkCol(1), mkCol(2)

    local item = Instance.new("Frame")
    item.Size = UDim2.new(1, 0, 0, 32)
    item.BackgroundTransparency = 1
    item.LayoutOrder = ord()
    item.Parent = nav

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(1, 0, 1, 0)
    pill.BackgroundColor3 = C.WHITE
    pill.BorderSizePixel = 0
    pill.Visible = false
    pill.ZIndex = 1
    pill.Parent = item
    corner(pill, 10)
    chromaFill(pill)
    deco(pill)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(6, 6)
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 11, 0.5, 0)
    dot.BackgroundColor3 = C.OFF
    dot.BorderSizePixel = 0
    dot.ZIndex = 2
    dot.Parent = item
    corner(dot, 3)
    deco(dot)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.AutoButtonColor = false
    btn.Text = label
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = C.SUB
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.ZIndex = 3
    btn.Parent = item
    local bp = Instance.new("UIPadding"); bp.PaddingLeft = UDim.new(0, 26); bp.Parent = btn
    bind(btn.Activated:Connect(function() selectPage(id) end))

    pages[id] = { scroll = sc, pill = pill, dot = dot, btn = btn, label = label, sub = sub }
    return left, right
end

refreshDots = function()
    local act = {
        effects = S.motion.on or S.blur.on,
        color   = S.color.on or S.bloom.on or S.rays.on or S.atmo.on or S.light.on,
        focus   = S.dof.on,
        zoom    = S.zoom.on,
        camera  = S.cam.on or S.pos.mode ~= "default",
    }
    for id, p in pairs(pages) do
        if act[id] then
            p.dot.BackgroundColor3 = (currentPage == id) and C.BG or C.WHITE
        else
            p.dot.BackgroundColor3 = C.OFF
        end
    end
end

selectPage = function(id)
    currentPage = id
    for pid, p in pairs(pages) do
        local on = (pid == id)
        p.scroll.Visible = on
        p.pill.Visible   = on
        p.btn.TextColor3 = on and C.BG or C.SUB
        p.btn.Font       = on and Enum.Font.GothamBold or Enum.Font.Gotham
    end
    pageTitle.Text = pages[id].label
    pageSub.Text   = pages[id].sub
    refreshDots()
end

-- ──────────────────────────────────────────
--  COMPONENTES
-- ──────────────────────────────────────────
local function makeSwitch(parent, default, cb)
    local sw = Instance.new("TextButton")
    sw.Size = UDim2.fromOffset(40, 22)
    sw.AutoButtonColor = false
    sw.Text = ""
    sw.BackgroundColor3 = default and C.WHITE or C.OFF
    sw.Parent = parent
    corner(sw, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = default and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    knob.BackgroundColor3 = default and C.BG or C.SUB
    knob.Parent = sw
    corner(knob, 8)

    local state = default
    local function set(v, fire)
        state = v
        local ti = TweenInfo.new(0.15, Enum.EasingStyle.Quad)
        TweenService:Create(sw, ti, { BackgroundColor3 = v and C.WHITE or C.OFF }):Play()
        TweenService:Create(knob, ti, {
            Position = v and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = v and C.BG or C.SUB,
        }):Play()
        if fire and cb then cb(v) end
    end
    bind(sw.Activated:Connect(function() set(not state, true) end))
    return sw, set
end

-- Devuelve set(valor, disparar) para cambiar el interruptor por código
local function toggleRow(parent, label, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BackgroundTransparency = 1
    row.LayoutOrder = ord()
    row.Parent = parent
    local l = text(row, label, 11, C.SUB)
    l.Size = UDim2.new(1, -48, 1, 0)
    local sw, set = makeSwitch(row, default, cb)
    sw.AnchorPoint = Vector2.new(1, 0.5)
    sw.Position = UDim2.new(1, 0, 0.5, 0)
    return set
end

-- Devuelve la etiqueta (para actualizar el texto)
local function note(parent, str)
    local l = text(parent, str, 10, C.DIM)
    l.TextTruncate = Enum.TextTruncate.None
    l.TextWrapped = true
    l.Size = UDim2.new(1, 0, 0, 0)
    l.AutomaticSize = Enum.AutomaticSize.Y
    l.TextYAlignment = Enum.TextYAlignment.Top
    l.LayoutOrder = ord()
    return l
end

-- Devuelve una función para cambiar el valor por código (actualiza UI y efecto)
local function slider(parent, label, min, max, def, step, dec, suffix, cb)
    suffix = suffix or ""
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 38)
    f.BackgroundTransparency = 1
    f.LayoutOrder = ord()
    f.Parent = parent

    local l = text(f, label, 11, C.SUB)
    l.Size = UDim2.new(0.6, 0, 0, 16)
    local v = text(f, "", 11, C.WHITE, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
    v.Size = UDim2.new(0.4, 0, 0, 16)
    v.Position = UDim2.new(0.6, 0, 0, 0)

    local hit = Instance.new("Frame")
    hit.Size = UDim2.new(1, 0, 0, 22)
    hit.Position = UDim2.new(0, 0, 0, 16)
    hit.BackgroundTransparency = 1
    hit.Parent = f

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -8, 0, 4)
    track.Position = UDim2.new(0, 4, 0.5, -2)
    track.BackgroundColor3 = C.OFF
    track.BorderSizePixel = 0
    track.Parent = hit
    corner(track, 2)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = C.WHITE
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, 2)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BackgroundColor3 = C.WHITE
    knob.Parent = track
    corner(knob, 7)

    local function setVal(val, fire)
        val = math.clamp(math.floor(val / step + 0.5) * step, min, max)
        local p = (val - min) / (max - min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        v.Text = string.format("%." .. dec .. "f%s", val, suffix)
        if fire then cb(val) end
    end
    setVal(def, false)

    local function fromX(x)
        local p = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        setVal(min + p * (max - min), true)
    end

    bind(hit.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        table.insert(sliders, { input = input, update = fromX })
        setScrolls(false)
        fromX(input.Position.X)
    end))

    return function(val) setVal(val, true) end
end

local function actionButton(parent, label, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 28)
    b.BackgroundColor3 = C.BG
    b.AutoButtonColor = false
    b.Text = label
    b.TextColor3 = C.WHITE
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.LayoutOrder = ord()
    b.Parent = parent
    corner(b, 9)
    local s = Instance.new("UIStroke"); s.Color = C.DIM; s.Thickness = 1; s.Parent = b
    bind(b.Activated:Connect(cb))
    return b
end

-- Lista desplegable. Devuelve set(id, silencioso): elige una opción por código.
local function dropdown(parent, options, defaultId, cb)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 0)
    wrap.AutomaticSize = Enum.AutomaticSize.Y
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = ord()
    wrap.Parent = parent

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 4)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = wrap

    local function labelOf(id)
        for _, o in ipairs(options) do if o.id == id then return o.label end end
        return ""
    end

    local current = defaultId
    local headBtn = Instance.new("TextButton")
    headBtn.Size = UDim2.new(1, 0, 0, 30)
    headBtn.BackgroundColor3 = C.BG
    headBtn.AutoButtonColor = false
    headBtn.TextColor3 = C.WHITE
    headBtn.Font = Enum.Font.GothamBold
    headBtn.TextSize = 11
    headBtn.LayoutOrder = 1
    headBtn.Parent = wrap
    corner(headBtn, 9)
    local hs = Instance.new("UIStroke"); hs.Color = C.DIM; hs.Thickness = 1; hs.Parent = headBtn

    local list = Instance.new("Frame")
    list.Size = UDim2.new(1, 0, 0, 0)
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.BackgroundTransparency = 1
    list.Visible = false
    list.LayoutOrder = 2
    list.Parent = wrap
    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 3)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Parent = list

    local btns = {}
    local function refresh()
        headBtn.Text = labelOf(current) .. "   " .. (list.Visible and "▲" or "▼")
        for id, b in pairs(btns) do
            local sel = (id == current)
            b.BackgroundColor3 = sel and C.WHITE or C.BG
            b.TextColor3 = sel and C.BG or C.WHITE
        end
    end

    for i, o in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 28)
        b.AutoButtonColor = false
        b.Text = o.label
        b.Font = Enum.Font.Gotham
        b.TextSize = 11
        b.LayoutOrder = i
        b.Parent = list
        corner(b, 9)
        btns[o.id] = b
        bind(b.Activated:Connect(function()
            current = o.id
            list.Visible = false
            refresh()
            cb(o.id)
        end))
    end

    bind(headBtn.Activated:Connect(function()
        list.Visible = not list.Visible
        refresh()
    end))
    refresh()

    return function(id, silent)
        current = id
        refresh()
        if not silent then cb(id) end
    end
end

-- Tarjeta: con onToggle lleva interruptor y sus ajustes aparecen al activarla.
-- Devuelve: body, tarjeta, setOn(valor, disparar)
local function card(col, name, onToggle)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, 0, 0, 0)
    c.AutomaticSize = Enum.AutomaticSize.Y
    c.BackgroundColor3 = C.PANEL
    c.BorderSizePixel = 0
    c.LayoutOrder = ord()
    c.Parent = col
    corner(c, 14)
    pad(c, 10)
    local st = chromaStroke(c, 1.5)
    st.Transparency = 0.8

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 8)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = c

    local head = Instance.new("Frame")
    head.Size = UDim2.new(1, 0, 0, 24)
    head.BackgroundTransparency = 1
    head.LayoutOrder = 0
    head.Parent = c

    local t = text(head, name, 13, C.WHITE, Enum.Font.GothamBold)
    t.Size = UDim2.new(1, -48, 1, 0)

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.Visible = (onToggle == nil)
    body.LayoutOrder = 1
    body.Parent = c
    local bl = Instance.new("UIListLayout")
    bl.Padding = UDim.new(0, 6)
    bl.SortOrder = Enum.SortOrder.LayoutOrder
    bl.Parent = body

    local setSw
    if onToggle then
        local sw
        sw, setSw = makeSwitch(head, false, function(on)
            body.Visible = on
            TweenService:Create(st, TweenInfo.new(0.2), { Transparency = on and 0 or 0.8 }):Play()
            onToggle(on)
        end)
        sw.AnchorPoint = Vector2.new(1, 0.5)
        sw.Position = UDim2.new(1, 0, 0.5, 0)
    end

    return body, c, setSw
end

-- ──────────────────────────────────────────
--  FORWARD DECLARATIONS
-- ──────────────────────────────────────────
local zoomBtn, zoomTop, zoomAmt, editBar
local editing = false
local updateZoomVis, startEdit, endEdit
local sharpCard, zoomBtnCard
local UI = {}   -- setters para que los presets muevan los controles

-- ──────────────────────────────────────────
--  PÁGINA 1 · EFECTOS
-- ──────────────────────────────────────────
LOAD.step(72, "Página Efectos...")
safe("página Efectos", function()
    local eL, eR = newPage("effects", "Efectos", "Motion blur y desenfoque de pantalla")
    local edgeCard

    local mb = card(eL, "Motion Blur", function(on)
        S.motion.on = on
        if edgeCard then edgeCard.Visible = on end
        refreshDots()
    end)
    note(mb, "Distorsión en los bordes al mover o girar la cámara.")
    dropdown(mb, {
        { id = "full",    label = "Completo" },
        { id = "rot",     label = "Solo giro (Minecraft)" },
        { id = "speed",   label = "Solo velocidad (NFS)" },
        { id = "classic", label = "Clásico (solo blur)" },
    }, S.motion.mode, function(id) S.motion.mode = id end)
    slider(mb, "Intensidad", 0, 100, S.motion.intensity, 1, 0, "%", function(v) S.motion.intensity = v end)
    slider(mb, "Máximo",     4, 40,  S.motion.max,       1, 0, "",  function(v) S.motion.max = v end)
    slider(mb, "Suavidad",   0, 100, S.motion.smooth,    1, 0, "%", function(v) S.motion.smooth = v end)

    local bl = card(eR, "Blur", function(on) S.blur.on = on; applyBlur(); refreshDots() end)
    slider(bl, "Tamaño", 0, 56, S.blur.size, 1, 0, "", function(v) S.blur.size = v; applyBlur() end)

    local edge
    edge, edgeCard = card(eR, "Bordes y velocidad", nil)
    edgeCard.Visible = false
    slider(edge, "Radial",        0, 100, S.motion.radial,   1, 0, "%",    function(v) S.motion.radial = v end)
    slider(edge, "Líneas",        0, 100, S.motion.lines,    1, 0, "%",    function(v) S.motion.lines = v end)
    slider(edge, "Viñeta",        0, 100, S.motion.vignette, 1, 0, "%",    function(v) S.motion.vignette = v end)
    slider(edge, "Giro",          0, 100, S.motion.twist,    1, 0, "%",    function(v) S.motion.twist = v end)
    slider(edge, "Impulso FOV",   0, 25,  S.motion.fov,      1, 0, "°",    function(v) S.motion.fov = v end)
    slider(edge, "Umbral veloc.", 0, 60,  S.motion.thresh,   1, 0, " st/s", function(v) S.motion.thresh = v end)
end)

-- ──────────────────────────────────────────
--  PÁGINA 2 · COLOR E ILUMINACIÓN
-- ──────────────────────────────────────────
LOAD.step(78, "Página Color...")
safe("página Color", function()
    local colL, colR = newPage("color", "Color", "Color, iluminación y atmósfera")
    local applyPreset

    -- Presets de look
    local pr = card(colL, "Presets de look", nil)
    note(pr, "Aplica color, bloom y atmósfera de una vez. Luego afina cada ajuste.")
    dropdown(pr, {
        { id = "none",  label = "Ninguno" },
        { id = "cine",  label = "Cinematográfico" },
        { id = "cyber", label = "Cyberpunk" },
        { id = "real",  label = "Realista" },
        { id = "soft",  label = "Suave" },
    }, "none", function(id) if applyPreset then applyPreset(id) end end)

    -- Corrección de color
    local cc, _, ccOn = card(colL, "Corrección de color", function(on)
        S.color.on = on; applyColor(); refreshDots()
    end)
    UI.colorOn = ccOn
    UI.bright   = slider(cc, "Brillo",      -0.5, 0.5, S.color.bright,   0.01, 2, "", function(v) S.color.bright = v; applyColor() end)
    UI.contrast = slider(cc, "Contraste",   -0.5, 1,   S.color.contrast, 0.01, 2, "", function(v) S.color.contrast = v; applyColor() end)
    UI.sat      = slider(cc, "Saturación",  -1,   1,   S.color.sat,      0.01, 2, "", function(v) S.color.sat = v; applyColor() end)
    UI.temp     = slider(cc, "Temperatura", -100, 100, S.color.temp,     1,    0, "", function(v) S.color.temp = v; applyColor() end)
    note(cc, "Temperatura: negativo = frío, positivo = cálido.")

    -- Iluminación (hora del día + exposición)
    local lt, _, ltOn = card(colL, "Iluminación", function(on)
        setLight(on); refreshDots()
    end)
    UI.lightOn = ltOn
    note(lt, "Fija la hora y la exposición aunque el juego tenga ciclo de día.")
    slider(lt, "Hora",       0,  24, S.light.time,     0.1, 1, " h", function(v) S.light.time = v end)
    slider(lt, "Exposición", -3, 3,  S.light.exposure, 0.1, 1, "",   function(v) S.light.exposure = v end)

    -- Bloom
    local bm, _, bmOn = card(colR, "Bloom", function(on)
        S.bloom.on = on; applyBloom(); refreshDots()
    end)
    UI.bloomOn = bmOn
    UI.bloomI = slider(bm, "Intensidad", 0, 3,  S.bloom.intensity, 0.05, 2, "", function(v) S.bloom.intensity = v; applyBloom() end)
    UI.bloomS = slider(bm, "Tamaño",     0, 56, S.bloom.size,      1,    0, "", function(v) S.bloom.size = v; applyBloom() end)
    UI.bloomT = slider(bm, "Umbral",     0, 4,  S.bloom.threshold, 0.05, 2, "", function(v) S.bloom.threshold = v; applyBloom() end)

    -- Rayos de luz (sol y luna)
    local rs, _, rsOn = card(colR, "Rayos de luz", function(on)
        S.rays.on = on; applyRays(); refreshDots()
    end)
    UI.raysOn = rsOn
    RAY.status = note(rs, "Detectando sol y luna...")
    UI.raysSrc = dropdown(rs, {
        { id = "auto", label = "Fuente: Auto (sol / luna)" },
        { id = "sun",  label = "Solo sol" },
        { id = "moon", label = "Solo luna" },
    }, S.rays.src, function(id) S.rays.src = id end)
    toggleRow(rs, "Rayos propios en el sol", S.rays.ownSun, function(v) S.rays.ownSun = v end)
    UI.raysI = slider(rs, "Intensidad", 0, 1, S.rays.intensity, 0.01, 2, "", function(v) S.rays.intensity = v; applyRays() end)
    UI.raysS = slider(rs, "Dispersión", 0, 1, S.rays.spread,    0.01, 2, "", function(v) S.rays.spread = v; applyRays() end)

    -- Atmósfera y niebla
    local at, _, atOn = card(colR, "Atmósfera y niebla", function(on)
        S.atmo.on = on; applyAtmo(); refreshDots()
    end)
    UI.atmoOn = atOn
    UI.atmoD = slider(at, "Densidad",   0, 1,  S.atmo.density, 0.01, 2, "", function(v) S.atmo.density = v; applyAtmo() end)
    UI.atmoH = slider(at, "Neblina",    0, 10, S.atmo.haze,    0.1,  1, "", function(v) S.atmo.haze = v; applyAtmo() end)
    UI.atmoG = slider(at, "Resplandor", 0, 10, S.atmo.glare,   0.1,  1, "", function(v) S.atmo.glare = v; applyAtmo() end)
    note(at, "Color de la niebla")
    UI.atmoColor = dropdown(at, {
        { id = "orig",   label = "Original" },
        { id = "gray",   label = "Gris" },
        { id = "blue",   label = "Azulado" },
        { id = "warm",   label = "Cálido" },
        { id = "purple", label = "Morado" },
    }, S.atmo.color, function(id) S.atmo.color = id; applyAtmo() end)

    -- Presets (datos y aplicación)
    local PRESET_DATA = {
        cine = {
            cc    = { bright = -0.03, contrast = 0.25, sat = -0.15, temp = 18 },
            bloom = { intensity = 0.6, size = 28, threshold = 1.6 },
        },
        cyber = {
            cc    = { bright = 0, contrast = 0.3, sat = 0.45, temp = -35, tint = Color3.fromRGB(255, 215, 255) },
            bloom = { intensity = 1.4, size = 40, threshold = 0.9 },
            atmo  = { density = 0.35, haze = 3, glare = 0, color = "purple" },
        },
        real = {
            cc    = { bright = 0, contrast = 0.1, sat = 0.1, temp = 0 },
            bloom = { intensity = 0.25, size = 24, threshold = 2 },
            rays  = { intensity = 0.12, spread = 0.8 },
        },
        soft = {
            cc    = { bright = 0.04, contrast = -0.05, sat = -0.05, temp = 12 },
            bloom = { intensity = 0.9, size = 36, threshold = 1.2 },
            atmo  = { density = 0.25, haze = 1.5, glare = 0, color = "warm" },
        },
    }

    applyPreset = function(id)
        local d = PRESET_DATA[id]

        local cfg = d and d.cc
        S.color.tint = (cfg and cfg.tint) or Color3.new(1, 1, 1)
        if cfg then
            UI.bright(cfg.bright); UI.contrast(cfg.contrast); UI.sat(cfg.sat); UI.temp(cfg.temp)
            UI.colorOn(true, true)
        else
            applyColor()
            UI.colorOn(false, true)
        end

        local b = d and d.bloom
        if b then
            UI.bloomI(b.intensity); UI.bloomS(b.size); UI.bloomT(b.threshold)
            UI.bloomOn(true, true)
        else
            UI.bloomOn(false, true)
        end

        local r = d and d.rays
        if r then
            UI.raysI(r.intensity); UI.raysS(r.spread)
            UI.raysOn(true, true)
        else
            UI.raysOn(false, true)
        end

        local a = d and d.atmo
        if a then
            UI.atmoD(a.density); UI.atmoH(a.haze); UI.atmoG(a.glare); UI.atmoColor(a.color)
            UI.atmoOn(true, true)
        else
            UI.atmoOn(false, true)
        end
    end

    -- ── Sistema de luz (Voxel / ShadowMap / Future / Unified ...) ──
    safe("tarjeta Sistema de luz", function()
        local sy = card(colR, "Sistema de luz", nil)
        local statusLbl = note(sy, "Leyendo sistema de luz...")

        local function refreshStatus(result)
            local d = detectLighting()
            local txt
            if d.known then
                txt = "Detectado: " .. d.label
                if d.style then
                    local p = (d.prio == nil) and "" or (d.prio and " · calidad ON" or " · calidad OFF")
                    txt = txt .. " (" .. d.style .. p .. ")"
                end
            else
                txt = "No se puede leer el sistema de luz en este ejecutor."
            end
            if result == true then
                txt = txt .. "  ✓ aplicado"
            elseif result == false then
                txt = txt .. "  ✗ no permitido (Roblox o tu ejecutor lo bloquean)"
            end
            statusLbl.Text = txt
        end

        local function syncControls()
            local d = detectLighting()
            if d.style and UI.styleSel then UI.styleSel(d.style, true) end
            if d.prio ~= nil and UI.prioSet then UI.prioSet(d.prio, false) end
        end

        -- Lista dinámica: toma los valores que existan en esta versión de Roblox
        local function enumList(enumName, labels)
            local list = { { id = "orig", label = "Original del juego" } }
            local ok, enumObj = pcall(function() return Enum[enumName] end)
            if ok and enumObj then
                local items = enumObj:GetEnumItems()
                table.sort(items, function(a, b) return a.Value < b.Value end)
                for _, it in ipairs(items) do
                    table.insert(list, {
                        id = it.Name,
                        label = (labels and labels[it.Name]) or (it.Name .. " (nuevo)"),
                    })
                end
            end
            return list
        end

        local function enumItem(enumName, itemName)
            local ok, item = pcall(function() return Enum[enumName][itemName] end)
            if ok then return item end
            return nil
        end

        local QUICK = {
            voxel     = { style = "Soft",      prio = false },
            shadowmap = { style = "Soft",      prio = true  },
            future    = { style = "Realistic", prio = true  },
            lite      = { style = "Realistic", prio = false },
        }

        note(sy, "Sistema rápido")
        UI.quick = dropdown(sy, {
            { id = "orig",      label = "Original del juego" },
            { id = "voxel",     label = "Voxel" },
            { id = "shadowmap", label = "ShadowMap" },
            { id = "future",    label = "Future" },
            { id = "lite",      label = "Realistic ligero" },
        }, "orig", function(id)
            if id == "orig" then
                local ok = SYS.restore({ "LightingStyle", "PrioritizeLightingQuality" })
                syncControls(); refreshStatus(ok)
                return
            end
            local q = QUICK[id]
            local styleItem = enumItem("LightingStyle", q.style)
            if not styleItem then refreshStatus(false); return end
            local ok = SYS.apply({ LightingStyle = styleItem, PrioritizeLightingQuality = q.prio })
            syncControls(); refreshStatus(ok)
        end)

        note(sy, "Estilo (Unified Lighting)")
        UI.styleSel = dropdown(sy, enumList("LightingStyle", {
            Realistic = "Realistic (realista)",
            Soft      = "Soft (suave)",
        }), "orig", function(id)
            if id == "orig" then
                refreshStatus(SYS.restore({ "LightingStyle" }))
                return
            end
            local item = enumItem("LightingStyle", id)
            if not item then refreshStatus(false); return end
            refreshStatus(SYS.apply({ LightingStyle = item }))
        end)

        local d0 = detectLighting()
        UI.prioSet = toggleRow(sy, "Priorizar calidad de luz", d0.prio == true, function(v)
            refreshStatus(SYS.apply({ PrioritizeLightingQuality = v }))
        end)

        note(sy, "Technology clásico (obsoleto)")
        UI.techSel = dropdown(sy, enumList("Technology", {
            Legacy        = "Legacy (obsoleto)",
            Voxel         = "Voxel",
            Compatibility = "Compatibility (obsoleto)",
            ShadowMap     = "ShadowMap",
            Future        = "Future",
            Unified       = "Unified",
        }), "orig", function(id)
            if id == "orig" then
                refreshStatus(SYS.restore({ "Technology" }))
                return
            end
            local item = enumItem("Technology", id)
            if not item then refreshStatus(false); return end
            refreshStatus(SYS.apply({ Technology = item }))
        end)

        refreshStatus()
    end)
end)

-- ──────────────────────────────────────────
--  PÁGINA 3 · ENFOQUE
-- ──────────────────────────────────────────
LOAD.step(88, "Página Enfoque...")
safe("página Enfoque", function()
    local fL, fR = newPage("focus", "Enfoque", "Profundidad de campo automática")

    local df = card(fL, "Depth of Field", function(on)
        S.dof.on = on
        applyDoF()
        if sharpCard then sharpCard.Visible = on end
        refreshDots()
    end)
    note(df, "3ª persona: enfoca al personaje. 1ª persona y zoom: enfoca lo que apuntas.")
    toggleRow(df, "Auto-enfoque", S.dof.auto, function(v) S.dof.auto = v; applyDoF() end)
    slider(df, "Ajuste",       -30, 30,  S.dof.offset, 1, 0, " st", function(v) S.dof.offset = v end)
    slider(df, "Dist. manual", 0,   200, S.dof.focus,  1, 0, " st", function(v) S.dof.focus = v; applyDoF() end)

    local sharp
    sharp, sharpCard = card(fR, "Nitidez", nil)
    sharpCard.Visible = false
    slider(sharp, "Radio nítido", 0, 100, S.dof.radius, 1,    0, " st", function(v) S.dof.radius = v; applyDoF() end)
    slider(sharp, "Lejano",       0, 1,   S.dof.far,    0.05, 2, "",    function(v) S.dof.far = v; applyDoF() end)
    slider(sharp, "Cercano",      0, 1,   S.dof.near,   0.05, 2, "",    function(v) S.dof.near = v; applyDoF() end)
end)

-- ──────────────────────────────────────────
--  PÁGINA 4 · ZOOM
-- ──────────────────────────────────────────
LOAD.step(93, "Página Zoom...")
safe("página Zoom", function()
    local zL, zR = newPage("zoom", "Zoom", "Acercamiento estilo Lava / Horizon")

    local zm = card(zL, "Zoom", function(on)
        S.zoom.on = on
        if not on then S.zoom.active = false end
        if zoomBtnCard then zoomBtnCard.Visible = on end
        updateZoomVis()
        refreshZoomBtn()
        refreshDots()
    end)
    actionButton(zm, "ACTIVAR ZOOM", function()
        S.zoom.active = not S.zoom.active
        refreshZoomBtn()
    end)
    slider(zm, "Cantidad", 1.5, 10, S.zoom.amount, 0.1, 1, "x", function(v)
        S.zoom.amount = v
        refreshZoomBtn()
    end)
    slider(zm, "Suavidad", 0, 100, S.zoom.smooth, 1, 0, "%", function(v) S.zoom.smooth = v end)

    local zb
    zb, zoomBtnCard = card(zR, "Botón flotante", nil)
    zoomBtnCard.Visible = false
    toggleRow(zb, "Mostrar botón", S.zoom.floating, function(v)
        S.zoom.floating = v
        updateZoomVis()
    end)
    toggleRow(zb, "Modo mantener", S.zoom.hold, function(v)
        S.zoom.hold = v
        S.zoom.active = false
        refreshZoomBtn()
    end)
    actionButton(zb, "EDITAR POSICIÓN", function() startEdit() end)
end)

-- ──────────────────────────────────────────
--  PÁGINA 5 · CÁMARA
-- ──────────────────────────────────────────
LOAD.step(96, "Página Cámara...")
safe("página Cámara", function()
    local cL, cR = newPage("camera", "Cámara", "Suavizado y posición de la cámara")

    local cs = card(cL, "Suavizado", function(on) S.cam.on = on; refreshDots() end)
    note(cs, "Giros más fluidos, como si tuvieras más FPS.")
    slider(cs, "Giro",         0, 100, S.cam.rot,    1, 0, "%", function(v) S.cam.rot = v end)
    slider(cs, "Seguimiento",  0, 100, S.cam.follow, 1, 0, "%", function(v) S.cam.follow = v end)
    slider(cs, "Blur de giro", 0, 100, S.cam.blur,   1, 0, "%", function(v) S.cam.blur = v end)

    local ps = card(cR, "Posición de cámara", nil)
    dropdown(ps, {
        { id = "default", label = "Predeterminada (Roblox)" },
        { id = "head",    label = "Cabeza" },
        { id = "torso",   label = "Torso" },
    }, S.pos.mode, function(id) S.pos.mode = id; refreshDots() end)
end)

-- ──────────────────────────────────────────
--  BOTÓN FLOTANTE DE ZOOM
-- ──────────────────────────────────────────
LOAD.step(98, "Últimos detalles...")
zoomBtn = Instance.new("Frame")
zoomBtn.Name = "ZoomFloat"
zoomBtn.Size = UDim2.fromOffset(74, 46)
zoomBtn.BackgroundColor3 = C.BG
zoomBtn.BorderSizePixel = 0
zoomBtn.Visible = false
zoomBtn.ZIndex = 5
zoomBtn.Parent = sg
corner(zoomBtn, 12)
chromaStroke(zoomBtn, 2.5)
do
    local x, y = clampXY(zoomBtn, vp0.X - 110, math.floor(vp0.Y * 0.45))
    zoomBtn.Position = UDim2.fromOffset(x, y)
end

zoomTop = text(zoomBtn, "ZOOM", 13, C.WHITE, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
zoomTop.Size = UDim2.new(1, 0, 0.55, 0)
zoomTop.Position = UDim2.new(0, 0, 0.06, 0)
zoomTop.ZIndex = 6

zoomAmt = text(zoomBtn, "", 11, C.SUB, Enum.Font.Gotham, Enum.TextXAlignment.Center)
zoomAmt.Size = UDim2.new(1, 0, 0.35, 0)
zoomAmt.Position = UDim2.new(0, 0, 0.58, 0)
zoomAmt.ZIndex = 6

refreshZoomBtn = function()
    zoomAmt.Text = string.format("%.1fx", S.zoom.amount)
    local on = S.zoom.active
    local ti = TweenInfo.new(0.12)
    TweenService:Create(zoomBtn, ti, { BackgroundColor3 = on and C.WHITE or C.BG }):Play()
    TweenService:Create(zoomTop, ti, { TextColor3 = on and C.BG or C.WHITE }):Play()
    TweenService:Create(zoomAmt, ti, { TextColor3 = on and Color3.fromRGB(70,70,70) or C.SUB }):Play()
end
refreshZoomBtn()

updateZoomVis = function()
    zoomBtn.Visible = editing or (S.zoom.on and S.zoom.floating)
end

bind(zoomBtn.InputBegan:Connect(function(input)
    if not isPress(input) then return end
    if editing then
        beginDrag(zoomBtn, input)
    elseif S.zoom.hold then
        holdInput = input
        S.zoom.active = true
        refreshZoomBtn()
    else
        S.zoom.active = not S.zoom.active
        refreshZoomBtn()
    end
end))

-- ── Barra de edición ──
editBar = Instance.new("Frame")
editBar.Name = "EditBar"
editBar.AnchorPoint = Vector2.new(0.5, 0)
editBar.Position = UDim2.new(0.5, 0, 0, 14)
editBar.Size = UDim2.fromOffset(200, 72)
editBar.BackgroundTransparency = 1
editBar.Visible = false
editBar.ZIndex = 20
editBar.Parent = sg

local doneBtn
do
    local hint = text(editBar, "Arrastra el botón ZOOM donde quieras", 12, C.WHITE, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    hint.Size = UDim2.new(1, 0, 0, 22)
    hint.TextTruncate = Enum.TextTruncate.None
    hint.ZIndex = 21

    doneBtn = Instance.new("TextButton")
    doneBtn.Size = UDim2.new(1, 0, 0, 40)
    doneBtn.Position = UDim2.new(0, 0, 0, 28)
    doneBtn.BackgroundColor3 = C.BG
    doneBtn.AutoButtonColor = false
    doneBtn.Text = "TERMINADO"
    doneBtn.TextColor3 = C.WHITE
    doneBtn.Font = Enum.Font.GothamBold
    doneBtn.TextSize = 14
    doneBtn.ZIndex = 21
    doneBtn.Parent = editBar
    corner(doneBtn, 12)
    chromaStroke(doneBtn, 2.5)
end

-- ──────────────────────────────────────────
--  MINIMIZADO (cuadrado con "G")
-- ──────────────────────────────────────────
local mini = Instance.new("Frame")
mini.Name = "Mini"
mini.Size = UDim2.fromOffset(46, 46)
mini.Position = main.Position
mini.BackgroundColor3 = C.BG
mini.BorderSizePixel = 0
mini.Visible = false
mini.Parent = sg
corner(mini, 12)
chromaStroke(mini, 2.5)
local miniScale = Instance.new("UIScale", mini)

do
    local gLbl = text(mini, "G", 26, C.WHITE, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
    gLbl.Size = UDim2.new(1, 0, 1, 0)
    chromaText(gLbl)
end

local function popIn(scaleObj, target)
    scaleObj.Scale = target * 0.8
    TweenService:Create(scaleObj, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play()
end

local function minimize()
    local x, y = clampXY(mini, main.Position.X.Offset, main.Position.Y.Offset)
    mini.Position = UDim2.fromOffset(x, y)
    main.Visible = false
    mini.Visible = true
    popIn(miniScale, 1)
end

local function restore()
    local x, y = clampXY(main, mini.Position.X.Offset, mini.Position.Y.Offset)
    main.Position = UDim2.fromOffset(x, y)
    mini.Visible = false
    main.Visible = true
    popIn(mainScale, baseScale)
end

startEdit = function()
    if editing then return end
    editing = true
    S.zoom.active = false
    refreshZoomBtn()
    main.Visible = false
    mini.Visible = false
    editBar.Visible = true
    updateZoomVis()
end

endEdit = function()
    if not editing then return end
    editing = false
    editBar.Visible = false
    updateZoomVis()
    local x, y = clampXY(main, main.Position.X.Offset, main.Position.Y.Offset)
    main.Position = UDim2.fromOffset(x, y)
    main.Visible = true
    popIn(mainScale, baseScale)
end

bind(doneBtn.Activated:Connect(endEdit))
bind(minBtn.Activated:Connect(minimize))
dragHandle(mini, mini, { onTap = restore })

mini.Position = main.Position
bind(sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    for _, f in ipairs({ main, mini, zoomBtn }) do
        local x, y = clampXY(f, f.Position.X.Offset, f.Position.Y.Offset)
        f.Position = UDim2.fromOffset(x, y)
    end
end))

-- Abrir la primera página disponible
do
    local first = pages.effects and "effects" or next(pages)
    if first then selectPage(first) end
end

if #errors > 0 then
    ver.Text = "v6.3 · " .. #errors .. " error(es), ver consola"
end

-- ──────────────────────────────────────────
--  CLEANUP
-- ──────────────────────────────────────────
_G.GodFX_Cleanup = function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, n in ipairs({ "GodFXPre", "GodFXPost" }) do
        pcall(function() RunService:UnbindFromRenderStep(n) end)
    end
    local cam = workspace.CurrentCamera
    if cam and fx.kickApplied ~= 0 then pcall(function() cam.FieldOfView = cam.FieldOfView - fx.kickApplied end) end
    if cam and zooming then cam.FieldOfView = baseFOV end
    if cam and posActive then
        local hum = getHumanoid()
        if hum then cam.CameraSubject = hum end
    end
    pcall(atmoRelease)
    pcall(function() setLight(false) end)
    pcall(function() SYS.restore() end)
    for _, n in ipairs({ "GodBlur", "GodMotionBlur", "GodSmoothBlur", "GodDOF", "GodColor", "GodBloom", "GodSunRays" }) do
        local e = Lighting:FindFirstChild(n)
        if e then e:Destroy() end
    end
    pcall(function() if RAY.gui then RAY.gui:Destroy() end end)
    pcall(function() if MBL.gui then MBL.gui:Destroy() end end)
    pcall(function()
        LOAD.done = true
        if LOAD.conn then LOAD.conn:Disconnect() end
        if LOAD.blur then LOAD.blur:Destroy() end
        if LOAD.gui then LOAD.gui:Destroy() end
    end)
    if sg then sg:Destroy() end
end

LOAD.onDone = function()
    main.Visible = true
    popIn(mainScale, baseScale)
end

print("[GOD FX v6.3] Cargado ✓" .. (#errors > 0 and (" con " .. #errors .. " error(es)") or ""))

LOAD.step(100, "Listo")
LOAD.finish()
