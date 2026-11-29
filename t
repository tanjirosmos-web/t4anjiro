-- [[ COMPLETE PEAKY BLINDER KEY SYSTEM + WHITE/BLACK GLASS TANJIRO HUB FOR DELTA ]]
-- Key: "PEAKY BLINDER TEST" | Theme: White + Black Glass + Night Ocean BG | Slide Right --> Open / Slide Left <-- Close

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local VirtualUser = nil
pcall(function() VirtualUser = game:GetService("VirtualUser") end)

local PRIMARY_LOGO_ID = "80714113600942"
local FALLBACK_LOGO_ID = "80714113600942"

local BACKGROUND_IMAGE_ID = "109260404850542"

local function NormalizeAssetId(rawId)
	local s = tostring(rawId or "")
	if s:find("rbxassetid://", 1, true) or s:find("rbxthumb://", 1, true) then
		return s
	end
	local digits = s:match("%d+")
	return digits and ("rbxassetid://" .. digits) or ""
end

local function ApplyLogoImage(parent, size, position, zIndex)
	local img = Instance.new("ImageLabel")
	img.Name = "TanjiroCrestLogo"
	img.Size = size or UDim2.new(0, 42, 0, 42)
	img.Position = position or UDim2.new(0, 10, 0.5, -21)
	img.BackgroundTransparency = 1
	img.Image = NormalizeAssetId(PRIMARY_LOGO_ID)
	img.ImageColor3 = Color3.fromRGB(255, 255, 255)
	img.ImageTransparency = 0
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = zIndex or 25
	img.Parent = parent
	Instance.new("UICorner", img).CornerRadius = UDim.new(0, 8)

	task.delay(2.5, function()
		if img and img.Parent and (img.IsLoaded == false or img.ImageContent.Uri == "") then
			local fb = NormalizeAssetId(FALLBACK_LOGO_ID)
			if fb ~= "" and img.Image ~= fb then
				img.Image = fb
			end
		end
	end)

	return img
end

local function ApplyPanelBackground(parentFrame, rawAssetId, cornerRadius, baseZ, imageTransparency, tintTransparency)
	local assetStr = NormalizeAssetId(rawAssetId)
	if assetStr == "" then return nil end

	local existing = parentFrame:FindFirstChild("PanelArtworkBG")
	if existing then existing:Destroy() end

	local bgZ = baseZ or ((parentFrame.ZIndex or 10) + 1)

	local bg = Instance.new("ImageLabel")
	bg.Name = "PanelArtworkBG"
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.Position = UDim2.new(0, 0, 0, 0)
	bg.BackgroundTransparency = 1
	bg.Image = assetStr
	bg.ImageColor3 = Color3.fromRGB(255, 255, 255)
	bg.ImageTransparency = imageTransparency or 0.14
	bg.ScaleType = Enum.ScaleType.Crop
	bg.BorderSizePixel = 0
	bg.ZIndex = bgZ
	bg.Parent = parentFrame
	Instance.new("UICorner", bg).CornerRadius = cornerRadius or UDim.new(0, 14)

	local tint = Instance.new("Frame")
	tint.Name = "BGDarkTint"
	tint.Size = UDim2.new(1, 0, 1, 0)
	tint.Position = UDim2.new(0, 0, 0, 0)
	tint.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
	tint.BackgroundTransparency = tintTransparency or 0.42
	tint.BorderSizePixel = 0
	tint.ZIndex = bgZ + 1
	tint.Parent = bg
	Instance.new("UICorner", tint).CornerRadius = cornerRadius or UDim.new(0, 14)

	return bg
end

local function GetSafeGuiParent()
	if gethui then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local okCore = pcall(function() return CoreGui.Name end)
	if okCore then
		return CoreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = GetSafeGuiParent()

pcall(function()
	for _, guiName in ipairs({"PeakyBlinderKeyGui", "TanjiroPanelGui", "TanjiroFPSGui"}) do
		local existing = GuiParent:FindFirstChild(guiName)
		if existing then existing:Destroy() end
	end
	local oldBlur = Lighting:FindFirstChild("PeakyBlinderGlassBlur")
	if oldBlur then oldBlur:Destroy() end
end)

local REQUIRED_KEY = "PEAKY BLINDER TEST"
local KEY_SAVE_FILE = "peaky_blinder_saved_key.txt"

local function ReadSavedKey()
	if isfile and readfile then
		local okExists, exists = pcall(function() return isfile(KEY_SAVE_FILE) end)
		if okExists and exists then
			local okRead, content = pcall(function() return readfile(KEY_SAVE_FILE) end)
			if okRead and type(content) == "string" then
				return (content:match("^%s*(.-)%s*$")) or ""
			end
		end
	end
	return ""
end

local function SaveVerifiedKey(keyVal)
	if writefile then
		pcall(function()
			writefile(KEY_SAVE_FILE, tostring(keyVal or ""))
		end)
	end
end

local function TryGetClipboardText()
	if getclipboard then
		local ok, clip = pcall(getclipboard)
		if ok and type(clip) == "string" then
			local trimmed = clip:match("^%s*(.-)%s*$")
			if trimmed and trimmed ~= "" then
				return trimmed
			end
		end
	end
	return nil
end

local function ApplyGlassSurface(frameObj, baseColor, transparency, borderColor, borderAlpha)
	frameObj.BackgroundColor3 = baseColor or Color3.fromRGB(22, 22, 24)
	frameObj.BackgroundTransparency = transparency or 0.25

	local grad = frameObj:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient", frameObj)
	grad.Rotation = 135
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(215, 217, 222)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 153, 160))
	})
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.5, 0.14),
		NumberSequenceKeypoint.new(1, 0.22)
	})

	local stroke = frameObj:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", frameObj)
	stroke.Color = borderColor or Color3.fromRGB(245, 245, 248)
	stroke.Transparency = borderAlpha or 0.55
	stroke.Thickness = 1.15
	return stroke
end

local function AddClickLightEffect(targetGuiObj)
	targetGuiObj.ClipsDescendants = true
	local flash = Instance.new("Frame")
	flash.Name = "LightPulse"
	flash.Size = UDim2.new(0.35, 0, 1.8, 0)
	flash.Position = UDim2.new(-0.45, 0, -0.4, 0)
	flash.Rotation = 18
	flash.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	flash.BackgroundTransparency = 0.65
	flash.BorderSizePixel = 0
	flash.ZIndex = (targetGuiObj.ZIndex or 10) + 12
	flash.Parent = targetGuiObj

	return function()
		flash.Position = UDim2.new(-0.45, 0, -0.4, 0)
		flash.BackgroundTransparency = 0.55
		local tw = TweenService:Create(
			flash,
			TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = UDim2.new(1.35, 0, -0.4, 0), BackgroundTransparency = 0.92 }
		)
		tw:Play()
	end
end

local function MakeMovableButton(btn, onTap)
	local dragging = false
	local moved = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = btn.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					local wasDrag = moved
					dragging = false
					if not wasDrag and onTap then
						onTap()
					end
				end
			end)
		end
	end)

	btn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			if delta.Magnitude > 5 then
				moved = true
			end
			btn.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local function CreateCrestLogoButton(parent, name, size, position, zIndex)
	local baseZ = zIndex or 20
	local btn = Instance.new("TextButton")
	btn.Name = name or "CrestLogoButton"
	btn.Size = size or UDim2.new(0, 50, 0, 50)
	btn.Position = position or UDim2.new(0, 10, 0, 10)
	btn.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
	btn.BackgroundTransparency = 0.12
	btn.Text = ""
	btn.Active = true
	btn.BorderSizePixel = 0
	btn.ZIndex = baseZ
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 11)

	local stroke = Instance.new("UIStroke", btn)
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.35
	stroke.Thickness = 1.25

	ApplyLogoImage(
		btn,
		UDim2.new(1, -4, 1, -4),
		UDim2.new(0, 2, 0, 2),
		baseZ + 2
	)

	local pulse = AddClickLightEffect(btn)
	return btn, pulse
end

-- ==================== PEAKY BLINDER KEY SYSTEM GUI ====================
local KeyGui = Instance.new("ScreenGui")
KeyGui.Name = "PeakyBlinderKeyGui"
KeyGui.ResetOnSpawn = false
KeyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
KeyGui.IgnoreGuiInset = true
KeyGui.Parent = GuiParent

local KeyCard = Instance.new("Frame")
KeyCard.Name = "KeySystemCard"
KeyCard.Size = UDim2.new(0, 490, 0, 232)
KeyCard.Position = UDim2.new(0.5, -245, 0.5, -116)
KeyCard.BorderSizePixel = 0
KeyCard.Active = true
KeyCard.ZIndex = 20
KeyCard.Parent = KeyGui
Instance.new("UICorner", KeyCard).CornerRadius = UDim.new(0, 14)
ApplyGlassSurface(KeyCard, Color3.fromRGB(24, 24, 27), 0.16, Color3.fromRGB(255, 255, 255), 0.45)
ApplyPanelBackground(KeyCard, BACKGROUND_IMAGE_ID, UDim.new(0, 14), 21, 0.18, 0.45)

local function RefreshKeyCardSize()
	local vp = Camera.ViewportSize
	if vp.X > 0 and vp.Y > 0 then
		local w = math.clamp(vp.X - 28, 300, 510)
		local h = math.clamp(vp.Y - 28, 198, 238)
		KeyCard.Size = UDim2.new(0, w, 0, h)
		KeyCard.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
	end
end
RefreshKeyCardSize()

do
	local endPos = KeyCard.Position
	KeyCard.Position = UDim2.new(endPos.X.Scale, endPos.X.Offset - 120, endPos.Y.Scale, endPos.Y.Offset)
	KeyCard.BackgroundTransparency = 0.85
	TweenService:Create(
		KeyCard,
		TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = endPos, BackgroundTransparency = 0.16 }
	):Play()
end

do
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	KeyCard.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = KeyCard.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	KeyCard.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			KeyCard.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local KeyStartBadge, PulseKeyStart = CreateCrestLogoButton(KeyCard, "KeyCrestLogoBtn", UDim2.new(0, 36, 0, 36), UDim2.new(0, 16, 0, 8), 24)

local KeySystemTitle = Instance.new("TextLabel")
KeySystemTitle.Size = UDim2.new(0, 180, 0, 24)
KeySystemTitle.Position = UDim2.new(0, 60, 0, 14)
KeySystemTitle.BackgroundTransparency = 1
KeySystemTitle.Text = "KEY SYSTEM"
KeySystemTitle.TextColor3 = Color3.fromRGB(240, 242, 246)
KeySystemTitle.Font = Enum.Font.GothamBold
KeySystemTitle.TextSize = 13
KeySystemTitle.TextXAlignment = Enum.TextXAlignment.Left
KeySystemTitle.ZIndex = 24
KeySystemTitle.Parent = KeyCard

local KeyCloseBtn = Instance.new("TextButton")
KeyCloseBtn.Size = UDim2.new(0, 44, 0, 36)
KeyCloseBtn.Position = UDim2.new(1, -48, 0, 4)
KeyCloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
KeyCloseBtn.BackgroundTransparency = 0.85
KeyCloseBtn.Text = "X"
KeyCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyCloseBtn.Font = Enum.Font.GothamBold
KeyCloseBtn.TextSize = 15
KeyCloseBtn.ZIndex = 25
KeyCloseBtn.Parent = KeyCard
Instance.new("UICorner", KeyCloseBtn).CornerRadius = UDim.new(0, 10)

local WelcomeLine1 = Instance.new("TextLabel")
WelcomeLine1.Size = UDim2.new(1, -32, 0, 28)
WelcomeLine1.Position = UDim2.new(0, 16, 0, 46)
WelcomeLine1.BackgroundTransparency = 1
WelcomeLine1.Text = "Welcome to The,"
WelcomeLine1.TextColor3 = Color3.fromRGB(255, 255, 255)
WelcomeLine1.Font = Enum.Font.GothamBold
WelcomeLine1.TextSize = 23
WelcomeLine1.TextXAlignment = Enum.TextXAlignment.Left
WelcomeLine1.ZIndex = 24
WelcomeLine1.Parent = KeyCard

local WelcomeLine2 = Instance.new("TextLabel")
WelcomeLine2.Size = UDim2.new(1, -32, 0, 30)
WelcomeLine2.Position = UDim2.new(0, 16, 0, 72)
WelcomeLine2.BackgroundTransparency = 1
WelcomeLine2.Text = "PEAKY BLINDER"
WelcomeLine2.TextColor3 = Color3.fromRGB(215, 218, 224)
WelcomeLine2.Font = Enum.Font.GothamBold
WelcomeLine2.TextSize = 25
WelcomeLine2.TextXAlignment = Enum.TextXAlignment.Left
WelcomeLine2.ZIndex = 24
WelcomeLine2.Parent = KeyCard

local PasteBtn = Instance.new("TextButton")
PasteBtn.Name = "PasteKeyButton"
PasteBtn.Size = UDim2.new(0, 82, 0, 46)
PasteBtn.Position = UDim2.new(0, 16, 0, 110)
PasteBtn.Text = "Paste"
PasteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PasteBtn.Font = Enum.Font.GothamBold
PasteBtn.TextSize = 14
PasteBtn.ZIndex = 24
PasteBtn.Parent = KeyCard
Instance.new("UICorner", PasteBtn).CornerRadius = UDim.new(0, 9)
ApplyGlassSurface(PasteBtn, Color3.fromRGB(255, 255, 255), 0.78, Color3.fromRGB(255, 255, 255), 0.45)
local PulsePaste = AddClickLightEffect(PasteBtn)

local KeyInputBox = Instance.new("TextBox")
KeyInputBox.Name = "KeyInputBox"
KeyInputBox.Size = UDim2.new(1, -122, 0, 46)
KeyInputBox.Position = UDim2.new(0, 106, 0, 110)
KeyInputBox.Text = ReadSavedKey()
KeyInputBox.PlaceholderText = "Enter your key here..."
KeyInputBox.PlaceholderColor3 = Color3.fromRGB(190, 194, 200)
KeyInputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInputBox.Font = Enum.Font.GothamMedium
KeyInputBox.TextSize = 14
KeyInputBox.ClearTextOnFocus = false
KeyInputBox.TextXAlignment = Enum.TextXAlignment.Left
KeyInputBox.ZIndex = 24
KeyInputBox.Parent = KeyCard
Instance.new("UICorner", KeyInputBox).CornerRadius = UDim.new(0, 9)
ApplyGlassSurface(KeyInputBox, Color3.fromRGB(16, 16, 18), 0.35, Color3.fromRGB(255, 255, 255), 0.45)

local InputPad = Instance.new("UIPadding", KeyInputBox)
InputPad.PaddingLeft = UDim.new(0, 12)
InputPad.PaddingRight = UDim.new(0, 12)

local SubmitKeyBtn = Instance.new("TextButton")
SubmitKeyBtn.Name = "SubmitKeyButton"
SubmitKeyBtn.Size = UDim2.new(1, -32, 0, 48)
SubmitKeyBtn.Position = UDim2.new(0, 16, 1, -60)
SubmitKeyBtn.Text = "Submit Key  >"
SubmitKeyBtn.TextColor3 = Color3.fromRGB(15, 15, 17)
SubmitKeyBtn.Font = Enum.Font.GothamBold
SubmitKeyBtn.TextSize = 15
SubmitKeyBtn.ZIndex = 24
SubmitKeyBtn.Parent = KeyCard
Instance.new("UICorner", SubmitKeyBtn).CornerRadius = UDim.new(0, 10)
ApplyGlassSurface(SubmitKeyBtn, Color3.fromRGB(255, 255, 255), 0.12, Color3.fromRGB(255, 255, 255), 0.35)
local PulseSubmit = AddClickLightEffect(SubmitKeyBtn)

-- ==================== TANJIRO HUB (WHITE + BLACK GLASS + BG, SLIDE --> OPEN / <-- CLOSE) ====================
local HubLoaded = false

local function LaunchTanjiroHub()
	if HubLoaded then return end
	HubLoaded = true

	local keyExitTw = TweenService:Create(
		KeyCard,
		TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		{
			Position = UDim2.new(KeyCard.Position.X.Scale, KeyCard.Position.X.Offset - 130, KeyCard.Position.Y.Scale, KeyCard.Position.Y.Offset),
			BackgroundTransparency = 0.9
		}
	)
	keyExitTw:Play()
	keyExitTw.Completed:Wait()
	if KeyGui then KeyGui:Destroy() end

	local ESP_Player = false
	local ZenithRedESP = false
	local HitboxEnabled = false
	local HitboxSize = 20
	local NormalSpeed = 16
	local NormalJump = 50
	local AimbotEnabled = false
	local FullbrightEnabled = false
	local ShowFPSToggle = false
	local NoclipEnabled = false
	local AntiServerShieldEnabled = false

	local AutoEquipRod = false
	local AutoCastFish = false
	local AutoClickReel = false
	local ClickAllOnSellName = false
	local SellNameClickDelay = 0.14
	local BuyRodDurabilityThreshold = 0
	local AutoBuyRodWalkEnabled = true
	local AutoRodSlot1Enabled = true
	local MarketStandDelaySeconds = 20
	local SellScrollDurationSeconds = 3.5
	local MarketCloseDelaySeconds = 20
	local AutoCloseMarketEnabled = true
	local MaxInventorySlots = 20
	local AutoReturnToFish = true
	local AutoSellWalkEnabled = false
	local IsBusyWalking = false

	local MarketWalkPosition = nil
	local FisherShopPosition = nil
	local FishSpotPosition = nil

	local SelectedConfigName = "default"
	local MemoryConfigStore = {}
	local RegisteredToggles = {}
	local RegisteredSliders = {}
	local RegisteredInputs = {}

	local PanelGui = Instance.new("ScreenGui")
	PanelGui.Name = "TanjiroPanelGui"
	PanelGui.ResetOnSpawn = false
	PanelGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	PanelGui.IgnoreGuiInset = true
	PanelGui.Parent = GuiParent

	local NotifyHolder = Instance.new("Frame")
	NotifyHolder.Name = "TanjiroNotifyHolder"
	NotifyHolder.Size = UDim2.new(0, 260, 1, -20)
	NotifyHolder.Position = UDim2.new(1, -272, 0, 10)
	NotifyHolder.BackgroundTransparency = 1
	NotifyHolder.ZIndex = 50
	NotifyHolder.Parent = PanelGui

	local NotifyLayout = Instance.new("UIListLayout")
	NotifyLayout.Padding = UDim.new(0, 6)
	NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	NotifyLayout.Parent = NotifyHolder

	local TanjiroUI = {}

	function TanjiroUI:Notify(opts)
		local title = (opts and opts.Title) or "TANJIRO"
		local content = (opts and opts.Content) or ""
		local duration = (opts and opts.Duration) or 3

		local card = Instance.new("Frame")
		card.Size = UDim2.new(0, 250, 0, 56)
		card.BorderSizePixel = 0
		card.ZIndex = 55
		card.Parent = NotifyHolder
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
		ApplyGlassSurface(card, Color3.fromRGB(22, 22, 25), 0.18, Color3.fromRGB(255, 255, 255), 0.45)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -16, 0, 18)
		tLbl.Position = UDim2.new(0, 8, 0, 6)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = tostring(title)
		tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		tLbl.Font = Enum.Font.GothamBold
		tLbl.TextSize = 12
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.ZIndex = 56
		tLbl.Parent = card

		local cLbl = Instance.new("TextLabel")
		cLbl.Size = UDim2.new(1, -16, 0, 26)
		cLbl.Position = UDim2.new(0, 8, 0, 24)
		cLbl.BackgroundTransparency = 1
		cLbl.Text = tostring(content)
		cLbl.TextColor3 = Color3.fromRGB(215, 218, 224)
		cLbl.Font = Enum.Font.Gotham
		cLbl.TextSize = 10
		cLbl.TextWrapped = true
		cLbl.TextXAlignment = Enum.TextXAlignment.Left
		cLbl.TextYAlignment = Enum.TextYAlignment.Top
		cLbl.ZIndex = 56
		cLbl.Parent = card

		task.delay(duration, function()
			pcall(function() card:Destroy() end)
		end)
	end

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainPanel"
	MainFrame.Size = UDim2.new(0, 580, 0, 350)
	MainFrame.Position = UDim2.new(0.5, -290, 0.5, -175)
	MainFrame.BorderSizePixel = 0
	MainFrame.Active = true
	MainFrame.Visible = true
	MainFrame.ZIndex = 10
	MainFrame.Parent = PanelGui
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)
	ApplyGlassSurface(MainFrame, Color3.fromRGB(20, 20, 23), 0.22, Color3.fromRGB(255, 255, 255), 0.42)
	ApplyPanelBackground(MainFrame, BACKGROUND_IMAGE_ID, UDim.new(0, 14), 11, 0.16, 0.46)

	local function GetTargetPanelBounds()
		local vp = Camera.ViewportSize
		local w = math.clamp(vp.X - 24, 340, 640)
		local h = math.clamp(vp.Y - 24, 255, 390)
		return UDim2.new(0, w, 0, h), UDim2.new(0.5, -w / 2, 0.5, -h / 2)
	end

	local targetSize, targetPos = GetTargetPanelBounds()
	MainFrame.Size = targetSize
	MainFrame.Position = targetPos

	local StartBtn, PulseStart = CreateCrestLogoButton(
		PanelGui,
		"PeakyBlinderCrestBtn",
		UDim2.new(0, 54, 0, 54),
		UDim2.new(0.025, 0, 0.31, 0),
		40
	)
	StartBtn.Visible = false

	local BodyFrame = Instance.new("Frame")
	BodyFrame.Name = "BodyFrame"
	BodyFrame.Size = UDim2.new(1, 0, 1, -57)
	BodyFrame.Position = UDim2.new(0, 0, 0, 57)
	BodyFrame.BackgroundTransparency = 1
	BodyFrame.ZIndex = 14
	BodyFrame.Parent = MainFrame

	local isAnimatingGui = false
	local function AnimateGuiState(isOpen)
		if isAnimatingGui then return end
		isAnimatingGui = true

		local curSize, curCenterPos = GetTargetPanelBounds()
		local slideDistance = 150

		if isOpen then
			StartBtn.Visible = false
			MainFrame.Size = curSize
			MainFrame.Position = UDim2.new(
				curCenterPos.X.Scale,
				curCenterPos.X.Offset - slideDistance,
				curCenterPos.Y.Scale,
				curCenterPos.Y.Offset
			)
			MainFrame.BackgroundTransparency = 0.85
			MainFrame.Visible = true
			BodyFrame.Visible = true

			local tw = TweenService:Create(
				MainFrame,
				TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Position = curCenterPos, BackgroundTransparency = 0.22 }
			)
			tw:Play()
			tw.Completed:Connect(function()
				isAnimatingGui = false
			end)
		else
			local closeTargetPos = UDim2.new(
				MainFrame.Position.X.Scale,
				MainFrame.Position.X.Offset - slideDistance,
				MainFrame.Position.Y.Scale,
				MainFrame.Position.Y.Offset
			)
			local tw = TweenService:Create(
				MainFrame,
				TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
				{ Position = closeTargetPos, BackgroundTransparency = 0.88 }
			)
			tw:Play()
			tw.Completed:Connect(function()
				MainFrame.Visible = false
				MainFrame.Position = curCenterPos
				StartBtn.Visible = true
				isAnimatingGui = false
			end)
		end
	end

	MakeMovableButton(StartBtn, function()
		PulseStart()
		AnimateGuiState(true)
	end)

	MainFrame.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset - 150, targetPos.Y.Scale, targetPos.Y.Offset)
	MainFrame.BackgroundTransparency = 0.85
	TweenService:Create(
		MainFrame,
		TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = targetPos, BackgroundTransparency = 0.22 }
	):Play()

	local HeaderBar = Instance.new("Frame")
	HeaderBar.Name = "HeaderBar"
	HeaderBar.Size = UDim2.new(1, 0, 0, 56)
	HeaderBar.BorderSizePixel = 0
	HeaderBar.ZIndex = 15
	HeaderBar.Parent = MainFrame
	Instance.new("UICorner", HeaderBar).CornerRadius = UDim.new(0, 14)
	ApplyGlassSurface(HeaderBar, Color3.fromRGB(16, 16, 19), 0.24, Color3.fromRGB(255, 255, 255), 0.55)
	local PulseHeader = AddClickLightEffect(HeaderBar)

	local HeaderDivider = Instance.new("Frame")
	HeaderDivider.Size = UDim2.new(1, 0, 0, 1)
	HeaderDivider.Position = UDim2.new(0, 0, 1, 0)
	HeaderDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	HeaderDivider.BackgroundTransparency = 0.72
	HeaderDivider.BorderSizePixel = 0
	HeaderDivider.ZIndex = 16
	HeaderDivider.Parent = HeaderBar

	ApplyLogoImage(
		HeaderBar,
		UDim2.new(0, 42, 0, 42),
		UDim2.new(0, 10, 0.5, -21),
		21
	)

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(0, 96, 0, 20)
	TitleLabel.Position = UDim2.new(0, 60, 0, 8)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = "TANJIRO"
	TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextSize = 15
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.ZIndex = 17
	TitleLabel.Parent = HeaderBar

	local VersionBadge = Instance.new("Frame")
	VersionBadge.Size = UDim2.new(0, 136, 0, 18)
	VersionBadge.Position = UDim2.new(0, 132, 0, 9)
	VersionBadge.BorderSizePixel = 0
	VersionBadge.ZIndex = 17
	VersionBadge.Parent = HeaderBar
	Instance.new("UICorner", VersionBadge).CornerRadius = UDim.new(0, 5)
	ApplyGlassSurface(VersionBadge, Color3.fromRGB(255, 255, 255), 0.78, Color3.fromRGB(255, 255, 255), 0.45)

	local VersionText = Instance.new("TextLabel")
	VersionText.Size = UDim2.new(1, 0, 1, 0)
	VersionText.BackgroundTransparency = 1
	VersionText.Text = "PEAKY BLINDER 1.25.7"
	VersionText.TextColor3 = Color3.fromRGB(255, 255, 255)
	VersionText.Font = Enum.Font.GothamBold
	VersionText.TextSize = 9
	VersionText.ZIndex = 18
	VersionText.Parent = VersionBadge

	local SubTitleLabel = Instance.new("TextLabel")
	SubTitleLabel.Size = UDim2.new(0, 230, 0, 15)
	SubTitleLabel.Position = UDim2.new(0, 60, 0, 29)
	SubTitleLabel.BackgroundTransparency = 1
	SubTitleLabel.Text = "made by tanjiro  •  White & Black Glass"
	SubTitleLabel.TextColor3 = Color3.fromRGB(210, 213, 219)
	SubTitleLabel.Font = Enum.Font.GothamMedium
	SubTitleLabel.TextSize = 10
	SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	SubTitleLabel.ZIndex = 17
	SubTitleLabel.Parent = HeaderBar

	local MinimizeBtn = Instance.new("TextButton")
	MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
	MinimizeBtn.Position = UDim2.new(1, -72, 0.5, -14)
	MinimizeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	MinimizeBtn.BackgroundTransparency = 0.85
	MinimizeBtn.Text = "—"
	MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	MinimizeBtn.Font = Enum.Font.GothamBold
	MinimizeBtn.TextSize = 13
	MinimizeBtn.ZIndex = 17
	MinimizeBtn.Parent = HeaderBar
	Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 7)

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 28, 0, 28)
	CloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
	CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	CloseBtn.BackgroundTransparency = 0.15
	CloseBtn.Text = "<--"
	CloseBtn.TextColor3 = Color3.fromRGB(15, 15, 17)
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 11
	CloseBtn.ZIndex = 17
	CloseBtn.Parent = HeaderBar
	Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

	do
		local dragging = false
		local dragInput = nil
		local dragStart = nil
		local startPos = nil

		HeaderBar.InputBegan:Connect(function(input)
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

		HeaderBar.InputChanged:Connect(function(input)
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

	MinimizeBtn.MouseButton1Click:Connect(function()
		PulseHeader()
		local willHide = BodyFrame.Visible
		BodyFrame.Visible = not willHide
		local w = MainFrame.Size.X.Offset
		MainFrame.Size = willHide
			and UDim2.new(0, w, 0, 57)
			or UDim2.new(0, w, 0, math.clamp(Camera.ViewportSize.Y - 24, 255, 390))
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		PulseHeader()
		AnimateGuiState(false)
	end)

	local SidebarScroll = Instance.new("ScrollingFrame")
	SidebarScroll.Name = "SidebarScroll"
	SidebarScroll.Size = UDim2.new(0, 148, 1, 0)
	SidebarScroll.Position = UDim2.new(0, 0, 0, 0)
	SidebarScroll.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
	SidebarScroll.BackgroundTransparency = 0.42
	SidebarScroll.BorderSizePixel = 0
	SidebarScroll.ScrollBarThickness = 2
	SidebarScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
	SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	SidebarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	SidebarScroll.ZIndex = 15
	SidebarScroll.Parent = BodyFrame

	local SidebarPad = Instance.new("UIPadding", SidebarScroll)
	SidebarPad.PaddingTop = UDim.new(0, 8)
	SidebarPad.PaddingBottom = UDim.new(0, 8)
	SidebarPad.PaddingLeft = UDim.new(0, 8)
	SidebarPad.PaddingRight = UDim.new(0, 8)

	local SidebarList = Instance.new("UIListLayout", SidebarScroll)
	SidebarList.Padding = UDim.new(0, 4)
	SidebarList.SortOrder = Enum.SortOrder.LayoutOrder

	local SidebarLine = Instance.new("Frame")
	SidebarLine.Size = UDim2.new(0, 1, 1, 0)
	SidebarLine.Position = UDim2.new(0, 148, 0, 0)
	SidebarLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	SidebarLine.BackgroundTransparency = 0.72
	SidebarLine.BorderSizePixel = 0
	SidebarLine.ZIndex = 16
	SidebarLine.Parent = BodyFrame

	local ContentArea = Instance.new("Frame")
	ContentArea.Name = "ContentArea"
	ContentArea.Size = UDim2.new(1, -149, 1, 0)
	ContentArea.Position = UDim2.new(0, 149, 0, 0)
	ContentArea.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
	ContentArea.BackgroundTransparency = 0.55
	ContentArea.BorderSizePixel = 0
	ContentArea.ClipsDescendants = true
	ContentArea.ZIndex = 15
	ContentArea.Parent = BodyFrame
	ApplyPanelBackground(ContentArea, BACKGROUND_IMAGE_ID, UDim.new(0, 0), 16, 0.22, 0.52)

	local TabEntries = {}
	local ActiveTabEntry = nil

	local function SelectTab(entry)
		if ActiveTabEntry == entry then return end
		local prevEntry = ActiveTabEntry
		ActiveTabEntry = entry

		for _, other in ipairs(TabEntries) do
			if other == entry then
				other.Btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				other.Btn.BackgroundTransparency = 0.82
				other.Stroke.Color = Color3.fromRGB(255, 255, 255)
				other.Stroke.Transparency = 0.4
				other.Label.TextColor3 = Color3.fromRGB(255, 255, 255)
				other.Icon.TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				other.Btn.BackgroundColor3 = Color3.fromRGB(20, 20, 23)
				other.Btn.BackgroundTransparency = 0.92
				other.Stroke.Color = Color3.fromRGB(255, 255, 255)
				other.Stroke.Transparency = 0.88
				other.Label.TextColor3 = Color3.fromRGB(185, 188, 194)
				other.Icon.TextColor3 = Color3.fromRGB(185, 188, 194)
			end
		end

		if prevEntry and prevEntry.Page then
			local oldPage = prevEntry.Page
			TweenService:Create(
				oldPage,
				TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.new(0, -60, 0, 0) }
			):Play()
			task.delay(0.16, function()
				if ActiveTabEntry ~= prevEntry then
					oldPage.Visible = false
					oldPage.Position = UDim2.new(0, 0, 0, 0)
				end
			end)
		end

		entry.Page.Position = UDim2.new(0, -70, 0, 0)
		entry.Page.Visible = true
		TweenService:Create(
			entry.Page,
			TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Position = UDim2.new(0, 0, 0, 0) }
		):Play()
	end

	function TanjiroUI:CreateTab(tabName, iconGlyph)
		local tabIndex = #TabEntries + 1

		local tabBtn = Instance.new("TextButton")
		tabBtn.Name = "Tab_" .. tostring(tabIndex)
		tabBtn.Size = UDim2.new(1, 0, 0, 32)
		tabBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 23)
		tabBtn.BackgroundTransparency = 0.92
		tabBtn.BorderSizePixel = 0
		tabBtn.Text = ""
		tabBtn.LayoutOrder = tabIndex
		tabBtn.ZIndex = 18
		tabBtn.Parent = SidebarScroll

		Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 8)
		local tStroke = Instance.new("UIStroke", tabBtn)
		tStroke.Color = Color3.fromRGB(255, 255, 255)
		tStroke.Transparency = 0.88
		tStroke.Thickness = 1

		local pulseTab = AddClickLightEffect(tabBtn)

		local iconLbl = Instance.new("TextLabel")
		iconLbl.Size = UDim2.new(0, 18, 1, 0)
		iconLbl.Position = UDim2.new(0, 7, 0, 0)
		iconLbl.BackgroundTransparency = 1
		iconLbl.Text = iconGlyph or "✦"
		iconLbl.TextColor3 = Color3.fromRGB(185, 188, 194)
		iconLbl.Font = Enum.Font.GothamBold
		iconLbl.TextSize = 11
		iconLbl.ZIndex = 19
		iconLbl.Parent = tabBtn

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -28, 1, 0)
		nameLbl.Position = UDim2.new(0, 26, 0, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = tabName
		nameLbl.TextColor3 = Color3.fromRGB(185, 188, 194)
		nameLbl.Font = Enum.Font.GothamMedium
		nameLbl.TextSize = 11
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.ZIndex = 19
		nameLbl.Parent = tabBtn

		local page = Instance.new("ScrollingFrame")
		page.Name = "Page_" .. tostring(tabIndex)
		page.Size = UDim2.new(1, 0, 1, 0)
		page.Position = UDim2.new(0, 0, 0, 0)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.ZIndex = 18
		page.Parent = ContentArea

		local pagePad = Instance.new("UIPadding", page)
		pagePad.PaddingTop = UDim.new(0, 10)
		pagePad.PaddingBottom = UDim.new(0, 14)
		pagePad.PaddingLeft = UDim.new(0, 12)
		pagePad.PaddingRight = UDim.new(0, 12)

		local pageList = Instance.new("UIListLayout", page)
		pageList.Padding = UDim.new(0, 8)
		pageList.SortOrder = Enum.SortOrder.LayoutOrder

		local entry = {
			Btn = tabBtn,
			Stroke = tStroke,
			Icon = iconLbl,
			Label = nameLbl,
			Page = page,
			Order = 0
		}
		table.insert(TabEntries, entry)

		tabBtn.MouseButton1Click:Connect(function()
			pulseTab()
			SelectTab(entry)
		end)

		if #TabEntries == 1 then
			SelectTab(entry)
		end

		local TabObj = {}

		local function NextOrder()
			entry.Order += 1
			return entry.Order
		end

		function TabObj:CreateSection(sectionTitle)
			local secLbl = Instance.new("TextLabel")
			secLbl.Size = UDim2.new(1, 0, 0, 20)
			secLbl.BackgroundTransparency = 1
			secLbl.Text = "— " .. tostring(sectionTitle or "Section") .. " —"
			secLbl.TextColor3 = Color3.fromRGB(225, 228, 235)
			secLbl.Font = Enum.Font.GothamBold
			secLbl.TextSize = 11
			secLbl.TextXAlignment = Enum.TextXAlignment.Left
			secLbl.LayoutOrder = NextOrder()
			secLbl.ZIndex = 19
			secLbl.Parent = page
			return secLbl
		end

		function TabObj:CreatePlayerProfileCard()
			local card = Instance.new("Frame")
			card.Name = "PlayerInfoCard"
			card.Size = UDim2.new(1, 0, 0, 104)
			card.BorderSizePixel = 0
			card.LayoutOrder = NextOrder()
			card.ZIndex = 19
			card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
			ApplyGlassSurface(card, Color3.fromRGB(24, 24, 28), 0.25, Color3.fromRGB(255, 255, 255), 0.48)

			local avatarRing = Instance.new("Frame")
			avatarRing.Size = UDim2.new(0, 74, 0, 74)
			avatarRing.Position = UDim2.new(0, 12, 0.5, -37)
			avatarRing.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
			avatarRing.BorderSizePixel = 0
			avatarRing.ZIndex = 20
			avatarRing.Parent = card
			Instance.new("UICorner", avatarRing).CornerRadius = UDim.new(1, 0)
			local ringStroke = Instance.new("UIStroke", avatarRing)
			ringStroke.Color = Color3.fromRGB(255, 255, 255)
			ringStroke.Thickness = 1.6

			local avatarImg = Instance.new("ImageLabel")
			avatarImg.Size = UDim2.new(1, -6, 1, -6)
			avatarImg.Position = UDim2.new(0, 3, 0, 3)
			avatarImg.BackgroundTransparency = 1
			avatarImg.Image = ""
			avatarImg.ZIndex = 21
			avatarImg.Parent = avatarRing
			Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)

			pcall(function()
				local thumb = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				if thumb then avatarImg.Image = thumb end
			end)

			local nameLine = Instance.new("TextLabel")
			nameLine.Size = UDim2.new(1, -100, 0, 20)
			nameLine.Position = UDim2.new(0, 96, 0, 10)
			nameLine.BackgroundTransparency = 1
			nameLine.Text = tostring(LocalPlayer.DisplayName) .. " (@" .. tostring(LocalPlayer.Name) .. ")"
			nameLine.TextColor3 = Color3.fromRGB(255, 255, 255)
			nameLine.Font = Enum.Font.GothamBold
			nameLine.TextSize = 13
			nameLine.TextTruncate = Enum.TextTruncate.AtEnd
			nameLine.TextXAlignment = Enum.TextXAlignment.Left
			nameLine.ZIndex = 20
			nameLine.Parent = card

			local uidLine = Instance.new("TextLabel")
			uidLine.Size = UDim2.new(1, -100, 0, 16)
			uidLine.Position = UDim2.new(0, 96, 0, 32)
			uidLine.BackgroundTransparency = 1
			uidLine.Text = "User ID: " .. tostring(LocalPlayer.UserId)
			uidLine.TextColor3 = Color3.fromRGB(215, 218, 224)
			uidLine.Font = Enum.Font.GothamMedium
			uidLine.TextSize = 11
			uidLine.TextXAlignment = Enum.TextXAlignment.Left
			uidLine.ZIndex = 20
			uidLine.Parent = card

			local accAge = tonumber(LocalPlayer.AccountAge) or 0
			local ageLine = Instance.new("TextLabel")
			ageLine.Size = UDim2.new(1, -100, 0, 16)
			ageLine.Position = UDim2.new(0, 96, 0, 50)
			ageLine.BackgroundTransparency = 1
			ageLine.Text = "Account Age: " .. tostring(accAge) .. " Days"
			ageLine.TextColor3 = Color3.fromRGB(215, 218, 224)
			ageLine.Font = Enum.Font.GothamMedium
			ageLine.TextSize = 11
			ageLine.TextXAlignment = Enum.TextXAlignment.Left
			ageLine.ZIndex = 20
			ageLine.Parent = card

			local premLine = Instance.new("TextLabel")
			premLine.Size = UDim2.new(1, -100, 0, 18)
			premLine.Position = UDim2.new(0, 96, 0, 68)
			premLine.BackgroundTransparency = 1
			premLine.Text = "Key Verified: " .. REQUIRED_KEY
			premLine.TextColor3 = Color3.fromRGB(255, 255, 255)
			premLine.Font = Enum.Font.GothamBold
			premLine.TextSize = 11
			premLine.TextTruncate = Enum.TextTruncate.AtEnd
			premLine.TextXAlignment = Enum.TextXAlignment.Left
			premLine.ZIndex = 20
			premLine.Parent = card

			return card
		end

		function TabObj:CreateParagraph(opts)
			local title = (opts and opts.Title) or ""
			local content = (opts and opts.Content) or ""

			local box = Instance.new("Frame")
			box.Size = UDim2.new(1, 0, 0, 78)
			box.AutomaticSize = Enum.AutomaticSize.Y
			box.BorderSizePixel = 0
			box.LayoutOrder = NextOrder()
			box.ZIndex = 19
			box.Parent = page
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 9)
			ApplyGlassSurface(box, Color3.fromRGB(24, 24, 28), 0.25, Color3.fromRGB(255, 255, 255), 0.55)

			local tLbl = Instance.new("TextLabel")
			tLbl.Size = UDim2.new(1, -20, 0, 18)
			tLbl.Position = UDim2.new(0, 10, 0, 8)
			tLbl.BackgroundTransparency = 1
			tLbl.Text = tostring(title)
			tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			tLbl.Font = Enum.Font.GothamBold
			tLbl.TextSize = 12
			tLbl.TextXAlignment = Enum.TextXAlignment.Left
			tLbl.ZIndex = 20
			tLbl.Parent = box

			local cLbl = Instance.new("TextLabel")
			cLbl.Size = UDim2.new(1, -20, 0, 46)
			cLbl.Position = UDim2.new(0, 10, 0, 26)
			cLbl.BackgroundTransparency = 1
			cLbl.Text = tostring(content)
			cLbl.TextColor3 = Color3.fromRGB(210, 213, 219)
			cLbl.Font = Enum.Font.Gotham
			cLbl.TextSize = 11
			cLbl.TextWrapped = true
			cLbl.TextXAlignment = Enum.TextXAlignment.Left
			cLbl.TextYAlignment = Enum.TextYAlignment.Top
			cLbl.ZIndex = 20
			cLbl.Parent = box

			return box
		end

		function TabObj:CreateButton(opts)
			local name = (opts and opts.Name) or "Button"
			local desc = (opts and opts.Desc) or "Tap to trigger action"
			local cb = opts and opts.Callback

			local card = Instance.new("TextButton")
			card.Size = UDim2.new(1, 0, 0, 48)
			card.BorderSizePixel = 0
			card.Text = ""
			card.LayoutOrder = NextOrder()
			card.ZIndex = 19
			card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
			ApplyGlassSurface(card, Color3.fromRGB(24, 24, 28), 0.25, Color3.fromRGB(255, 255, 255), 0.55)
			local pulseBtn = AddClickLightEffect(card)

			local iconBox = Instance.new("Frame")
			iconBox.Size = UDim2.new(0, 26, 0, 26)
			iconBox.Position = UDim2.new(0, 10, 0.5, -13)
			iconBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			iconBox.BackgroundTransparency = 0.14
			iconBox.BorderSizePixel = 0
			iconBox.ZIndex = 20
			iconBox.Parent = card
			Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 7)

			local iconTxt = Instance.new("TextLabel")
			iconTxt.Size = UDim2.new(1, 0, 1, 0)
			iconTxt.BackgroundTransparency = 1
			iconTxt.Text = "✦"
			iconTxt.TextColor3 = Color3.fromRGB(15, 15, 17)
			iconTxt.Font = Enum.Font.GothamBlack
			iconTxt.TextSize = 12
			iconTxt.ZIndex = 21
			iconTxt.Parent = iconBox

			local nLbl = Instance.new("TextLabel")
			nLbl.Size = UDim2.new(1, -52, 0, 17)
			nLbl.Position = UDim2.new(0, 44, 0, 7)
			nLbl.BackgroundTransparency = 1
			nLbl.Text = tostring(name)
			nLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nLbl.Font = Enum.Font.GothamBold
			nLbl.TextSize = 12
			nLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nLbl.TextXAlignment = Enum.TextXAlignment.Left
			nLbl.ZIndex = 20
			nLbl.Parent = card

			local dLbl = Instance.new("TextLabel")
			dLbl.Size = UDim2.new(1, -52, 0, 15)
			dLbl.Position = UDim2.new(0, 44, 0, 25)
			dLbl.BackgroundTransparency = 1
			dLbl.Text = tostring(desc)
			dLbl.TextColor3 = Color3.fromRGB(195, 198, 205)
			dLbl.Font = Enum.Font.Gotham
			dLbl.TextSize = 10
			dLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dLbl.TextXAlignment = Enum.TextXAlignment.Left
			dLbl.ZIndex = 20
			dLbl.Parent = card

			card.MouseButton1Click:Connect(function()
				pulseBtn()
				if cb then pcall(cb) end
			end)

			return card
		end

		function TabObj:CreateToggle(opts)
			local name = (opts and opts.Name) or "Toggle"
			local desc = (opts and opts.Desc) or "Enable or disable feature"
			local state = (opts and opts.CurrentValue) or false
			local cb = opts and opts.Callback
			local configKey = opts and opts.ConfigKey

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, 0, 0, 50)
			card.BorderSizePixel = 0
			card.LayoutOrder = NextOrder()
			card.ZIndex = 19
			card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
			ApplyGlassSurface(card, Color3.fromRGB(24, 24, 28), 0.25, Color3.fromRGB(255, 255, 255), 0.55)
			local pulseToggle = AddClickLightEffect(card)

			local nLbl = Instance.new("TextLabel")
			nLbl.Size = UDim2.new(1, -82, 0, 17)
			nLbl.Position = UDim2.new(0, 12, 0, 8)
			nLbl.BackgroundTransparency = 1
			nLbl.Text = tostring(name)
			nLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nLbl.Font = Enum.Font.GothamBold
			nLbl.TextSize = 12
			nLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nLbl.TextXAlignment = Enum.TextXAlignment.Left
			nLbl.ZIndex = 20
			nLbl.Parent = card

			local dLbl = Instance.new("TextLabel")
			dLbl.Size = UDim2.new(1, -82, 0, 15)
			dLbl.Position = UDim2.new(0, 12, 0, 26)
			dLbl.BackgroundTransparency = 1
			dLbl.Text = tostring(desc)
			dLbl.TextColor3 = Color3.fromRGB(195, 198, 205)
			dLbl.Font = Enum.Font.Gotham
			dLbl.TextSize = 10
			dLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dLbl.TextXAlignment = Enum.TextXAlignment.Left
			dLbl.ZIndex = 20
			dLbl.Parent = card

			local pillBtn = Instance.new("TextButton")
			pillBtn.Size = UDim2.new(0, 42, 0, 22)
			pillBtn.Position = UDim2.new(1, -52, 0.5, -11)
			pillBtn.BorderSizePixel = 0
			pillBtn.Text = ""
			pillBtn.ZIndex = 20
			pillBtn.Parent = card
			Instance.new("UICorner", pillBtn).CornerRadius = UDim.new(1, 0)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 16, 0, 16)
			knob.Position = UDim2.new(0, 3, 0.5, -8)
			knob.BorderSizePixel = 0
			knob.ZIndex = 21
			knob.Parent = pillBtn
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

			local function ApplyVisual(val, fireCb)
				state = not not val
				if state then
					pillBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					knob.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
					knob.Position = UDim2.new(1, -19, 0.5, -8)
				else
					pillBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
					knob.BackgroundColor3 = Color3.fromRGB(235, 237, 242)
					knob.Position = UDim2.new(0, 3, 0.5, -8)
				end
				if fireCb and cb then
					pcall(cb, state)
				end
			end

			ApplyVisual(state, false)

			pillBtn.MouseButton1Click:Connect(function()
				pulseToggle()
				ApplyVisual(not state, true)
			end)

			local ToggleApi = {}
			function ToggleApi:Set(val) ApplyVisual(val, false) end
			function ToggleApi:ApplyConfigValue(val) ApplyVisual(val, true) end
			if configKey then RegisteredToggles[configKey] = ToggleApi end
			return ToggleApi
		end

		function TabObj:CreateSlider(opts)
			local name = (opts and opts.Name) or "Slider"
			local range = (opts and opts.Range) or {0, 100}
			local inc = (opts and opts.Increment) or 1
			local suffix = (opts and opts.Suffix) or ""
			local minV = tonumber(range[1]) or 0
			local maxV = tonumber(range[2]) or 100
			local curV = tonumber(opts and opts.CurrentValue) or minV
			local cb = opts and opts.Callback
			local configKey = opts and opts.ConfigKey

			local function RoundVal(v)
				local clamped = math.clamp(v, minV, maxV)
				if inc > 0 then
					clamped = math.floor((clamped / inc) + 0.5) * inc
					clamped = math.clamp(clamped, minV, maxV)
				end
				return tonumber(string.format("%.2f", clamped))
			end

			curV = RoundVal(curV)

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, 0, 0, 54)
			card.BorderSizePixel = 0
			card.LayoutOrder = NextOrder()
			card.ZIndex = 19
			card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
			ApplyGlassSurface(card, Color3.fromRGB(24, 24, 28), 0.25, Color3.fromRGB(255, 255, 255), 0.55)

			local nLbl = Instance.new("TextLabel")
			nLbl.Size = UDim2.new(0.68, 0, 0, 18)
			nLbl.Position = UDim2.new(0, 10, 0, 6)
			nLbl.BackgroundTransparency = 1
			nLbl.Text = tostring(name)
			nLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nLbl.Font = Enum.Font.GothamBold
			nLbl.TextSize = 11
			nLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nLbl.TextXAlignment = Enum.TextXAlignment.Left
			nLbl.ZIndex = 20
			nLbl.Parent = card

			local vLbl = Instance.new("TextLabel")
			vLbl.Size = UDim2.new(0.3, -10, 0, 18)
			vLbl.Position = UDim2.new(0.7, 0, 0, 6)
			vLbl.BackgroundTransparency = 1
			vLbl.Text = tostring(curV) .. tostring(suffix)
			vLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			vLbl.Font = Enum.Font.GothamBold
			vLbl.TextSize = 11
			vLbl.TextXAlignment = Enum.TextXAlignment.Right
			vLbl.ZIndex = 20
			vLbl.Parent = card

			local track = Instance.new("Frame")
			track.Size = UDim2.new(1, -20, 0, 8)
			track.Position = UDim2.new(0, 10, 0, 32)
			track.BackgroundColor3 = Color3.fromRGB(42, 42, 48)
			track.BorderSizePixel = 0
			track.ZIndex = 20
			track.Parent = card
			Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new(0, 0, 1, 0)
			fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			fill.BorderSizePixel = 0
			fill.ZIndex = 21
			fill.Parent = track
			Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

			local function SetSlider(val, fireCb)
				curV = RoundVal(val)
				local alpha = (maxV > minV) and ((curV - minV) / (maxV - minV)) or 0
				fill.Size = UDim2.new(math.clamp(alpha, 0, 1), 0, 1, 0)
				vLbl.Text = tostring(curV) .. tostring(suffix)
				if fireCb and cb then pcall(cb, curV) end
			end

			SetSlider(curV, false)

			local sliding = false
			local function UpdateFromX(px)
				local rel = (px - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
				SetSlider(minV + (maxV - minV) * math.clamp(rel, 0, 1), true)
			end

			track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					UpdateFromX(input.Position.X)
				end
			end)

			card.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if input.Position.Y >= track.AbsolutePosition.Y - 10 then
						sliding = true
						UpdateFromX(input.Position.X)
					end
				end
			end)

			UserInputService.InputChanged:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					UpdateFromX(input.Position.X)
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = false
				end
			end)

			local SliderApi = { Frame = card, Set = function(_, val) SetSlider(val, true) end }
			if configKey then RegisteredSliders[configKey] = SliderApi end
			return SliderApi
		end

		function TabObj:CreateInput(opts)
			local name = (opts and opts.Name) or "Input"
			local placeholder = (opts and opts.PlaceholderText) or "Enter text..."
			local defaultVal = tostring((opts and opts.DefaultValue) or "")
			local cb = opts and opts.Callback
			local configKey = opts and opts.ConfigKey

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, 0, 0, 50)
			card.BorderSizePixel = 0
			card.LayoutOrder = NextOrder()
			card.ZIndex = 19
			card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
			ApplyGlassSurface(card, Color3.fromRGB(24, 24, 28), 0.25, Color3.fromRGB(255, 255, 255), 0.55)

			local nLbl = Instance.new("TextLabel")
			nLbl.Size = UDim2.new(0.45, 0, 1, 0)
			nLbl.Position = UDim2.new(0, 10, 0, 0)
			nLbl.BackgroundTransparency = 1
			nLbl.Text = tostring(name)
			nLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nLbl.Font = Enum.Font.GothamBold
			nLbl.TextSize = 11
			nLbl.TextXAlignment = Enum.TextXAlignment.Left
			nLbl.ZIndex = 20
			nLbl.Parent = card

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0.5, -14, 0, 30)
			box.Position = UDim2.new(0.5, 4, 0.5, -15)
			box.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
			box.BackgroundTransparency = 0.25
			box.Text = defaultVal
			box.PlaceholderText = tostring(placeholder)
			box.PlaceholderColor3 = Color3.fromRGB(175, 178, 185)
			box.TextColor3 = Color3.fromRGB(255, 255, 255)
			box.Font = Enum.Font.Gotham
			box.TextSize = 11
			box.ClearTextOnFocus = false
			box.ZIndex = 20
			box.Parent = card
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

			box.FocusLost:Connect(function()
				if cb then pcall(cb, box.Text) end
			end)

			local InputApi = {
				Box = box,
				Set = function(_, val)
					box.Text = tostring(val or "")
					if cb then pcall(cb, box.Text) end
				end
			}
			if configKey then RegisteredInputs[configKey] = InputApi end
			return InputApi
		end

		return TabObj
	end

	local HomeTab = TanjiroUI:CreateTab("HOME", "✦")
	local FisherTab = TanjiroUI:CreateTab("Fisher", "❖")
	local SetPosTab = TanjiroUI:CreateTab("Set Pos", "◎")
	local EspTab = TanjiroUI:CreateTab("Esp", "◐")
	local AimbotTab = TanjiroUI:CreateTab("AIMBOT", "✦")
	local SpeedJumpTab = TanjiroUI:CreateTab("boost speed&jump", "⚡")
	local BreakShieldTab = TanjiroUI:CreateTab("break sheid server", "◈")
	local ConfigTab = TanjiroUI:CreateTab("config", "❖")

	HomeTab:CreatePlayerProfileCard()
	HomeTab:CreateParagraph({
		Title = "PEAKY BLINDER 1.25.7 — made by tanjiro",
		Content = "Made by: TANJIRO\nTheme: White + Black Glass + Night Ocean BG\nOpen: Slide Right -->  |  Close: Slide Left <--"
	})

	local function GetCurrentHRP()
		local char = LocalPlayer.Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	local function WalkToPosition(targetPos)
		local hrp = GetCurrentHRP()
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or typeof(targetPos) ~= "Vector3" then return false end
		IsBusyWalking = true
		hum:MoveTo(targetPos)
		local deadline = os.clock() + 12
		while os.clock() < deadline do
			hrp = GetCurrentHRP()
			if not hrp or (hrp.Position - targetPos).Magnitude <= 4 then
				break
			end
			hum:MoveTo(targetPos)
			task.wait(0.25)
		end
		IsBusyWalking = false
		return true
	end

	local function EquipRodNow()
		local char = LocalPlayer.Character
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return false end
		local currentTool = char and char:FindFirstChildOfClass("Tool")
		if currentTool and (currentTool.Name:lower():find("rod") or currentTool.Name:lower():find("fish") or currentTool.Name:lower():find("pole")) then
			return true
		end
		if backpack then
			for _, item in ipairs(backpack:GetChildren()) do
				if item:IsA("Tool") and (item.Name:lower():find("rod") or item.Name:lower():find("fish") or item.Name:lower():find("pole")) then
					pcall(function() hum:EquipTool(item) end)
					return true
				end
			end
		end
		return false
	end

	local function FireAllSellTargetsOnce()
		local pGui = LocalPlayer:FindFirstChild("PlayerGui")
		if not pGui then return end
		for _, desc in ipairs(pGui:GetDescendants()) do
			if desc:IsA("GuiButton") and desc.Visible then
				local txt = tostring(desc.Text or ""):upper()
				local nm = tostring(desc.Name or ""):upper()
				if (txt:find("SELL") or nm:find("SELL")) and not txt:find("CLOSE") and not nm:find("CLOSE") then
					if firesignal then
						pcall(function() firesignal(desc.MouseButton1Click) end)
						pcall(function() firesignal(desc.Activated) end)
					end
				end
			end
		end
	end

	local function OpenMarketAction()
		local pGui = LocalPlayer:FindFirstChild("PlayerGui")
		if not pGui then return end
		for _, desc in ipairs(pGui:GetDescendants()) do
			if desc:IsA("GuiButton") and desc.Visible then
				local txt = tostring(desc.Text or ""):upper()
				local nm = tostring(desc.Name or ""):upper()
				if (txt:find("MARKET") or nm:find("MARKET")) and not txt:find("CLOSE") then
					if firesignal then
						pcall(function() firesignal(desc.MouseButton1Click) end)
						pcall(function() firesignal(desc.Activated) end)
					end
				end
			end
		end
	end

	local function CloseMarketAction()
		local pGui = LocalPlayer:FindFirstChild("PlayerGui")
		if not pGui then return end
		for _, desc in ipairs(pGui:GetDescendants()) do
			if desc:IsA("GuiButton") and desc.Visible then
				local txt = tostring(desc.Text or ""):upper()
				local nm = tostring(desc.Name or ""):upper()
				if (txt == "X" or txt == "×" or txt:find("CLOSE") or nm:find("CLOSE")) and (nm:find("MARKET") or txt:find("CLOSE") or txt == "X" or txt == "×") then
					if firesignal then
						pcall(function() firesignal(desc.MouseButton1Click) end)
						pcall(function() firesignal(desc.Activated) end)
					end
				end
			end
		end
	end

	local function BuyRodAction()
		local pGui = LocalPlayer:FindFirstChild("PlayerGui")
		if not pGui then return end
		for _, desc in ipairs(pGui:GetDescendants()) do
			if desc:IsA("GuiButton") and desc.Visible then
				local txt = tostring(desc.Text or ""):upper()
				local nm = tostring(desc.Name or ""):upper()
				if (txt:find("BUY ROD") or (txt:find("BUY") and txt:find("ROD")) or nm:find("BUYROD")) then
					if firesignal then
						pcall(function() firesignal(desc.MouseButton1Click) end)
						pcall(function() firesignal(desc.Activated) end)
					end
				end
			end
		end
	end

	FisherTab:CreateSection("Auto Farm Fish")

	FisherTab:CreateToggle({
		Name = "Auto Equip / Hold Rod",
		Desc = "Equip fishing rod automatically",
		CurrentValue = false,
		ConfigKey = "AutoEquipRod",
		Callback = function(v)
			AutoEquipRod = v
			if v then task.spawn(EquipRodNow) end
		end
	})

	FisherTab:CreateToggle({
		Name = "Auto Cast (No Cancel)",
		Desc = "Cast fishing line automatically",
		CurrentValue = false,
		ConfigKey = "AutoCastFish",
		Callback = function(v) AutoCastFish = v end
	})

	FisherTab:CreateToggle({
		Name = "Auto Click Reel",
		Desc = "Reel in fish automatically",
		CurrentValue = false,
		ConfigKey = "AutoClickReel",
		Callback = function(v) AutoClickReel = v end
	})

	FisherTab:CreateSection("Click All on SELL Name")

	FisherTab:CreateToggle({
		Name = "Click All on SELL Name",
		Desc = "Click visible SELL buttons/labels",
		CurrentValue = false,
		ConfigKey = "ClickAllOnSellName",
		Callback = function(v) ClickAllOnSellName = v end
	})

	FisherTab:CreateSlider({
		Name = "SELL Name Click Speed (Sec)",
		Range = {0.05, 1.0},
		Increment = 0.02,
		Suffix = " sec",
		CurrentValue = 0.14,
		ConfigKey = "SellNameClickDelay",
		Callback = function(v) SellNameClickDelay = v end
	})

	FisherTab:CreateSection("Auto Buy Rod (When Rod Broke / No Rod - Auto Walk)")

	FisherTab:CreateSlider({
		Name = "Buy Rod When Durability <=",
		Range = {0, 24},
		Increment = 1,
		Suffix = " / 25",
		CurrentValue = 0,
		ConfigKey = "BuyRodDurabilityThreshold",
		Callback = function(v) BuyRodDurabilityThreshold = v end
	})

	FisherTab:CreateToggle({
		Name = "Auto Buy Rod When No Rod / Broke (Auto Walk)",
		Desc = "Walk to rod shop & buy when needed",
		CurrentValue = true,
		ConfigKey = "AutoBuyRodWalkEnabled",
		Callback = function(v)
			AutoBuyRodWalkEnabled = v
			if not v then IsBusyWalking = false end
		end
	})

	FisherTab:CreateToggle({
		Name = "Auto Rod Slot 1",
		Desc = "Keep rod in slot 1",
		CurrentValue = true,
		ConfigKey = "AutoRodSlot1Enabled",
		Callback = function(v)
			AutoRodSlot1Enabled = v
			if v then task.spawn(EquipRodNow) end
		end
	})

	FisherTab:CreateSection("Market Auto Walk & Auto Close")

	FisherTab:CreateSlider({
		Name = "Delay Sell Fish (Sec)",
		Range = {0, 60},
		Increment = 1,
		Suffix = " sec",
		CurrentValue = 20,
		ConfigKey = "MarketStandDelaySeconds",
		Callback = function(v) MarketStandDelaySeconds = v end
	})

	FisherTab:CreateSlider({
		Name = "Scroll Down / Up Time (Sec)",
		Range = {1, 15},
		Increment = 0.5,
		Suffix = " sec",
		CurrentValue = 3.5,
		ConfigKey = "SellScrollDurationSeconds",
		Callback = function(v) SellScrollDurationSeconds = v end
	})

	FisherTab:CreateSlider({
		Name = "Close Market Delay (Sec)",
		Range = {0, 60},
		Increment = 1,
		Suffix = " sec",
		CurrentValue = 20,
		ConfigKey = "MarketCloseDelaySeconds",
		Callback = function(v) MarketCloseDelaySeconds = v end
	})

	FisherTab:CreateToggle({
		Name = "Auto Close Market UI (20s Delay)",
		Desc = "Close market UI after delay",
		CurrentValue = true,
		ConfigKey = "AutoCloseMarketEnabled",
		Callback = function(v) AutoCloseMarketEnabled = v end
	})

	FisherTab:CreateSlider({
		Name = "Max Inventory Slots",
		Range = {1, 60},
		Increment = 1,
		Suffix = " Slots",
		CurrentValue = 20,
		ConfigKey = "MaxInventorySlots",
		Callback = function(v) MaxInventorySlots = v end
	})

	FisherTab:CreateToggle({
		Name = "Return to Fishing Spot After Walk",
		Desc = "Walk back to saved fishing spot",
		CurrentValue = true,
		ConfigKey = "AutoReturnToFish",
		Callback = function(v) AutoReturnToFish = v end
	})

	FisherTab:CreateToggle({
		Name = "Auto Sell on Full Inventory (Auto Walk)",
		Desc = "Walk to market when inventory is full",
		CurrentValue = false,
		ConfigKey = "AutoSellWalkEnabled",
		Callback = function(v)
			AutoSellWalkEnabled = v
			if not v then IsBusyWalking = false end
		end
	})

	FisherTab:CreateButton({
		Name = "Open Market Now",
		Desc = "Trigger market UI open & close timer",
		Callback = function()
			OpenMarketAction()
			if AutoCloseMarketEnabled then
				task.delay(MarketCloseDelaySeconds, CloseMarketAction)
			end
		end
	})

	FisherTab:CreateButton({
		Name = "Buy Rod Now (Only If No Rod / Broke)",
		Desc = "Walk to rod shop if set & buy rod",
		Callback = function()
			if FisherShopPosition then
				WalkToPosition(FisherShopPosition)
			end
			BuyRodAction()
			if AutoReturnToFish and FishSpotPosition then
				WalkToPosition(FishSpotPosition)
			end
		end
	})

	SetPosTab:CreateButton({
		Name = "Set Market Pos (Current)",
		Desc = "Save market position",
		Callback = function()
			local hrp = GetCurrentHRP()
			if hrp then
				MarketWalkPosition = hrp.Position
				TanjiroUI:Notify({Title = "Set Pos", Content = "Saved Market position!", Duration = 2.5})
			end
		end
	})
	SetPosTab:CreateButton({
		Name = "Set Farm Fish Pos (Current)",
		Desc = "Save fishing position",
		Callback = function()
			local hrp = GetCurrentHRP()
			if hrp then
				FishSpotPosition = hrp.Position
				TanjiroUI:Notify({Title = "Set Pos", Content = "Saved Fish Farm position!", Duration = 2.5})
			end
		end
	})
	SetPosTab:CreateButton({
		Name = "Set Buy Rod Shop Pos (Current)",
		Desc = "Save rod shop position",
		Callback = function()
			local hrp = GetCurrentHRP()
			if hrp then
				FisherShopPosition = hrp.Position
				TanjiroUI:Notify({Title = "Set Pos", Content = "Saved Buy Rod Shop position!", Duration = 2.5})
			end
		end
	})

	local FPSGui = Instance.new("ScreenGui")
	FPSGui.Name = "TanjiroFPSGui"
	FPSGui.ResetOnSpawn = false
	FPSGui.Parent = GuiParent

	local FPSLabel = Instance.new("TextLabel")
	FPSLabel.Parent = FPSGui
	FPSLabel.Size = UDim2.new(0, 90, 0, 26)
	FPSLabel.Position = UDim2.new(0.5, -45, 0, 8)
	FPSLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	FPSLabel.TextSize = 14
	FPSLabel.Font = Enum.Font.Code
	FPSLabel.Text = "FPS: 0"
	FPSLabel.Visible = false
	Instance.new("UICorner", FPSLabel).CornerRadius = UDim.new(0, 8)
	ApplyGlassSurface(FPSLabel, Color3.fromRGB(20, 20, 24), 0.25, Color3.fromRGB(255, 255, 255), 0.5)

	RunService.RenderStepped:Connect(function(deltaTime)
		if ShowFPSToggle and deltaTime > 0 then
			FPSLabel.Text = "FPS: " .. math.floor(1 / deltaTime)
		end
	end)

	EspTab:CreateToggle({
		Name = "Player Highlight ESP",
		Desc = "Highlight players",
		CurrentValue = false,
		ConfigKey = "ESP_Player",
		Callback = function(v) ESP_Player = v end
	})
	EspTab:CreateToggle({
		Name = "Glass White ESP",
		Desc = "White highlight on players",
		CurrentValue = false,
		ConfigKey = "ZenithRedESP",
		Callback = function(v) ZenithRedESP = v end
	})
	EspTab:CreateToggle({
		Name = "FPS Counter",
		Desc = "Show FPS",
		CurrentValue = false,
		ConfigKey = "ShowFPSToggle",
		Callback = function(v) ShowFPSToggle = v; FPSLabel.Visible = v end
	})
	EspTab:CreateToggle({
		Name = "Fullbright",
		Desc = "Bright lighting",
		CurrentValue = false,
		ConfigKey = "FullbrightEnabled",
		Callback = function(v) FullbrightEnabled = v end
	})

	AimbotTab:CreateToggle({
		Name = "Aimbot",
		Desc = "Camera lock onto nearest player",
		CurrentValue = false,
		ConfigKey = "AimbotEnabled",
		Callback = function(v) AimbotEnabled = v end
	})
	AimbotTab:CreateToggle({
		Name = "Expand Hitbox",
		Desc = "Resize player hitbox",
		CurrentValue = false,
		ConfigKey = "HitboxEnabled",
		Callback = function(v) HitboxEnabled = v end
	})
	AimbotTab:CreateSlider({
		Name = "Hitbox Size",
		Range = {5, 60},
		Increment = 1,
		Suffix = " studs",
		CurrentValue = 20,
		ConfigKey = "HitboxSize",
		Callback = function(v) HitboxSize = v end
	})

	SpeedJumpTab:CreateSlider({
		Name = "WalkSpeed",
		Range = {16, 150},
		Increment = 1,
		Suffix = " ws",
		CurrentValue = 16,
		ConfigKey = "NormalSpeed",
		Callback = function(v) NormalSpeed = v end
	})
	SpeedJumpTab:CreateSlider({
		Name = "JumpPower",
		Range = {50, 220},
		Increment = 5,
		Suffix = " jp",
		CurrentValue = 50,
		ConfigKey = "NormalJump",
		Callback = function(v) NormalJump = v end
	})
	SpeedJumpTab:CreateToggle({
		Name = "Noclip",
		Desc = "Walk through walls",
		CurrentValue = false,
		ConfigKey = "NoclipEnabled",
		Callback = function(v) NoclipEnabled = v end
	})

	BreakShieldTab:CreateToggle({
		Name = "Break Shield / Anti-AFK Protection",
		Desc = "Bypass idle kick & client shield locks",
		CurrentValue = false,
		ConfigKey = "AntiServerShieldEnabled",
		Callback = function(v) AntiServerShieldEnabled = v end
	})

	BreakShieldTab:CreateButton({
		Name = "Unlock Client Prompts & Proximity",
		Desc = "Remove hold duration & unlock blocked UI",
		Callback = function()
			local unlocked = 0
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					pcall(function()
						obj.HoldDuration = 0
						obj.RequiresLineOfSight = false
						unlocked += 1
					end)
				end
			end
			TanjiroUI:Notify({
				Title = "break sheid server",
				Content = "Unlocked " .. tostring(unlocked) .. " prompts!",
				Duration = 2.5
			})
		end
	})

	local function SanitizeConfigName(rawName)
		local cleaned = tostring(rawName or ""):gsub("[^%w_%-]", "_")
		if cleaned == "" or cleaned:match("^_+$") then return "default" end
		return cleaned
	end

	local function GetConfigFilePath(cfgName)
		return "tanjiro_peaky_cfg_" .. SanitizeConfigName(cfgName) .. ".json"
	end

	local function SerializeVec3(v)
		if typeof(v) == "Vector3" then return {x = v.X, y = v.Y, z = v.Z} end
		return nil
	end

	local function DeserializeVec3(tbl)
		if type(tbl) == "table" and tonumber(tbl.x) and tonumber(tbl.y) and tonumber(tbl.z) then
			return Vector3.new(tonumber(tbl.x), tonumber(tbl.y), tonumber(tbl.z))
		end
		return nil
	end

	local function BuildCurrentConfigSnapshot()
		return {
			version = "PEAKY BLINDER 1.25.7",
			toggles = {
				ESP_Player = ESP_Player,
				ZenithRedESP = ZenithRedESP,
				ShowFPSToggle = ShowFPSToggle,
				FullbrightEnabled = FullbrightEnabled,
				AimbotEnabled = AimbotEnabled,
				HitboxEnabled = HitboxEnabled,
				NoclipEnabled = NoclipEnabled,
				AntiServerShieldEnabled = AntiServerShieldEnabled,
				AutoEquipRod = AutoEquipRod,
				AutoCastFish = AutoCastFish,
				AutoClickReel = AutoClickReel,
				ClickAllOnSellName = ClickAllOnSellName,
				AutoBuyRodWalkEnabled = AutoBuyRodWalkEnabled,
				AutoRodSlot1Enabled = AutoRodSlot1Enabled,
				AutoCloseMarketEnabled = AutoCloseMarketEnabled,
				AutoReturnToFish = AutoReturnToFish,
				AutoSellWalkEnabled = AutoSellWalkEnabled,
			},
			sliders = {
				HitboxSize = HitboxSize,
				NormalSpeed = NormalSpeed,
				NormalJump = NormalJump,
				SellNameClickDelay = SellNameClickDelay,
				BuyRodDurabilityThreshold = BuyRodDurabilityThreshold,
				MarketStandDelaySeconds = MarketStandDelaySeconds,
				SellScrollDurationSeconds = SellScrollDurationSeconds,
				MarketCloseDelaySeconds = MarketCloseDelaySeconds,
				MaxInventorySlots = MaxInventorySlots,
			},
			positions = {
				MarketWalkPosition = SerializeVec3(MarketWalkPosition),
				FishSpotPosition = SerializeVec3(FishSpotPosition),
				FisherShopPosition = SerializeVec3(FisherShopPosition),
			}
		}
	end

	local function SaveConfigByName(cfgName)
		local safeName = SanitizeConfigName(cfgName)
		SelectedConfigName = safeName
		local data = BuildCurrentConfigSnapshot()
		MemoryConfigStore[safeName] = data
		if writefile then
			local okEncode, encoded = pcall(function() return HttpService:JSONEncode(data) end)
			if okEncode and encoded then
				pcall(function() writefile(GetConfigFilePath(safeName), encoded) end)
			end
		end
		return safeName
	end

	local function LoadConfigByName(cfgName)
		local safeName = SanitizeConfigName(cfgName)
		SelectedConfigName = safeName
		local data = MemoryConfigStore[safeName]
		if not data and isfile and readfile then
			local filePath = GetConfigFilePath(safeName)
			local okEx, exists = pcall(function() return isfile(filePath) end)
			if okEx and exists then
				local okRead, raw = pcall(function() return readfile(filePath) end)
				if okRead and raw and raw ~= "" then
					local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
					if okDec and type(decoded) == "table" then
						data = decoded
						MemoryConfigStore[safeName] = data
					end
				end
			end
		end
		if type(data) ~= "table" then return false, safeName end
		if type(data.positions) == "table" then
			MarketWalkPosition = DeserializeVec3(data.positions.MarketWalkPosition) or MarketWalkPosition
			FishSpotPosition = DeserializeVec3(data.positions.FishSpotPosition) or FishSpotPosition
			FisherShopPosition = DeserializeVec3(data.positions.FisherShopPosition) or FisherShopPosition
		end
		if type(data.sliders) == "table" then
			for k, v in pairs(data.sliders) do
				if RegisteredSliders[k] and RegisteredSliders[k].Set then RegisteredSliders[k]:Set(tonumber(v)) end
			end
		end
		if type(data.toggles) == "table" then
			for k, v in pairs(data.toggles) do
				if RegisteredToggles[k] and RegisteredToggles[k].ApplyConfigValue then
					RegisteredToggles[k]:ApplyConfigValue(not not v)
				end
			end
		end
		return true, safeName
	end

	local ConfigNameInputApi = ConfigTab:CreateInput({
		Name = "Config Name",
		PlaceholderText = "default",
		DefaultValue = "default",
		Callback = function(txt) SelectedConfigName = SanitizeConfigName(txt) end
	})

	ConfigTab:CreateButton({
		Name = "Save Config",
		Desc = "Save toggles, sliders & positions",
		Callback = function()
			local saved = SaveConfigByName(ConfigNameInputApi and ConfigNameInputApi.Box.Text or SelectedConfigName)
			if ConfigNameInputApi then ConfigNameInputApi.Box.Text = saved end
			TanjiroUI:Notify({Title = "Config Saved", Content = "Saved [" .. saved .. "]", Duration = 2.5})
		end
	})

	ConfigTab:CreateButton({
		Name = "Load Saved Config",
		Desc = "Load your saved config",
		Callback = function()
			local ok, loaded = LoadConfigByName(ConfigNameInputApi and ConfigNameInputApi.Box.Text or SelectedConfigName)
			TanjiroUI:Notify({
				Title = ok and "Config Loaded" or "Not Found",
				Content = ok and ("Loaded [" .. loaded .. "]") or ("No config [" .. loaded .. "]"),
				Duration = 2.5
			})
		end
	})

	ConfigTab:CreateButton({
		Name = "Close GUI",
		Desc = "Slide left <-- back to floating Logo",
		Callback = function() AnimateGuiState(false) end
	})

	task.spawn(function()
		while true do
			task.wait(SellNameClickDelay)
			if ClickAllOnSellName then
				FireAllSellTargetsOnce()
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.8)
			if AutoEquipRod or AutoRodSlot1Enabled then
				EquipRodNow()
			end
			if AutoCastFish then
				local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
				if tool then
					pcall(function() tool:Activate() end)
				end
			end
			if AutoClickReel then
				local pGui = LocalPlayer:FindFirstChild("PlayerGui")
				if pGui then
					for _, desc in ipairs(pGui:GetDescendants()) do
						if desc:IsA("GuiButton") and desc.Visible and tostring(desc.Text or ""):upper():find("REEL") then
							if firesignal then
								pcall(function() firesignal(desc.MouseButton1Click) end)
								pcall(function() firesignal(desc.Activated) end)
							end
						end
					end
				end
			end
		end
	end)

	RunService.RenderStepped:Connect(function()
		for _, p in pairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character then
				local hl = p.Character:FindFirstChild("TanjiroHl")
				if ESP_Player or ZenithRedESP then
					if not hl then
						hl = Instance.new("Highlight", p.Character)
						hl.Name = "TanjiroHl"
						hl.FillTransparency = 0.55
					end
					hl.FillColor = ZenithRedESP and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 205)
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				elseif hl then
					hl:Destroy()
				end
			end
		end

		if AimbotEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
			local myPos = LocalPlayer.Character.HumanoidRootPart.Position
			local bestHead = nil
			local bestDist = math.huge
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character then
					local head = p.Character:FindFirstChild("Head")
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					if head and hum and hum.Health > 0 then
						local d = (head.Position - myPos).Magnitude
						if d < bestDist then
							bestDist = d
							bestHead = head
						end
					end
				end
			end
			if bestHead then
				Camera.CFrame = CFrame.new(Camera.CFrame.Position, bestHead.Position)
			end
		end

		if FullbrightEnabled then
			Lighting.Ambient = Color3.fromRGB(255, 255, 255)
			Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.25)
			if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
				local hum = LocalPlayer.Character.Humanoid
				hum.WalkSpeed = NormalSpeed
				hum.UseJumpPower = true
				hum.JumpPower = NormalJump
			end
			if HitboxEnabled then
				for _, p in pairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
						local hrp = p.Character.HumanoidRootPart
						hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
						hrp.Transparency = 0.7
						hrp.CanCollide = false
					end
				end
			end
		end
	end)

	RunService.Stepped:Connect(function()
		if NoclipEnabled and LocalPlayer.Character then
			for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
				if v:IsA("BasePart") then v.CanCollide = false end
			end
		end
	end)

	LocalPlayer.Idled:Connect(function()
		if AntiServerShieldEnabled and VirtualUser then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end)
end

-- ==================== KEY SUBMIT & PASTE LOGIC ====================
local function SetKeyFeedback(msg, isError)
	WelcomeLine1.Text = msg
	WelcomeLine1.TextColor3 = isError and Color3.fromRGB(220, 220, 225) or Color3.fromRGB(255, 255, 255)
	task.delay(2, function()
		if KeyGui and KeyGui.Parent then
			WelcomeLine1.Text = "Welcome to The,"
			WelcomeLine1.TextColor3 = Color3.fromRGB(255, 255, 255)
		end
	end)
end

MakeMovableButton(KeyStartBadge, function()
	PulseKeyStart()
	if tostring(KeyInputBox.Text or ""):match("^%s*(.-)%s*$") == "" then
		KeyInputBox.Text = REQUIRED_KEY
	end
	SetKeyFeedback("Ready: click Submit Key", false)
end)

PasteBtn.MouseButton1Click:Connect(function()
	PulsePaste()
	local pasted = TryGetClipboardText()
	if pasted and pasted ~= "" then
		KeyInputBox.Text = pasted
		SetKeyFeedback("Pasted key!", false)
	else
		KeyInputBox:CaptureFocus()
		SetKeyFeedback("Tap box & paste key", true)
	end
end)

local function VerifyAndSubmitKey()
	PulseSubmit()
	local entered = tostring(KeyInputBox.Text or ""):match("^%s*(.-)%s*$")
	if entered == REQUIRED_KEY then
		SaveVerifiedKey(entered)
		LaunchTanjiroHub()
	else
		SetKeyFeedback("Wrong key! Use: PEAKY BLINDER TEST", true)
	end
end

SubmitKeyBtn.MouseButton1Click:Connect(VerifyAndSubmitKey)
KeyInputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		VerifyAndSubmitKey()
	end
end)

KeyCloseBtn.MouseButton1Click:Connect(function()
	local closeTw = TweenService:Create(
		KeyCard,
		TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		{
			Position = UDim2.new(KeyCard.Position.X.Scale, KeyCard.Position.X.Offset - 130, KeyCard.Position.Y.Scale, KeyCard.Position.Y.Offset),
			BackgroundTransparency = 0.9
		}
	)
	closeTw:Play()
	closeTw.Completed:Connect(function()
		if KeyGui then KeyGui:Destroy() end
	end)
end)
