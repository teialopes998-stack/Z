-- clean by prince

print("Legend")

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local MIN_V, MAX_V = 1000, 200000
local NET_INDEX = 6
local DEFAULT_VALUE = 150000
local DEFAULT_PACKET_KEY = Enum.KeyCode.S
local DEFAULT_CFRAME_KEY = Enum.KeyCode.C
local CFG_PATH = "Legend_cfg.json"

local function getRemote()
	local pk = ReplicatedStorage:FindFirstChild("Packages") or ReplicatedStorage:WaitForChild("Packages", 10)
	if not pk then return nil end
	local net = pk:FindFirstChild("Net") or pk:WaitForChild("Net", 10)
	if not net then return nil end
	local child = net:GetChildren()[NET_INDEX]
	if child and child:IsA("BaseRemoteEvent") then
		return child
	end
	return nil
end

local function readCfg()
	local ok, raw = pcall(function()
		if isfile and isfile(CFG_PATH) then
			return readfile(CFG_PATH)
		end
		return nil
	end)
	if ok and type(raw) == "string" and raw ~= "" then
		local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok2 and type(data) == "table" then return data end
	end
	return {}
end

local function saveCfg(key, val)
	local data = readCfg()
	data[key] = val
	local ok, encoded = pcall(function() return HttpService:JSONEncode(data) end)
	if ok and writefile then
		pcall(writefile, CFG_PATH, encoded)
	end
end

local cfg = readCfg()
local initValue = math.clamp(tonumber(cfg.value) or DEFAULT_VALUE, MIN_V, MAX_V)
local initPos = UDim2.new(0.5, -132, 0.23, 0)
if type(cfg.pos) == "table" and #cfg.pos == 4 then
	initPos = UDim2.new(cfg.pos[1], cfg.pos[2], cfg.pos[3], cfg.pos[4])
end

local function deserializeBind(raw, defaultKeyCode)
	if type(raw) == "string" and raw ~= "" then
		local kind, name = raw:match("^(%a+):(.+)$")
		if kind == "KeyCode" and Enum.KeyCode[name] then
			return {kind = "KeyCode", value = Enum.KeyCode[name], name = name}
		elseif kind == "UserInputType" and Enum.UserInputType[name] then
			return {kind = "UserInputType", value = Enum.UserInputType[name], name = name}
		elseif Enum.KeyCode[raw] then
			return {kind = "KeyCode", value = Enum.KeyCode[raw], name = raw}
		end
	end
	return {kind = "KeyCode", value = defaultKeyCode, name = defaultKeyCode.Name}
end

local function serializeBind(bind)
	return bind.kind .. ":" .. bind.name
end

local function sameBind(bind, input)
	if not bind then return false end
	if bind.kind == "KeyCode" then
		return input.KeyCode == bind.value
	elseif bind.kind == "UserInputType" then
		return input.UserInputType == bind.value
	end
	return false
end

local fallbackPacket = (cfg.keybind and Enum.KeyCode[cfg.keybind]) or DEFAULT_PACKET_KEY
local bindPacket = deserializeBind(cfg.bindPacket or cfg.keybindPacket, fallbackPacket)
local bindCFrame = deserializeBind(cfg.bindCFrame or cfg.keybindCFrame, DEFAULT_CFRAME_KEY)

local locked = cfg.locked == true
local cframeStuds = math.clamp(tonumber(cfg.cframeStuds) or 1, 0.1, 20)
local cframeDelay = math.clamp(tonumber(cfg.cframeDelay) or 0.1, 0.01, 2)
local loadedCFrame = cfg.cframeOn == true

local C = {
	bg = Color3.fromRGB(18, 14, 12),
	surface = Color3.fromRGB(34, 27, 23),
	surface2 = Color3.fromRGB(49, 39, 32),
	stroke = Color3.fromRGB(126, 99, 77),
	accent = Color3.fromRGB(194, 145, 99),
	accentLight = Color3.fromRGB(232, 195, 151),
	text = Color3.fromRGB(250, 241, 229),
	muted = Color3.fromRGB(190, 171, 151),
	off = Color3.fromRGB(65, 50, 40),
}

local function New(class, props)
	local obj = Instance.new(class)
	for k, v in pairs(props or {}) do obj[k] = v end
	return obj
end

local function round(obj, radius)
	New("UICorner", {CornerRadius = UDim.new(0, radius), Parent = obj})
end

local function outline(obj, color, thickness)
	New("UIStroke", {
		Color = color or C.stroke,
		Thickness = thickness or 1,
		Transparency = 0.12,
		Parent = obj
	})
end

local function getParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then return hui end
	local ok2 = pcall(function() return CoreGui.Name end)
	if ok2 then return CoreGui end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local gui = New("ScreenGui", {
	Name = "Legend",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 2147483000,
})

local CLOSED_H = 124
local OPEN_H = 352

local window = New("Frame", {
	Name = "Main",
	Position = initPos,
	Size = UDim2.fromOffset(310, CLOSED_H),
	BackgroundColor3 = C.bg,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
	Parent = gui,
})
New("UIScale", {Scale = 0.85, Parent = window})
round(window, 22)
outline(window, C.accent, 1.4)

local background = New("ImageLabel", {
	Name = "Background",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "rbxassetid://83296191282520",
	ScaleType = Enum.ScaleType.Crop,
	ImageTransparency = 0.15,
	ZIndex = 0,
	Parent = window,
})
round(background, 22)

local overlay = New("Frame", {
	Name = "Overlay",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(12, 7, 3),
	BackgroundTransparency = 0.40,
	BorderSizePixel = 0,
	ZIndex = 1,
	Parent = window,
})
round(overlay, 22)

local header = New("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, CLOSED_H),
	BackgroundTransparency = 1,
	ZIndex = 2,
	Parent = window,
})

New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 10),
	Size = UDim2.new(1, -70, 0, 24),
	Text = "LEGEND PACKET",
	Font = Enum.Font.GothamBlack,
	TextSize = 17,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = header,
})

New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(17, 34),
	Size = UDim2.new(1, -80, 0, 14),
	Text = "BY • LEGEND",
	Font = Enum.Font.GothamMedium,
	TextSize = 9,
	TextColor3 = C.accentLight,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = header,
})

local lockButton = New("TextButton", {
	Position = UDim2.new(1, -46, 0, 12),
	Size = UDim2.fromOffset(32, 32),
	BackgroundColor3 = locked and C.off or C.surface2,
	Text = locked and "🔒" or "🔓",
	TextSize = 14,
	Font = Enum.Font.GothamBold,
	TextColor3 = C.text,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 4,
	Parent = header,
})
round(lockButton, 11)
outline(lockButton)

local function makeActionButton(parent, name, text, pos, size)
	local button = New("TextButton", {
		Name = name,
		Position = pos,
		Size = size,
		BackgroundColor3 = C.accent,
		Text = text,
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(28, 15, 6),
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent,
	})
	round(button, 12)
	outline(button, C.accentLight, 1)
	local scale = New("UIScale", {Scale = 1, Parent = button})
	return button, scale
end

local on = false
local cframeOn = false

local activateButton, activateScale = makeActionButton(
	header, "ActivateButton", "ACTIVATE",
	UDim2.fromOffset(16, 65), UDim2.fromOffset(124, 42)
)
local cframeButton, cframeScale = makeActionButton(
	header, "CFrameButton", "CFRAME  •  OFF",
	UDim2.fromOffset(148, 65), UDim2.fromOffset(112, 42)
)

local function animateToggle(button, scale, activeState)
	TweenService:Create(scale, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 0.94
	}):Play()
	task.delay(0.09, function()
		TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end)
	TweenService:Create(button, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundColor3 = activeState and C.accentLight or C.accent
	}):Play()
end

local function paintActivate(animate)
	activateButton.Text = on and "ACTIVE" or "ACTIVATE"
	activateButton.TextColor3 = Color3.fromRGB(28, 15, 6)
	if animate then
		animateToggle(activateButton, activateScale, on)
	else
		activateButton.BackgroundColor3 = on and C.accentLight or C.accent
	end
end

local function paintCFrame(animate)
	cframeButton.Text = cframeOn and "CFRAME  •  ON" or "CFRAME  •  OFF"
	cframeButton.TextColor3 = Color3.fromRGB(28, 15, 6)
	if animate then
		animateToggle(cframeButton, cframeScale, cframeOn)
	else
		cframeButton.BackgroundColor3 = cframeOn and C.accentLight or C.accent
	end
end

activateButton.MouseEnter:Connect(function()
	TweenService:Create(activateScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1.04
	}):Play()
	TweenService:Create(activateButton, TweenInfo.new(0.14), {
		BackgroundColor3 = on and C.text or C.accentLight
	}):Play()
end)
activateButton.MouseLeave:Connect(function()
	TweenService:Create(activateScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1
	}):Play()
	TweenService:Create(activateButton, TweenInfo.new(0.14), {
		BackgroundColor3 = on and C.accentLight or C.accent
	}):Play()
end)

cframeButton.MouseEnter:Connect(function()
	TweenService:Create(cframeScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1.04
	}):Play()
	TweenService:Create(cframeButton, TweenInfo.new(0.14), {
		BackgroundColor3 = cframeOn and C.text or C.accentLight
	}):Play()
end)
cframeButton.MouseLeave:Connect(function()
	TweenService:Create(cframeScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1
	}):Play()
	TweenService:Create(cframeButton, TweenInfo.new(0.14), {
		BackgroundColor3 = cframeOn and C.accentLight or C.accent
	}):Play()
end)

local expandButton = New("TextButton", {
	Name = "ExpandButton",
	Position = UDim2.new(1, -47, 1, -50),
	Size = UDim2.fromOffset(34, 34),
	BackgroundColor3 = Color3.fromRGB(35, 27, 22),
	Text = "+",
	TextSize = 21,
	Font = Enum.Font.GothamBold,
	TextColor3 = C.accentLight,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 5,
	Parent = header,
})
round(expandButton, 12)
outline(expandButton, C.accent, 1.25)
New("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(78, 59, 43)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 24, 20)),
	}),
	Rotation = 45,
	Parent = expandButton,
})
local expandScale = New("UIScale", {Scale = 1, Parent = expandButton})
expandButton.MouseEnter:Connect(function()
	TweenService:Create(expandScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1.08
	}):Play()
	TweenService:Create(expandButton, TweenInfo.new(0.13), {
		BackgroundColor3 = Color3.fromRGB(83, 64, 48)
	}):Play()
end)
expandButton.MouseLeave:Connect(function()
	TweenService:Create(expandScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1
	}):Play()
	TweenService:Create(expandButton, TweenInfo.new(0.13), {
		BackgroundColor3 = Color3.fromRGB(35, 27, 22)
	}):Play()
end)

local content = New("Frame", {
	Name = "Settings",
	Position = UDim2.fromOffset(0, CLOSED_H),
	Size = UDim2.new(1, 0, 0, OPEN_H - CLOSED_H),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 2,
	Parent = window,
})

local function makeRowBase(y, labelText, height)
	local h = height or 43
	local row = New("Frame", {
		Position = UDim2.fromOffset(14, y),
		Size = UDim2.new(1, -28, 0, h),
		BackgroundColor3 = C.surface,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = content,
	})
	round(row, 12)
	outline(row, C.stroke, 0.8)

	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.45, 0, 1, 0),
		Text = labelText,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = row,
	})
	return row
end

local function makeBoxRow(y, labelText, defaultText, placeholder)
	local row = makeRowBase(y, labelText, 43)
	local box = New("TextBox", {
		Position = UDim2.new(1, -112, 0.5, -14),
		Size = UDim2.fromOffset(100, 28),
		BackgroundColor3 = C.bg,
		Text = defaultText,
		PlaceholderText = placeholder or "",
		PlaceholderColor3 = C.muted,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.accentLight,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = row,
	})
	round(box, 9)
	outline(box, C.stroke, 0.8)
	return box
end

local packetPowerBox = makeBoxRow(10, "PACKET POWER", tostring(initValue), "1000 - 200000")

local keyRow = makeRowBase(61, "KEYBIND", 52)

New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -154, 0, 3),
	Size = UDim2.fromOffset(68, 12),
	Text = "PACKET",
	Font = Enum.Font.GothamBold,
	TextSize = 8,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 4,
	Parent = keyRow,
})

New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -80, 0, 3),
	Size = UDim2.fromOffset(68, 12),
	Text = "CFRAME",
	Font = Enum.Font.GothamBold,
	TextSize = 8,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 4,
	Parent = keyRow,
})

local keybindPacketBtn = New("TextButton", {
	Position = UDim2.new(1, -154, 0, 16),
	Size = UDim2.fromOffset(68, 28),
	BackgroundColor3 = C.bg,
	Text = bindPacket.name,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = C.accentLight,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 4,
	Parent = keyRow,
})
round(keybindPacketBtn, 9)
outline(keybindPacketBtn, C.stroke, 0.8)

local keybindCFrameBtn = New("TextButton", {
	Position = UDim2.new(1, -80, 0, 16),
	Size = UDim2.fromOffset(68, 28),
	BackgroundColor3 = C.bg,
	Text = bindCFrame.name,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = C.accentLight,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 4,
	Parent = keyRow,
})
round(keybindCFrameBtn, 9)
outline(keybindCFrameBtn, C.stroke, 0.8)

local cframePowerBox = makeBoxRow(121, "CFRAME POWER", tostring(cframeStuds), "0.1 - 20")
local cframeDelayBox = makeBoxRow(172, "CFRAME DELAY", tostring(cframeDelay), "0.01 - 2")

local expanded = false
local function setExpanded(state)
	expanded = state
	content.Visible = state
	expandButton.Text = state and "−" or "+"
	local target = state and UDim2.fromOffset(310, OPEN_H) or UDim2.fromOffset(310, CLOSED_H)
	TweenService:Create(window, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = target
	}):Play()
end

expandButton.Activated:Connect(function()
	setExpanded(not expanded)
end)

local packetValue = initValue
local packetRemote = nil
local packetPayload = table.create(initValue, function() end)

local alive = true
local fireserving = false
local fireThread = nil

local function stopFireServer()
	fireserving = false
	if fireThread then
		pcall(task.cancel, fireThread)
		fireThread = nil
	end
end

local function startFireServer()
	if fireserving or not alive then return end
	local remote = packetRemote
	if not remote then return end
	fireserving = true
	if not packetPayload then
		packetPayload = table.create(packetValue, function() end)
	end
	fireThread = task.spawn(function()
		while fireserving and alive do
			local currentPayload = packetPayload
			for _ = 1, 3 do
				pcall(function() remote:FireServer(currentPayload) end)
			end
			task.wait(0.01)
		end
	end)
end

local function readValue()
	local n = tonumber((packetPowerBox.Text:gsub("[^%d]", "")))
	n = math.clamp(math.floor(n or packetValue or DEFAULT_VALUE), MIN_V, MAX_V)
	packetPowerBox.Text = tostring(n)
	packetValue = n
	packetPayload = table.create(n, function() end)
	return n
end

packetPowerBox.FocusLost:Connect(function()
	readValue()
	saveCfg("value", packetValue)
end)

local listeningTarget = nil
local listenConn = nil
local ignoreInputUntil = 0

local function stopListening()
	listeningTarget = nil
	if listenConn then
		listenConn:Disconnect()
		listenConn = nil
	end
	keybindPacketBtn.Text = bindPacket.name
	keybindPacketBtn.BackgroundColor3 = C.bg
	keybindPacketBtn.TextColor3 = C.accentLight

	keybindCFrameBtn.Text = bindCFrame.name
	keybindCFrameBtn.BackgroundColor3 = C.bg
	keybindCFrameBtn.TextColor3 = C.accentLight
end

local function setOn(v, animate)
	on = v and true or false
	if on then
		readValue()
		if not packetRemote then
			packetRemote = getRemote()
		end
		if packetRemote then
			startFireServer()
		end
	else
		stopFireServer()
	end
	paintActivate(animate)
end

local cframeEnabled = false
local cframeRunId = 0
local defaultWalkSpeed = 16

local function getCharacterParts()
	local character = LocalPlayer.Character
	if not character then return nil, nil end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart")
end

local function stopCFrame()
	cframeEnabled = false
	local hum = getCharacterParts()
	if hum then
		hum.WalkSpeed = defaultWalkSpeed
	end
end

local function startCFrame()
	if cframeEnabled or not alive then return end
	cframeEnabled = true
	cframeRunId = cframeRunId + 1
	local currentRun = cframeRunId

	local hum = getCharacterParts()
	if hum and hum.WalkSpeed > 0 then
		defaultWalkSpeed = hum.WalkSpeed
	end

	task.spawn(function()
		while cframeEnabled and cframeRunId == currentRun and alive do
			local humanoid, root = getCharacterParts()
			if humanoid and root and humanoid.Health > 0 then
				local direction = humanoid.MoveDirection
				if direction.Magnitude > 0 then
					humanoid.WalkSpeed = 0
					root.CFrame = root.CFrame + direction * cframeStuds
				else
					humanoid.WalkSpeed = defaultWalkSpeed
				end
			end
			task.wait(cframeDelay)
		end
	end)
end

local function setCFrame(state, animate)
	cframeOn = state and true or false
	if cframeOn then
		startCFrame()
	else
		stopCFrame()
	end
	paintCFrame(animate)
	saveCfg("cframeOn", cframeOn)
end

activateButton.Activated:Connect(function()
	if listeningTarget then stopListening() end
	setOn(not on, true)
end)

cframeButton.Activated:Connect(function()
	if listeningTarget then stopListening() end
	setCFrame(not cframeOn, true)
end)

cframePowerBox.FocusLost:Connect(function()
	local n = tonumber(cframePowerBox.Text)
	if n and n > 0 then
		cframeStuds = math.clamp(n, 0.1, 20)
	end
	cframePowerBox.Text = tostring(cframeStuds)
	saveCfg("cframeStuds", cframeStuds)
end)

cframeDelayBox.FocusLost:Connect(function()
	local n = tonumber(cframeDelayBox.Text)
	if n and n > 0 then
		cframeDelay = math.clamp(n, 0.01, 2)
	end
	cframeDelayBox.Text = tostring(cframeDelay)
	saveCfg("cframeDelay", cframeDelay)
end)

local globalConns = {}

globalConns[#globalConns + 1] = LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")
	if humanoid.WalkSpeed > 0 then
		defaultWalkSpeed = humanoid.WalkSpeed
	end
end)

local function extractBindFromInput(input)
	if input.KeyCode ~= Enum.KeyCode.Unknown then
		return {kind = "KeyCode", value = input.KeyCode, name = input.KeyCode.Name}
	end
	local uType = input.UserInputType
	if uType == Enum.UserInputType.MouseButton3
		or uType == Enum.UserInputType.MouseButton4
		or uType == Enum.UserInputType.MouseButton5 then
		return {kind = "UserInputType", value = uType, name = uType.Name}
	end
	return nil
end

local function startListening(target, btn)
	if listeningTarget == target then
		stopListening()
		return
	end
	stopListening()
	listeningTarget = target
	ignoreInputUntil = os.clock() + 0.05
	btn.Text = "..."
	btn.BackgroundColor3 = C.accent
	btn.TextColor3 = Color3.fromRGB(28, 15, 6)

	listenConn = UserInputService.InputBegan:Connect(function(input)
		if listeningTarget ~= target then return end
		if os.clock() < ignoreInputUntil then return end
		if input.KeyCode == Enum.KeyCode.Escape then
			stopListening()
			return
		end
		local newBind = extractBindFromInput(input)
		if not newBind then return end

		if target == "packet" then
			bindPacket = newBind
			saveCfg("bindPacket", serializeBind(newBind))
		elseif target == "cframe" then
			bindCFrame = newBind
			saveCfg("bindCFrame", serializeBind(newBind))
		end
		ignoreInputUntil = os.clock() + 0.08
		stopListening()
	end)
end

keybindPacketBtn.Activated:Connect(function()
	startListening("packet", keybindPacketBtn)
end)

keybindCFrameBtn.Activated:Connect(function()
	startListening("cframe", keybindCFrameBtn)
end)

local function updateLock()
	lockButton.Text = locked and "🔒" or "🔓"
	lockButton.BackgroundColor3 = locked and C.off or C.surface2
	saveCfg("locked", locked)
end

lockButton.Activated:Connect(function()
	locked = not locked
	updateLock()
end)

local packetKbCooldown = false
local cframeKbCooldown = false

globalConns[#globalConns + 1] = UserInputService.InputBegan:Connect(function(input)
	if listeningTarget then return end
	if os.clock() < ignoreInputUntil then return end
	if UserInputService:GetFocusedTextBox() then return end

	if sameBind(bindPacket, input) and not packetKbCooldown then
		packetKbCooldown = true
		setOn(not on, true)
		task.delay(0.18, function() packetKbCooldown = false end)
	end
	if sameBind(bindCFrame, input) and not cframeKbCooldown then
		cframeKbCooldown = true
		setCFrame(not cframeOn, true)
		task.delay(0.18, function() cframeKbCooldown = false end)
	end
end)

do
	local dragging, dragInput, dragStart, startPosition
	header.InputBegan:Connect(function(input)
		if locked then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPosition = window.Position
			dragInput = input
		end
	end)

	header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	globalConns[#globalConns + 1] = UserInputService.InputChanged:Connect(function(input)
		if dragging and not locked and dragInput and input == dragInput then
			local delta = input.Position - dragStart
			window.Position = UDim2.new(
				startPosition.X.Scale, startPosition.X.Offset + delta.X,
				startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
			)
		end
	end)

	globalConns[#globalConns + 1] = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging and not locked then
				saveCfg("pos", {
					window.Position.X.Scale, window.Position.X.Offset,
					window.Position.Y.Scale, window.Position.Y.Offset
				})
			end
			dragging = false
		end
	end)
end

task.spawn(function()
	local r = getRemote()
	if alive and r then packetRemote = r end
end)

if loadedCFrame then
	setCFrame(true, false)
end

local function cleanup()
	alive = false
	stopFireServer()
	stopCFrame()
	stopListening()
	for _, c in ipairs(globalConns) do pcall(function() c:Disconnect() end) end
	table.clear(globalConns)
	pcall(function() gui:Destroy() end)
end

gui.AncestryChanged:Connect(function(_, parent)
	if not parent then
		cleanup()
	end
end)

gui.Parent = getParent()
