-- Pulsar X Loader -- Sem Key System
if not game:IsLoaded() then game.Loaded:Wait() end

local cloneref = cloneref or function(a) return a end
local function getService(s) return cloneref(game:GetService(s)) end

local CoreGui      = getService("CoreGui")
local TweenService = getService("TweenService")
local HttpService  = getService("HttpService")

-- Cores da UI
local Theme = {
    Card           = Color3.fromRGB(20, 25, 40),
    Accent         = Color3.fromRGB(0, 255, 170),
    Text           = Color3.fromRGB(255, 255, 255),
    TextDark       = Color3.fromRGB(150, 160, 180),
    NotificationBG = Color3.fromRGB(25, 30, 45),
    NotifySuccess  = Color3.fromRGB(0, 255, 170),
    NotifyError    = Color3.fromRGB(255, 70, 70),
}

-- Destrói instância anterior se existir
pcall(function()
    if getgenv().PulsarLoader then
        getgenv().PulsarLoader:Destroy()
    end
end)

-- ScreenGui principal
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PulsarLoader"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
getgenv().PulsarLoader = ScreenGui

if gethui then
    ScreenGui.Parent = gethui()
else
    ScreenGui.Parent = CoreGui
end

-- ========================
-- SISTEMA DE NOTIFICAÇÕES
-- ========================
local NotifContainer = Instance.new("Frame")
NotifContainer.Size = UDim2.new(0, 300, 1, 0)
NotifContainer.Position = UDim2.new(1, -20, 1, -20)
NotifContainer.AnchorPoint = Vector2.new(1, 1)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = ScreenGui

local activeNotifs = {}

local function repositionNotifs()
    for i, notif in ipairs(activeNotifs) do
        local offset = (#activeNotifs - i) * 70
        TweenService:Create(
            notif.Frame,
            TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Position = UDim2.new(0, 0, 1, -offset - 60) }
        ):Play()
    end
end

local function sendNotification(title, message, notifType, duration)
    if #activeNotifs >= 3 then
        local old = table.remove(activeNotifs, 1)
        if old and old.Frame then old.Frame:Destroy() end
    end

    local color = Theme.NotifySuccess
    if notifType == "Error" then color = Theme.NotifyError end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 60)
    frame.Position = UDim2.new(0, 350, 1, 0)
    frame.BackgroundColor3 = Theme.NotificationBG
    frame.BorderSizePixel = 0
    frame.Parent = NotifContainer

    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = color
    stroke.Thickness = 1
    stroke.Transparency = 0.5

    local titleLabel = Instance.new("TextLabel", frame)
    titleLabel.Size = UDim2.new(1, -20, 0, 20)
    titleLabel.Position = UDim2.new(0, 10, 0, 8)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = color
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left

    local msgLabel = Instance.new("TextLabel", frame)
    msgLabel.Size = UDim2.new(1, -20, 0, 20)
    msgLabel.Position = UDim2.new(0, 10, 0, 28)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = message
    msgLabel.TextColor3 = Theme.Text
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.TextSize = 12
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left

    local entry = { Frame = frame }
    table.insert(activeNotifs, entry)
    repositionNotifs()

    task.spawn(function()
        task.wait(duration or 4)
        if frame and frame.Parent then
            for i, n in ipairs(activeNotifs) do
                if n.Frame == frame then
                    table.remove(activeNotifs, i)
                    break
                end
            end
            TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 80, frame.Position.Y.Scale, frame.Position.Y.Offset)
            }):Play()
            task.wait(0.3)
            frame:Destroy()
            repositionNotifs()
        end
    end)
end

-- ========================
-- TELA DE LOADING
-- ========================
local LoadingCard = Instance.new("Frame")
LoadingCard.Size = UDim2.new(0, 320, 0, 180)
LoadingCard.Position = UDim2.new(0.5, 0, 0.5, 0)
LoadingCard.AnchorPoint = Vector2.new(0.5, 0.5)
LoadingCard.BackgroundColor3 = Theme.Card
LoadingCard.BorderSizePixel = 0
LoadingCard.Parent = ScreenGui

Instance.new("UICorner", LoadingCard).CornerRadius = UDim.new(0, 16)

-- Logo / Título
local logoLabel = Instance.new("TextLabel", LoadingCard)
logoLabel.Size = UDim2.new(1, 0, 0, 35)
logoLabel.Position = UDim2.new(0, 0, 0.18, 0)
logoLabel.BackgroundTransparency = 1
logoLabel.Text = "PULSAR X"
logoLabel.TextColor3 = Theme.Text
logoLabel.Font = Enum.Font.GothamBlack
logoLabel.TextSize = 28

-- Subtítulo
local subLabel = Instance.new("TextLabel", LoadingCard)
subLabel.Size = UDim2.new(1, 0, 0, 20)
subLabel.Position = UDim2.new(0, 0, 0.48, 0)
subLabel.BackgroundTransparency = 1
subLabel.Text = "Carregando script..."
subLabel.TextColor3 = Theme.TextDark
subLabel.Font = Enum.Font.GothamMedium
subLabel.TextSize = 14

-- Barra de progresso (fundo)
local barBG = Instance.new("Frame", LoadingCard)
barBG.Size = UDim2.new(0.65, 0, 0, 6)
barBG.Position = UDim2.new(0.5, 0, 0.72, 0)
barBG.AnchorPoint = Vector2.new(0.5, 0.5)
barBG.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
barBG.BorderSizePixel = 0
Instance.new("UICorner", barBG).CornerRadius = UDim.new(1, 0)

-- Barra de progresso (preenchimento)
local barFill = Instance.new("Frame", barBG)
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Theme.Accent
barFill.BorderSizePixel = 0
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

-- Status
local statusLabel = Instance.new("TextLabel", LoadingCard)
statusLabel.Size = UDim2.new(1, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 0, 0.85, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Iniciando..."
statusLabel.TextColor3 = Theme.Accent
statusLabel.Font = Enum.Font.GothamMedium
statusLabel.TextSize = 12

-- ========================
-- FUNÇÃO DE CARREGAMENTO
-- ========================
local function loadScript()
    -- Animação da barra
    TweenService:Create(
        barFill,
        TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.new(1, 0, 1, 0) }
    ):Play()

    task.wait(0.5)
    statusLabel.Text = "Conectando ao servidor..."
    task.wait(0.8)
    statusLabel.Text = "Carregando módulos..."
    task.wait(0.7)
    statusLabel.Text = "Pronto!"

    -- =====================================================
    -- COLOQUE O SEU SCRIPT AQUI (substitua o loadstring)
    -- =====================================================
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://SEU_SCRIPT_AQUI.lua"))()
    end)

    if success then
        sendNotification("Sucesso", "Script carregado com sucesso!", "Success", 4)
        task.wait(1)
        ScreenGui:Destroy()
    else
        statusLabel.Text = "Erro ao carregar!"
        statusLabel.TextColor3 = Theme.NotifyError
        sendNotification("Erro", "Falha ao carregar o script.", "Error", 5)
        task.wait(3)
        ScreenGui:Destroy()
    end
end

task.spawn(loadScript)
