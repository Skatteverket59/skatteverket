
--[[
    SKATTEVERKET V3
    Roblox Studio - LocalScript
    StarterPlayer > StarterPlayerScripts

    Includes:
    - Rage / Legit / Visuals / Settings
    - Independent FOV and smoothing
    - FPS counter (always visible)
    - Player ESP boxes, names, health, distance
    - Spin effect
    - Configurable visual hitbox expander
    - First-person compatible camera aim for your own Studio experience
    - Rebindable aim and menu keys
    - Session config save/load
    - Unload
]]


--[[
    SKATTEVERKET V4 - KEY VALIDATION LOADER
    One-script executor loader
]]


--[[
    SKATTEVERKET LOADER
    Key validation + remote script loader
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CONFIGURATION
local VALIDATION_URL = "https://skatteverket-auth.zyveriq.workers.dev/api/validate"
local SCRIPT_URL = "YOUR_RAW_LUA_URL_HERE"

-- Executor HTTP support
local httpRequest =
    (syn and syn.request)
    or (http and http.request)
    or http_request
    or request

if not httpRequest then
    warn("[SKATTEVERKET] HTTP requests are not supported by this executor.")
    return
end

-- Remove previous loader
local previous = PlayerGui:FindFirstChild("SKATTEVERKET_LOADER")
if previous then
    previous:Destroy()
end

-- UI helpers
local function create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function stroke(parent, color, thickness)
    create("UIStroke", {
        Color = color,
        Thickness = thickness,
        Transparency = 0.15
    }, parent)
end

-- Main GUI
local Gui = create("ScreenGui", {
    Name = "SKATTEVERKET_LOADER",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 999999
}, PlayerGui)

local Background = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(12, 9, 20),
    BorderSizePixel = 0
}, Gui)

local BackgroundGradient = create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 12, 48)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 8, 17))
    }),
    Rotation = 45
}, Background)

local Panel = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(430, 310),
    BackgroundColor3 = Color3.fromRGB(20, 17, 30),
    BorderSizePixel = 0
}, Background)

corner(Panel, 12)
stroke(Panel, Color3.fromRGB(135, 75, 220), 1.5)

local Header = create("TextLabel", {
    Position = UDim2.fromOffset(0, 27),
    Size = UDim2.new(1, 0, 0, 35),
    BackgroundTransparency = 1,
    Text = "SKATTEVERKET",
    TextColor3 = Color3.fromRGB(190, 135, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 25
}, Panel)

local Subtitle = create("TextLabel", {
    Position = UDim2.fromOffset(0, 65),
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "SECURE ACCESS SYSTEM",
    TextColor3 = Color3.fromRGB(135, 125, 150),
    Font = Enum.Font.GothamMedium,
    TextSize = 10
}, Panel)

local Divider = create("Frame", {
    Position = UDim2.fromOffset(35, 101),
    Size = UDim2.new(1, -70, 0, 1),
    BackgroundColor3 = Color3.fromRGB(65, 48, 85),
    BorderSizePixel = 0
}, Panel)

local KeyTitle = create("TextLabel", {
    Position = UDim2.fromOffset(36, 119),
    Size = UDim2.new(1, -72, 0, 20),
    BackgroundTransparency = 1,
    Text = "LICENSE KEY",
    TextColor3 = Color3.fromRGB(190, 180, 205),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, Panel)

local InputFrame = create("Frame", {
    Position = UDim2.fromOffset(35, 146),
    Size = UDim2.new(1, -70, 0, 43),
    BackgroundColor3 = Color3.fromRGB(29, 25, 41),
    BorderSizePixel = 0
}, Panel)

corner(InputFrame, 7)
stroke(InputFrame, Color3.fromRGB(75, 60, 100), 1)

local KeyBox = create("TextBox", {
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(1, -85, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Enter your license key...",
    PlaceholderColor3 = Color3.fromRGB(110, 100, 125),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false,
    ZIndex = 3
}, InputFrame)

-- Visible masked text layer
local KeyDisplay = create("TextLabel", {
    Position = KeyBox.Position,
    Size = KeyBox.Size,
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Color3.fromRGB(240, 235, 250),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ZIndex = 2
}, InputFrame)

local keyVisible = false

local EyeButton = create("TextButton", {
    Position = UDim2.new(1, -66, 0, 0),
    Size = UDim2.fromOffset(60, 43),
    BackgroundTransparency = 1,
    Text = "SHOW",
    TextColor3 = Color3.fromRGB(180, 130, 245),
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, InputFrame)

local function updateKeyDisplay()
    if keyVisible then
        KeyDisplay.Text = KeyBox.Text
    else
        KeyDisplay.Text = string.rep("•", #KeyBox.Text)
    end
end

KeyBox:GetPropertyChangedSignal("Text"):Connect(updateKeyDisplay)

EyeButton.MouseButton1Click:Connect(function()
    keyVisible = not keyVisible
    EyeButton.Text = keyVisible and "HIDE" or "SHOW"
    updateKeyDisplay()
end)

local ValidateButton = create("TextButton", {
    Position = UDim2.fromOffset(35, 207),
    Size = UDim2.new(1, -70, 0, 43),
    BackgroundColor3 = Color3.fromRGB(130, 65, 210),
    BorderSizePixel = 0,
    Text = "UNLOCK ACCESS",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = true
}, Panel)

corner(ValidateButton, 7)

local Status = create("TextLabel", {
    Position = UDim2.fromOffset(25, 263),
    Size = UDim2.new(1, -50, 0, 22),
    BackgroundTransparency = 1,
    Text = "Waiting for license key...",
    TextColor3 = Color3.fromRGB(145, 135, 160),
    Font = Enum.Font.Gotham,
    TextSize = 11
}, Panel)

local Busy = false

local function setStatus(message, color)
    Status.Text = message
    Status.TextColor3 = color
end

local function fadeOut()
    local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    TweenService:Create(Background, tweenInfo, {
        BackgroundTransparency = 1
    }):Play()

    TweenService:Create(Panel, tweenInfo, {
        BackgroundTransparency = 1
    }):Play()

    for _, object in ipairs(Panel:GetDescendants()) do
        if object:IsA("TextLabel") or object:IsA("TextButton") then
            TweenService:Create(object, tweenInfo, {
                TextTransparency = 1
            }):Play()
        elseif object:IsA("Frame") then
            TweenService:Create(object, tweenInfo, {
                BackgroundTransparency = 1
            }):Play()
        end
    end

    task.wait(0.5)
    Gui:Destroy()
end

local function validateKey()
    if Busy then
        return
    end

    local key = KeyBox.Text

    if key == "" then
        setStatus("Please enter a license key.", Color3.fromRGB(255, 100, 100))
        return
    end

    Busy = true
    ValidateButton.Text = "VERIFYING..."
    ValidateButton.BackgroundColor3 = Color3.fromRGB(90, 55, 135)
    setStatus("Connecting to secure server...", Color3.fromRGB(190, 160, 255))

    local requestOK, response = pcall(function()
        return httpRequest({
            Url = VALIDATION_URL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = HttpService:JSONEncode({
                key = key,
                userId = tostring(Player.UserId)
            })
        })
    end)

    if not requestOK or type(response) ~= "table" then
        setStatus("Connection failed. Try again.", Color3.fromRGB(255, 100, 100))
        ValidateButton.Text = "TRY AGAIN"
        Busy = false
        return
    end

    local decodeOK, data = pcall(function()
        return HttpService:JSONDecode(response.Body or "")
    end)

    if not decodeOK or type(data) ~= "table" then
        setStatus("Invalid server response.", Color3.fromRGB(255, 100, 100))
        ValidateButton.Text = "TRY AGAIN"
        Busy = false
        return
    end

    if data.valid ~= true then
        setStatus(data.message or data.error or "Invalid or expired key.", Color3.fromRGB(255, 100, 100))
        ValidateButton.Text = "TRY AGAIN"
        Busy = false
        return
    end

    setStatus("KEY ACCEPTED", Color3.fromRGB(100, 255, 150))
    ValidateButton.Text = "ACCESS GRANTED"
    ValidateButton.BackgroundColor3 = Color3.fromRGB(45, 145, 90)

    task.wait(0.8)

    setStatus("Loading SKATTEVERKET...", Color3.fromRGB(190, 160, 255))

    -- Fetch the protected main script
    local fetchOK, scriptResponse = pcall(function()
        return httpRequest({
            Url = SCRIPT_URL,
            Method = "GET"
        })
    end)

    if not fetchOK or type(scriptResponse) ~= "table" or type(scriptResponse.Body) ~= "string" then
        setStatus("Could not download main script.", Color3.fromRGB(255, 100, 100))
        ValidateButton.Text = "TRY AGAIN"
        Busy = false
        return
    end

    if scriptResponse.Body == "" then
        setStatus("Main script is empty.", Color3.fromRGB(255, 100, 100))
        ValidateButton.Text = "TRY AGAIN"
        Busy = false
        return
    end

    local compileOK, compiled = pcall(function()
        return loadstring(scriptResponse.Body)
    end)

    if not compileOK or type(compiled) ~= "function" then
        setStatus("Main script could not be compiled.", Color3.fromRGB(255, 100, 100))
        ValidateButton.Text = "TRY AGAIN"
        Busy = false
        return
    end

    fadeOut()

    local runOK, runError = pcall(compiled)

    if not runOK then
        warn("[SKATTEVERKET] Main script error: " .. tostring(runError))
    end
end

ValidateButton.MouseButton1Click:Connect(validateKey)

KeyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        validateKey()
    end
end)




local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local HitboxRemote = ReplicatedStorage:WaitForChild("SKATTEVERKET_HitboxRemote", 15)

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local Config = {
    MenuKey = Enum.KeyCode.RightShift,
    AimKey = Enum.UserInputType.MouseButton2,

    FOV = 150,
    Smoothness = 12,
    AimEnabled = true,
    AimActive = false,
    TargetPart = "Head",
    TeamCheck = true,

    Spinbot = false,
    SpinSpeed = 20,

    RapidFire = false,
    NoReload = false,

    -- Server-expanded hitboxes are controlled through the server remote.
    -- The local adornments below are only a visual overlay for those hitboxes.
    HitboxEnabled = false,
    HitboxVisualize = true,
    HitboxScale = 1.5,
    HitboxTransparency = 55,
    HitboxMaxDistance = 1500,
    HitboxAlwaysOnTop = true,
    HitboxTargetPart = "All",
    HitboxTeamCheck = true,
    HitboxColorName = "Purple",

    ESP = true,
    Box = true,
    Names = true,
    Health = true,
    Distance = true,
    Skeleton = false,
    MaxDistance = 1500,

    -- Client-side world customization
    FPSBoost = false,
    RemoveTextures = true,
    DisableParticles = true,
    FullBright = false,
    TimeEditorEnabled = false,
    WorldTime = 14,
    DisableShadows = true,
}

local function syncServerHitboxes()
    if not HitboxRemote then
        return
    end

    HitboxRemote:FireServer("Configure", {
        Enabled = Config.HitboxEnabled,
        Scale = Config.HitboxScale,
        Parts = Config.HitboxTargetPart,
        MaxDistance = Config.HitboxMaxDistance,
        TeamCheck = Config.HitboxTeamCheck,
    })
end

local SavedConfig
local Connections = {}
local ESPObjects = {}
local HitboxObjects = {}
local WaitingFor = nil
local Unloaded = false
local Target = nil

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(Connections, c)
    return c
end

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function tween(obj, props)
    TweenService:Create(
        obj,
        TweenInfo.new(0.15, Enum.EasingStyle.Quart),
        props
    ):Play()
end

local function corner(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 6)
    }, obj)
end

-- GUI

local Gui = create("ScreenGui", {
    Name = "SKATTEVERKET",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100
}, PG)

local Main = create("Frame", {
    Size = UDim2.fromOffset(600, 450),
    Position = UDim2.new(0.5, -300, 0.5, -225),
    BackgroundColor3 = Color3.fromRGB(17, 17, 21),
    BorderSizePixel = 0
}, Gui)
corner(Main, 9)

create("UIStroke", {
    Color = Color3.fromRGB(70, 53, 87),
    Thickness = 1
}, Main)

local Top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 68),
    BackgroundColor3 = Color3.fromRGB(23, 22, 28),
    BorderSizePixel = 0
}, Main)
corner(Top, 9)

create("TextLabel", {
    Position = UDim2.fromOffset(20, 9),
    Size = UDim2.fromOffset(200, 15),
    BackgroundTransparency = 1,
    Text = "MADE BY",
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextColor3 = Color3.fromRGB(145, 130, 165),
    TextXAlignment = Enum.TextXAlignment.Left
}, Top)

create("TextLabel", {
    Position = UDim2.fromOffset(19, 24),
    Size = UDim2.fromOffset(260, 30),
    BackgroundTransparency = 1,
    Text = "SKATTEVERKET",
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextColor3 = Color3.fromRGB(220, 195, 255),
    TextXAlignment = Enum.TextXAlignment.Left
}, Top)

local Status = create("TextLabel", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -18, 0.5, 0),
    Size = UDim2.fromOffset(150, 25),
    BackgroundTransparency = 1,
    Text = "● SYSTEM ONLINE",
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Color3.fromRGB(120, 210, 150),
    TextXAlignment = Enum.TextXAlignment.Right
}, Top)

if HitboxRemote then
    connect(HitboxRemote.OnClientEvent, function(action, success, message)
        if action == "Status" then
            if Status then
                Status.Text = success and "● " .. tostring(message) or "● " .. tostring(message)
                Status.TextColor3 = success
                    and Color3.fromRGB(120, 210, 150)
                    or Color3.fromRGB(235, 135, 115)
            end
        end
    end)
else
    warn("[SKATTEVERKET] Hitbox server script was not found. Add the server script to ServerScriptService.")
end


local Sidebar = create("Frame", {
    Position = UDim2.fromOffset(0, 68),
    Size = UDim2.new(0, 150, 1, -68),
    BackgroundColor3 = Color3.fromRGB(20, 19, 24),
    BorderSizePixel = 0
}, Main)

local Content = create("Frame", {
    Position = UDim2.fromOffset(150, 68),
    Size = UDim2.new(1, -150, 1, -68),
    BackgroundTransparency = 1
}, Main)

local PageTitle = create("TextLabel", {
    Position = UDim2.fromOffset(22, 17),
    Size = UDim2.new(1, -40, 0, 28),
    BackgroundTransparency = 1,
    Text = "RAGE",
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageDescription = create("TextLabel", {
    Position = UDim2.fromOffset(22, 44),
    Size = UDim2.new(1, -40, 0, 18),
    BackgroundTransparency = 1,
    Text = "Aggressive gameplay settings",
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Color3.fromRGB(130, 125, 140),
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local Page = create("ScrollingFrame", {
    Position = UDim2.fromOffset(18, 75),
    Size = UDim2.new(1, -36, 1, -90),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Color3.fromRGB(160, 115, 210),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.fromOffset(0, 0)
}, Content)

create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Page)

local function clearPage()
    for _, child in ipairs(Page:GetChildren()) do
        if not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

local function section(text)
    create("TextLabel", {
        Size = UDim2.new(1, -5, 0, 24),
        BackgroundTransparency = 1,
        Text = string.upper(text),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(175, 145, 205),
        TextXAlignment = Enum.TextXAlignment.Left
    }, Page)
end

local function makeRow(label, height)
    local holder = create("Frame", {
        Size = UDim2.new(1, -5, 0, height or 43),
        BackgroundColor3 = Color3.fromRGB(28, 27, 34),
        BorderSizePixel = 0
    }, Page)
    corner(holder, 6)

    create("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(0.55, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(225, 222, 230),
        TextXAlignment = Enum.TextXAlignment.Left
    }, holder)

    return holder
end

local function toggle(label, get, set)
    local holder = makeRow(label)

    local button = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.fromOffset(48, 23),
        BackgroundColor3 = Color3.fromRGB(55, 53, 63),
        Text = "",
        AutoButtonColor = false
    }, holder)
    corner(button, 20)

    local dot = create("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0
    }, button)
    corner(dot, 20)

    local function refresh()
        local enabled = get()
        tween(button, {
            BackgroundColor3 = enabled
                and Color3.fromRGB(145, 95, 190)
                or Color3.fromRGB(55, 53, 63)
        })
        tween(dot, {
            Position = enabled
                and UDim2.fromOffset(28, 3)
                or UDim2.fromOffset(3, 3)
        })
    end

    connect(button.MouseButton1Click, function()
        set(not get())
        refresh()
    end)

    refresh()
end

local function slider(label, minimum, maximum, get, set, step)
    step = step or 1
    local holder = makeRow(label, 65)

    local valueLabel = create("TextLabel", {
        Position = UDim2.new(1, -55, 0, 4),
        Size = UDim2.fromOffset(43, 18),
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(195, 160, 230),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        Text = tostring(get())
    }, holder)

    local bar = create("TextButton", {
        Position = UDim2.fromOffset(12, 40),
        Size = UDim2.new(1, -24, 0, 5),
        BackgroundColor3 = Color3.fromRGB(55, 52, 65),
        Text = "",
        AutoButtonColor = false
    }, holder)
    corner(bar, 5)

    local fill = create("Frame", {
        Size = UDim2.fromScale(math.clamp((get() - minimum) / (maximum - minimum), 0, 1), 1),
        BackgroundColor3 = Color3.fromRGB(165, 110, 210),
        BorderSizePixel = 0
    }, bar)
    corner(fill, 5)

    local dragging = false

    local function update(x)
        local alpha = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )

        local raw = minimum + alpha * (maximum - minimum)
        local value = minimum + math.floor((raw - minimum) / step + 0.5) * step
        value = math.clamp(value, minimum, maximum)

        set(value)
        valueLabel.Text = step < 1 and string.format("%.1f", value) or tostring(value)
        fill.Size = UDim2.fromScale(alpha, 1)
    end

    connect(bar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input.Position.X)
        end
    end)

    connect(UIS.InputChanged, function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end)

    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function keybind(label, keyName)
    local holder = makeRow(label)

    local button = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(105, 26),
        BackgroundColor3 = Color3.fromRGB(48, 43, 57),
        TextColor3 = Color3.fromRGB(220, 195, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, holder)
    corner(button, 5)

    local function refresh()
        button.Text = Config[keyName].Name
    end
    refresh()

    connect(button.MouseButton1Click, function()
        WaitingFor = keyName
        button.Text = "PRESS KEY"
    end)
end

local function cycle(label, options, get, set)
    local holder = makeRow(label)

    local button = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(115, 27),
        BackgroundColor3 = Color3.fromRGB(48, 43, 57),
        TextColor3 = Color3.fromRGB(220, 195, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, holder)
    corner(button, 5)

    local function refresh()
        button.Text = tostring(get())
    end

    connect(button.MouseButton1Click, function()
        local index = table.find(options, get()) or 1
        index = index % #options + 1
        set(options[index])
        refresh()
    end)

    refresh()
end

local function actionButton(label, buttonText, callback, color)
    local holder = makeRow(label)

    local button = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(100, 26),
        BackgroundColor3 = color or Color3.fromRGB(110, 75, 145),
        Text = buttonText,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, holder)
    corner(button, 5)

    connect(button.MouseButton1Click, callback)
end

-- FOV circle
local FOVCircle = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(Config.FOV * 2, Config.FOV * 2),
    BackgroundTransparency = 1,
    Visible = false
}, Gui)
corner(FOVCircle, 500)

create("UIStroke", {
    Color = Color3.fromRGB(175, 125, 220),
    Thickness = 1,
    Transparency = 0.2
}, FOVCircle)

-- FPS counter (always visible)
local FPSLabel = create("TextLabel", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -18, 0, 12),
    Size = UDim2.fromOffset(150, 27),
    BackgroundColor3 = Color3.fromRGB(20, 19, 25),
    TextColor3 = Color3.fromRGB(200, 180, 220),
    Text = "FPS: -- | MS: --",
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, Gui)
corner(FPSLabel, 5)

-- World customization ---------------------------------------------------------
-- FPS mode changes local visual properties only. It does not change server
-- physics or guarantee a particular FPS increase. Original values are restored
-- when the feature is switched off or the menu is unloaded.

local worldOriginals = {}
local worldParentOriginals = {}
local lightingOriginals = nil
local fullBrightSnapshot = nil
local worldApplyBusy = false

local function rememberProperty(instance, property)
    worldOriginals[instance] = worldOriginals[instance] or {}
    if worldOriginals[instance][property] == nil then
        local ok, value = pcall(function() return instance[property] end)
        if ok then
            worldOriginals[instance][property] = value
        end
    end
end

local function setWorldProperty(instance, property, value)
    if property == "Parent" and value == nil then
        if worldParentOriginals[instance] == nil then
            worldParentOriginals[instance] = instance.Parent
        end
        pcall(function() instance.Parent = nil end)
        return
    end
    rememberProperty(instance, property)
    pcall(function() instance[property] = value end)
end

local function restoreWorld()
    for instance, properties in pairs(worldOriginals) do
        if instance and instance.Parent then
            for property, value in pairs(properties) do
                pcall(function() instance[property] = value end)
            end
        end
    end
    table.clear(worldOriginals)
    for instance, originalParent in pairs(worldParentOriginals) do
        if instance and originalParent and originalParent.Parent then
            pcall(function() instance.Parent = originalParent end)
        end
    end
    table.clear(worldParentOriginals)
end

local function applyFPSWorld()
    if worldApplyBusy then return end
    worldApplyBusy = true

    for _, instance in ipairs(Workspace:GetDescendants()) do
        if instance:IsA("BasePart") then
            setWorldProperty(instance, "Material", Enum.Material.SmoothPlastic)
            setWorldProperty(instance, "Reflectance", 0)
            if Config.DisableShadows then
                setWorldProperty(instance, "CastShadow", false)
            end
        elseif Config.RemoveTextures and (instance:IsA("Decal") or instance:IsA("Texture")) then
            setWorldProperty(instance, "Transparency", 1)
        elseif Config.RemoveTextures and instance:IsA("SurfaceAppearance") then
            setWorldProperty(instance, "Parent", nil)
        elseif Config.DisableParticles and (instance:IsA("ParticleEmitter") or instance:IsA("Trail")
            or instance:IsA("Beam") or instance:IsA("Smoke")
            or instance:IsA("Fire") or instance:IsA("Sparkles")) then
            setWorldProperty(instance, "Enabled", false)
        elseif instance:IsA("PostEffect") then
            setWorldProperty(instance, "Enabled", false)
        end
    end

    if Config.DisableShadows then
        if lightingOriginals == nil then
            lightingOriginals = {
                GlobalShadows = Lighting.GlobalShadows
            }
        end
        Lighting.GlobalShadows = false
    end

    worldApplyBusy = false
end

local function setFPSBoost(enabled)
    Config.FPSBoost = enabled
    if enabled then
        applyFPSWorld()
    else
        restoreWorld()
        if lightingOriginals then
            Lighting.GlobalShadows = lightingOriginals.GlobalShadows
            lightingOriginals = nil
        end
    end
end

local function setFullBright(enabled)
    Config.FullBright = enabled
    if enabled then
        if not fullBrightSnapshot then
            fullBrightSnapshot = {
                Brightness = Lighting.Brightness,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                ColorShift_Top = Lighting.ColorShift_Top,
                ColorShift_Bottom = Lighting.ColorShift_Bottom,
                FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows,
            }
        end
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.ColorShift_Top = Color3.new(0, 0, 0)
        Lighting.ColorShift_Bottom = Color3.new(0, 0, 0)
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        if lightingOriginals then
            Lighting.GlobalShadows = lightingOriginals.GlobalShadows
        end
        -- Restore the saved lighting snapshot when fullbright is disabled.
        if fullBrightSnapshot then
            for property, value in pairs(fullBrightSnapshot) do
                pcall(function() Lighting[property] = value end)
            end
            fullBrightSnapshot = nil
        end
        if Config.FPSBoost and Config.DisableShadows then
            Lighting.GlobalShadows = false
        end
    end
end

local function setWorldTime(value)
    Config.WorldTime = math.clamp(value, 0, 24)
    Config.TimeEditorEnabled = true
    Lighting.ClockTime = Config.WorldTime
end

local function showWorldLoading(callback)
    local overlay = create("Frame", {
        Name = "WorldTweaksLoading",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(105, 55, 155),
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ZIndex = 100
    }, Gui)

    local title = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.46),
        Size = UDim2.fromOffset(420, 42),
        BackgroundTransparency = 1,
        Text = "APPLYING WORLD TWEAKS",
        Font = Enum.Font.GothamBold,
        TextSize = 21,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 101
    }, overlay)

    local subtitle = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.53),
        Size = UDim2.fromOffset(350, 24),
        BackgroundTransparency = 1,
        Text = "Optimizing local world visuals...",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(230, 215, 245),
        ZIndex = 101
    }, overlay)

    local track = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.59),
        Size = UDim2.fromOffset(260, 4),
        BackgroundColor3 = Color3.fromRGB(70, 40, 100),
        BorderSizePixel = 0,
        ZIndex = 101
    }, overlay)
    corner(track, 4)

    local fill = create("Frame", {
        Size = UDim2.fromScale(0.08, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 102
    }, track)
    corner(fill, 4)

    tween(fill, {Size = UDim2.fromScale(1, 1)})

    task.spawn(function()
        task.wait(0.85)
        local ok, err = pcall(callback)
        if not ok then
            warn("[SKATTEVERKET] World tweak error:", err)
        end
        subtitle.Text = ok and "World settings applied" or "Some settings could not be applied"
        task.wait(0.35)
        local fade = TweenService:Create(
            overlay,
            TweenInfo.new(0.25, Enum.EasingStyle.Quad),
            {BackgroundTransparency = 1}
        )
        fade:Play()
        for _, child in ipairs(overlay:GetDescendants()) do
            if child:IsA("TextLabel") then
                TweenService:Create(child, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
            elseif child:IsA("Frame") then
                TweenService:Create(child, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
            end
        end
        fade.Completed:Wait()
        overlay:Destroy()
    end)
end

local function applySavedWorldConfig()
    if Config.FPSBoost then
        setFPSBoost(true)
    end
    if Config.FullBright then
        setFullBright(true)
    end
    if Config.TimeEditorEnabled then
        Lighting.ClockTime = Config.WorldTime
    end
end

-- Apply FPS mode to newly streamed-in objects while enabled.
connect(Workspace.DescendantAdded, function(instance)
    if not Config.FPSBoost then return end
    task.defer(function()
        if not instance or not instance.Parent or not Config.FPSBoost then return end
        if instance:IsA("BasePart") then
            setWorldProperty(instance, "Material", Enum.Material.SmoothPlastic)
            setWorldProperty(instance, "Reflectance", 0)
            if Config.DisableShadows then setWorldProperty(instance, "CastShadow", false) end
        elseif Config.RemoveTextures and (instance:IsA("Decal") or instance:IsA("Texture")) then
            setWorldProperty(instance, "Transparency", 1)
        elseif Config.RemoveTextures and instance:IsA("SurfaceAppearance") then
            setWorldProperty(instance, "Parent", nil)
        elseif Config.DisableParticles and (instance:IsA("ParticleEmitter") or instance:IsA("Trail")
            or instance:IsA("Beam") or instance:IsA("Smoke")
            or instance:IsA("Fire") or instance:IsA("Sparkles")) then
            setWorldProperty(instance, "Enabled", false)
        elseif instance:IsA("PostEffect") then
            setWorldProperty(instance, "Enabled", false)
        end
    end)
end)

-- Spin effect: local character cosmetic only.
local spinAngle = 0

local function applySpin(dt)
    local character = LP.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or not Config.Spinbot then return end

    spinAngle += Config.SpinSpeed * dt
    root.CFrame = CFrame.new(root.Position)
        * CFrame.Angles(0, spinAngle, 0)
end

-- Player ESP
local function createESP(player)
    if player == LP or ESPObjects[player] then return end

    local frame = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1)
    }, Gui)

    local box = create("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false
    }, frame)

    local stroke = create("UIStroke", {
        Color = Color3.fromRGB(180, 130, 230),
        Thickness = 1.5
    }, box)

    local name = create("TextLabel", {
        BackgroundTransparency = 1,
        TextColor3 = Color3.new(1, 1, 1),
        TextStrokeTransparency = 0.3,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        Visible = false
    }, frame)

    local distance = create("TextLabel", {
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(200, 175, 225),
        TextStrokeTransparency = 0.3,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        Visible = false
    }, frame)

    local healthBG = create("Frame", {
        BackgroundColor3 = Color3.fromRGB(35, 35, 40),
        BorderSizePixel = 0,
        Visible = false
    }, frame)

    local healthFill = create("Frame", {
        BackgroundColor3 = Color3.fromRGB(80, 210, 120),
        BorderSizePixel = 0
    }, healthBG)

    ESPObjects[player] = {
        Frame = frame,
        Box = box,
        Stroke = stroke,
        Name = name,
        Distance = distance,
        HealthBG = healthBG,
        HealthFill = healthFill,
        Health = 1
    }
end

local function hideESP(data)
    data.Box.Visible = false
    data.Name.Visible = false
    data.Distance.Visible = false
    data.HealthBG.Visible = false
end

local function updateESP(player, data, camera, dt)
    if not Config.ESP then
        hideESP(data)
        return
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")

    if not hum or not root or not myRoot or hum.Health <= 0 then
        hideESP(data)
        return
    end

    local dist = (root.Position - myRoot.Position).Magnitude
    if dist > Config.MaxDistance then
        hideESP(data)
        return
    end

    local cf, size = char:GetBoundingBox()
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local count = 0

    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local world = cf:PointToWorldSpace(
                    Vector3.new(size.X * x / 2, size.Y * y / 2, size.Z * z / 2)
                )

                local p, visible = camera:WorldToViewportPoint(world)
                if visible and p.Z > 0 then
                    count += 1
                    minX = math.min(minX, p.X)
                    minY = math.min(minY, p.Y)
                    maxX = math.max(maxX, p.X)
                    maxY = math.max(maxY, p.Y)
                end
            end
        end
    end

    if count < 4 then
        hideESP(data)
        return
    end

    local width = maxX - minX
    local height = maxY - minY
    if width <= 0 or height <= 0 then
        hideESP(data)
        return
    end

    local color = player.Team and player.TeamColor.Color
        or Color3.fromRGB(180, 130, 230)

    data.Box.Visible = Config.Box
    data.Box.Position = UDim2.fromOffset(minX, minY)
    data.Box.Size = UDim2.fromOffset(width, height)
    data.Stroke.Color = color

    data.Name.Visible = Config.Names
    data.Name.Text = player.DisplayName
    data.Name.Position = UDim2.fromOffset(minX, minY - 19)
    data.Name.Size = UDim2.fromOffset(width, 16)

    data.Distance.Visible = Config.Distance
    data.Distance.Text = math.floor(dist) .. " studs"
    data.Distance.Position = UDim2.fromOffset(minX, maxY + 2)
    data.Distance.Size = UDim2.fromOffset(width, 14)

    data.HealthBG.Visible = Config.Health
    data.HealthBG.Position = UDim2.fromOffset(minX - 6, minY)
    data.HealthBG.Size = UDim2.fromOffset(3, height)

    local health = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    data.Health += (health - data.Health) * math.clamp(dt * 12, 0, 1)

    data.HealthFill.Position = UDim2.new(0, 0, 1 - data.Health, 0)
    data.HealthFill.Size = UDim2.new(1, 0, data.Health, 0)
end

for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end

connect(Players.PlayerAdded, function(player)
    createESP(player)
end)

connect(Players.PlayerRemoving, function(player)
    clearHitboxVisuals(player)
    local data = ESPObjects[player]
    if data then
        data.Frame:Destroy()
        ESPObjects[player] = nil
    end
end)

-- Local hitbox visual overlay.
-- Actual invisible, queryable hitbox parts are created by the server script.
-- This overlay simply shows their configured dimensions on the client.

local HitboxColors = {
    Purple = Color3.fromRGB(180, 115, 245),
    Red = Color3.fromRGB(245, 85, 100),
    Cyan = Color3.fromRGB(75, 205, 230),
    Green = Color3.fromRGB(95, 220, 145),
    Orange = Color3.fromRGB(245, 165, 75)
}

local function clearHitboxVisuals(player)
    local data = HitboxObjects[player]
    if not data then return end

    for _, adornment in pairs(data.Adornments) do
        if adornment and adornment.Parent then
            adornment:Destroy()
        end
    end

    HitboxObjects[player] = nil
end

local function isHitboxPlayerValid(player)
    if player == LP or not player.Character then
        return false
    end

    if Config.HitboxTeamCheck and LP.Team and player.Team == LP.Team then
        return false
    end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false
    end

    local myCharacter = LP.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    local theirRoot = player.Character:FindFirstChild("HumanoidRootPart")
    if myRoot and theirRoot then
        if (myRoot.Position - theirRoot.Position).Magnitude > Config.HitboxMaxDistance then
            return false
        end
    end

    return true
end

local function getHitboxParts(character)
    local parts = {}

    if Config.HitboxTargetPart == "Head" then
        local head = character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            table.insert(parts, head)
        end
    elseif Config.HitboxTargetPart == "Torso" then
        local torso = character:FindFirstChild("UpperTorso")
            or character:FindFirstChild("Torso")
            or character:FindFirstChild("HumanoidRootPart")
        if torso and torso:IsA("BasePart") then
            table.insert(parts, torso)
        end
    else
        for _, name in ipairs({
            "Head", "UpperTorso", "LowerTorso", "Torso",
            "LeftUpperArm", "LeftLowerArm", "LeftHand",
            "RightUpperArm", "RightLowerArm", "RightHand",
            "Left Arm", "Right Arm",
            "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
            "RightUpperLeg", "RightLowerLeg", "RightFoot",
            "Left Leg", "Right Leg"
        }) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                table.insert(parts, part)
            end
        end
    end

    return parts
end

local function rebuildHitboxVisuals(player)
    clearHitboxVisuals(player)

    if not Config.HitboxEnabled or not Config.HitboxVisualize then
        return
    end

    if not isHitboxPlayerValid(player) then
        return
    end

    local character = player.Character
    local data = {
        Character = character,
        Adornments = {}
    }
    HitboxObjects[player] = data

    for _, part in ipairs(getHitboxParts(character)) do
        local adornment = Instance.new("BoxHandleAdornment")
        adornment.Name = "SKATTEVERKET_PracticeHitbox"
        adornment.Adornee = part
        adornment.AlwaysOnTop = Config.HitboxAlwaysOnTop
        adornment.ZIndex = 5
        adornment.CFrame = CFrame.new()
        adornment.Size = part.Size * Config.HitboxScale
        adornment.Color3 = HitboxColors[Config.HitboxColorName] or HitboxColors.Purple
        adornment.Transparency = math.clamp(Config.HitboxTransparency / 100, 0, 1)
        adornment.Visible = true
        adornment.Parent = PG

        data.Adornments[part] = adornment
    end
end

local function updateHitboxVisuals()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local data = HitboxObjects[player]

            if not Config.HitboxEnabled or not Config.HitboxVisualize
                or not isHitboxPlayerValid(player) then
                if data then
                    clearHitboxVisuals(player)
                end
            else
                local character = player.Character
                local wantedParts = getHitboxParts(character)
                local needsRebuild = not data or data.Character ~= character

                if not needsRebuild then
                    local wantedCount = #wantedParts
                    local currentCount = 0

                    for part, adornment in pairs(data.Adornments) do
                        if part.Parent == character and adornment and adornment.Parent then
                            currentCount += 1
                        else
                            needsRebuild = true
                            break
                        end
                    end

                    if currentCount ~= wantedCount then
                        needsRebuild = true
                    else
                        for _, part in ipairs(wantedParts) do
                            if not data.Adornments[part] then
                                needsRebuild = true
                                break
                            end
                        end
                    end
                end

                if needsRebuild then
                    rebuildHitboxVisuals(player)
                    data = HitboxObjects[player]
                end

                if data then
                    local color = HitboxColors[Config.HitboxColorName] or HitboxColors.Purple
                    local transparency = math.clamp(Config.HitboxTransparency / 100, 0, 1)

                    for part, adornment in pairs(data.Adornments) do
                        if part.Parent and adornment.Parent then
                            adornment.Size = part.Size * Config.HitboxScale
                            adornment.AlwaysOnTop = Config.HitboxAlwaysOnTop
                            adornment.Color3 = color
                            adornment.Transparency = transparency
                        end
                    end
                end
            end
        end
    end
end

local function clearAllHitboxVisuals()
    for player in pairs(HitboxObjects) do
        clearHitboxVisuals(player)
    end
end

-- Pages
local function buildPage(tab)
    clearPage()
    PageTitle.Text = string.upper(tab)

    if tab == "Rage" then
        PageDescription.Text = "Aggressive gameplay mechanics"

        section("Character")
        toggle("Spinbot cosmetic effect",
            function() return Config.Spinbot end,
            function(v) Config.Spinbot = v end)

        slider("Spin speed", 1, 60,
            function() return Config.SpinSpeed end,
            function(v) Config.SpinSpeed = v end)

        section("Weapon mechanics")
        toggle("Rapid fire setting",
            function() return Config.RapidFire end,
            function(v) Config.RapidFire = v end)

        toggle("No reload setting",
            function() return Config.NoReload end,
            function(v) Config.NoReload = v end)

        section("Hitbox expander / visualizer")
        toggle("Enable hitbox display",
            function() return Config.HitboxEnabled end,
            function(v)
                Config.HitboxEnabled = v
                if not v then clearAllHitboxVisuals() end
                updateHitboxVisuals()
                syncServerHitboxes()
            end)

        toggle("Visualize hitboxes",
            function() return Config.HitboxVisualize end,
            function(v)
                Config.HitboxVisualize = v
                if not v then clearAllHitboxVisuals() end
                updateHitboxVisuals()
            end)

        slider("Displayed hitbox scale", 1.0, 4.0,
            function() return Config.HitboxScale end,
            function(v)
                Config.HitboxScale = v
                updateHitboxVisuals()
                syncServerHitboxes()
            end, 0.1)

        slider("Hitbox transparency", 0, 100,
            function() return Config.HitboxTransparency end,
            function(v)
                Config.HitboxTransparency = v
                updateHitboxVisuals()
            end)

        slider("Hitbox render distance", 100, 1500,
            function() return Config.HitboxMaxDistance end,
            function(v)
                Config.HitboxMaxDistance = v
                clearAllHitboxVisuals()
                updateHitboxVisuals()
                syncServerHitboxes()
            end)

        toggle("Always show through walls",
            function() return Config.HitboxAlwaysOnTop end,
            function(v)
                Config.HitboxAlwaysOnTop = v
                updateHitboxVisuals()
            end)

        cycle("Hitbox target parts", {"All", "Head", "Torso"},
            function() return Config.HitboxTargetPart end,
            function(v)
                Config.HitboxTargetPart = v
                clearAllHitboxVisuals()
                updateHitboxVisuals()
                syncServerHitboxes()
            end)

        toggle("Hitbox team check",
            function() return Config.HitboxTeamCheck end,
            function(v)
                Config.HitboxTeamCheck = v
                clearAllHitboxVisuals()
                updateHitboxVisuals()
                syncServerHitboxes()
            end)

        cycle("Hitbox color", {"Purple", "Red", "Cyan", "Green", "Orange"},
            function() return Config.HitboxColorName end,
            function(v)
                Config.HitboxColorName = v
                updateHitboxVisuals()
            end)

        actionButton("Hitbox settings", "RESET", function()
            Config.HitboxScale = 1.5
            Config.HitboxTransparency = 55
            Config.HitboxMaxDistance = 1500
            Config.HitboxAlwaysOnTop = true
            Config.HitboxTargetPart = "All"
            Config.HitboxTeamCheck = true
            Config.HitboxColorName = "Purple"
            clearAllHitboxVisuals()
            updateHitboxVisuals()
            syncServerHitboxes()
            Status.Text = "● HITBOX SETTINGS RESET"
            buildPage("Rage")
        end, Color3.fromRGB(85, 70, 110))

        create("TextLabel", {
            Size = UDim2.new(1, -5, 0, 34),
            BackgroundTransparency = 1,
            Text = "Server-expanded invisible hitboxes are active when authorized. The overlay is visual only; weapons must raycast character descendants.",
            TextWrapped = true,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextColor3 = Color3.fromRGB(160, 150, 170),
            TextXAlignment = Enum.TextXAlignment.Left
        }, Page)

        section("Lobby actions")
        create("TextLabel", {
            Size = UDim2.new(1, -5, 0, 35),
            BackgroundTransparency = 1,
            Text = "Fling, silent aim and magic bullets require server-side game mechanics. These client toggles do not bypass weapon validation.",
            TextWrapped = true,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextColor3 = Color3.fromRGB(160, 150, 170),
            TextXAlignment = Enum.TextXAlignment.Left
        }, Page)

    elseif tab == "Legit" then
        PageDescription.Text = "Aim and customization only"

        section("Aim")
        toggle("Enable aimbot",
            function() return Config.AimEnabled end,
            function(v) Config.AimEnabled = v end)

        keybind("Aim activation key", "AimKey")

        cycle("Target part", {"Head", "HumanoidRootPart"},
            function() return Config.TargetPart end,
            function(v) Config.TargetPart = v end)

        toggle("Team check",
            function() return Config.TeamCheck end,
            function(v) Config.TeamCheck = v end)

        section("Target filtering")
        toggle("Require living target",
            function() return Config.AliveCheck ~= false end,
            function(v) Config.AliveCheck = v end)

        slider("Maximum aim distance", 100, 2000,
            function() return Config.AimMaxDistance or 1500 end,
            function(v) Config.AimMaxDistance = v end)

        section("Customization")

        slider("Aim FOV", 30, 500,
            function() return Config.FOV end,
            function(v)
                Config.FOV = v
                FOVCircle.Size = UDim2.fromOffset(v * 2, v * 2)
            end)

        slider("Aim smoothness", 1, 30,
            function() return Config.Smoothness end,
            function(v)
                Config.Smoothness = v
            end)

    elseif tab == "Visuals" then
        PageDescription.Text = "Player visual settings"

        section("Player ESP")

        toggle("Enable ESP",
            function() return Config.ESP end,
            function(v) Config.ESP = v end)

        toggle("2D boxes",
            function() return Config.Box end,
            function(v) Config.Box = v end)

        toggle("Player names",
            function() return Config.Names end,
            function(v) Config.Names = v end)

        toggle("Health bars",
            function() return Config.Health end,
            function(v) Config.Health = v end)

        toggle("Distance",
            function() return Config.Distance end,
            function(v) Config.Distance = v end)

        slider("Maximum distance", 100, 1500,
            function() return Config.MaxDistance end,
            function(v) Config.MaxDistance = v end)

        section("FOV display")

        toggle("Show FOV circle",
            function() return Config.ShowFOV ~= false end,
            function(v) Config.ShowFOV = v end)

    elseif tab == "World" then
        PageDescription.Text = "Client-side graphics, lighting and atmosphere"

        section("Performance")
        toggle("FPS boost / remove textures",
            function() return Config.FPSBoost end,
            function(v)
                showWorldLoading(function()
                    setFPSBoost(v)
                    Status.Text = v and "● FPS MODE ENABLED" or "● WORLD RESTORED"
                end)
            end)

        toggle("Remove decals and surface textures",
            function() return Config.RemoveTextures end,
            function(v)
                Config.RemoveTextures = v
                if Config.FPSBoost then
                    showWorldLoading(function() setFPSBoost(true) end)
                end
            end)

        toggle("Disable particles and effects",
            function() return Config.DisableParticles end,
            function(v)
                Config.DisableParticles = v
                if Config.FPSBoost then
                    showWorldLoading(function() setFPSBoost(true) end)
                end
            end)

        toggle("Disable world shadows",
            function() return Config.DisableShadows end,
            function(v)
                Config.DisableShadows = v
                if Config.FPSBoost then
                    showWorldLoading(function() setFPSBoost(true) end)
                end
            end)

        section("Lighting")
        toggle("Full bright",
            function() return Config.FullBright end,
            function(v)
                if v and not fullBrightSnapshot then
                    fullBrightSnapshot = {
                        Brightness = Lighting.Brightness,
                        Ambient = Lighting.Ambient,
                        OutdoorAmbient = Lighting.OutdoorAmbient,
                        ColorShift_Top = Lighting.ColorShift_Top,
                        ColorShift_Bottom = Lighting.ColorShift_Bottom,
                        FogEnd = Lighting.FogEnd,
                        GlobalShadows = Lighting.GlobalShadows,
                    }
                end
                setFullBright(v)
            end)

        toggle("Time editor",
            function() return Config.TimeEditorEnabled end,
            function(v)
                Config.TimeEditorEnabled = v
                if v then
                    setWorldTime(Config.WorldTime)
                end
            end)

        slider("Time of day", 0, 24,
            function() return Config.WorldTime end,
            function(v)
                Config.TimeEditorEnabled = true
                Config.WorldTime = v
                Lighting.ClockTime = v
            end)

        section("Quick time presets")
        cycle("Time preset", {"Sunrise", "Day", "Sunset", "Night"},
            function()
                return Config.TimePreset or "Day"
            end,
            function(v)
                Config.TimePreset = v
                local times = {Sunrise = 6, Day = 14, Sunset = 18, Night = 0}
                Config.TimeEditorEnabled = true
                Config.WorldTime = times[v]
                Lighting.ClockTime = times[v]
                buildPage("World")
            end)

    elseif tab == "Settings" then
        PageDescription.Text = "Menu and configuration"

        section("Interface")
        keybind("Menu toggle key", "MenuKey")

        actionButton("Save configuration", "SAVE", function()
            SavedConfig = table.clone(Config)
            Status.Text = "● CONFIG SAVED"
        end)

        actionButton("Load configuration", "LOAD", function()
            if SavedConfig then
                Config = table.clone(SavedConfig)
                syncServerHitboxes()
                applySavedWorldConfig()
                Status.Text = "● CONFIG LOADED"
                buildPage("Settings")
            end
        end, Color3.fromRGB(70, 110, 90))

        actionButton("Unload interface", "UNLOAD", function()
            Unloaded = true
            setFPSBoost(false)
            if Config.FullBright then setFullBright(false) end
            if HitboxRemote then
                HitboxRemote:FireServer("Configure", {Enabled = false})
            end
            clearAllHitboxVisuals()
            for _, c in ipairs(Connections) do
                c:Disconnect()
            end
            Gui:Destroy()
            fullBrightSnapshot = nil
        end, Color3.fromRGB(140, 55, 65))
    end
end

-- Navigation
for i, tab in ipairs({"Rage", "Legit", "Visuals", "World", "Settings"}) do
    local button = create("TextButton", {
        Position = UDim2.fromOffset(10, 12 + (i - 1) * 40),
        Size = UDim2.new(1, -20, 0, 34),
        BackgroundColor3 = i == 1
            and Color3.fromRGB(95, 60, 125)
            or Color3.fromRGB(30, 28, 36),
        Text = tab,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(220, 210, 230),
        AutoButtonColor = false
    }, Sidebar)
    corner(button, 5)

    connect(button.MouseButton1Click, function()
        for _, child in ipairs(Sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                tween(child, {
                    BackgroundColor3 = Color3.fromRGB(30, 28, 36)
                })
            end
        end

        tween(button, {
            BackgroundColor3 = Color3.fromRGB(95, 60, 125)
        })

        buildPage(tab)
    end)
end

buildPage("Rage")

-- Draggable window
do
    local dragging = false
    local dragStart
    local startPosition

    connect(Top.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = Main.Position
        end
    end)

    connect(UIS.InputChanged, function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function inputMatches(input, binding)
    if typeof(binding) ~= "EnumItem" then return false end

    if binding.EnumType == Enum.KeyCode then
        return input.KeyCode == binding
    end

    if binding.EnumType == Enum.UserInputType then
        return input.UserInputType == binding
    end

    return false
end

connect(UIS.InputBegan, function(input, processed)
    if Unloaded then return end

    if WaitingFor then
        local keyName = WaitingFor

        if input.UserInputType == Enum.UserInputType.Keyboard then
            Config[keyName] = input.KeyCode
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            Config[keyName] = Enum.UserInputType.MouseButton2
        elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
            Config[keyName] = Enum.UserInputType.MouseButton3
        end

        WaitingFor = nil
        buildPage("Settings")
        return
    end

    if inputMatches(input, Config.MenuKey) then
        Main.Visible = not Main.Visible
        return
    end

    if Config.AimEnabled and not UIS:GetFocusedTextBox()
        and inputMatches(input, Config.AimKey) then
        Config.AimActive = true
    end
end)

connect(UIS.InputEnded, function(input)
    if inputMatches(input, Config.AimKey) then
        Config.AimActive = false
        Target = nil
    end
end)

local function findTarget(camera)
    -- In first person Roblox keeps the aiming ray at the viewport centre.
    -- Using ViewportSize/2 therefore works both in first and third person.
    local center = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
    local closestPart = nil
    local bestScreenDistance = Config.FOV
    local myCharacter = LP.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local part = character and character:FindFirstChild(Config.TargetPart)
            local targetRoot = character and character:FindFirstChild("HumanoidRootPart")

            local validTeam = not Config.TeamCheck
                or LP.Team == nil
                or player.Team ~= LP.Team

            local alive = humanoid ~= nil and (Config.AliveCheck == false or humanoid.Health > 0)
            local withinDistance = true
            if myRoot and targetRoot then
                withinDistance = (myRoot.Position - targetRoot.Position).Magnitude
                    <= (Config.AimMaxDistance or 1500)
            end

            if alive and validTeam and withinDistance and part and part:IsA("BasePart") then
                local viewportPoint, onScreen = camera:WorldToViewportPoint(part.Position)
                if onScreen and viewportPoint.Z > 0 then
                    local screenDistance = (
                        Vector2.new(viewportPoint.X, viewportPoint.Y) - center
                    ).Magnitude

                    if screenDistance <= bestScreenDistance then
                        bestScreenDistance = screenDistance
                        closestPart = part
                    end
                end
            end
        end
    end

    return closestPart
end

-- Main update loop
local elapsed = 0
local frames = 0

connect(RunService.RenderStepped, function(dt)
    if Unloaded then return end

    local camera = workspace.CurrentCamera
    if not camera then return end

    -- FPS and frame time
    elapsed += dt
    frames += 1

    if elapsed >= 0.5 then
        local fps = math.floor(frames / elapsed)
        local ms = math.floor((elapsed / frames) * 1000)
        FPSLabel.Text = "FPS: " .. fps .. " | MS: " .. ms
        elapsed = 0
        frames = 0
    end

    -- FOV circle is independent of smoothing
    FOVCircle.Position = UDim2.fromOffset(
        camera.ViewportSize.X / 2,
        camera.ViewportSize.Y / 2
    )
    FOVCircle.Size = UDim2.fromOffset(
        Config.FOV * 2,
        Config.FOV * 2
    )
    FOVCircle.Visible = Config.AimEnabled
        and Config.ShowFOV ~= false
        and Main.Visible

    -- ESP
    for player, data in pairs(ESPObjects) do
        updateESP(player, data, camera, dt)
    end

    -- Hitbox display
    updateHitboxVisuals()

    -- Spin
    applySpin(dt)

end)

-- Run after Roblox's default camera controller. This avoids the default
-- first-person camera update immediately overwriting the aim rotation.
RunService:BindToRenderStep(
    "SKATTEVERKET_AimCamera",
    Enum.RenderPriority.Camera.Value + 1,
    function(dt)
        if Unloaded or not Config.AimActive or not Config.AimEnabled then
            Target = nil
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

        if not Target or not Target.Parent then
            Target = findTarget(camera)
        end

        if Target and Target:IsA("BasePart") then
            local desired = CFrame.lookAt(camera.CFrame.Position, Target.Position)
            local alpha = 1 - math.exp(-math.max(Config.Smoothness, 1) * dt)
            camera.CFrame = camera.CFrame:Lerp(desired, alpha)
        else
            Target = nil
        end
    end
)

script.Destroying:Connect(function()
    Unloaded = true
    setFPSBoost(false)
    if Config.FullBright then setFullBright(false) end
    if HitboxRemote then
        HitboxRemote:FireServer("Configure", {Enabled = false})
    end
    pcall(function()
        RunService:UnbindFromRenderStep("SKATTEVERKET_AimCamera")
    end)
    clearAllHitboxVisuals()
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
end)

print("[SKATTEVERKET V4] Loaded. Real hitbox expansion requires the SKATTEVERKET server script in ServerScriptService.")
