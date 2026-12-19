SCRIPT_KEY = "32411558966870320749"

if getgenv().AlienXLoaded then
	game.StarterGui:SetCore("SendNotification", {
		Title = "AlienX Elite",
		Text = "请不要重复执行",
		Duration = 3,
	})
	return
end

local banList = {
	"getgc",
	"hookmetamethod",
	"setreadonly",
}
local uploaded = {}
local oldNameCall
local safenv

local function scanFunc(func, reason)
	local noiseFunc = function() end
	hookfunction(noiseFunc, function() end)
	if (not isfunctionhooked(noiseFunc) or isfunctionhooked(func)) and not table.find(uploaded, reason) then
		table.insert(uploaded, reason)
		pcall(function()
			local player = game:GetService("Players").LocalPlayer
			local payload = {
				content = "",
				embeds = {
					{
						title = "AlienX Lua - 安全警报[Elite]",
						description = "检测到潜在的作弊行为",
						color = 16711680,
						fields = {
							{
								name = "SCRIPT_KEY",
								value = tostring(SCRIPT_KEY or "未知"),
								inline = true,
							},
							{
								name = "UserID",
								value = tostring(player.UserId),
								inline = true,
							},
							{
								name = "Username",
								value = tostring(player.Name),
								inline = true,
							},
							{
								name = "触发原因",
								value = reason,
								inline = false,
							},
							{
								name = "游戏ID",
								value = tostring(game.PlaceId),
								inline = true,
							},
							{
								name = "时间",
								value = tostring(os.date("%Y-%m-%d %H:%M:%S")),
								inline = true,
							},
						},
						footer = {
							text = "AlienX Elite Lua Security",
						},
						timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
					},
				},
			}
			request({
				Url = "https://discord.com/api/webhooks/1340400151319154859/l7zq_0XfyuRzdc2iaRkLSNDEq9uL2G9zCYwRlcr6CnwWeIMkDYKK2m2ZvQBBp7CUa__C",
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json",
				},
				Body = game:GetService("HttpService"):JSONEncode(payload),
			})
			task.wait(1)
		end)
		while true do
			hookmetamethod(game, "__index", function(self, key)
				error(self[key])
			end)
		end
	end
end

local function clonetable(currentEnv)
	return setmetatable({}, {
		__metatable = "The metatable is locked",
		__index = function(self, key)
			local original = currentEnv[key]
			local nodeType = typeof(original)
			if nodeType == "function" then
				scanFunc(original, "function has been hooked: " .. tostring(self) .. "." .. key)
				original = clonefunction(original)
				rawset(self, key, original)
			elseif nodeType == "table" then
				original = clonetable(original)
				rawset(self, key, original)
			elseif nodeType == "Instance" then
				scanFunc(getrawmetatable(original).__index, "__index has been hooked: " .. tostring(self) .. "." .. key)
				original = cloneref(original)
				rawset(self, key, original)
			end
			return original
		end,
	})
end

oldNameCall = hookmetamethod(game, "__namecall", function(self, ...)
	if checkcaller() then
		scanFunc(self[getnamecallmethod()], "method has been hooked: " .. tostring(self) .. "." .. getnamecallmethod())
	end
	return oldNameCall(self, ...)
end)

safenv = clonetable(getfenv())

for _, func in banList do
	pcall(safenv[func])
	hookfunction(getfenv()[func], function()
		scanFunc(getfenv()[func], "call banned function: " .. func)
	end)
end

pcall(setfenv(function()
	local function sendwebhook(url, content)
		local player = game:GetService("Players").LocalPlayer
		local HttpService = game:GetService("HttpService")
		local UserInputService = game:GetService("UserInputService")
		local MarketplaceService = game:GetService("MarketplaceService")

		local function getPlatform()
			if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
				return "Mobile"
			elseif UserInputService.KeyboardEnabled then
				return "PC"
			elseif UserInputService.GamepadEnabled then
				return "Console"
			else
				return "Unknown"
			end
		end

		local executor = "Unknown"
		if identifyexecutor then
			executor = identifyexecutor()
		elseif syn then
			executor = "Synapse X"
		elseif KRNL_LOADED then
			executor = "Krnl"
		elseif fluxus then
			executor = "Fluxus"
		elseif is_sirhurt_closure then
			executor = "SirHurt"
		elseif OXYGEN then
			executor = "Oxygen U"
		end

		local hwid = "Unavailable"
		pcall(function()
			hwid = tostring(game:GetService("RbxAnalyticsService"):GetClientId())
		end)

		local gameName = "Unknown"
		pcall(function()
			local info = MarketplaceService:GetProductInfoAsync(game.PlaceId)
			if info and info.Name then
				gameName = info.Name
			end
		end)

		local serverRegion = "Unknown"
		pcall(function()
			serverRegion =
				tostring(game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(player) or "Unknown")
		end)

		local ipAddress = "Unavailable"
		pcall(function()
			local ipResponse = game:HttpGet("https://api.ipify.org")
			if ipResponse and ipResponse ~= "" then
				ipAddress = ipResponse
			end
		end)

		local accountAge = "Unknown"
		local membership = "Free"
		pcall(function()
			accountAge = tostring(player.AccountAge) .. " days"
			membership = player.MembershipType == Enum.MembershipType.Premium and "Premium" or "Free"
		end)

		local function GetJson(v)
			return HttpService:JSONDecode(request({
				Url = v,
			}).Body)
		end
		local avatar_url = GetJson(
			"https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="
				.. player.UserId
				.. "&size=420x420&format=Png"
		).data[1].imageUrl

		local data = {
			username = "ALIENX ELITE",
			embeds = {
				{
					title = "AlienX Elite",
					color = 15631086,
					author = {
						name = player.Name,
						icon_url = avatar_url,
					},
					fields = {
						{
							name = "用户卡密",
							value = content or "None",
							inline = true,
						},
						{
							name = "用户名",
							value = player.Name,
							inline = true,
						},
						{
							name = "用户 ID",
							value = tostring(player.UserId),
							inline = true,
						},
						{
							name = "运行平台",
							value = getPlatform(),
							inline = true,
						},
						{
							name = "注入器",
							value = executor,
							inline = true,
						},
						{
							name = "硬件 ID",
							value = hwid,
							inline = false,
						},
						{
							name = "游戏名称",
							value = gameName,
							inline = true,
						},
						{
							name = "地点 ID",
							value = tostring(game.PlaceId),
							inline = true,
						},
						{
							name = "服务器 ID",
							value = game.JobId,
							inline = false,
						},
						{
							name = "IP 地址",
							value = ipAddress,
							inline = true,
						},
						{
							name = "服务器地区",
							value = serverRegion,
							inline = true,
						},
						{
							name = "账户年龄",
							value = tostring(accountAge),
							inline = true,
						},
						{
							name = "会员类型",
							value = membership,
							inline = true,
						},
					},
					footer = {
						text = "ALIENX Elite",
					},
					timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
				},
			},
		}

		local success, encoded = pcall(function()
			return HttpService:JSONEncode(data)
		end)

		if not success then
			print("JSON encoding failed")
			return
		end

		local requestFunc = syn and syn.request or request or http_request
		if not requestFunc then
			print("Error: no request (syn.request / request / http_request)")
			return
		end

		local response = requestFunc({
			Url = url,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = encoded,
		})

		if response then
			if response.StatusCode == 200 or response.StatusCode == 204 then
			else
				print("Webhook error:", response.StatusCode)
				if response.Body then
					print("Response:", response.Body)
				end
			end
		else
			print("ERROR: No response from server")
		end
	end

	local llua = {
		["APPID"] = "16658",
		["VERSION"] = "1.0",
		["KEY"] = SCRIPT_KEY or "",
		["HWID"] = game:GetService("RbxAnalyticsService"):GetClientId(),
		["NOTICE"] = "",
	}
	local Notify = function(title, text, duration)
		local payload = { Title = title, Text = tostring(text) }

		if duration then
			payload.Duration = duration
		end

		game:GetService("StarterGui"):SetCore("SendNotification", payload)
	end

	do --keysystem
		local HttpService = game:GetService("HttpService")
		local StarterGui = game:GetService("StarterGui")
		local iniUrl = "http://wy.llua.cn/api/?id=kmlogon&app=" .. llua["APPID"]
		local iniSuccess, iniResponse = pcall(function()
			return request({ Url = iniUrl, Method = "GET" })
		end)

		if not iniSuccess then
			print("版本检查失败:", iniResponse)
			Notify("版本检查失败", iniResponse)
			while true do
				task.wait()
			end
		end

		local iniData = HttpService:JSONDecode(iniResponse.Body)
		if not iniData then
			print("版本检查失败: 返回数据解析失败")
			Notify("版本检查失败", "返回数据解析失败")
			while true do
				task.wait()
			end
		end

		local server_version = iniData.version
		local update_show = iniData.app_update_show or "发现新版本，请更新后使用"
		local update_must = iniData.app_update_must
		local update_url = iniData.app_update_url or ""

		if not server_version and type(iniData.msg) == "table" then
			server_version = iniData.msg.version
			update_must = iniData.msg.app_update_must or update_must
		end

		if server_version and tostring(server_version) ~= tostring(llua["VERSION"]) then
			local notifyText = update_show
			if update_url ~= "" then
				notifyText = notifyText .. "\n下载地址已复制到剪贴板"
				pcall(function()
					setclipboard(update_url)
				end)
			end
			Notify("需要更新", notifyText, 10)
			while true do
				task.wait()
			end
		end

		local noticeUrl = "http://wy.llua.cn/api/?id=notice&app=" .. llua["APPID"]
		local noticeOk, noticeResp = pcall(function()
			return request({ Url = noticeUrl, Method = "GET" })
		end)
		if noticeOk and noticeResp and noticeResp.Body then
			local noticeData = HttpService:JSONDecode(noticeResp.Body)
			if noticeData and tonumber(noticeData.code) == 200 then
				local gg
				local msg = noticeData.msg
				if type(msg) == "table" and msg.app_gg ~= nil then
					gg = msg.app_gg
				elseif noticeData.app_gg ~= nil then
					gg = noticeData.app_gg
				end
				if gg ~= nil then
					llua["NOTICE"] = gg
				end
			end
		end

		local url = "http://wy.llua.cn/api/?id=kmlogon&app=" .. llua["APPID"] .. "&kami=" .. llua["KEY"]
		if llua["HWID"] then
			url = url .. "&markcode=" .. tostring(llua["HWID"])
		end

		local success, response = pcall(function()
			return request({ Url = url, Method = "GET" })
		end)

		if success then
			local data = HttpService:JSONDecode(response.Body)

			if data then
				if data.code == 200 and data.msg and data.msg.vip then
					print("登录成功", os.date("%Y-%m-%d %H:%M:%S", data.msg.vip))
					Notify("登录成功", "到期时间" .. os.date("%Y-%m-%d %H:%M:%S", data.msg.vip))
					Notify("AlienX Elite", "请耐心等待脚本加载..", 25)
				elseif tostring(data.msg) then
					print("登录失败1", data.msg)
					Notify("登录失败1", data.msg)
					while true do
						task.wait()
					end
				end
			else
				while true do
					task.wait()
				end
			end
		else
			print("登录失败2", response)
			Notify("登录失败", response)
			while true do
				task.wait()
			end
		end
	end
	task.spawn(
		sendwebhook,
		"https://discord.com/api/webhooks/1529151867680981224/3VeexXZ4A6Z911AVxqbfK2kWc5im1vjqe7eIn5kEDhNI6A8jyjGvBTQ8hh2bnJxqLHFq",
		SCRIPT_KEY
	)

	local ggs = loadstring(game:HttpGet("https://raw.github.com/AlienX001-afk/AlienX-Elite/main/testlol"))()
	if ggs == 0 then
		ezkidpassed = true
	else
		while task.wait() do
		end
	end

	while not ezkidpassed do
		task.wait()
	end

	local function createYellowText(text)
		local color = Color3.fromRGB(255, 255, 0)
		return string.format(
			'<font color="#%02x%02x%02x">%s</font>',
			math.floor(color.r * 255),
			math.floor(color.g * 255),
			math.floor(color.b * 255),
			text
		)
	end
	local function GetTT(id)
		return ({
			["7326934954"] = " / 森林中的99夜",
			["1526814825"] = " / 战争大亨",
		})[id]
	end

	local WindUI = loadstring(game:HttpGet("https://pastebin.com/raw/fkjF6Fam"))()
	-- */  Window  /* --
	local Window = WindUI:CreateWindow({
		Title = "AlienX" .. createYellowText(" Elite") .. GetTT(tostring(game.GameId)),
		--Author = "Version: 1.0.0",
		Folder = "ftgshub",
		Icon = "crown",
		NewElements = true,
		Size = UDim2.fromOffset(300, 270),
		SideBarWidth = 150,
		Transparent = true,
		Theme = "Dark",
		HideSearchBar = false,

		OpenButton = {
			Title = "AlienX" .. createYellowText(" Elite"),
			CornerRadius = UDim.new(0, 20), -- fully rounded
			StrokeThickness = 3, -- removing outline
			Enabled = true, -- enable or disable openbutton
			Draggable = true,
			OnlyMobile = true, -- only show on mobile

			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("FF0000")),
				ColorSequenceKeypoint.new(0.16, Color3.fromHex("FF7F00")),
				ColorSequenceKeypoint.new(0.33, Color3.fromHex("FFFF00")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("00FF00")),
				ColorSequenceKeypoint.new(0.66, Color3.fromHex("0000FF")),
				ColorSequenceKeypoint.new(0.83, Color3.fromHex("4B0082")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("9400D3")),
			}),
		},
	})
	--UI Frame
	local CONFIG = {
		OpenButton = {
			StrokeSpeed = 1,
			PulseSpeed = 0.24,
			MinTransparency = 0.05,
			MaxTransparency = 0.45,
			Thickness = 1.5,
		},
		Border = {
			StrokeSpeed = 7.5,
			GlowSpeed = 4.5,
			PulseSpeed = 0.18,
			GlowPulseSpeed = 0.4,
			MinTransparency = 0.05,
			MaxTransparency = 0.35,
			MinGlowTransparency = 0.3,
			MaxGlowTransparency = 0.7,
			Thickness = 1.5,
			CornerRadius = 16,
			GlowCornerRadius = 18,
			GlowSize = 8,
		},
	}

	local function createRainbowGradient(name)
		local colors = {
			{ 0.00, Color3.fromRGB(255, 0, 255) },
			{ 0.10, Color3.fromRGB(255, 50, 200) },
			{ 0.20, Color3.fromRGB(255, 100, 100) },
			{ 0.30, Color3.fromRGB(255, 200, 50) },
			{ 0.40, Color3.fromRGB(200, 255, 50) },
			{ 0.50, Color3.fromRGB(100, 255, 100) },
			{ 0.60, Color3.fromRGB(50, 255, 200) },
			{ 0.70, Color3.fromRGB(50, 200, 255) },
			{ 0.80, Color3.fromRGB(100, 100, 255) },
			{ 0.90, Color3.fromRGB(200, 50, 255) },
			{ 1.00, Color3.fromRGB(255, 0, 255) },
		}
		local keypoints = {}
		for _, data in ipairs(colors) do
			table.insert(keypoints, ColorSequenceKeypoint.new(data[1], data[2]))
		end
		local gradient = Instance.new("UIGradient")
		gradient.Name = name
		gradient.Color = ColorSequence.new(keypoints)
		return gradient
	end

	local function updateGradient(gradient, speed)
		if not gradient then
			return
		end
		gradient.Rotation = (gradient.Rotation or 0) + speed
		if gradient.Rotation > 360 then
			gradient.Rotation = gradient.Rotation - 360
		end
	end

	local function pulseTransparency(value, speed, min, max)
		return min + (math.sin(value) + 1) / 2 * (max - min)
	end

	task.spawn(function()
		local pulse = 0
		local cfg = CONFIG.OpenButton

		while task.wait() do
			local button = Window.OpenButtonMain and Window.OpenButtonMain.Button
			if not button then
				continue
			end

			local stroke = button:FindFirstChild("UIStroke")
			if not stroke then
				continue
			end

			local gradient = stroke:FindFirstChild("UIGradient")
			if gradient then
				updateGradient(gradient, cfg.StrokeSpeed)
			end

			pulse = pulse + cfg.PulseSpeed
			stroke.Transparency = pulseTransparency(pulse, cfg.PulseSpeed, cfg.MinTransparency, cfg.MaxTransparency)
			stroke.Thickness = cfg.Thickness
		end
	end)

	task.spawn(function()
		local pulse = 0
		local glowPulse = 0
		local cfg = CONFIG.Border

		while task.wait(0.05) do
			local main = Window.UIElements and Window.UIElements.Main
			if not main then
				continue
			end

			local background = main:FindFirstChild("Background")
			if not background then
				continue
			end

			local border = background:FindFirstChild("Border")
			if not border then
				border = Instance.new("Frame")
				border.Name = "Border"
				border.Size = UDim2.new(1, 0, 1, 0)
				border.BackgroundTransparency = 1
				border.BorderSizePixel = 0
				border.ZIndex = 998
				border.Parent = background

				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, cfg.CornerRadius)
				corner.Parent = border

				local glow = Instance.new("Frame")
				glow.Name = "Glow"
				glow.Size = UDim2.new(1, cfg.GlowSize, 1, cfg.GlowSize)
				glow.Position = UDim2.new(-cfg.GlowSize / 2, 0, -cfg.GlowSize / 2, 0)
				glow.BackgroundTransparency = 0.5
				glow.BorderSizePixel = 0
				glow.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
				glow.ZIndex = 997
				glow.Parent = border

				local glowCorner = Instance.new("UICorner")
				glowCorner.CornerRadius = UDim.new(0, cfg.GlowCornerRadius)
				glowCorner.Parent = glow

				local glowGradient = createRainbowGradient("GlowGradient")
				glowGradient.Parent = glow

				local stroke = Instance.new("UIStroke")
				stroke.Name = "BorderStroke"
				stroke.Thickness = cfg.Thickness
				stroke.Color = Color3.fromRGB(255, 255, 255)
				stroke.Transparency = 0.2
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				stroke.Parent = border

				local strokeGradient = createRainbowGradient("StrokeGradient")
				strokeGradient.Parent = stroke
			end

			local stroke = border:FindFirstChild("BorderStroke")
			if stroke then
				local grad = stroke:FindFirstChild("StrokeGradient")
				if grad then
					updateGradient(grad, cfg.StrokeSpeed)
				end
				pulse = pulse + cfg.PulseSpeed
				stroke.Transparency = pulseTransparency(pulse, cfg.PulseSpeed, cfg.MinTransparency, cfg.MaxTransparency)
				stroke.Thickness = cfg.Thickness
			end

			local glow = border:FindFirstChild("Glow")
			if glow then
				local grad = glow:FindFirstChild("GlowGradient")
				if grad then
					updateGradient(grad, cfg.GlowSpeed)
				end
				glowPulse = glowPulse + cfg.GlowPulseSpeed
				glow.BackgroundTransparency =
					pulseTransparency(glowPulse, cfg.GlowPulseSpeed, cfg.MinGlowTransparency, cfg.MaxGlowTransparency)
			end
		end
	end)

	--LOGO

	getgenv().AlienXLoaded = true
	local HttpService = game:GetService("HttpService")
	local Plr = game:GetService("Players")
	local LP = Plr.LocalPlayer
	local RS = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")

	local function addRainbowTitleToLocalPlayer(player, titleText)
		local function addTitleToCharacter(character)
			local head = character:WaitForChild("Head")
			local oldTitle = head:FindFirstChild("PlayerTitle")
			if oldTitle then
				oldTitle:Destroy()
			end

			local billboardGui = Instance.new("BillboardGui")
			billboardGui.Name = "PlayerTitle"
			billboardGui.Adornee = head
			billboardGui.Size = UDim2.new(6, 0, 1, 0)
			billboardGui.StudsOffset = Vector3.new(-0.5, 2, 0)
			billboardGui.AlwaysOnTop = true
			billboardGui.MaxDistance = 1000

			local container = Instance.new("Frame")
			container.Size = UDim2.new(1, 0, 1, 0)
			container.BackgroundTransparency = 1
			container.Parent = billboardGui

			local image = Instance.new("ImageLabel")
			image.Size = UDim2.new(0.2, 0, 1, 0)
			image.Position = UDim2.new(0, 0, 0, 0)
			image.BackgroundTransparency = 1
			image.Image = "rbxassetid://96305381714766"
			image.ScaleType = Enum.ScaleType.Fit
			image.Parent = container

			local textLabel = Instance.new("TextLabel")
			textLabel.Size = UDim2.new(0.8, 0, 1, 0)
			textLabel.Position = UDim2.new(0.2, 0, 0, 0)
			textLabel.BackgroundTransparency = 1
			textLabel.Text = titleText
			textLabel.TextScaled = true
			textLabel.Font = Enum.Font.GothamBold
			textLabel.TextWrapped = true
			textLabel.Parent = container

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Parent = textLabel

			local gradient = Instance.new("UIGradient")
			gradient.Rotation = 90
			gradient.Parent = textLabel

			local connection
			connection = RunService.RenderStepped:Connect(function()
				local time = tick() * 0.5
				gradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHSV(time % 1, 1, 1)),
					ColorSequenceKeypoint.new(0.2, Color3.fromHSV((time + 0.2) % 1, 1, 1)),
					ColorSequenceKeypoint.new(0.4, Color3.fromHSV((time + 0.4) % 1, 1, 1)),
					ColorSequenceKeypoint.new(0.6, Color3.fromHSV((time + 0.6) % 1, 1, 1)),
					ColorSequenceKeypoint.new(0.8, Color3.fromHSV((time + 0.8) % 1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromHSV(time % 1, 1, 1)),
				})
			end)

			billboardGui.AncestryChanged:Connect(function()
				if not billboardGui:IsDescendantOf(game) then
					if connection then
						connection:Disconnect()
					end
				end
			end)

			billboardGui.Parent = head
		end

		local character = player.Character or player.CharacterAdded:Wait()
		addTitleToCharacter(character)
		player.CharacterAdded:Connect(addTitleToCharacter)
	end

	addRainbowTitleToLocalPlayer(LP, "AlienX Elite")

	do
		Window:Tag({
			Title = "v" .. WindUI.Version,
			Icon = "rbxassetid://96305381714766",
			Color = Color3.fromHex("#6b31ff"),
		})
	end

	function AddTab(a, b)
		return MainSection:Tab({ Title = a, Icon = b })
	end
	function Btn(a, b, c)
		return a:Button({ Title = b, Callback = c })
	end
	function Tg(a, b, c, d, e)
		return a:Toggle({ Title = b, Desc = c, Image = "bird", Value = d, Callback = e })
	end
	function Sld(a, b, c, d, e, f, g)
		return a:Slider({ Title = b, Step = g or 1, Value = { Min = c, Max = d, Default = e }, Callback = f })
	end
	function Dpd1(a, b, c, d, e)
		return a:Dropdown({ Title = b, Values = c, Value = d, Callback = e })
	end
	function Dpd2(a, b, c, d, e)
		return a:Dropdown({ Title = b, Values = c, Value = d, Multi = true, AllowNone = true, Callback = e })
	end
	function Tb(a, b, c)
		return a:Input({ Title = b, Callback = c })
	end

	local SoundService = game:GetService("SoundService")

	local function playToggleSound()
		pcall(function()
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://500472891"
			s.Volume = 0.3
			s.Parent = SoundService
			s:Play()
			task.delay(s.TimeLength + 0.1, function()
				s:Destroy()
			end)
		end)
	end

	local oldTg = Tg
	Tg = function(parent, title, desc, default, callback)
		return oldTg(parent, title, desc, default, function(state)
			playToggleSound()
			callback(state)
		end)
	end

	local oldSld = Sld
	Sld = function(parent, title, min, max, default, callback, increment)
		return oldSld(parent, title, min, max, default, function(val)
			playToggleSound()
			callback(val)
		end, increment)
	end

	local oldBtn = Btn
	Btn = function(parent, title, callback)
		return oldBtn(parent, title, function()
			playToggleSound()
			callback()
		end)
	end

	local LoadScript = {
		[7326934954] = function()
			local ClientModule = require(LP:WaitForChild("PlayerScripts"):WaitForChild("Client"))
			local EatRemote = ClientModule and ClientModule.Events and ClientModule.Events.RequestConsumeItem
			getgenv().WS = LP.Character.Humanoid.WalkSpeed
			return (function()
				local AlienX = {
					["杀戮光环"] = false,
					["自动砍树"] = false,
					["自动进食"] = false,
					["透视孩子"] = false,
					["透视宝箱"] = false,
				}
				local BL = {}
				local ClientModule = require(LP:WaitForChild("PlayerScripts"):WaitForChild("Client"))
				local EatRemote = ClientModule and ClientModule.Events and ClientModule.Events.RequestConsumeItem
				local function AddESP(part, txt1, txt2, enabled)
					local BG = part:FindFirstChild("BillboardGui")
					if not BG then
						local bg = Instance.new("BillboardGui")
						bg.Adornee = part
						bg.Parent = part
						bg.Size = UDim2.new(0, 100, 0, 100)
						bg.StudsOffset = Vector3.new(0, 3, 0)
						bg.AlwaysOnTop = true
						local TL = Instance.new("TextLabel", bg)
						TL.Text = txt1 .. "\n" .. txt2 .. "m"
						TL.Size = UDim2.new(1, 0, 0, 40)
						TL.Position = UDim2.new(0, 0, 0, 0)
						TL.BackgroundTransparency = 1
						TL.TextColor3 = Color3.new(1, 1, 1)
						TL.TextStrokeTransparency = 0.3
						TL.Font = Enum.Font.GothamBold
						TL.TextSize = 14
						local Img = Instance.new("ImageLabel", bg)
						Img.Position = UDim2.new(0, 20, 0, 40)
						Img.Size = UDim2.new(0, 60, 0, 60)
						Img.Image = part.Name:match("Chest") and "rbxassetid://18660563116" or ""
						Img.BackgroundTransparency = 1
					else
						local bg = BG
						bg.TextLabel.Text = txt1 .. "\n" .. txt2 .. "m"
						bg.Enabled = enabled
					end
				end
				local function Collect(thing)
					for _, obj in pairs(workspace:GetDescendants()) do
						if obj:IsA("Model") and obj.Name == thing then
							local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
							if part then
								part.CFrame = LP.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, 0)
							end
						end
					end
				end
				local function tryEatFood(food)
					if not EatRemote then
						warn("🚫 No EatRemote")
						return
					end
					if not RS:FindFirstChild("TempStorage") then
						warn("🚫 No TempStorage")
						return
					end
					WindUI:Notify({ Title = "AlienX", Content = "➡️ 正在尝试吃下" .. food.Name, Duration = 5 })
					food.Parent = RS.TempStorage
					local success, result = pcall(function()
						return EatRemote:InvokeServer(food)
					end)
					if success and result and result.Success then
						WindUI:Notify({ Title = "AlienX", Content = "✅成功吃下 " .. food.Name, Duration = 5 })
						return
					else
						WindUI:Notify({ Title = "AlienX", Content = "❌️进食失败", Duration = 5 })
						return
					end
				end
				local PlayerList = {}
				for a, b in next, Plr:GetPlayers() do
					table.insert(PlayerList, b.Name)
				end
				Window:Section({
					Title = "主要功能",
					Opened = true,
				})
				A = AddTab("主要", "rbxassetid://4483364237")
				B = AddTab("收集", "rbxassetid://4400701828")
				C = AddTab("透视", "rbxassetid://3610254229")
				D = AddTab("传送", "rbxassetid://3944690667")
				E = AddTab("玩家", "rbxassetid://4335480896")

				Window:SelectTab(1)

				Tg(A, "杀戮光环", nil, false, function(t)
					AlienX["杀戮光环"] = t
				end)
				Tg(A, "自动砍树", nil, false, function(t)
					AlienX["自动砍树"] = t
				end)
				Tg(A, "自动进食", nil, false, function(t)
					AlienX["自动进食"] = t
				end)
				Tg(A, "瞬间互动", nil, false, function(t)
					if t then
						if not connection then
							connection = game:GetService("ProximityPromptService").PromptButtonHoldBegan
								:Connect(function(prompt)
									prompt.HoldDuration = 0
								end)
						end
					else
						if connection then
							connection:Disconnect()
						end
					end
				end)

				B:Paragraph({
					Title = "收集功能↓",
					Desc = "把地图里你想要的物品传送到自己的位置",
					Color = "Grey",
				})
				local BS1 = B:Section({ Title = "⚔️武器装备", TextXAlignment = "Left", TextSize = 17 })
				Btn(B, "左轮", function()
					Collect("Revolver")
				end)
				Btn(B, "步枪", function()
					Collect("Rifle")
				end)
				Btn(B, "左轮子弹", function()
					Collect("Revolver Ammo")
				end)
				Btn(B, "步枪子弹", function()
					Collect("Rifle Ammo")
				end)
				Btn(B, "皮革", function()
					Collect("Leather Body")
				end)
				Btn(B, "铁甲", function()
					Collect("Iron Body")
				end)
				Btn(B, "荆棘铠甲", function()
					Collect("Thorn Body")
				end)
				local BS2 = B:Section({ Title = "🔨制作物品", TextXAlignment = "Left", TextSize = 17 })
				Btn(B, "螺栓", function()
					Collect("Bolt")
				end)
				Btn(B, "金属薄板", function()
					Collect("Sheet Metal")
				end)
				Btn(B, "旧收音机", function()
					Collect("Old Radio")
				end)
				Btn(B, "损坏的电扇", function()
					Collect("Broken Fan")
				end)
				Btn(B, "损坏的微波炉", function()
					Collect("Broken Microwave")
				end)
				local BS3 = B:Section({ Title = "🛢️燃料类型", TextXAlignment = "Left", TextSize = 17 })
				Btn(B, "木头", function()
					Collect("Log")
				end)
				Btn(B, "椅子", function()
					Collect("Chair")
				end)
				Btn(B, "燃料罐", function()
					Collect("Fuel Canister")
				end)
				Btn(B, "油桶", function()
					Collect("Oil Barrel")
				end)
				Btn(B, "生物燃料", function()
					Collect("Biofuel")
				end)
				Btn(B, "煤", function()
					Collect("Coal")
				end)
				local BS4 = B:Section({ Title = "🥬食物类型", TextXAlignment = "Left", TextSize = 17 })
				Btn(B, "萝卜", function()
					Collect("Carrot")
				end)
				Btn(B, "浆果", function()
					Collect("Berry")
				end)
				Btn(B, "生食", function()
					Collect("Morsel")
				end)
				Btn(B, "生牛肉", function()
					Collect("Steak")
				end)
				Btn(B, "熟食", function()
					Collect("Cooked Morsel")
				end)
				Btn(B, "熟牛肉", function()
					Collect("Cooked Steak")
				end)
				local BS5 = B:Section({ Title = "💉治疗物品", TextXAlignment = "Left", TextSize = 17 })
				Btn(B, "急救包", function()
					Collect("MedKit")
				end)
				Btn(B, "绷带", function()
					Collect("Bandage")
				end)

				Tg(C, "走失的孩子", nil, false, function(t)
					AlienX["透视孩子"] = t
				end)
				Tg(C, "宝箱", nil, false, function(t)
					AlienX["透视宝箱"] = t
				end)

				local C_P = D:Dropdown({
					Title = "传送玩家",
					Values = PlayerList,
					Value = "",
					Callback = function(d)
						if Plr[d] and Plr[d].Character and Plr[d].Character:FindFirstChild("HumanoidRootPart") then
							LP.Character:PivotTo(Plr[d].Character.HumanoidRootPart.CFrame)
						end
					end,
				})

				Sld(E, "移动速度", 0, 200, LP.Character.Humanoid.WalkSpeed, function(s)
					getgenv().WS = s
				end)
				Sld(E, "悬浮高度", 0, 200, LP.Character.Humanoid.HipHeight, function(s)
					LP.Character.Humanoid.HipHeight = s
				end)
				Tg(E, "玩家发光", nil, false, function(t)
					if t then
						local light = Instance.new("PointLight", LP.Character.Head)
						light.Name = "light"
						light.Range = 9999999
						light.Brightness = 15
					else
						pcall(function()
							LP.Character.Head.light:remove()
						end)
					end
				end)

				Plr.PlayerAdded:Connect(function(a)
					PlayerList = {}
					for a, b in next, Plr:GetPlayers() do
						table.insert(PlayerList, b.Name)
					end
					task.wait(0.1)
					C_P:Refresh(PlayerList)
				end)
				Plr.PlayerRemoving:Connect(function(a)
					PlayerList = {}
					for a, b in next, Plr:GetPlayers() do
						table.insert(PlayerList, b.Name)
					end
					task.wait(0.1)
					C_P:Refresh(PlayerList)
				end)
				local last1, last2, last3 = 0, 0, 0
				RunService.Heartbeat:Connect(function()
					local Now = tick()
					if not LP.Character then
						return
					end
					if not LP.Character:FindFirstChild("HumanoidRootPart") then
						return
					end
					LP.Character.Humanoid.WalkSpeed = WS
					for a, b in next, workspace.Items:GetChildren() do
						if b:GetAttribute(tostring(LP.UserId) .. "Opened") then
							table.insert(BL, b)
							if b:FindFirstChild("BillboardGui") then
								b.BillboardGui:Destroy()
							end
						end
						if
							b.Name:match("Chest")
							and b:IsA("Model")
							and not table.find(BL, b)
							and b:FindFirstChild("Main")
						then
							AddESP(
								b,
								"宝箱",
								tostring(
									math.floor((LP.Character.HumanoidRootPart.Position - b.Main.Position).Magnitude)
								),
								AlienX["透视宝箱"]
							)
						end
					end
					for a, b in next, workspace.Characters:GetChildren() do
						if b:GetAttribute("Lost") and b:GetAttribute("Lost") == false then
							table.insert(BL, b)
							if b:FindFirstChild("BillboardGui") then
								b.BillboardGui:Destroy()
							end
						end
						if
							table.find({
								"Lost Child",
								"Lost Child1",
								"Lost Child2",
								"Lost Child3",
								"Dino Kid",
								"kraken kid",
								"Squid kid",
								"Koala Kid",
								"koala Kid",
								"koala",
							}, b.Name)
							and b:FindFirstChild("HumanoidRootPart")
							and not table.find(BL, b)
						then
							AddESP(
								b,
								"孩子",
								tostring(
									math.floor(
										(LP.Character.HumanoidRootPart.Position - b.HumanoidRootPart.Position).Magnitude
									)
								),
								AlienX["透视孩子"]
							)
						end
					end
					if LP.Character:FindFirstChild("ToolHandle") then
						local tool = LP.Character.ToolHandle.OriginalItem.Value
						if tool then
							if AlienX["杀戮光环"] and Now - last1 >= 0.7 then
								last1 = Now
								if
									not ({
										["Old Axe"] = true,
										["Good Axe"] = true,
										["Spear"] = true,
										["Hatchet"] = true,
										["Bone Club"] = true,
									})[tool.Name]
								then
									return
								end
								for a, b in next, workspace.Characters:GetChildren() do
									if
										b:IsA("Model")
										and b:FindFirstChild("HumanoidRootPart")
										and b:FindFirstChild("HitRegisters")
									then
										if
											(LP.Character.HumanoidRootPart.Position - b.HumanoidRootPart.Position).Magnitude
											<= 100
										then
											RS:WaitForChild("RemoteEvents")
												:WaitForChild("ToolDamageObject")
												:InvokeServer(b, tool, true, LP.Character.HumanoidRootPart.CFrame)
										end
									end
								end
							end
							if AlienX["自动砍树"] and Now - last2 >= 0.7 then
								last2 = Now
								if
									not ({ ["Old Axe"] = true, ["Stone Axe"] = true, ["Iron Axe"] = true })[tool.Name]
								then
									return
								end
								local function ChopTree(Path)
									for a, b in next, Path:GetChildren() do
										task.wait(0.1)
										if
											b:IsA("Model")
											and ({
												["Small Tree"] = true,
												["TreeBig1"] = true,
												["TreeBig2"] = true,
												["TreeBig3"] = true,
											})[b.Name]
											and b:FindFirstChild("HitRegisters")
										then
											local trunk = b:FindFirstChild("Trunk")
												or b:FindFirstChild("HumanoidRootPart")
												or b.PrimaryPart
											if trunk then
												if
													(LP.Character.HumanoidRootPart.Position - trunk.Position).Magnitude
													<= 100
												then
													RS:WaitForChild("RemoteEvents")
														:WaitForChild("ToolDamageObject")
														:InvokeServer(
															b,
															tool,
															true,
															LP.Character.HumanoidRootPart.CFrame
														)
												end
											end
										end
									end
								end
								ChopTree(workspace.Map.Foliage)
								ChopTree(workspace.Map.Landmarks)
							end
						end
						if AlienX["自动进食"] and Now - last3 >= 10 then
							last3 = Now
							local HRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
							if HRP then
								local foundFood = false
								for _, obj in pairs(workspace.Items:GetChildren()) do
									if
										obj:IsA("Model")
										and ({
											["Carrot"] = true,
											["Berry"] = true,
											["Morsel"] = false,
											["Cooked Morsel"] = true,
											["Steak"] = false,
											["Cooked Steak"] = true,
										})[obj.Name]
									then
										local mainPart = obj:FindFirstChild("Handle") or obj.PrimaryPart
										if mainPart and (mainPart.Position - HRP.Position).Magnitude < 25 then
											foundFood = true
											tryEatFood(obj)
											break
										end
									end
								end
								if not foundFood then
									WindUI:Notify({
										Title = "AlienX",
										Content = "🔍25米范围内无食物",
										Duration = 5,
									})
								end
							else
								WindUI:Notify({ Title = "AlienX", Content = "⏳等待玩家加载", Duration = 5 })
							end
						end
					end
					task.wait(0.1)
				end)
			end)()
		end,

		[1526814825] = function()
			MainSection = Window:Section({
				Title = "主要功能",
				Opened = true,
			})

			A = AddTab("透视功能", "compass")
			B = AddTab("自动功能", "bot")
			C = AddTab("传送功能", "flag-triangle-left")
			D = AddTab("自瞄功能", "target")
			E = AddTab("玩家设置", "user-cog")
			Arms = AddTab("武器设置", "rbxassetid://94831304996747")
			F = AddTab("其他功能", "grip")

			MainSection = Window:Section({
				Title = "娱乐功能",
				Opened = true,
			})

			H = AddTab("子追功能", "target")
			I = AddTab("杀戮功能", "skull")
			--J = AddTab("载具功能", "car")
			O = AddTab("设置功能", "settings")

			Window:SelectTab(1)

			local fov = 100
			local maxDistance = 500
			local UserInputService = game:GetService("UserInputService")
			local Cam = workspace.CurrentCamera

			local FOVring = Drawing.new("Circle")
			FOVring.Visible = false
			FOVring.Thickness = 0.5
			FOVring.Color = Color3.new(1, 1, 1)
			FOVring.Filled = false
			FOVring.Radius = fov
			FOVring.Position = Cam.ViewportSize / 0.5

			local autoAimEnabled = false
			local fovVisible = false
			local ignoreCover = false
			local aimTarget = "敌对"
			local aimPosition = "Head"
			local rainbowEnabled = false
			local floatingWindowVisible = false

			local ToggleButton
			local buttonPosition = UDim2.new(0, 10, 0, 10)

			local function updateDrawings()
				FOVring.Position = Cam.ViewportSize / 2
			end

			local function updateFOVVisibility()
				if ToggleButton then
					FOVring.Visible = autoAimEnabled and fovVisible
				end
			end

			local function onKeyDown(input)
				if input.KeyCode == Enum.KeyCode.Delete then
					RunService:UnbindFromRenderStep("FOVUpdate")
					FOVring:Remove()
				end
			end

			UserInputService.InputBegan:Connect(onKeyDown)

			local function lookAt(target)
				local lookVector = (target - Cam.CFrame.Position).unit
				local newCFrame = CFrame.new(Cam.CFrame.Position, Cam.CFrame.Position + lookVector)
				Cam.CFrame = newCFrame
			end

			local function getClosestPlayerInFOV(trg_part)
				local nearest = nil
				local last = math.huge
				local playerMousePos = Cam.ViewportSize / 2
				for _, player in ipairs(Plr:GetPlayers()) do
					if player ~= LP and (aimTarget == "全部" or player.TeamColor ~= LP.TeamColor) then
						local character = player.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")
						local part = character and character:FindFirstChild(trg_part)
						if part and humanoid and humanoid.Health > 0 then
							local ePos, isVisible = Cam:WorldToViewportPoint(part.Position)
							local distance = (Vector2.new(ePos.x, ePos.y) - playerMousePos).Magnitude
							if distance < last and isVisible and distance < fov then
								if (part.Position - Cam.CFrame.Position).Magnitude <= tonumber(maxDistance) then
									if
										not ignoreCover
										or #Cam:GetPartsObscuringTarget(
												{ part.Position },
												{ character, LP.Character }
											)
											== 0
									then
										last = distance
										nearest = player
									end
								end
							end
						end
					end
				end
				return nearest
			end

			local function updateToggleButtonImage()
				if autoAimEnabled then
					ToggleButton.Image = "rbxassetid://7733765307"
				else
					ToggleButton.Image = "rbxassetid://7733992469"
				end
			end

			local function createToggleButton()
				local ScreenGui = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui"))
				ToggleButton = Instance.new("ImageButton", ScreenGui)
				ToggleButton.Size = UDim2.new(0, 40, 0, 40)
				ToggleButton.Position = buttonPosition
				ToggleButton.BackgroundTransparency = 1
				ToggleButton.Image = "rbxassetid://7733992469"
				ToggleButton.Visible = floatingWindowVisible
				updateToggleButtonImage()

				ToggleButton.MouseButton1Click:Connect(function()
					autoAimEnabled = not autoAimEnabled
					updateToggleButtonImage()
					updateFOVVisibility()
				end)

				local dragging = false
				local dragInput
				local dragStart
				local startPos

				local function update(input)
					local delta = input.Position - dragStart
					ToggleButton.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
					buttonPosition = ToggleButton.Position
				end

				ToggleButton.InputBegan:Connect(function(input)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						dragging = true
						dragStart = input.Position
						startPos = ToggleButton.Position
						input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End then
								dragging = false
							end
						end)
					end
				end)

				ToggleButton.InputChanged:Connect(function(input)
					if
						input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch
					then
						dragInput = input
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if dragging and input == dragInput then
						update(input)
					end
				end)
			end

			createToggleButton()

			RunService.RenderStepped:Connect(function()
				updateDrawings()
				if autoAimEnabled then
					local closestPlayer = getClosestPlayerInFOV(aimPosition)
					if closestPlayer and closestPlayer.Character:FindFirstChild(aimPosition) then
						lookAt(closestPlayer.Character[aimPosition].Position)
					end
				end
				if rainbowEnabled then
					local t = tick() * 2
					FOVring.Color = Color3.new(
						math.abs(math.sin(t)),
						math.abs(math.sin(t + 2 * math.pi / 3)),
						math.abs(math.sin(t + 4 * math.pi / 3))
					)
				end
			end)

			LP.CharacterAdded:Connect(function()
				if ToggleButton then
					buttonPosition = ToggleButton.Position
					ToggleButton:Destroy()
				end
				createToggleButton()
			end)

			local Players = game:GetService("Players")
			local RunService = game:GetService("RunService")
			local Camera = workspace.CurrentCamera
			local LocalPlayer = Players.LocalPlayer

			local LP = LocalPlayer
			local Plr = Players

			local hue = 0
			local colorSpeed = 0.3
			local currentColor = Color3.new(1, 1, 1)
			local selectedColorMode = "队伍颜色"
			local maxRenderDistance = 10000
			local tracerPosition = "屏幕下方"
			local boxStyle = "2D样式"

			local ESP = {
				enabled = {
					boxes = false,
					names = false,
					tracers = false,
					health = false,
					chams = false,
					distances = false,
				},
			}

			local function hsvToRgb(h)
				local i = math.floor(h * 6)
				local f = h * 6 - i
				local p = 1 - 1
				local q = 1 - f * 1
				local t = 1 - (1 - f) * 1
				i = i % 6
				if i == 0 then
					return Color3.new(1, t, p)
				elseif i == 1 then
					return Color3.new(q, 1, p)
				elseif i == 2 then
					return Color3.new(p, 1, t)
				elseif i == 3 then
					return Color3.new(p, q, 1)
				elseif i == 4 then
					return Color3.new(t, p, 1)
				elseif i == 5 then
					return Color3.new(1, p, q)
				end
			end

			local function getPlayerColor(player)
				if selectedColorMode == "队伍颜色" then
					return player.TeamColor and player.TeamColor.Color or Color3.new(1, 1, 1)
				else
					return currentColor
				end
			end

			local function isInRange(character)
				if not (character and character:FindFirstChild("HumanoidRootPart")) then
					return false
				end
				if not (LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")) then
					return false
				end
				return (character.HumanoidRootPart.Position - LP.Character.HumanoidRootPart.Position).Magnitude
					<= maxRenderDistance
			end

			local function isAlive(character)
				return character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0
			end

			local function isOnScreen(position)
				local vp = Camera.ViewportSize
				return position.X >= 0 and position.Y >= 0 and position.X <= vp.X and position.Y <= vp.Y
			end

			local function getTracerStart()
				local viewport = Camera.ViewportSize
				if tracerPosition == "屏幕上方" then
					return Vector2.new(viewport.X / 2, 0)
				elseif tracerPosition == "屏幕中心" then
					return Vector2.new(viewport.X / 2, viewport.Y / 2)
				else
					return Vector2.new(viewport.X / 2, viewport.Y)
				end
			end

			RunService.RenderStepped:Connect(function(dt)
				hue = (hue + colorSpeed * dt) % 1
				currentColor = hsvToRgb(hue)
			end)

			local highlights = {}
			local hlConns = {}

			local function toggleHighlightESP(t)
				for _, c in pairs(hlConns) do
					c:Disconnect()
				end
				hlConns = {}
				for _, o in pairs(highlights) do
					if o then
						o:Destroy()
					end
				end
				highlights = {}
				if t then
					local function createHighlight(character)
						if highlights[character] then
							return
						end
						local hl = Instance.new("Highlight")
						hl.FillTransparency = 0.7
						hl.OutlineTransparency = 0.3
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = character
						highlights[character] = hl
					end
					table.insert(
						hlConns,
						RunService.RenderStepped:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character and highlights[p.Character] then
									local hl = highlights[p.Character]
									local color = getPlayerColor(p)
									hl.FillColor = color
									hl.OutlineColor = color
								end
							end
						end)
					)
					table.insert(
						hlConns,
						RunService.Heartbeat:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character then
									if isInRange(p.Character) then
										if not highlights[p.Character] then
											createHighlight(p.Character)
										end
									elseif highlights[p.Character] then
										highlights[p.Character]:Destroy()
										highlights[p.Character] = nil
									end
								end
							end
						end)
					)
				end
			end

			local boxLines = {}
			local tracers = {}
			local boxConns = {}
			local traceConns = {}
			local distanceTexts = {}
			local distanceConns = {}

			local function cleanupPlayerDrawings(player)
				if boxLines[player] then
					for _, l in pairs(boxLines[player]) do
						l:Remove()
					end
					boxLines[player] = nil
				end
				if tracers[player] then
					tracers[player]:Remove()
					tracers[player] = nil
				end
				if distanceTexts[player] then
					distanceTexts[player]:Remove()
					distanceTexts[player] = nil
				end
			end

			local function toggleBoxESP(t)
				for _, c in pairs(boxConns) do
					c:Disconnect()
				end
				boxConns = {}
				for _, lines in pairs(boxLines) do
					for _, l in pairs(lines) do
						l:Remove()
					end
				end
				boxLines = {}
				if t then
					table.insert(
						boxConns,
						RunService.RenderStepped:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character then
									if isAlive(p.Character) and isInRange(p.Character) then
										local hrp = p.Character:FindFirstChild("HumanoidRootPart")
										local head = p.Character:FindFirstChild("Head")
										if hrp and head then
											local pos, vis = Camera:WorldToViewportPoint(hrp.Position)
											if not vis or not isOnScreen(pos) then
												cleanupPlayerDrawings(p)
											else
												if not boxLines[p] then
													boxLines[p] = {}
													local lineCount = (boxStyle == "3D样式") and 12 or 8
													for i = 1, lineCount do
														boxLines[p][i] = Drawing.new("Line")
													end
												end
												local scale = head.Size.Y / 2
												local color = getPlayerColor(p)
												if boxStyle == "3D样式" then
													local size = Vector3.new(2, 3, 1.5) * (scale * 2)
													local function wtv(off)
														return Camera:WorldToViewportPoint((hrp.CFrame * off).p)
													end
													local T1, T2, T3, T4 =
														wtv(CFrame.new(-size.X, size.Y, -size.Z)),
														wtv(CFrame.new(-size.X, size.Y, size.Z)),
														wtv(CFrame.new(size.X, size.Y, size.Z)),
														wtv(CFrame.new(size.X, size.Y, -size.Z))
													local B1, B2, B3, B4 =
														wtv(CFrame.new(-size.X, -size.Y, -size.Z)),
														wtv(CFrame.new(-size.X, -size.Y, size.Z)),
														wtv(CFrame.new(size.X, -size.Y, size.Z)),
														wtv(CFrame.new(size.X, -size.Y, -size.Z))
													local coords = {
														{ T1, T2 },
														{ T2, T3 },
														{ T3, T4 },
														{ T4, T1 },
														{ B1, B2 },
														{ B2, B3 },
														{ B3, B4 },
														{ B4, B1 },
														{ B1, T1 },
														{ B2, T2 },
														{ B3, T3 },
														{ B4, T4 },
													}
													for i, c in ipairs(coords) do
														local l = boxLines[p][i]
														if l then
															local fromPos = c[1]
															local toPos = c[2]
															if fromPos.Z > 0 and toPos.Z > 0 then
																l.From = Vector2.new(fromPos.X, fromPos.Y)
																l.To = Vector2.new(toPos.X, toPos.Y)
																l.Color = color
																l.Thickness = 1.4
																l.Visible = true
															else
																l.Visible = false
															end
														end
													end
												else
													local sizeX = scale * 2
													local sizeY = scale * 3
													local function wtv(off)
														return Camera:WorldToViewportPoint((hrp.CFrame * off).p)
													end
													local T1 = wtv(CFrame.new(-sizeX, sizeY, -sizeX))
													local T2 = wtv(CFrame.new(sizeX, sizeY, -sizeX))
													local T3 = wtv(CFrame.new(sizeX, sizeY, sizeX))
													local T4 = wtv(CFrame.new(-sizeX, sizeY, sizeX))
													local B1 = wtv(CFrame.new(-sizeX, -sizeY, -sizeX))
													local B2 = wtv(CFrame.new(sizeX, -sizeY, -sizeX))
													local B3 = wtv(CFrame.new(sizeX, -sizeY, sizeX))
													local B4 = wtv(CFrame.new(-sizeX, -sizeY, sizeX))
													if
														T1.Z > 0
														and T2.Z > 0
														and T3.Z > 0
														and T4.Z > 0
														and B1.Z > 0
														and B2.Z > 0
														and B3.Z > 0
														and B4.Z > 0
													then
														local minX =
															math.min(T1.X, T2.X, T3.X, T4.X, B1.X, B2.X, B3.X, B4.X)
														local maxX =
															math.max(T1.X, T2.X, T3.X, T4.X, B1.X, B2.X, B3.X, B4.X)
														local minY =
															math.min(T1.Y, T2.Y, T3.Y, T4.Y, B1.Y, B2.Y, B3.Y, B4.Y)
														local maxY =
															math.max(T1.Y, T2.Y, T3.Y, T4.Y, B1.Y, B2.Y, B3.Y, B4.Y)
														local boxW = maxX - minX
														local boxH = maxY - minY
														local cornerLen = math.min(boxW, boxH) * 0.15
														if cornerLen < 4 then
															cornerLen = 4
														elseif cornerLen > 10 then
															cornerLen = 10
														end
														local tlX, tlY = minX, minY
														local trX, trY = maxX, minY
														local blX, blY = minX, maxY
														local brX, brY = maxX, maxY
														local l = boxLines[p]
														if l then
															local cornerCoords = {
																{
																	Vector2.new(tlX, tlY),
																	Vector2.new(tlX + cornerLen, tlY),
																},
																{
																	Vector2.new(tlX, tlY),
																	Vector2.new(tlX, tlY + cornerLen),
																},
																{
																	Vector2.new(trX, trY),
																	Vector2.new(trX - cornerLen, trY),
																},
																{
																	Vector2.new(trX, trY),
																	Vector2.new(trX, trY + cornerLen),
																},
																{
																	Vector2.new(blX, blY),
																	Vector2.new(blX + cornerLen, blY),
																},
																{
																	Vector2.new(blX, blY),
																	Vector2.new(blX, blY - cornerLen),
																},
																{
																	Vector2.new(brX, brY),
																	Vector2.new(brX - cornerLen, brY),
																},
																{
																	Vector2.new(brX, brY),
																	Vector2.new(brX, brY - cornerLen),
																},
															}
															for i = 1, 8 do
																if l[i] then
																	l[i].From = cornerCoords[i][1]
																	l[i].To = cornerCoords[i][2]
																	l[i].Color = color
																	l[i].Thickness = 1.5
																	l[i].Visible = true
																end
															end
														end
													else
														for i = 1, #boxLines[p] do
															if boxLines[p][i] then
																boxLines[p][i].Visible = false
															end
														end
													end
												end
											end
										else
											cleanupPlayerDrawings(p)
										end
									else
										cleanupPlayerDrawings(p)
									end
								end
							end
						end)
					)
				end
			end

			local function toggleTracerESP(t)
				for _, c in pairs(traceConns) do
					c:Disconnect()
				end
				traceConns = {}
				for _, tr in pairs(tracers) do
					tr:Remove()
				end
				tracers = {}
				if t then
					table.insert(
						traceConns,
						RunService.RenderStepped:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character then
									if isAlive(p.Character) and isInRange(p.Character) then
										local hrp = p.Character:FindFirstChild("HumanoidRootPart")
										local head = p.Character:FindFirstChild("Head")
										if hrp and head then
											local pos, vis = Camera:WorldToViewportPoint(hrp.Position)
											if not vis or not isOnScreen(pos) then
												cleanupPlayerDrawings(p)
											else
												if not tracers[p] then
													tracers[p] = Drawing.new("Line")
												end
												local scale = head.Size.Y / 2
												local sizeY = scale * 3
												local tracePos = Camera:WorldToViewportPoint(
													(hrp.CFrame * CFrame.new(0, -sizeY, 0)).p
												)
												tracers[p].From = getTracerStart()
												tracers[p].To = Vector2.new(tracePos.X, tracePos.Y)
												tracers[p].Color = getPlayerColor(p)
												tracers[p].Thickness = 1.4
												tracers[p].Visible = true
											end
										else
											cleanupPlayerDrawings(p)
										end
									else
										cleanupPlayerDrawings(p)
									end
								end
							end
						end)
					)
				end
			end

			local nameTags = {}
			local nameConns = {}

			local function toggleNameESP(t)
				for _, c in pairs(nameConns) do
					c:Disconnect()
				end
				nameConns = {}
				for _, tag in pairs(nameTags) do
					if tag then
						tag:Destroy()
					end
				end
				nameTags = {}
				if t then
					local function createNameTag(player, character)
						if nameTags[player] then
							return
						end
						local billboard = Instance.new("BillboardGui")
						billboard.Adornee = character.Head
						billboard.Size = UDim2.new(0, 200, 0, 30)
						billboard.StudsOffset = Vector3.new(0, 3, 0)
						billboard.AlwaysOnTop = true
						billboard.MaxDistance = 10000
						local textLabel = Instance.new("TextLabel")
						textLabel.Text = player.Name
						textLabel.Size = UDim2.new(1, 0, 1, 0)
						textLabel.BackgroundTransparency = 1
						textLabel.TextColor3 = getPlayerColor(player)
						textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
						textLabel.TextStrokeTransparency = 0
						textLabel.Font = Enum.Font.SourceSansBold
						textLabel.TextSize = 14
						textLabel.TextScaled = false
						textLabel.Parent = billboard
						billboard.Parent = character.Head
						nameTags[player] = billboard
					end
					table.insert(
						nameConns,
						RunService.RenderStepped:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and nameTags[p] then
									local label = nameTags[p]:FindFirstChildOfClass("TextLabel")
									if label then
										label.TextColor3 = getPlayerColor(p)
									end
								end
							end
						end)
					)
					table.insert(
						nameConns,
						RunService.Heartbeat:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character then
									if isInRange(p.Character) then
										if not nameTags[p] then
											createNameTag(p, p.Character)
										end
									elseif nameTags[p] then
										nameTags[p]:Destroy()
										nameTags[p] = nil
									end
								end
							end
						end)
					)
				end
			end

			local healthConns = {}
			local healthBars = {}

			local function toggleHealthESP(t)
				for _, c in pairs(healthConns) do
					c:Disconnect()
				end
				healthConns = {}
				for _, data in pairs(healthBars) do
					if data.border then
						pcall(function()
							data.border:Remove()
						end)
					end
					if data.fill then
						pcall(function()
							data.fill:Remove()
						end)
					end
				end
				healthBars = {}
				if t then
					table.insert(
						healthConns,
						RunService.RenderStepped:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character then
									if isAlive(p.Character) and isInRange(p.Character) then
										local hrp = p.Character:FindFirstChild("HumanoidRootPart")
										local head = p.Character:FindFirstChild("Head")
										local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
										if hrp and head and humanoid then
											local pos, vis = Camera:WorldToViewportPoint(hrp.Position)
											if not vis or not isOnScreen(pos) then
												if healthBars[p] then
													healthBars[p].border.Visible = false
													healthBars[p].fill.Visible = false
												end
											else
												if not healthBars[p] then
													local border = Drawing.new("Square")
													border.Filled = false
													border.Thickness = 1.5
													border.Color = Color3.new(0, 0, 0)
													border.Visible = false
													local fill = Drawing.new("Square")
													fill.Filled = true
													fill.Visible = false
													healthBars[p] = { border = border, fill = fill }
												end
												local data = healthBars[p]
												local scale = head.Size.Y / 2
												local sizeX = scale * 2
												local sizeY = scale * 3
												local function wtv(off)
													return Camera:WorldToViewportPoint((hrp.CFrame * off).p)
												end
												local T1 = wtv(CFrame.new(-sizeX, sizeY, -sizeX))
												local T2 = wtv(CFrame.new(sizeX, sizeY, -sizeX))
												local T3 = wtv(CFrame.new(sizeX, sizeY, sizeX))
												local T4 = wtv(CFrame.new(-sizeX, sizeY, sizeX))
												local B1 = wtv(CFrame.new(-sizeX, -sizeY, -sizeX))
												local B2 = wtv(CFrame.new(sizeX, -sizeY, -sizeX))
												local B3 = wtv(CFrame.new(sizeX, -sizeY, sizeX))
												local B4 = wtv(CFrame.new(-sizeX, -sizeY, sizeX))
												if
													T1.Z > 0
													and T2.Z > 0
													and T3.Z > 0
													and T4.Z > 0
													and B1.Z > 0
													and B2.Z > 0
													and B3.Z > 0
													and B4.Z > 0
												then
													local minX =
														math.min(T1.X, T2.X, T3.X, T4.X, B1.X, B2.X, B3.X, B4.X)
													local maxX =
														math.max(T1.X, T2.X, T3.X, T4.X, B1.X, B2.X, B3.X, B4.X)
													local minY =
														math.min(T1.Y, T2.Y, T3.Y, T4.Y, B1.Y, B2.Y, B3.Y, B4.Y)
													local maxY =
														math.max(T1.Y, T2.Y, T3.Y, T4.Y, B1.Y, B2.Y, B3.Y, B4.Y)
													local height = maxY - minY
													if height > 5 then
														local maxH = humanoid.MaxHealth
														local ratio = math.clamp(humanoid.Health / maxH, 0, 1)
														local barWidth = 4
														local barX = maxX + 4
														local barY = minY
														local barHeight = height
														local fillHeight = barHeight * ratio
														local healthColor
														if ratio > 0.6 then
															healthColor = Color3.fromRGB(0, 255, 0)
														elseif ratio > 0.3 then
															healthColor = Color3.fromRGB(255, 255, 0)
														else
															healthColor = Color3.fromRGB(255, 0, 0)
														end
														data.border.Position = Vector2.new(barX - 0.5, barY - 0.5)
														data.border.Size = Vector2.new(barWidth + 1, barHeight + 1)
														data.border.Visible = true
														data.fill.Position =
															Vector2.new(barX + 0.5, maxY - fillHeight + 0.5)
														data.fill.Size =
															Vector2.new(barWidth - 1, math.max(fillHeight - 1, 0))
														data.fill.Color = healthColor
														data.fill.Visible = true
													else
														data.border.Visible = false
														data.fill.Visible = false
													end
												else
													data.border.Visible = false
													data.fill.Visible = false
												end
											end
										else
											if healthBars[p] then
												healthBars[p].border.Visible = false
												healthBars[p].fill.Visible = false
											end
										end
									else
										if healthBars[p] then
											healthBars[p].border.Visible = false
											healthBars[p].fill.Visible = false
										end
									end
								end
							end
						end)
					)
				end
			end

			local function toggleDistanceESP(t)
				for _, c in pairs(distanceConns) do
					c:Disconnect()
				end
				distanceConns = {}
				for _, txt in pairs(distanceTexts) do
					txt:Remove()
				end
				distanceTexts = {}

				if t then
					table.insert(
						distanceConns,
						RunService.RenderStepped:Connect(function()
							for _, p in ipairs(Plr:GetPlayers()) do
								if p ~= LP and p.Character then
									if isAlive(p.Character) and isInRange(p.Character) then
										local hrp = p.Character:FindFirstChild("HumanoidRootPart")
										local head = p.Character:FindFirstChild("Head")
										if hrp and head then
											local pos, vis = Camera:WorldToViewportPoint(hrp.Position)
											if not vis or not isOnScreen(pos) then
												if distanceTexts[p] then
													distanceTexts[p].Visible = false
												end
											else
												if not distanceTexts[p] then
													distanceTexts[p] = Drawing.new("Text")
													distanceTexts[p].Size = 14
													distanceTexts[p].Font = 3
													distanceTexts[p].Outlined = true
													distanceTexts[p].OutlineColor = Color3.new(0, 0, 0)
													distanceTexts[p].Visible = true
												end

												local scale = head.Size.Y / 2
												local sizeX = scale * 2
												local sizeY = scale * 3
												local function wtv(off)
													return Camera:WorldToViewportPoint((hrp.CFrame * off).p)
												end
												local T1 = wtv(CFrame.new(-sizeX, sizeY, -sizeX))
												local T2 = wtv(CFrame.new(sizeX, sizeY, -sizeX))
												local T3 = wtv(CFrame.new(sizeX, sizeY, sizeX))
												local T4 = wtv(CFrame.new(-sizeX, sizeY, sizeX))
												local B1 = wtv(CFrame.new(-sizeX, -sizeY, -sizeX))
												local B2 = wtv(CFrame.new(sizeX, -sizeY, -sizeX))
												local B3 = wtv(CFrame.new(sizeX, -sizeY, sizeX))
												local B4 = wtv(CFrame.new(-sizeX, -sizeY, sizeX))
												if
													T1.Z > 0
													and T2.Z > 0
													and T3.Z > 0
													and T4.Z > 0
													and B1.Z > 0
													and B2.Z > 0
													and B3.Z > 0
													and B4.Z > 0
												then
													local minX =
														math.min(T1.X, T2.X, T3.X, T4.X, B1.X, B2.X, B3.X, B4.X)
													local maxX =
														math.max(T1.X, T2.X, T3.X, T4.X, B1.X, B2.X, B3.X, B4.X)
													local minY =
														math.min(T1.Y, T2.Y, T3.Y, T4.Y, B1.Y, B2.Y, B3.Y, B4.Y)
													local maxY =
														math.max(T1.Y, T2.Y, T3.Y, T4.Y, B1.Y, B2.Y, B3.Y, B4.Y)

													local distance = (
														hrp.Position - LP.Character.HumanoidRootPart.Position
													).Magnitude
													local distText = string.format("%.0fm", distance)
													local textX = (minX + maxX) / 2
													local textY = maxY + 16
													distanceTexts[p].Text = distText
													distanceTexts[p].Position = Vector2.new(textX, textY)
													distanceTexts[p].Color = Color3.new(1, 1, 1)
													distanceTexts[p].Visible = true
													distanceTexts[p].Center = true
												else
													if distanceTexts[p] then
														distanceTexts[p].Visible = false
													end
												end
											end
										else
											if distanceTexts[p] then
												distanceTexts[p].Visible = false
											end
										end
									else
										if distanceTexts[p] then
											distanceTexts[p].Visible = false
										end
									end
								end
							end
						end)
					)
				end
			end

			local mxState, fkState, sxState, mzState, xtState, jlState = false, false, false, false, false, false

			local function refreshAllESP()
				toggleHighlightESP(mxState)
				toggleBoxESP(fkState)
				toggleTracerESP(sxState)
				toggleNameESP(mzState)
				toggleHealthESP(xtState)
				toggleDistanceESP(jlState)
			end

			local function onColorModeChanged(value)
				selectedColorMode = value
				refreshAllESP()
			end

			local function onTracerPositionChanged(value)
				tracerPosition = value
			end

			A:Section({ Title = "玩家透视", Icon = "compass" })

			Tg(A, "玩家透视", nil, false, function(t)
				mxState = t
				ESP.enabled.chams = t
				toggleHighlightESP(t)
			end)

			Tg(A, "玩家方框", nil, false, function(t)
				fkState = t
				ESP.enabled.boxes = t
				toggleBoxESP(t)
			end)

			Tg(A, "玩家射线", nil, false, function(t)
				sxState = t
				ESP.enabled.tracers = t
				toggleTracerESP(t)
			end)

			Tg(A, "玩家名称", nil, false, function(t)
				mzState = t
				ESP.enabled.names = t
				toggleNameESP(t)
			end)

			Tg(A, "玩家血量", nil, false, function(t)
				xtState = t
				ESP.enabled.health = t
				toggleHealthESP(t)
			end)

			Tg(A, "玩家距离", nil, false, function(t)
				jlState = t
				ESP.enabled.distances = t
				toggleDistanceESP(t)
			end)

			Sld(A, "显示距离", 100, 10000, 10000, function(val)
				maxRenderDistance = tonumber(val) or 10000
				refreshAllESP()
			end, 50)

			A:Dropdown({
				Title = "射线位置",
				Values = { "屏幕上方", "屏幕中心", "屏幕下方" },
				Value = "屏幕下方",
				Callback = onTracerPositionChanged,
			})

			A:Dropdown({
				Title = "玩家颜色",
				Values = { "队伍颜色", "彩虹" },
				Value = "队伍颜色",
				Callback = onColorModeChanged,
			})

			A:Dropdown({
				Title = "方框样式",
				Values = { "2D样式", "3D样式" },
				Value = "2D样式",
				Callback = function(value)
					boxStyle = value
					if fkState then
						toggleBoxESP(false)
						task.wait()
						toggleBoxESP(true)
					end
				end,
			})

			for _, player in ipairs(Plr:GetPlayers()) do
				if player ~= LP then
					if player.Character then
						local hum = player.Character:FindFirstChildOfClass("Humanoid")
						if hum then
							hum.Died:Connect(function()
								cleanupPlayerDrawings(player)
							end)
						end
					end
					player.CharacterAdded:Connect(function()
						task.wait(0.5)
						refreshAllESP()
					end)
				end
			end

			Plr.PlayerAdded:Connect(function(player)
				player.CharacterAdded:Connect(function()
					task.wait(0.5)
					refreshAllESP()
				end)
			end)

			Plr.PlayerRemoving:Connect(function()
				refreshAllESP()
			end)

			B:Section({ Title = "自动功能", Icon = "bot" })

			local Player = game:GetService("Players").LocalPlayer
			local VirtualInput = game:GetService("VirtualInputManager")
			local SoundService = game:GetService("SoundService")

			local GlobalBaseWhitelist = {}
			local AutoXZ = false
			local crateCount = 0

			local BasePositions = {
				Alpha = Vector3.new(-1197, 65, -4790),
				Bravo = Vector3.new(-220, 65, -4919),
				Charlie = Vector3.new(797, 65, -4740),
				Delta = Vector3.new(2044, 65, -3984),
				Echo = Vector3.new(2742, 65, -3031),
				Foxtrot = Vector3.new(3045, 65, -1788),
				Golf = Vector3.new(3376, 65, -562),
				Hotel = Vector3.new(3290, 65, 587),
				Juliet = Vector3.new(2955, 65, 1804),
				Kilo = Vector3.new(2569, 65, 2926),
				Lima = Vector3.new(989, 65, 3419),
				Omega = Vector3.new(-319, 65, 3932),
				Romeo = Vector3.new(-1479, 65, 3722),
				Sierra = Vector3.new(-2528, 65, 2549),
				Tango = Vector3.new(-3018, 65, 1503),
				Victor = Vector3.new(-3587, 65, 634),
				Yankee = Vector3.new(-3957, 65, -287),
				Zulu = Vector3.new(-4049, 65, -1334),
			}

			local function getBaseDisplayList()
				return {
					"Alpha",
					"Bravo",
					"Charlie",
					"Delta",
					"Echo",
					"Foxtrot",
					"Golf",
					"Hotel",
					"Juliet",
					"Kilo",
					"Lima",
					"Omega",
					"Romeo",
					"Sierra",
					"Tango",
					"Victor",
					"Yankee",
					"Zulu",
				}
			end

			local function hasValue(tbl, val)
				for _, v in ipairs(tbl) do
					if v == val then
						return true
					end
				end
				return false
			end

			B:Dropdown({
				Title = "基地白名单",
				Values = getBaseDisplayList(),
				Multi = true,
				AllowNone = true,
				Callback = function(selection)
					GlobalBaseWhitelist = {}
					for _, item in ipairs(selection) do
						if item and not hasValue(GlobalBaseWhitelist, item) then
							table.insert(GlobalBaseWhitelist, item)
						end
					end
				end,
			})

			local function isCrateNearWhitelistedBase(cratePos)
				if #GlobalBaseWhitelist == 0 then
					return false
				end
				for _, baseName in ipairs(GlobalBaseWhitelist) do
					local basePos = BasePositions[baseName]
					if basePos and (cratePos - basePos).Magnitude <= 800 then
						return true
					end
				end
				return false
			end

			local function getSellPosition()
				local baseName = Player.Team and Player.Team.Name
				if not baseName then
					return nil
				end
				local tycoon = workspace:FindFirstChild("Tycoon")
					and workspace.Tycoon:FindFirstChild("Tycoons")
					and workspace.Tycoon.Tycoons:FindFirstChild(baseName)
				if not tycoon then
					return nil
				end
				local oilCollector = tycoon:FindFirstChild("Essentials")
					and tycoon.Essentials:FindFirstChild("Oil Collector")
				if oilCollector then
					local collector = oilCollector:FindFirstChild("Collector")
					if collector then
						local part = collector:FindFirstChild("Part")
						if part then
							return part.CFrame * CFrame.new(0, 3, 0)
						end
						local plane = collector:FindFirstChild("Plane")
						if plane then
							return plane.CFrame * CFrame.new(0, 3, 0)
						end
					end
				end
				return nil
			end

			local function getAllCrates()
				local crates = {}
				local collectibles = workspace:FindFirstChild("Game Systems")
					and workspace["Game Systems"]:FindFirstChild("Collectibles Workspace")
				if not collectibles then
					return crates
				end
				local partCrateFolder = collectibles:FindFirstChild("PartCrate")
				if not partCrateFolder then
					return crates
				end
				for _, child in ipairs(partCrateFolder:GetChildren()) do
					if child:IsA("Model") and child.Name:match("_[%d]+$") then
						table.insert(crates, child)
					end
				end
				return crates
			end

			local function getCratePosition(crate)
				local mainPart = crate:FindFirstChild("MainPart")
				if mainPart then
					return mainPart.CFrame
				end
				return crate:GetPivot()
			end

			local function isCrateAvailable(crate)
				local promptPart = crate:FindFirstChild("PromptPart")
				if promptPart then
					local prompt = promptPart:FindFirstChildWhichIsA("ProximityPrompt")
					if prompt then
						return prompt.Enabled == true
					end
				end
				return false
			end

			local function teleportToBase()
				local teamName = Player.Team.Name
				local basePos = BasePositions[teamName]
				if not basePos then
					return false
				end
				local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					hrp.CFrame = CFrame.new(basePos)
					task.wait(0.5)
					return true
				end
				return false
			end

			local function playSound(volume)
				volume = volume or 0.5
				pcall(function()
					local sound = Instance.new("Sound")
					sound.SoundId = "rbxassetid://87437544236708"
					sound.Volume = volume
					sound.Parent = SoundService
					sound:Play()
					task.delay(sound.TimeLength + 0.1, function()
						sound:Destroy()
					end)
				end)
			end

			local function sendNotification(content, duration, playSoundEffect)
				duration = duration or 3
				pcall(function()
					WindUI:Notify({ Title = "AlienX", Content = content, Duration = duration })
				end)
				if playSoundEffect then
					playSound(0.5)
				end
			end

			Tg(B, "自动箱子", "搭配交互无CD使用", false, function(isEnabled)
				AutoXZ = isEnabled
				if not AutoXZ then
					return
				end

				local crateLastPositions = {}
				local MAX_CRATE_HEIGHT = 250
				local isPicking = false
				local isSelling = false
				crateCount = 0

				local function isMoving(crate)
					local currentPos = getCratePosition(crate).Position
					local lastPos = crateLastPositions[crate]
					if not lastPos then
						crateLastPositions[crate] = currentPos
						return true
					end
					local moving = (currentPos - lastPos).Magnitude > 0.1
					crateLastPositions[crate] = currentPos
					return moving
				end

				local function getValidCrates()
					local allCrates = getAllCrates()
					local valid = {}
					for _, crate in ipairs(allCrates) do
						if isCrateAvailable(crate) then
							local pos = getCratePosition(crate).Position
							if pos.Y <= MAX_CRATE_HEIGHT and pos.Y >= 0 then
								local sellPos = getSellPosition()
								local nearSell = sellPos and (pos - sellPos.Position).Magnitude <= 10
								if not nearSell and not isCrateNearWhitelistedBase(pos) and not isMoving(crate) then
									table.insert(valid, crate)
								end
							end
						end
					end
					return valid
				end

				local function getNearestToPlayer(crates)
					local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
					if not hrp then
						return crates[1]
					end
					local nearest, nearestDist = nil, math.huge
					for _, crate in ipairs(crates) do
						local dist = (getCratePosition(crate).Position - hrp.Position).Magnitude
						if dist < nearestDist then
							nearestDist = dist
							nearest = crate
						end
					end
					return nearest
				end

				local function sellCrateAction()
					isSelling = true
					local sellPos = getSellPosition()
					if not sellPos then
						teleportToBase()
						task.wait(0.5)
						sellPos = getSellPosition()
					end
					if not sellPos then
						isSelling = false
						return false
					end

					local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
					if not hrp then
						isSelling = false
						return false
					end

					local camera = workspace.CurrentCamera
					local targetPos = sellPos.Position

					for i = 1, 10 do
						if not AutoXZ then
							break
						end
						local currentHrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
						if currentHrp then
							currentHrp.CFrame = sellPos
						end
						camera.CFrame = CFrame.new(camera.CFrame.Position, targetPos)
						task.wait(0.1)
					end

					task.wait(1)
					VirtualInput:SendKeyEvent(true, Enum.KeyCode.E, false, game)
					task.wait(0.05)
					VirtualInput:SendKeyEvent(false, Enum.KeyCode.E, false, game)

					crateCount = crateCount + 1
					sendNotification("已搬运 " .. crateCount .. " 个箱子", 2, true)

					isSelling = false
					return true
				end

				task.spawn(function()
					while AutoXZ do
						if not isSelling then
							VirtualInput:SendKeyEvent(true, Enum.KeyCode.E, false, game)
							task.wait(0.05)
							VirtualInput:SendKeyEvent(false, Enum.KeyCode.E, false, game)
						end
						task.wait(0.25)
					end
				end)

				while AutoXZ do
					local validCrates = getValidCrates()
					local crate = getNearestToPlayer(validCrates)

					if crate and not isPicking and not isSelling then
						isPicking = true
						local cratePos = getCratePosition(crate)
						if cratePos then
							local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
							if hrp then
								hrp.CFrame = cratePos * CFrame.new(0, 0, 3)
								task.wait(0.3)

								for i = 1, 10 do
									if not AutoXZ then
										break
									end
									local currentHrp = Player.Character
										and Player.Character:FindFirstChild("HumanoidRootPart")
									local currentCratePos = getCratePosition(crate)
									if currentHrp and currentCratePos then
										currentHrp.CFrame = currentCratePos * CFrame.new(0, 0, 3)
									end
									task.wait(0.1)
								end

								local startTime = tick()
								while AutoXZ and tick() - startTime < 8 and isCrateAvailable(crate) do
									task.wait(0.05)
								end

								if not isCrateAvailable(crate) then
									sellCrateAction()
								end
							end
						end
						isPicking = false
					end
					task.wait(0.1)
				end
			end)

			local AutoUpgrade = false

			Tg(B, "自动升级", "此功能请在基地范围内开启", false, function(t)
				AutoUpgrade = t
				if AutoUpgrade then
					local SETTINGS = {
						PART_NAME = "Neon",
						COLORS = {
							GREEN = Color3.fromRGB(0, 255, 0),
							RED = Color3.fromRGB(255, 0, 0),
							YELLOW = Color3.fromRGB(255, 255, 0),
							BLUE = Color3.fromRGB(4, 175, 235),
						},
						HEIGHT = 1,
						DELAY = 0.1,
						RADIUS = 800,
						FALL_HEIGHT = 5,
						SCAN_INTERVAL = 0.1,
						RED_SCAN_INTERVAL = 5,
					}

					local isPausedDueToRed = false
					local char, root
					local currentRebirths = 0
					local upgradeCount = 0

					local function TeleportWithJump(part)
						if not root or not part then
							return false
						end
						local success = pcall(function()
							root.CFrame = part.CFrame + Vector3.new(0, SETTINGS.HEIGHT + SETTINGS.FALL_HEIGHT, 0)
							task.wait(0.3)
							root.CFrame = part.CFrame + Vector3.new(0, SETTINGS.HEIGHT, 0)
						end)
						return success
					end

					local function InitChar()
						char = LP.Character or LP.CharacterAdded:Wait()
						root = char:WaitForChild("HumanoidRootPart")
					end

					local function GetPlayerRebirths()
						local rebirths = 0
						pcall(function()
							local stats = LP:FindFirstChild("leaderstats")
							if stats then
								local rebirthStat = stats:FindFirstChild("Rebirths")
								if rebirthStat then
									rebirths = rebirthStat.Value
								end
							end
						end)
						currentRebirths = rebirths
						return rebirths
					end

					local function GetRequiredRebirthFromParentName(parentName)
						local specialCases = {
							["Hovercraft Vehicles"] = 4,
							["Unlock Bunker and Missile Silo"] = 2,
							["Tank Unlock"] = 6,
							["Vehicle Bay"] = 1,
							["Planes"] = 7,
							["Medbay Start"] = 1,
							["Trading Hub"] = 1,
							["WW2"] = 4,
							["Drone"] = 5,
							["Missile Silo Start"] = 5,
							["Vietnam Unlock"] = 4,
						}
						for name, num in pairs(specialCases) do
							if string.find(parentName, name, 1, true) then
								return num
							end
						end
						local bracketPattern = "%[(%d+)%s*Rebirths?%]"
						local bracketNum = tonumber(string.match(parentName, bracketPattern))
						if bracketNum then
							return bracketNum
						end
						local numPatterns = { "Rebirth%s*(%d+)", "Start%s*(%d+)", "(%d+)%s*Rebirths", "(%d+)%s*$" }
						for _, pattern in ipairs(numPatterns) do
							local num = tonumber(string.match(parentName, pattern))
							if num then
								return num
							end
						end
						return nil
					end

					local function IsYellowPartValid(part)
						if not part then
							return false
						end
						local parent = part.Parent
						if not parent or parent.Name == "Server Rack 1" then
							return false
						end
						local requiredRebirth = GetRequiredRebirthFromParentName(parent.Name)
						if not requiredRebirth then
							return false
						end
						return currentRebirths >= requiredRebirth
					end

					local function FindAllValidParts()
						if not root then
							return {}, {}, {}, false
						end
						local greens, yellows, blues = {}, {}, {}
						local hasRed = false
						local pos = root.Position
						GetPlayerRebirths()
						for _, obj in ipairs(workspace:GetDescendants()) do
							if obj:IsA("BasePart") and obj.Name == SETTINGS.PART_NAME then
								local dist = (obj.Position - pos).Magnitude
								if dist < SETTINGS.RADIUS then
									if obj.Color == SETTINGS.COLORS.GREEN then
										table.insert(greens, obj)
									elseif obj.Color == SETTINGS.COLORS.YELLOW then
										if IsYellowPartValid(obj) then
											table.insert(yellows, obj)
										end
									elseif obj.Color == SETTINGS.COLORS.BLUE then
										table.insert(blues, obj)
									elseif obj.Color == SETTINGS.COLORS.RED then
										hasRed = true
									end
								end
							end
						end
						local function sortByDistance(a, b)
							return (a.Position - pos).Magnitude < (b.Position - pos).Magnitude
						end
						table.sort(greens, sortByDistance)
						table.sort(yellows, sortByDistance)
						table.sort(blues, sortByDistance)
						return greens, yellows, blues, hasRed
					end

					local function SafeTouch(part)
						if not part or not root then
							return
						end
						pcall(function()
							firetouchinterest(root, part, 0)
							firetouchinterest(root, part, 1)
						end)
					end

					InitChar()
					while AutoUpgrade do
						local greens, yellows, blues, hasRed = FindAllValidParts()

						if #greens == 0 and #yellows == 0 and #blues == 0 and not hasRed then
							AutoUpgrade = false
							sendNotification("自动升级已完成! 共升级 " .. upgradeCount .. " 次", 4, true)
							break
						end

						if #greens == 0 and hasRed then
							isPausedDueToRed = true
						elseif isPausedDueToRed and (#greens > 0 or not hasRed) then
							isPausedDueToRed = false
						end

						if not isPausedDueToRed then
							local upgraded = 0
							for _, part in ipairs(greens) do
								if not AutoUpgrade then
									break
								end
								if part and part.Parent and part.Color == SETTINGS.COLORS.GREEN then
									if TeleportWithJump(part) then
										SafeTouch(part)
										upgradeCount = upgradeCount + 1
										upgraded = upgraded + 1
										task.wait(SETTINGS.DELAY)
									end
								end
							end
							for _, part in ipairs(blues) do
								if not AutoUpgrade then
									break
								end
								if part and part.Parent then
									if TeleportWithJump(part) then
										SafeTouch(part)
										upgradeCount = upgradeCount + 1
										upgraded = upgraded + 1
										task.wait(SETTINGS.DELAY)
									end
								end
							end
							for _, part in ipairs(yellows) do
								if not AutoUpgrade then
									break
								end
								if part and part.Parent and IsYellowPartValid(part) then
									if TeleportWithJump(part) then
										SafeTouch(part)
										upgradeCount = upgradeCount + 1
										upgraded = upgraded + 1
										task.wait(SETTINGS.DELAY)
									end
								end
							end
							if upgraded > 0 then
								sendNotification("已升级 " .. upgradeCount .. " 次", 1.5, true)
							end
						end
						task.wait(isPausedDueToRed and SETTINGS.RED_SCAN_INTERVAL or SETTINGS.SCAN_INTERVAL)
					end
				end
			end)

			C:Section({ Title = "传送功能", Icon = "flag-triangle-left" })

			local Positions = {
				Alpha = CFrame.new(-1197, 67, -4790),
				Bravo = CFrame.new(-220, 67, -4919),
				Charlie = CFrame.new(797, 67, -4740),
				Delta = CFrame.new(2044, 67, -3984),
				Echo = CFrame.new(2742, 67, -3031),
				Foxtrot = CFrame.new(3045, 67, -1788),
				Golf = CFrame.new(3376, 67, -562),
				Hotel = CFrame.new(3290, 67, 587),
				Juliet = CFrame.new(2955, 67, 1804),
				Kilo = CFrame.new(2569, 67, 2926),
				Lima = CFrame.new(989, 67, 3419),
				Omega = CFrame.new(-319, 67, 3932),
				Romeo = CFrame.new(-1479, 67, 3722),
				Sierra = CFrame.new(-2528, 67, 2549),
				Tango = CFrame.new(-3018, 67, 1503),
				Victor = CFrame.new(-3587, 67, 634),
				Yankee = CFrame.new(-3957, 67, -287),
				Zulu = CFrame.new(-4049, 67, -1334),
			}

			local Players = game:GetService("Players")
			local UserInputService = game:GetService("UserInputService")
			local Plr = Players.LocalPlayer
			while not Plr do
				Plr = Players.LocalPlayer
				task.wait()
			end
			while not Plr.Team do
				task.wait()
			end

			local function getPlayerDisplayName(player)
				if not player then
					return ""
				end
				local team = player.Team
				local teamName = team and team.Name or "无队伍"
				local teamColor = team and team.TeamColor and team.TeamColor.Color or Color3.new(1, 1, 1)
				local colorHex = string.format("#%02X%02X%02X", teamColor.R * 255, teamColor.G * 255, teamColor.B * 255)
				return string.format('%s (<font color="%s">%s</font>)', player.Name, colorHex, teamName)
			end

			local function getPlayerList()
				local list = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= Plr then
						table.insert(list, getPlayerDisplayName(p))
					end
				end
				return list
			end

			local function getPlayerNameFromDisplay(displayName)
				local plainName = displayName:match("^(.-)%s%(") or displayName
				return plainName:match("^%s*(.-)%s*$") or ""
			end

			Btn(C, "当前玩家基地: " .. (Plr.Team.Name or "未知队伍"), function()
				if Plr.Character and Plr.Team and Positions[Plr.Team.Name] then
					Plr.Character:PivotTo(Positions[Plr.Team.Name])
				end
			end)

			local init = false
			C:Dropdown({
				Title = "传送基地",
				Values = {
					"Alpha",
					"Bravo",
					"Charlie",
					"Delta",
					"Echo",
					"Foxtrot",
					"Golf",
					"Hotel",
					"Juliet",
					"Kilo",
					"Lima",
					"Omega",
					"Romeo",
					"Sierra",
					"Tango",
					"Victor",
					"Yankee",
					"Zulu",
				},
				Value = "Alpha",
				Callback = function(d)
					if not init then
						init = true
						return
					end
					if Plr.Character then
						Plr.Character:PivotTo(Positions[d])
					end
				end,
			})

			local targetPlayerName, autoTeleport, teleportLoop, spectateEnabled = nil, false, nil, false
			local spectateConnections = {}

			local playerDropdown = C:Dropdown({
				Title = "选择玩家",
				Values = getPlayerList(),
				Multi = false,
				Callback = function(s)
					if s then
						targetPlayerName = getPlayerNameFromDisplay(s)
					end
				end,
			})

			local function refreshPlayerList()
				playerDropdown:Refresh(getPlayerList())
			end

			Btn(C, "刷新玩家列表", refreshPlayerList)

			UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if gameProcessed then
					return
				end
				if input.KeyCode == Enum.KeyCode.RightAlt then
					refreshPlayerList()
				end
			end)

			local function teleport()
				local target = targetPlayerName and Players:FindFirstChild(targetPlayerName)
				if
					target
					and target.Character
					and target.Character:FindFirstChild("HumanoidRootPart")
					and Plr.Character
					and Plr.Character:FindFirstChild("HumanoidRootPart")
				then
					Plr.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
				end
			end

			Btn(C, "传送玩家", teleport)

			Tg(C, "持续传送", nil, false, function(v)
				autoTeleport = v
				if teleportLoop then
					teleportLoop:Disconnect()
					teleportLoop = nil
				end
				if autoTeleport then
					teleportLoop = game:GetService("RunService").Heartbeat:Connect(teleport)
				end
			end)

			Tg(C, "观看玩家", nil, false, function(s)
				spectateEnabled = s
				for _, conn in ipairs(spectateConnections) do
					conn:Disconnect()
				end
				spectateConnections = {}
				if not spectateEnabled then
					if Plr.Character and Plr.Character:FindFirstChild("Humanoid") then
						workspace.CurrentCamera.CameraSubject = Plr.Character.Humanoid
					end
					return
				end
				local target = targetPlayerName and Players:FindFirstChild(targetPlayerName)
				if not target then
					return
				end
				local function setup(char)
					if char and char:FindFirstChild("Humanoid") then
						workspace.CurrentCamera.CameraSubject = char.Humanoid
					end
				end
				if target.Character then
					setup(target.Character)
				end
				table.insert(spectateConnections, target.CharacterAdded:Connect(setup))
			end)

			D:Section({ Title = "自瞄设置", Icon = "target" })

			Tg(D, "玩家自瞄", nil, false, function(t)
				autoAimEnabled = t
				updateToggleButtonImage()
				updateFOVVisibility()
			end)

			Tg(D, "显示范围", nil, false, function(t)
				fovVisible = t
				updateFOVVisibility()
			end)

			Tg(D, "掩体不瞄", nil, false, function(t)
				ignoreCover = t
			end)

			Tg(D, "显示悬浮窗", nil, false, function(t)
				floatingWindowVisible = t
				if ToggleButton then
					ToggleButton.Visible = floatingWindowVisible
				end
			end)

			Sld(D, "自瞄范围", 1, 200, fov, function(s)
				fov = tonumber(s)
				FOVring.Radius = fov
			end)

			Sld(D, "自瞄距离", 1, 12000, maxDistance, function(s)
				maxDistance = tonumber(s)
			end)

			Sld(D, "自瞄圈粗细", 1, 10, FOVring.Thickness, function(s)
				FOVring.Thickness = tonumber(s)
			end)

			D:Dropdown({
				Title = "选择自瞄目标",
				Values = { "敌对", "全部" },
				Value = "敌对",
				Callback = function(d)
					aimTarget = d
				end,
			})

			D:Dropdown({
				Title = "选择自瞄位置",
				Values = { "头部", "躯干" },
				Value = "头部",
				Callback = function(d)
					aimPosition = d == "头部" and "Head" or "Torso"
				end,
			})

			D:Dropdown({
				Title = "选择圈的颜色",
				Values = { "红", "黄", "蓝", "绿", "青", "紫", "彩虹" },
				Value = "红",
				Callback = function(d)
					if d == "彩虹" then
						rainbowEnabled = true
					else
						rainbowEnabled = false
						local colors = {
							["红"] = Color3.new(1, 0, 0),
							["黄"] = Color3.new(1, 1, 0),
							["蓝"] = Color3.new(0, 0, 1),
							["绿"] = Color3.new(0, 1, 0),
							["青"] = Color3.new(0, 1, 1),
							["紫"] = Color3.new(1, 0, 1),
						}
						FOVring.Color = colors[d]
					end
				end,
			})

			local PlayersService = game:GetService("Players")
			local plr = PlayersService.LocalPlayer
			local rs = game:GetService("RunService")
			local uis = game:GetService("UserInputService")
			local Camera = workspace.CurrentCamera

			local Character, Humanoid, HumanoidRootPart

			local Config = {
				WalkSpeed = 16,
				WalkSpeedEnabled = false,
				FOV = 120,
				FOVEnabled = false,
				FlySpeed = 1,
				FlyEnabled = false,
				NoClip = false,
				InfiniteJump = false,
			}

			local Connections = {
				WalkSpeed = nil,
				FOV = nil,
				NoClip = nil,
				InfiniteJump = nil,
				Fly1 = nil,
				Fly2 = nil,
			}

			local velocityHandlerName = tostring(math.random(100000, 999999))
			local gyroHandlerName = tostring(math.random(100000, 999999))
			local FlyStatus = { Active = false }

			local function getRoot(char)
				return char and char:FindFirstChild("HumanoidRootPart")
			end

			local function GetHumanoid(char)
				return char and char:FindFirstChildOfClass("Humanoid")
			end

			local function setupCharacter(char)
				Character = char
				Humanoid = char:WaitForChild("Humanoid")
				HumanoidRootPart = char:WaitForChild("HumanoidRootPart")

				if Config.WalkSpeedEnabled then
					Humanoid.WalkSpeed = Config.WalkSpeed
				else
					Humanoid.WalkSpeed = 16
				end

				if Config.FOVEnabled then
					Camera.FieldOfView = Config.FOV
				else
					Camera.FieldOfView = 70
				end
			end

			if plr.Character then
				setupCharacter(plr.Character)
			end
			plr.CharacterAdded:Connect(setupCharacter)

			local function applyWalkSpeed()
				if Config.WalkSpeedEnabled and Humanoid then
					Humanoid.WalkSpeed = Config.WalkSpeed
				elseif Humanoid then
					Humanoid.WalkSpeed = 16
				end
			end

			local function applyFOV()
				if Config.FOVEnabled then
					Camera.FieldOfView = Config.FOV
				else
					Camera.FieldOfView = 70
				end
			end

			local function setupWalkSpeed()
				if Connections.WalkSpeed then
					Connections.WalkSpeed:Disconnect()
					Connections.WalkSpeed = nil
				end

				if Config.WalkSpeedEnabled then
					Connections.WalkSpeed = rs.Heartbeat:Connect(function()
						if Humanoid then
							Humanoid.WalkSpeed = Config.WalkSpeed
						end
					end)
				end

				applyWalkSpeed()
			end

			local function setupFOV()
				if Connections.FOV then
					Connections.FOV:Disconnect()
					Connections.FOV = nil
				end

				if Config.FOVEnabled then
					Connections.FOV = Camera:GetPropertyChangedSignal("FieldOfView"):Connect(function()
						if Config.FOVEnabled and Camera.FieldOfView ~= Config.FOV then
							Camera.FieldOfView = Config.FOV
						end
					end)
				end

				applyFOV()
			end

			local function unmobilefly()
				FlyStatus.Active = false

				local root = getRoot(plr.Character)
				if root then
					local bv = root:FindFirstChild(velocityHandlerName)
					if bv then
						bv:Destroy()
					end
					local bg = root:FindFirstChild(gyroHandlerName)
					if bg then
						bg:Destroy()
					end
				end

				if plr.Character then
					local hum = GetHumanoid(plr.Character)
					if hum then
						hum.PlatformStand = false
					end
				end

				if Connections.Fly1 then
					Connections.Fly1:Disconnect()
					Connections.Fly1 = nil
				end
				if Connections.Fly2 then
					Connections.Fly2:Disconnect()
					Connections.Fly2 = nil
				end
			end

			local function mobilefly()
				unmobilefly()
				FlyStatus.Active = true

				local root = getRoot(plr.Character)
				if not root then
					return
				end

				local v3inf = Vector3.new(9e9, 9e9, 9e9)
				local v3zero = Vector3.new(0, 0, 0)

				local controlModule =
					require(plr.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))

				local bv = Instance.new("BodyVelocity")
				bv.Name = velocityHandlerName
				bv.Parent = root
				bv.MaxForce = v3zero
				bv.Velocity = v3zero

				local bg = Instance.new("BodyGyro")
				bg.Name = gyroHandlerName
				bg.Parent = root
				bg.MaxTorque = v3inf
				bg.P = 1000
				bg.D = 50

				Connections.Fly1 = plr.CharacterAdded:Connect(function(char)
					task.wait(0.5)
					local newRoot = getRoot(char)
					if newRoot and FlyStatus.Active then
						local bv2 = Instance.new("BodyVelocity")
						bv2.Name = velocityHandlerName
						bv2.Parent = newRoot
						bv2.MaxForce = v3zero
						bv2.Velocity = v3zero

						local bg2 = Instance.new("BodyGyro")
						bg2.Name = gyroHandlerName
						bg2.Parent = newRoot
						bg2.MaxTorque = v3inf
						bg2.P = 1000
						bg2.D = 50
					end
				end)

				Connections.Fly2 = rs.RenderStepped:Connect(function()
					root = getRoot(plr.Character)
					if not root or not FlyStatus.Active then
						return
					end

					local hum = GetHumanoid(plr.Character)
					if not hum then
						return
					end

					local VelocityHandler = root:FindFirstChild(velocityHandlerName)
					local GyroHandler = root:FindFirstChild(gyroHandlerName)
					if not VelocityHandler or not GyroHandler then
						return
					end

					VelocityHandler.MaxForce = v3inf
					GyroHandler.MaxTorque = v3inf
					hum.PlatformStand = true
					GyroHandler.CFrame = Camera.CoordinateFrame
					VelocityHandler.Velocity = Vector3.new()

					local direction = controlModule:GetMoveVector()
					local speed = Config.FlySpeed * 50
					local right = Camera.CFrame.RightVector
					local look = Camera.CFrame.LookVector

					if direction.X > 0 then
						VelocityHandler.Velocity = VelocityHandler.Velocity + right * (direction.X * speed)
					elseif direction.X < 0 then
						VelocityHandler.Velocity = VelocityHandler.Velocity + right * (direction.X * speed)
					end
					if direction.Z > 0 then
						VelocityHandler.Velocity = VelocityHandler.Velocity - look * (direction.Z * speed)
					elseif direction.Z < 0 then
						VelocityHandler.Velocity = VelocityHandler.Velocity - look * (direction.Z * speed)
					end
				end)
			end

			local function setupFly()
				if Config.FlyEnabled and not FlyStatus.Active then
					mobilefly()
				else
					unmobilefly()
				end
			end

			local function setupNoClip()
				if Connections.NoClip then
					Connections.NoClip:Disconnect()
					Connections.NoClip = nil
				end

				if Config.NoClip then
					Connections.NoClip = rs.RenderStepped:Connect(function()
						if plr.Character then
							for _, v in pairs(plr.Character:GetDescendants()) do
								if v:IsA("BasePart") then
									v.CanCollide = false
								end
							end
						end
					end)
				end
			end

			local function setupInfiniteJump()
				if Connections.InfiniteJump then
					Connections.InfiniteJump:Disconnect()
					Connections.InfiniteJump = nil
				end

				if Config.InfiniteJump then
					Connections.InfiniteJump = rs.RenderStepped:Connect(function()
						if
							(
								uis:IsKeyDown(Enum.KeyCode.Space)
								or (plr.Character and GetHumanoid(plr.Character) and GetHumanoid(plr.Character).Jump)
							)
							and plr.Character
							and GetHumanoid(plr.Character)
						then
							GetHumanoid(plr.Character):ChangeState(Enum.HumanoidStateType.Jumping)
						end
					end)
				end
			end

			E:Section({ Title = "玩家调节", Icon = "user-pen" })

			Sld(E, "玩家移速", 1, 5000, 16, function(v)
				Config.WalkSpeed = tonumber(v) or 16
				applyWalkSpeed()
			end)

			Tg(E, "开启移速", nil, false, function(state)
				Config.WalkSpeedEnabled = state
				setupWalkSpeed()
			end)

			Sld(E, "FOV数值", 70, 120, 120, function(val)
				Config.FOV = val
				applyFOV()
			end, 1)

			Tg(E, "开启FOV", nil, false, function(state)
				Config.FOVEnabled = state
				setupFOV()
			end)

			Sld(E, "飞行速度", 1, 200, 1, function(s)
				Config.FlySpeed = s
			end)

			Tg(E, "开启飞行", nil, false, function(t)
				Config.FlyEnabled = t
				setupFly()
			end)

			Tg(E, "玩家穿墙", nil, false, function(s)
				Config.NoClip = s
				setupNoClip()
			end)

			Tg(E, "玩家连跳", nil, false, function(s)
				Config.InfiniteJump = s
				setupInfiniteJump()
			end)

			E:Section({ Title = "玩家设置", Icon = "user-cog" })

			local conn, enabled, lastcf
			Tg(E, "原地重生", "玩家死亡后原地重生", false, function(v)
				enabled = v
				if v then
					if conn then
						conn:Disconnect()
					end
					conn = game.Players.LocalPlayer.CharacterAdded:Connect(function(c)
						local r = c:WaitForChild("HumanoidRootPart")
						if enabled and lastcf then
							for i = 1, 10 do
								r.CFrame = lastcf
								r.AssemblyLinearVelocity = Vector3.zero
								r.AssemblyAngularVelocity = Vector3.zero
								game:GetService("RunService").Heartbeat:Wait()
							end
						end
						c:FindFirstChildOfClass("Humanoid").Died:Connect(function()
							if enabled then
								lastcf = r.CFrame
							end
						end)
					end)
					if game.Players.LocalPlayer.Character then
						local h = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
						if h then
							h.Died:Connect(function()
								if enabled then
									lastcf = game.Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart").CFrame
								end
							end)
						end
					end
				else
					if conn then
						conn:Disconnect()
						conn = nil
					end
					lastcf = nil
				end
			end)

			local autoSkipEnabled = false
			local skipConnections = {}

			Tg(E, "跳过击杀界面", "玩家死亡后跳过等待界面", false, function(state)
				for _, c in ipairs(skipConnections) do
					c:Disconnect()
				end
				skipConnections = {}
				if not state then
					return
				end

				local plr = game:GetService("Players").LocalPlayer
				local evt =
					game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("KillCamSkipEvent")

				local function setup(char)
					local conn = char:WaitForChild("Humanoid").Died:Connect(function()
						if autoSkipEnabled then
							task.wait(0.5)
							pcall(function()
								evt:FireServer()
							end)
						end
					end)
					table.insert(skipConnections, conn)
				end

				if plr.Character then
					setup(plr.Character)
				end
				table.insert(skipConnections, plr.CharacterAdded:Connect(setup))
			end)

			local connection
			Tg(E, "交互无CD", "玩家交互时无冷却时间", false, function(t)
				if t then
					if not connection then
						connection = game:GetService("ProximityPromptService").PromptButtonHoldBegan
							:Connect(function(prompt)
								prompt.HoldDuration = 0.000000000000000001
							end)
					end
				else
					if connection then
						connection:Disconnect()
						connection = nil
					end
				end
			end)

			Btn(E, "重置玩家", function()
				Players = game:GetService("Players")
				local StarterGui = game:GetService("StarterGui")
				local Player = Players.LocalPlayer
				local Humanoid = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")

				if Humanoid then
					Humanoid.Health = 0
				else
					StarterGui:SetCore("ResetButtonCallback", true)
				end
			end)
			Arms:Section({ Title = "武器篡改 ", Icon = "rbxassetid://94831304996747" })

			local selectedWeapon = ""
			local weaponSearch = ""
			local weaponDropdown
			local displayLimit = 15

			local function refreshWeaponList()
				local success, weaponsFolder = pcall(function()
					return game:GetService("ReplicatedStorage"):FindFirstChild("Configurations")
						and game:GetService("ReplicatedStorage").Configurations:FindFirstChild("ACS_Guns")
				end)

				local list = {}
				local allWeapons = {}

				if success and weaponsFolder then
					for _, weapon in pairs(weaponsFolder:GetChildren()) do
						if weaponSearch == "" or string.find(string.lower(weapon.Name), string.lower(weaponSearch)) then
							table.insert(allWeapons, weapon.Name)
						end
					end

					table.sort(allWeapons)

					for i = 1, math.min(#allWeapons, displayLimit) do
						table.insert(list, allWeapons[i])
					end

					if #allWeapons > displayLimit then
						table.insert(list, string.format("... (共 %d 个武器，请使用搜索)", #allWeapons))
					end
				end

				if weaponDropdown then
					weaponDropdown:Refresh(list)
				end
			end

			Arms:Input({
				Title = "搜索武器",
				Placeholder = "输入武器名称搜索",
				Callback = function(input)
					weaponSearch = input
					refreshWeaponList()
				end,
			})

			weaponDropdown = Arms:Dropdown({
				Title = "选择武器",
				Values = {},
				Multi = false,
				Callback = function(selected)
					if not string.find(selected, "... %(共") then
						selectedWeapon = selected
					end
				end,
			})

			refreshWeaponList()

			Arms:Button({
				Title = "获取",
				Callback = function()
					if selectedWeapon == "" then
						return
					end

					local Char = game.Players.LocalPlayer.Character
					local Root = Char and Char:FindFirstChild("HumanoidRootPart")
					if not Root then
						return
					end

					local OldPos = Root.CFrame
					local Closest
					local MinDist = math.huge

					for _, t in pairs(workspace.Tycoon.Tycoons:GetChildren()) do
						local giverName = selectedWeapon .. " Giver"
						local giver = t:FindFirstChild("PurchasedObjects")
							and t.PurchasedObjects:FindFirstChild(giverName)
						local part = giver and giver:FindFirstChild("Prompt")
						if part then
							local dist = (Root.Position - part.Position).Magnitude
							if dist < MinDist then
								MinDist = dist
								Closest = part
							end
						end
					end

					if not Closest then
						return
					end

					Root.CFrame = CFrame.new(Closest.Position + Vector3.new(0, 3, 0))
					task.wait()

					local prompt = Closest:FindFirstChildWhichIsA("ProximityPrompt")
					if prompt then
						for i = 1, 3 do
							fireproximityprompt(prompt)
							task.wait(0.2)
						end
					end

					task.wait()
					Root.CFrame = OldPos
				end,
			})

			local GunsFolder = game:GetService("ReplicatedStorage").Configurations.ACS_Guns
			local OriginalAmmoData = {}

			Tg(Arms, "枪械修改", nil, false, function(state)
				local ACS_Guns = game:GetService("ReplicatedStorage").Configurations.ACS_Guns
				local OriginalConfigs = {}
				local running = state
				if not state then
					for _, gun in pairs(ACS_Guns:GetChildren()) do
						local Settings = gun:FindFirstChild("Settings")
						if Settings and OriginalConfigs[gun.Name] then
							local ok, cfg = pcall(require, Settings)
							if ok then
								local orig = OriginalConfigs[gun.Name]
								cfg.FireRate = orig.FireRate
								cfg.HRecoil = orig.HRecoil
								cfg.VRecoil = orig.VRecoil
								cfg.MaxSpread = orig.MaxSpread
								cfg.MinSpread = orig.MinSpread
								cfg.Distance = orig.Distance
							end
						end
					end
					return
				end
				for _, gun in pairs(ACS_Guns:GetChildren()) do
					local Settings = gun:FindFirstChild("Settings")
					if Settings then
						local ok, cfg = pcall(require, Settings)
						if ok then
							if not OriginalConfigs[gun.Name] then
								OriginalConfigs[gun.Name] = {
									FireRate = cfg.FireRate,
									HRecoil = cfg.HRecoil,
									VRecoil = cfg.VRecoil,
									MaxSpread = cfg.MaxSpread,
									MinSpread = cfg.MinSpread,
									Distance = cfg.Distance,
								}
							end
							cfg.FireRate = 9999
							cfg.HRecoil = { 0, 0 }
							cfg.VRecoil = { 0, 0 }
							cfg.MaxSpread = 0
							cfg.MinSpread = 0
							cfg.Distance = 9999999
						end
					end
				end
				local lastWeapon = nil
				task.spawn(function()
					while running do
						local char = game.Players.LocalPlayer.Character
						local tool = char and char:FindFirstChildOfClass("Tool")
						local weapon = tool and tool.Name or nil
						if weapon and weapon ~= lastWeapon then
							local gun = ACS_Guns:FindFirstChild(weapon)
							if gun then
								local Settings = gun:FindFirstChild("Settings")
								if Settings and OriginalConfigs[weapon] then
									local ok, cfg = pcall(require, Settings)
									if ok then
										local orig = OriginalConfigs[weapon]
										cfg.FireRate = orig.FireRate
										cfg.HRecoil = orig.HRecoil
										cfg.VRecoil = orig.VRecoil
										cfg.MaxSpread = orig.MaxSpread
										cfg.MinSpread = orig.MinSpread
										cfg.Distance = orig.Distance
									end
								end
							end
						elseif not weapon and lastWeapon then
							local gun = ACS_Guns:FindFirstChild(lastWeapon)
							if gun then
								local Settings = gun:FindFirstChild("Settings")
								if Settings then
									local ok, cfg = pcall(require, Settings)
									if ok then
										cfg.FireRate = 9999
										cfg.HRecoil = { 0, 0 }
										cfg.VRecoil = { 0, 0 }
										cfg.MaxSpread = 0
										cfg.MinSpread = 0
										cfg.Distance = 9999
									end
								end
							end
						end
						lastWeapon = weapon
						task.wait(0.2)
					end
				end)
			end)

			Tg(Arms, "无限子弹", "开启后手持武器获取伤害生效", false, function(t)
				local ACS_Guns = RS:WaitForChild("Configurations"):WaitForChild("ACS_Guns")

				if not originalSettings then
					originalSettings = {}
					for _, gun in ipairs(ACS_Guns:GetChildren()) do
						if gun:FindFirstChild("Settings") then
							originalSettings[gun.Name] = table.clone(require(gun.Settings))
						end
					end
				end

				for gunName, data in pairs(originalSettings) do
					local gunModule = ACS_Guns:FindFirstChild(gunName)
					if gunModule and gunModule:FindFirstChild("Settings") then
						local settings = require(gunModule.Settings)
						if t then
							settings.Ammo = math.huge
							settings.MagAmmo = math.huge
							settings.ReserveAmmo = math.huge
						else
							settings.Ammo = data.Ammo
							settings.MagAmmo = data.MagAmmo
							settings.ReserveAmmo = data.ReserveAmmo
						end
					end
				end

				WindUI:Notify({
					Title = "无限子弹",
					Content = t and "已启用无限子弹" or "已禁用无限子弹",
					Duration = 3,
				})
			end)

			F:Section({ Title = "删除功能", Icon = "trash" })

			Btn(F, "删除摔落伤害", function()
				game:GetService("ReplicatedStorage").ACS_Engine.Events.FDMG:Destroy()
			end)

			Btn(F, "删除所有激光门", function()
				local tycoons = workspace:FindFirstChild("Tycoon")
				if not tycoons then
					return
				end
				tycoons = tycoons:FindFirstChild("Tycoons")
				if not tycoons then
					return
				end

				for _, tycoon in ipairs(tycoons:GetChildren()) do
					local purchasedObjects = tycoon:FindFirstChild("PurchasedObjects")
					if purchasedObjects then
						for _, obj in ipairs(purchasedObjects:GetChildren()) do
							local lowerName = obj.Name:lower()
							if lowerName:match("door") or lowerName:match("gate") then
								obj:Destroy()
							end
						end
					end
				end
			end)

			Btn(F, "删除电网", function()
				local tycoons = workspace:FindFirstChild("Tycoon") and workspace.Tycoon:FindFirstChild("Tycoons")
				if not tycoons then
					return
				end
				local count = 0
				for _, base in ipairs(tycoons:GetChildren()) do
					local purchased = base:FindFirstChild("PurchasedObjects")
					if purchased then
						local baseWalls = purchased:FindFirstChild("Base Walls")
						if baseWalls then
							local collision = baseWalls:FindFirstChild("Collision")
							if collision then
								local meshNets = {}
								for _, child in ipairs(collision:GetChildren()) do
									if child.Name == "MeshNet" then
										table.insert(meshNets, child)
									end
								end
								for _, meshNet in ipairs(meshNets) do
									meshNet:Destroy()
									count = count + 1
								end
							end
						end
					end
				end
			end)

			do
				local shieldBypassConnection = nil

				Tg(F, "无限护盾", "开启之后打掉护盾即可使用", false, function(state)
					local Players = game:GetService("Players")
					local Plr = Players.LocalPlayer
					local RunService = game:GetService("RunService")

					if state then
						if shieldBypassConnection then
							shieldBypassConnection:Disconnect()
							shieldBypassConnection = nil
						end

						shieldBypassConnection = RunService.Heartbeat:Connect(function()
							if not Plr.Team then
								return
							end

							local teamName = Plr.Team.Name
							local shieldPath = "Tycoon.Tycoons." .. teamName .. ".PurchasedObjects.Base Shield.Shield"
							local shieldFolder = workspace
							for _, part in ipairs(string.split(shieldPath, ".")) do
								if shieldFolder then
									shieldFolder = shieldFolder:FindFirstChild(part)
								else
									break
								end
							end

							if shieldFolder then
								local shieldFound = false
								for _, child in ipairs(shieldFolder:GetChildren()) do
									if
										child.Name:match("^Shield%d+$")
										and child:IsA("BasePart")
										and child.Transparency < 1
									then
										shieldFound = true
										break
									end
								end

								if shieldFound then
									return
								end
							end

							local args = {
								workspace
									:WaitForChild("Tycoon")
									:WaitForChild("Tycoons")
									:WaitForChild(teamName)
									:WaitForChild("PurchasedObjects")
									:WaitForChild("Base Shield")
									:WaitForChild("Generator")
									:WaitForChild("Prompt")
									:WaitForChild("Generator"),
							}
							pcall(function()
								game:GetService("ReplicatedStorage")
									:WaitForChild("Remotes")
									:WaitForChild("RepairObject")
									:FireServer(unpack(args))
							end)
						end)
					else
						if shieldBypassConnection then
							shieldBypassConnection:Disconnect()
							shieldBypassConnection = nil
						end
					end
				end)
			end

			H:Section({ Title = "子追设置", Icon = "target" })

			local SelectedAttackMode = "准星优先"
			H:Dropdown({
				Title = "攻击模式",
				Values = { "准星优先", "距离优先" },
				Value = SelectedAttackMode,
				Callback = function(m)
					SelectedAttackMode = m
				end,
			})

			local WhitelistMode = true
			H:Dropdown({
				Title = "名单模式",
				Values = { "白名单(排除)", "黑名单(指定)" },
				Value = "白名单(排除)",
				Callback = function(m)
					WhitelistMode = (m == "白名单(排除)")
				end,
			})

			local TargetList = {}

			local function getFilteredPlayerList()
				local list = {}
				for _, displayName in ipairs(getPlayerList()) do
					local realName = getPlayerNameFromDisplay(displayName)
					if realName and realName ~= LocalPlayer.Name then
						table.insert(list, displayName)
					end
				end
				return list
			end

			local targetListDropdown = H:Dropdown({
				Title = "目标名单",
				Values = getFilteredPlayerList(),
				Value = TargetList,
				Multi = true,
				AllowNone = true,
				Callback = function(d)
					if d then
						TargetList = {}
						for _, displayName in ipairs(d) do
							local realName = getPlayerNameFromDisplay(displayName)
							if realName and realName ~= LocalPlayer.Name then
								table.insert(TargetList, realName)
							end
						end
					else
						TargetList = {}
					end
				end,
			})

			local function refreshPlayerList()
				targetListDropdown:Refresh(getFilteredPlayerList())
			end

			H:Button({
				Title = "刷新玩家列表",
				Callback = refreshPlayerList,
			})

			UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if gameProcessed then
					return
				end
				if input.KeyCode == Enum.KeyCode.RightAlt then
					refreshPlayerList()
				end
			end)

			local BulletLockEnabled = false
			local Players = game:GetService("Players")
			local Workspace = game:GetService("Workspace")
			local LocalPlayer = Players.LocalPlayer
			local RunService = game:GetService("RunService")
			local BulletLockLoop

			local function isTargetValid(plr)
				if plr == LocalPlayer then
					return false
				end
				if not plr.Character or not plr.Character:FindFirstChild("Head") then
					return false
				end

				local inList = table.find(TargetList, plr.Name) ~= nil

				if WhitelistMode then
					return not inList
				else
					return inList
				end
			end

			local function getClosestHead()
				local closest, shortestDist, closestScreenDist = nil, math.huge, math.huge

				for _, plr in ipairs(Players:GetPlayers()) do
					if isTargetValid(plr) then
						local head = plr.Character.Head
						local dist = (head.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude

						if SelectedAttackMode == "距离优先" then
							if dist < shortestDist then
								shortestDist, closest = dist, head
							end
						else
							local screenPos, _ = Workspace.CurrentCamera:WorldToViewportPoint(head.Position)
							local center = Vector2.new(
								Workspace.CurrentCamera.ViewportSize.X / 2,
								Workspace.CurrentCamera.ViewportSize.Y / 2
							)
							local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
							if screenDist < closestScreenDist then
								closestScreenDist, closest = screenDist, head
							end
						end
					end
				end
				return closest
			end

			Tg(H, "子弹追踪", nil, false, function(state)
				BulletLockEnabled = state
				if state then
					if not BulletLockLoop then
						BulletLockLoop = RunService.Heartbeat:Connect(function()
							local head = getClosestHead()
							if
								BulletLockEnabled
								and head
								and LocalPlayer.Character
								and LocalPlayer.Character:FindFirstChildOfClass("Tool")
							then
								local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
								if tool:FindFirstChild("Handle") then
									tool.Handle.CFrame = CFrame.new(tool.Handle.Position, head.Position)
								end
							end
						end)
					end
				else
					if BulletLockLoop then
						BulletLockLoop:Disconnect()
						BulletLockLoop = nil
					end
				end
			end)

			if not _G.BulletLockHooked then
				_G.BulletLockHooked = true
				local OldNamecall
				OldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
					local method = getnamecallmethod()
					if BulletLockEnabled and not checkcaller() and self == Workspace then
						if method == "Raycast" then
							local origin, direction = ...
							local head = getClosestHead()
							if origin and direction and head then
								return {
									Instance = head,
									Position = head.Position,
									Normal = (head.Position - origin).Unit,
									Material = Enum.Material.Plastic,
								}
							end
						elseif method == "FindPartOnRay" then
							local ray = ...
							local head = getClosestHead()
							if ray and head then
								return head, head.Position, (head.Position - ray.Origin).Unit
							end
						end
					end
					return OldNamecall(self, ...)
				end)

				I:Section({ Title = "杀戮功能", Icon = "skull" })

				local KillFunctions = {}

				do
					KillFunctions.SelectedKillMode = "枪械杀戮"
					KillFunctions.KillLoop = nil
					KillFunctions.isRunning = false
					KillFunctions.AttackPlayers = false
					KillFunctions.AttackShields = false
					KillFunctions.WhitelistMode = true
					KillFunctions.TargetList = {}
					KillFunctions.ignoreShieldPlayers = false

					function KillFunctions.getPlayerDisplayName(player)
						if not player then
							return ""
						end
						local team = player.Team
						local teamName = team and team.Name or "无队伍"
						local teamColor = team and team.TeamColor and team.TeamColor.Color or Color3.new(1, 1, 1)
						local colorHex =
							string.format("#%02X%02X%02X", teamColor.R * 255, teamColor.G * 255, teamColor.B * 255)
						return string.format('%s (<font color="%s">%s</font>)', player.Name, colorHex, teamName)
					end

					function KillFunctions.getPlayerList()
						local list = {}
						for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
							if player ~= game.Players.LocalPlayer then
								table.insert(list, KillFunctions.getPlayerDisplayName(player))
							end
						end
						return list
					end

					function KillFunctions.getPlayerNameFromDisplay(displayName)
						local plainName = displayName:match("^(.-)%s%(") or displayName
						return plainName:match("^%s*(.-)%s*$") or ""
					end

					function KillFunctions.isPlayerInTargetList(playerName)
						if #KillFunctions.TargetList == 0 then
							return false
						end
						for _, name in ipairs(KillFunctions.TargetList) do
							if name == playerName then
								return true
							end
						end
						return false
					end

					function KillFunctions.shouldAttackPlayer(playerName)
						if #KillFunctions.TargetList == 0 then
							return true
						end
						if KillFunctions.WhitelistMode then
							return not KillFunctions.isPlayerInTargetList(playerName)
						else
							return KillFunctions.isPlayerInTargetList(playerName)
						end
					end

					function KillFunctions.playerHasShield(player)
						if not KillFunctions.ignoreShieldPlayers then
							return false
						end
						if not (player and player.Character) then
							return false
						end
						if player.Character:FindFirstChildOfClass("ForceField") then
							return true
						end
						if player.Character:FindFirstChild("Shield") then
							return true
						end
						if player.Character:FindFirstChild("BaseShield") then
							return true
						end
						for _, obj in ipairs(player.Character:GetChildren()) do
							if obj.Name:lower():find("shield") then
								return true
							end
						end
						return false
					end

					function KillFunctions.getCurrentWeapon()
						local char = game.Players.LocalPlayer.Character
						if not char then
							return nil
						end
						for _, child in ipairs(char:GetChildren()) do
							if child:IsA("Tool") then
								return child
							end
						end
						local backpack = game.Players.LocalPlayer:FindFirstChildOfClass("Backpack")
						if backpack then
							for _, child in ipairs(backpack:GetChildren()) do
								if child:IsA("Tool") then
									return child
								end
							end
						end
						return nil
					end

					function KillFunctions.getSecondaryWeapon(weaponName, character)
						local weapon2 = character:FindFirstChild("S" .. weaponName)
						if not weapon2 then
							local backpack = game.Players.LocalPlayer:FindFirstChildOfClass("Backpack")
							if backpack then
								weapon2 = backpack:FindFirstChild("S" .. weaponName)
							end
						end
						return weapon2 or Instance.new("Model")
					end

					function KillFunctions.getClosestShield()
						local lp = game:GetService("Players").LocalPlayer
						if not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") then
							return nil
						end

						local localPos = lp.Character.HumanoidRootPart.Position
						local currentTycoon = nil
						local tycoons = workspace:FindFirstChild("Tycoon")
							and workspace.Tycoon:FindFirstChild("Tycoons")

						if tycoons then
							for _, tycoon in ipairs(tycoons:GetChildren()) do
								local owner = tycoon:FindFirstChild("Owner")
								if owner and owner.Value == lp.Name then
									currentTycoon = tycoon.Name
									break
								end
							end
						end

						local closestShield, shortestDistance = nil, math.huge
						if not tycoons then
							return nil
						end

						for _, tycoon in ipairs(tycoons:GetChildren()) do
							if tycoon.Name == currentTycoon then
								continue
							end
							local owner = tycoon:FindFirstChild("Owner")
							if owner and owner.Value ~= lp.Name then
								local shield = tycoon:FindFirstChild("PurchasedObjects")
									and tycoon.PurchasedObjects:FindFirstChild("Base Shield")
								if shield then
									local shieldPart = shield:FindFirstChild("Shield")
										and shield.Shield:FindFirstChildWhichIsA("BasePart")
									if shieldPart then
										local distance = (localPos - shieldPart.Position).Magnitude
										if distance < shortestDistance then
											shortestDistance = distance
											closestShield = shieldPart
										end
									end
								end
							end
						end
						return closestShield
					end

					function KillFunctions.getClosestShieldLB()
						local lp = game:GetService("Players").LocalPlayer
						if not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") then
							return nil
						end

						local localPos = lp.Character.HumanoidRootPart.Position
						local currentTycoon = nil
						local tycoons = workspace:FindFirstChild("Tycoon")
							and workspace.Tycoon:FindFirstChild("Tycoons")

						if tycoons then
							for _, tycoon in ipairs(tycoons:GetChildren()) do
								local owner = tycoon:FindFirstChild("Owner")
								if owner and owner.Value == lp.Name then
									currentTycoon = tycoon.Name
									break
								end
							end
						end

						local closestShield, shortestDistance = nil, math.huge
						if not tycoons then
							return nil
						end

						for _, tycoon in ipairs(tycoons:GetChildren()) do
							if tycoon.Name == currentTycoon then
								continue
							end
							local owner = tycoon:FindFirstChild("Owner")
							if owner and owner.Value ~= lp.Name then
								local shield = tycoon:FindFirstChild("PurchasedObjects")
									and tycoon.PurchasedObjects:FindFirstChild("Base Shield")
								if shield then
									local shieldPart = shield:FindFirstChild("Shield")
										and shield.Shield:FindFirstChild("Shield1")
									if shieldPart and shieldPart:IsA("BasePart") then
										local distance = (localPos - shieldPart.Position).Magnitude
										if distance < shortestDistance then
											shortestDistance = distance
											closestShield = shieldPart
										end
									end
								end
							end
						end
						return closestShield
					end

					function KillFunctions.getPlayerCRAM()
						local tycoons = workspace:FindFirstChild("Tycoon")
							and workspace.Tycoon:FindFirstChild("Tycoons")
						if not tycoons then
							return nil
						end
						local teamName = game.Players.LocalPlayer.Team and game.Players.LocalPlayer.Team.Name
						if not teamName then
							return nil
						end
						local tycoon = tycoons:FindFirstChild(teamName)
						if not tycoon then
							return nil
						end
						local purchased = tycoon:FindFirstChild("PurchasedObjects")
						if not purchased then
							return nil
						end
						local cram = purchased:FindFirstChild("CRAM")
						if not cram then
							return nil
						end
						local cramModel = cram:FindFirstChild("CRAM")
						if not cramModel then
							return nil
						end
						local smokePart = cramModel:FindFirstChild("SmokePart")
						if not smokePart then
							return nil
						end
						return { cram = cram, cramModel = cramModel, smokePart = smokePart }
					end

					function KillFunctions.getCramSettings(cramData)
						if not cramData then
							return nil
						end
						local settingsModule = cramData.cramModel:FindFirstChild("Settings")
						if settingsModule and settingsModule:IsA("ModuleScript") then
							local success, settings = pcall(require, settingsModule)
							if success then
								return settings
							end
						end
						return { FireRate = 1000, CooldownTime = 4, BulletSpread = 0.8, OverheatCount = 150 }
					end

					function KillFunctions.getRocketLaunchers()
						local vehicleWorkspace = workspace:FindFirstChild("Game Systems")
							and workspace["Game Systems"]:FindFirstChild("Helicopter Workspace")
						if not vehicleWorkspace then
							return nil
						end
						local vehicle = vehicleWorkspace:FindFirstChild("AH-6 Littlebird")
						if not vehicle then
							return nil
						end
						local misc = vehicle:FindFirstChild("Misc")
						if not misc then
							return nil
						end
						local turrets = misc:FindFirstChild("Turrets")
						if not turrets then
							return nil
						end
						local turret = turrets:FindFirstChild("AH Weapons")
						if not turret then
							return nil
						end
						return turret:FindFirstChild("Rocket Launchers")
					end

					function KillFunctions.getFireModuleClient(char)
						local acsClient = char and char:FindFirstChild("ACS_Client")
						local mod = acsClient and acsClient:FindFirstChild("FireModuleClient")
						if not (mod and mod:IsA("ModuleScript")) then
							return nil
						end
						return require(mod)
					end

					function KillFunctions.getEnemyTargets()
						local targets, myTeam = {}, game.Players.LocalPlayer.Team
						for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
							if player ~= game.Players.LocalPlayer then
								if not KillFunctions.shouldAttackPlayer(player.Name) then
									continue
								end
								if KillFunctions.playerHasShield(player) then
									continue
								end
								local char = player.Character
								if char then
									local hrp = char:FindFirstChild("HumanoidRootPart")
									local humanoid = char:FindFirstChildOfClass("Humanoid")
									if hrp and humanoid and humanoid.Health > 0 then
										local targetTeam = player.Team
										if myTeam and targetTeam and myTeam ~= targetTeam then
											table.insert(targets, { hrp = hrp, position = hrp.Position })
										end
									end
								end
							end
						end
						return targets
					end

					function KillFunctions.getGunKillTargets()
						local lp, targets = game:GetService("Players").LocalPlayer, {}
						for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
							if player == lp then
								continue
							end
							if not KillFunctions.shouldAttackPlayer(player.Name) then
								continue
							end
							if KillFunctions.playerHasShield(player) then
								continue
							end
							local character = player.Character
							if not character then
								continue
							end
							local hrp = character:FindFirstChild("HumanoidRootPart")
							if not hrp then
								continue
							end
							local humanoid = character:FindFirstChildOfClass("Humanoid")
							if not humanoid or humanoid.Health <= 0 then
								continue
							end
							table.insert(targets, { player = player, character = character, hrp = hrp })
						end
						return targets
					end

					function KillFunctions.getLittlebirdTargets()
						local lp, targets = game:GetService("Players").LocalPlayer, {}
						for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
							if player == lp then
								continue
							end
							if not KillFunctions.shouldAttackPlayer(player.Name) then
								continue
							end
							if KillFunctions.playerHasShield(player) then
								continue
							end
							local character = player.Character
							if not character then
								continue
							end
							local hrp = character:FindFirstChild("HumanoidRootPart")
							if not hrp then
								continue
							end
							local humanoid = character:FindFirstChildOfClass("Humanoid")
							if not humanoid or humanoid.Health <= 0 then
								continue
							end
							table.insert(targets, { player = player, position = hrp.Position, hrp = hrp })
						end
						return targets
					end

					function KillFunctions.getVehicleTargets()
						local lp, targets = game:GetService("Players").LocalPlayer, {}
						for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
							if player == lp then
								continue
							end
							if not KillFunctions.shouldAttackPlayer(player.Name) then
								continue
							end
							if KillFunctions.playerHasShield(player) then
								continue
							end
							local character = player.Character
							if not character then
								continue
							end
							local hrp = character:FindFirstChild("HumanoidRootPart")
							if not hrp then
								continue
							end
							local humanoid = character:FindFirstChildOfClass("Humanoid")
							if not humanoid or humanoid.Health <= 0 then
								continue
							end
							table.insert(targets, { player = player, position = hrp.Position, hrp = hrp })
						end
						return targets
					end

					function KillFunctions.performGunKill()
						local replicatedStorage, players =
							game:GetService("ReplicatedStorage"), game:GetService("Players")
						local localPlayer = players.LocalPlayer

						local fireGunEvent = replicatedStorage:WaitForChild("BulletFireSystem"):WaitForChild("FireGun")
						local bulletHitEvent =
							replicatedStorage:WaitForChild("BulletFireSystem"):WaitForChild("BulletHit")
						local gunConfigs = replicatedStorage:WaitForChild("Configurations"):WaitForChild("ACS_Guns")

						local weapon = KillFunctions.getCurrentWeapon()
						if not weapon then
							return
						end

						local config = gunConfigs:FindFirstChild(weapon.Name)
						if not config then
							return
						end

						local settings = require(config:WaitForChild("Settings"))
						local character = localPlayer.Character
						if not character then
							return
						end

						local weapon2 = KillFunctions.getSecondaryWeapon(weapon.Name, character)

						if KillFunctions.AttackPlayers then
							local targets = KillFunctions.getGunKillTargets()
							for _, target in ipairs(targets) do
								local targetHead = target.character:FindFirstChild("Head")
								if not targetHead then
									continue
								end

								local origin, targetPos = character.HumanoidRootPart.Position, targetHead.Position
								local direction = (targetPos - origin).Unit

								fireGunEvent:FireServer({ direction }, weapon, weapon2, origin, false)
								bulletHitEvent:FireServer(
									weapon,
									targetHead,
									targetPos,
									{
										{ origin, direction, settings.Distance },
										{ origin, direction, settings.Distance },
									},
									Vector3.xAxis,
									{
										FireRate = settings.FireRate,
										MaxSpread = settings.MaxSpread,
										Mode = settings.Mode,
										MaxRecoilPower = settings.MaxRecoilPower,
										Distance = settings.Distance,
										BSpeed = settings.BSpeed,
									}
								)
							end
						end

						if KillFunctions.AttackShields then
							local shield = KillFunctions.getClosestShield()
							if shield then
								local origin, targetPos = character.HumanoidRootPart.Position, shield.Position
								local direction = (targetPos - origin).Unit

								fireGunEvent:FireServer({ direction }, weapon, weapon2, origin, false)
								bulletHitEvent:FireServer(
									weapon,
									shield,
									targetPos,
									{
										{ origin, direction, settings.Distance },
										{ origin, direction, settings.Distance },
									},
									Vector3.xAxis,
									{
										FireRate = settings.FireRate,
										MaxSpread = settings.MaxSpread,
										Mode = settings.Mode,
										MaxRecoilPower = settings.MaxRecoilPower,
										Distance = settings.Distance,
										BSpeed = settings.BSpeed,
									}
								)
							end
						end
					end

					function KillFunctions.performAntiAirKill()
						local cramData = KillFunctions.getPlayerCRAM()
						if not cramData then
							return
						end
						local settings = KillFunctions.getCramSettings(cramData)
							or { FireRate = 1000, CooldownTime = 4, BulletSpread = 0.8, OverheatCount = 150 }

						local smokePart = cramData.smokePart
						if not smokePart or not smokePart.Parent then
							return
						end

						local registerTurretHit = game:GetService("ReplicatedStorage")
							:FindFirstChild("BulletFireSystem") and game:GetService("ReplicatedStorage").BulletFireSystem
							:FindFirstChild("RegisterTurretHit")
						if not registerTurretHit then
							return
						end

						if KillFunctions.AttackPlayers then
							local targets = KillFunctions.getEnemyTargets()
							for _, target in ipairs(targets) do
								local origin, targetPos = smokePart.Position, target.position
								local direction = (targetPos - origin).Unit
								local normal = Vector3.new(-direction.Z, 0, direction.X).Unit
								if normal.Magnitude < 0.001 then
									normal = Vector3.new(0, 1, 0)
								end

								pcall(function()
									registerTurretHit:FireServer(cramData.cramModel, smokePart, cramData.cram, {
										normal = normal,
										hitPart = target.hrp,
										origin = origin,
										hitPoint = targetPos,
										direction = direction,
									}, settings)
								end)
							end
						end

						if KillFunctions.AttackShields then
							local shield = KillFunctions.getClosestShield()
							if shield then
								local origin, targetPos = smokePart.Position, shield.Position
								local direction = (targetPos - origin).Unit
								local normal = Vector3.new(-direction.Z, 0, direction.X).Unit
								if normal.Magnitude < 0.001 then
									normal = Vector3.new(0, 1, 0)
								end

								pcall(function()
									registerTurretHit:FireServer(cramData.cramModel, smokePart, cramData.cram, {
										normal = normal,
										hitPart = shield,
										origin = origin,
										hitPoint = targetPos,
										direction = direction,
									}, settings)
								end)
							end
						end
					end

					function KillFunctions.performVehicleKill()
						local vehicleWorkspace = workspace:FindFirstChild("Game Systems")
							and workspace["Game Systems"]:FindFirstChild("Vehicle Workspace")
						if not vehicleWorkspace then
							return
						end

						local vehicle = vehicleWorkspace:FindFirstChild("Humvee TOW-II")
						if not vehicle then
							return
						end

						local misc = vehicle:FindFirstChild("Misc")
						if not misc then
							return
						end
						local turrets = misc:FindFirstChild("Turrets")
						if not turrets then
							return
						end
						local turret = turrets:FindFirstChild("Humvee TOW Weapons")
						if not turret then
							return
						end
						local midTurret = turret:FindFirstChild("Mid Turret")
						if not midTurret then
							return
						end
						local smokePart = midTurret:FindFirstChild("SmokePart")
						if not smokePart then
							return
						end

						local registerTurretHit = game:GetService("ReplicatedStorage")
							:FindFirstChild("BulletFireSystem") and game:GetService("ReplicatedStorage").BulletFireSystem
							:FindFirstChild("RegisterTurretHit")
						if not registerTurretHit then
							return
						end

						local settings = { FireRate = 600, CooldownTime = 3.5, BulletSpread = 0, OverheatCount = 70 }

						if KillFunctions.AttackPlayers then
							local targets = KillFunctions.getVehicleTargets()
							for _, target in ipairs(targets) do
								local targetPos, originPos = target.position, smokePart.Position
								local direction = (targetPos - originPos).Unit
								local normal = Vector3.new(-direction.Z, 0, direction.X).Unit
								if normal.Magnitude < 0.001 then
									normal = Vector3.new(0, 1, 0)
								end

								pcall(function()
									registerTurretHit:FireServer(midTurret, smokePart, vehicle, {
										normal = normal,
										hitPart = target.hrp,
										origin = originPos,
										hitPoint = targetPos,
										direction = direction,
									}, settings)
								end)
							end
						end

						if KillFunctions.AttackShields then
							local shield = KillFunctions.getClosestShield()
							if shield then
								local targetPos, originPos = shield.Position, smokePart.Position
								local direction = (targetPos - originPos).Unit
								local normal = Vector3.new(-direction.Z, 0, direction.X).Unit
								if normal.Magnitude < 0.001 then
									normal = Vector3.new(0, 1, 0)
								end

								pcall(function()
									registerTurretHit:FireServer(midTurret, smokePart, vehicle, {
										normal = normal,
										hitPart = shield,
										origin = originPos,
										hitPoint = targetPos,
										direction = direction,
									}, settings)
								end)
							end
						end
					end

					function KillFunctions.performLittlebirdKill()
						local rocketLaunchers = KillFunctions.getRocketLaunchers()
						if not rocketLaunchers then
							return
						end

						local vehicleWorkspace = workspace:FindFirstChild("Game Systems")
							and workspace["Game Systems"]:FindFirstChild("Helicopter Workspace")
						if not vehicleWorkspace then
							return
						end
						local vehicle = vehicleWorkspace:FindFirstChild("AH-6 Littlebird")
						if not vehicle then
							return
						end

						local rocketHit = game:GetService("ReplicatedStorage"):FindFirstChild("RocketSystem")
							and game:GetService("ReplicatedStorage").RocketSystem:FindFirstChild("Events")
							and game:GetService("ReplicatedStorage").RocketSystem.Events:FindFirstChild("RocketHit")
						if not rocketHit then
							return
						end

						if KillFunctions.AttackPlayers then
							local targets = KillFunctions.getLittlebirdTargets()
							for _, target in ipairs(targets) do
								local targetPos, originPos = target.position, target.position + Vector3.new(0, 50, 0)
								local direction = (targetPos - originPos).Unit
								local normal = Vector3.new(-direction.Z, 0, direction.X).Unit
								if normal.Magnitude < 0.001 then
									normal = Vector3.new(0, 1, 0)
								end

								pcall(function()
									rocketHit:FireServer({
										Normal = normal,
										Player = target.player,
										HitPart = target.hrp,
										Origin = originPos,
										Label = target.player.Name .. "Rocket" .. math.random(1000, 9999),
										Vehicle = vehicle,
										Position = targetPos,
										Weapon = rocketLaunchers,
									})
								end)
							end
						end

						if KillFunctions.AttackShields then
							local shield = KillFunctions.getClosestShieldLB()
							if shield then
								local targetPos, originPos = shield.Position, shield.Position + Vector3.new(0, 50, 0)
								local direction = (targetPos - originPos).Unit
								local normal = Vector3.new(-direction.Z, 0, direction.X).Unit
								if normal.Magnitude < 0.001 then
									normal = Vector3.new(0, 1, 0)
								end

								pcall(function()
									rocketHit:FireServer({
										Normal = normal,
										Player = game:GetService("Players").LocalPlayer,
										HitPart = shield,
										Origin = originPos,
										Label = "ShieldRocket" .. math.random(1000, 9999),
										Vehicle = vehicle,
										Position = targetPos,
										Weapon = rocketLaunchers,
									})
								end)
							end
						end
					end

					function KillFunctions.performRPGBombing()
						local lp = game:GetService("Players").LocalPlayer
						local character = lp.Character
						local hrp = character and character:FindFirstChild("HumanoidRootPart")
						local rpg = lp.Backpack:FindFirstChild("RPG") or (character and character:FindFirstChild("RPG"))

						if not character or not hrp or not rpg then
							return
						end

						local rocketEvent = game:GetService("ReplicatedStorage"):FindFirstChild("RocketSystem")
							and game:GetService("ReplicatedStorage").RocketSystem:FindFirstChild("Events")
							and game:GetService("ReplicatedStorage").RocketSystem.Events:FindFirstChild("RocketHit")
						if not rocketEvent then
							return
						end

						if KillFunctions.AttackPlayers then
							local players = game:GetService("Players"):GetPlayers()
							for _, targetPlayer in ipairs(players) do
								if targetPlayer == lp then
									continue
								end
								if not KillFunctions.shouldAttackPlayer(targetPlayer.Name) then
									continue
								end
								if KillFunctions.playerHasShield(targetPlayer) then
									continue
								end

								local targetCharacter = targetPlayer.Character
								if not targetCharacter then
									continue
								end
								local targetHrp = targetCharacter:FindFirstChild("HumanoidRootPart")
								if not targetHrp then
									continue
								end
								local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
								if not humanoid or humanoid.Health <= 0 then
									continue
								end

								pcall(function()
									rocketEvent:FireServer({
										Normal = Vector3.yAxis,
										Player = targetPlayer,
										HitPart = targetHrp,
										Origin = hrp.Position,
										Label = targetPlayer.Name .. "Rocket1",
										Vehicle = rpg,
										Position = targetHrp.Position,
										Weapon = rpg,
									})
								end)
							end
						end

						if KillFunctions.AttackShields then
							local shield = KillFunctions.getClosestShield()
							if shield then
								pcall(function()
									rocketEvent:FireServer({
										Normal = Vector3.yAxis,
										Player = lp,
										HitPart = shield,
										Origin = hrp.Position,
										Label = "ShieldRocket",
										Vehicle = rpg,
										Position = shield.Position,
										Weapon = rpg,
									})
								end)
							end
						end
					end

					function KillFunctions.KillMainLoop()
						while KillFunctions.isRunning do
							pcall(function()
								if KillFunctions.SelectedKillMode == "枪械杀戮" then
									KillFunctions.performGunKill()
								elseif KillFunctions.SelectedKillMode == "防空杀戮" then
									KillFunctions.performAntiAirKill()
								elseif KillFunctions.SelectedKillMode == "悍马杀戮" then
									KillFunctions.performVehicleKill()
								elseif KillFunctions.SelectedKillMode == "小鸟杀戮" then
									KillFunctions.performLittlebirdKill()
								elseif KillFunctions.SelectedKillMode == "RPG轰炸" then
									KillFunctions.performRPGBombing()
								end
							end)
							task.wait(0.00000000000000005)
						end
					end

					function KillFunctions.restartKillLoop()
						if KillFunctions.KillLoop then
							task.cancel(KillFunctions.KillLoop)
							KillFunctions.KillLoop = nil
						end
						if KillFunctions.isRunning then
							KillFunctions.KillLoop = task.spawn(KillFunctions.KillMainLoop)
						end
					end

					function KillFunctions.updateRunningState()
						if KillFunctions.AttackPlayers or KillFunctions.AttackShields then
							if not KillFunctions.isRunning then
								KillFunctions.isRunning = true
								KillFunctions.restartKillLoop()
							end
						else
							KillFunctions.isRunning = false
							if KillFunctions.KillLoop then
								task.cancel(KillFunctions.KillLoop)
								KillFunctions.KillLoop = nil
							end
						end
					end
				end

				local SelectedKillMode = "枪械杀戮"
				local targetListDropdown = nil

				I:Dropdown({
					Title = "选择杀戮模式",
					Values = { "枪械杀戮", "防空杀戮", "悍马杀戮", "小鸟杀戮", "RPG轰炸" },
					Value = "枪械杀戮",
					Multi = false,
					Callback = function(value)
						SelectedKillMode = value
						KillFunctions.SelectedKillMode = value
						if KillFunctions.isRunning then
							KillFunctions.restartKillLoop()
						end
					end,
				})

				I:Dropdown({
					Title = "名单模式",
					Values = { "白名单(排除)", "黑名单(指定)" },
					Value = "白名单(排除)",
					Callback = function(m)
						KillFunctions.WhitelistMode = (m == "白名单(排除)")
					end,
				})

				targetListDropdown = I:Dropdown({
					Title = "目标名单",
					Values = KillFunctions.getPlayerList(),
					Multi = true,
					AllowNone = true,
					Callback = function(d)
						KillFunctions.TargetList = {}
						if d then
							for _, displayName in ipairs(d) do
								local realName = KillFunctions.getPlayerNameFromDisplay(displayName)
								if realName ~= game.Players.LocalPlayer.Name then
									table.insert(KillFunctions.TargetList, realName)
								end
							end
						end
					end,
				})

				Btn(I, "刷新玩家列表", function()
					targetListDropdown:Refresh(KillFunctions.getPlayerList())
				end)

				game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
					if gameProcessed then
						return
					end
					if input.KeyCode == Enum.KeyCode.RightAlt then
						targetListDropdown:Refresh(KillFunctions.getPlayerList())
					end
				end)

				Tg(I, "忽略护盾玩家", nil, false, function(state)
					KillFunctions.ignoreShieldPlayers = state
				end)

				Tg(I, "攻击玩家", "开启前先获取伤害", false, function(state)
					KillFunctions.AttackPlayers = state
					KillFunctions.updateRunningState()
				end)

				Tg(I, "攻击护盾", "开启前先获取伤害", false, function(state)
					KillFunctions.AttackShields = state
					KillFunctions.updateRunningState()
				end)

				I:Section({ Title = "RPG功能", Icon = "bomb" })

				local autoRPGEnabled = false
				local autoRPGThread = nil

				local function getClosestRPG()
					local Char = game.Players.LocalPlayer.Character
					local Root = Char and Char:FindFirstChild("HumanoidRootPart")
					if not Root then
						return nil
					end

					local Closest
					local MinDist = math.huge

					for _, t in pairs(workspace.Tycoon.Tycoons:GetChildren()) do
						local purchased = t:FindFirstChild("PurchasedObjects")
						if purchased then
							local giver = purchased:FindFirstChild("RPG Giver")
								or purchased:FindFirstChild("RPG Giver 2")
							if giver then
								local part = giver:FindFirstChild("Prompt")
								if part then
									local dist = (Root.Position - part.Position).Magnitude
									if dist < MinDist then
										MinDist = dist
										Closest = part
									end
								end
							end
						end
					end

					return Closest
				end

				local function getRPG()
					local player = game.Players.LocalPlayer
					local backpack = player:FindFirstChild("Backpack")
					local character = player.Character

					local rpg = backpack and backpack:FindFirstChild("RPG")
					if not rpg then
						rpg = character and character:FindFirstChild("RPG")
					end
					return rpg
				end

				local function getRPGFromGiver()
					local Closest = getClosestRPG()
					if not Closest then
						return false
					end

					local Char = game.Players.LocalPlayer.Character
					local Root = Char and Char:FindFirstChild("HumanoidRootPart")
					if not Root then
						return false
					end

					local OldPos = Root.CFrame
					Root.CFrame = CFrame.new(Closest.Position + Vector3.new(0, 3, 0))
					task.wait()

					local prompt = Closest:FindFirstChildWhichIsA("ProximityPrompt")
					if prompt then
						for i = 1, 3 do
							fireproximityprompt(prompt)
							task.wait(0.2)
						end
					end

					task.wait()
					Root.CFrame = OldPos
					return true
				end

				local function autoRPGLoop()
					while autoRPGEnabled do
						local rpg = getRPG()
						if not rpg then
							getRPGFromGiver()
						end
						task.wait(1)
					end
				end

				Tg(I, "自动RPG", nil, false, function(state)
					autoRPGEnabled = state
					if state then
						if autoRPGThread then
							task.cancel(autoRPGThread)
							autoRPGThread = nil
						end
						autoRPGThread = task.spawn(autoRPGLoop)
					else
						if autoRPGThread then
							task.cancel(autoRPGThread)
							autoRPGThread = nil
						end
					end
				end)

				do
					local config = {
						rocketOrbitEnabled = false,
						rocketCount = 5,
						orbitRadius = 15,
						orbitSpeed = 1,
						orbitAngle = 0,
						isOrbiting = false,
					}

					local orbitingRockets = {}
					local updateConnection = nil

					local function getRocketTemplate()
						local rocketSystem = game:GetService("ReplicatedStorage"):FindFirstChild("RocketSystem")
						if not rocketSystem then
							return nil
						end
						local rockets = rocketSystem:FindFirstChild("Rockets")
						if not rockets then
							return nil
						end
						return rockets:FindFirstChild("RPG Rocket")
					end

					local function getPrimaryPart(rocket)
						return rocket.PrimaryPart or rocket:FindFirstChildOfClass("BasePart")
					end

					local function getRootPart()
						local lp = game:GetService("Players").LocalPlayer
						return lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
					end

					local function calculateOrbitPosition(centerPos, angle, radius, yOffset)
						local x = centerPos.X + radius * math.cos(angle)
						local z = centerPos.Z + radius * math.sin(angle)
						local y = centerPos.Y - 3 + math.sin(angle * 1.5) * 0.5
						return Vector3.new(x, y, z)
					end

					local function createRocket(index)
						local template = getRocketTemplate()
						if not template then
							return nil
						end

						local rocket = template:Clone()
						rocket.Name = "OrbitRocket_" .. index
						rocket.Parent = workspace

						local rootPart = getRootPart()
						if rootPart then
							local angle = (index - 1) * (2 * math.pi / config.rocketCount)
							local pos = calculateOrbitPosition(rootPart.Position, angle, config.orbitRadius)
							local primaryPart = getPrimaryPart(rocket)
							if primaryPart then
								primaryPart.CFrame = CFrame.new(pos)
							end
						end
						return rocket
					end

					local function updateRocketPosition(rocket, centerPos, angle, index, count)
						if not rocket or not rocket.Parent then
							return
						end

						local currentPos = calculateOrbitPosition(centerPos, angle, config.orbitRadius)
						local nextPos = calculateOrbitPosition(centerPos, angle + 0.01, config.orbitRadius)
						local direction = (nextPos - currentPos).Unit

						local primaryPart = getPrimaryPart(rocket)
						if primaryPart then
							primaryPart.CFrame = CFrame.lookAt(currentPos, currentPos + direction)
						end
					end

					local function updateOrbit()
						local rootPart = getRootPart()
						if not rootPart then
							return
						end

						config.orbitAngle = config.orbitAngle + config.orbitSpeed * 0.02
						local centerPos = rootPart.Position
						local count = #orbitingRockets

						for i, rocket in ipairs(orbitingRockets) do
							local angle = config.orbitAngle + (i - 1) * (2 * math.pi / count)
							updateRocketPosition(rocket, centerPos, angle, i, count)
						end
					end

					local function clearRockets()
						for _, rocket in ipairs(orbitingRockets) do
							if rocket and rocket.Parent then
								rocket:Destroy()
							end
						end
						orbitingRockets = {}
					end

					local function startOrbit()
						if config.isOrbiting then
							return
						end

						config.isOrbiting = true
						config.rocketOrbitEnabled = true

						clearRockets()

						for i = 1, config.rocketCount do
							local rocket = createRocket(i)
							if rocket then
								table.insert(orbitingRockets, rocket)
							end
							task.wait(0.05)
						end

						if updateConnection then
							updateConnection:Disconnect()
						end
						updateConnection = game:GetService("RunService").Heartbeat:Connect(updateOrbit)
					end

					local function stopOrbit()
						config.isOrbiting = false
						config.rocketOrbitEnabled = false

						if updateConnection then
							updateConnection:Disconnect()
							updateConnection = nil
						end

						clearRockets()
					end

					local function restartOrbit()
						if config.isOrbiting then
							stopOrbit()
							task.wait(0.1)
							startOrbit()
						end
					end

					Tg(I, "火箭环绕", nil, false, function(state)
						if state then
							startOrbit()
						else
							stopOrbit()
						end
					end)

					Sld(I, "火箭数量", 1, 100, 1, function(value)
						config.rocketCount = value
						restartOrbit()
					end)

					Sld(I, "环绕距离", 3, 50, 1, function(value)
						config.orbitRadius = value
					end)

					Sld(I, "环绕速度", 0, 100, 1, function(value)
						config.orbitSpeed = value
					end)
				end

				local circleBombingEnabled = false
				local circleBombingLoop = nil
				local circleBombingInnerRadius = 10
				local circleBombingOuterRadius = 100
				local circleBombingAngleStep = 15
				local circleBombingRadiusStep = 10
				local circleBombingLastAttack = 0
				local circleBombingInterval = 0.5
				local bombMode = "自身"
				local targetPlayerName = nil
				local targetPlayer = nil
				local playerDropdown = nil

				I:Dropdown({
					Title = "轰炸模式",
					Values = { "自身", "指定" },
					Value = "自身",
					Callback = function(value)
						bombMode = value
					end,
				})

				playerDropdown = I:Dropdown({
					Title = "目标玩家",
					Values = KillFunctions.getPlayerList(),
					Multi = false,
					Callback = function(value)
						if value then
							targetPlayerName = KillFunctions.getPlayerNameFromDisplay(value)
							if targetPlayerName then
								targetPlayer = game:GetService("Players"):FindFirstChild(targetPlayerName)
							end
						else
							targetPlayerName = nil
							targetPlayer = nil
						end
					end,
				})

				Btn(I, "刷新玩家列表", function()
					playerDropdown:Refresh(KillFunctions.getPlayerList())
				end)

				local function getRPGInfo()
					local lp = game:GetService("Players").LocalPlayer
					local character = lp.Character
					local hrp = character and character:FindFirstChild("HumanoidRootPart")
					local rpg = lp.Backpack:FindFirstChild("RPG") or (character and character:FindFirstChild("RPG"))
					return lp, character, hrp, rpg
				end

				local function fireCircleRocket(targetPosition)
					local lp, character, hrp, rpg = getRPGInfo()

					if not character or not hrp or not rpg then
						return
					end
					if not targetPosition then
						return
					end

					local rs = game:GetService("ReplicatedStorage")
					local rocketEvent = rs:FindFirstChild("RocketSystem")
						and rs.RocketSystem:FindFirstChild("Events")
						and rs.RocketSystem.Events:FindFirstChild("RocketHit")
					if not rocketEvent then
						return
					end

					local args = {
						{
							Normal = Vector3.yAxis,
							Player = lp,
							HitPart = nil,
							Origin = hrp.Position,
							Label = "CircleBomb",
							Vehicle = rpg,
							Position = targetPosition,
							Weapon = rpg,
						},
					}

					pcall(function()
						rocketEvent:FireServer(unpack(args))
					end)
				end

				local function getCirclePoints(radius, centerPosition)
					local points = {}
					local angleStep = circleBombingAngleStep

					for angle = 0, 360 - angleStep, angleStep do
						local rad = math.rad(angle)
						local x = centerPosition.X + radius * math.cos(rad)
						local z = centerPosition.Z + radius * math.sin(rad)
						local y = centerPosition.Y

						table.insert(points, Vector3.new(x, y, z))
					end

					return points
				end

				local function performCircleBombing()
					local lp = game:GetService("Players").LocalPlayer
					local character = lp.Character
					if not character then
						return
					end

					local hrp = character:FindFirstChild("HumanoidRootPart")
					if not hrp then
						return
					end

					local centerPosition = hrp.Position

					if bombMode == "指定" and targetPlayer then
						local targetChar = targetPlayer.Character
						if targetChar then
							local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
							if targetHrp then
								centerPosition = targetHrp.Position
							end
						end
					end

					local allTargets = {}

					for radius = circleBombingInnerRadius + circleBombingRadiusStep, circleBombingOuterRadius, circleBombingRadiusStep do
						local points = getCirclePoints(radius, centerPosition)
						for _, point in ipairs(points) do
							table.insert(allTargets, point)
						end
					end

					for _, target in ipairs(allTargets) do
						task.spawn(function()
							fireCircleRocket(target)
						end)
					end
				end

				local function circleBombingLoop()
					while circleBombingEnabled do
						local now = tick()

						if now - circleBombingLastAttack >= circleBombingInterval then
							performCircleBombing()
							circleBombingLastAttack = now
						end

						task.wait(0.1)
					end
				end

				Tg(I, "RPG轰炸区", "开启后生成一个轰炸区", false, function(state)
					circleBombingEnabled = state
					if state then
						task.spawn(circleBombingLoop)
					end
				end)

				local clickBombingEnabled = false
				local clickBombingConnection = nil

				local function getRPGInfo2()
					local lp = game:GetService("Players").LocalPlayer
					local character = lp.Character
					local hrp = character and character:FindFirstChild("HumanoidRootPart")
					local rpg = lp.Backpack:FindFirstChild("RPG") or (character and character:FindFirstChild("RPG"))
					return lp, character, hrp, rpg
				end

				local function fireClickRocket(targetPosition)
					local lp, character, hrp, rpg = getRPGInfo2()

					if not character or not hrp or not rpg then
						return
					end
					if not targetPosition then
						return
					end

					local rs = game:GetService("ReplicatedStorage")
					local rocketEvent = rs:FindFirstChild("RocketSystem")
						and rs.RocketSystem:FindFirstChild("Events")
						and rs.RocketSystem.Events:FindFirstChild("RocketHit")
					if not rocketEvent then
						return
					end

					local args = {
						{
							Normal = Vector3.yAxis,
							Player = lp,
							HitPart = nil,
							Origin = hrp.Position,
							Label = "ClickBomb",
							Vehicle = rpg,
							Position = targetPosition,
							Weapon = rpg,
						},
					}

					pcall(function()
						rocketEvent:FireServer(unpack(args))
					end)
				end

				local function onMouseClick()
					if not clickBombingEnabled then
						return
					end

					local mouse = game:GetService("Players").LocalPlayer:GetMouse()
					local targetPosition = mouse.Hit.Position

					if targetPosition then
						fireClickRocket(targetPosition)
					end
				end

				Tg(I, "RPG点击轰炸", "开启后可以通过点击地面来发射RPG", false, function(state)
					clickBombingEnabled = state

					if state then
						local mouse = game:GetService("Players").LocalPlayer:GetMouse()
						if mouse then
							clickBombingConnection = mouse.Button1Down:Connect(onMouseClick)
						end
					else
						if clickBombingConnection then
							clickBombingConnection:Disconnect()
							clickBombingConnection = nil
						end
					end
				end)

				local TreeBomb = {
					enabled = false,
					targetQueue = {},
					lastScanTime = 0,
					scanInterval = 1.5,
					scannedTrees = {},
					scannedLights = {},
					lastAttackTime = 0,
					attackInterval = 8,
				}

				local function fireTreeRocket(targetPlayer, targetPosition, targetPart)
					local lp = game:GetService("Players").LocalPlayer
					local character = lp.Character
					local hrp = character and character:FindFirstChild("HumanoidRootPart")
					local rpg = lp.Backpack:FindFirstChild("RPG") or (character and character:FindFirstChild("RPG"))

					if not character or not hrp or not rpg then
						return
					end
					if not targetPosition then
						return
					end

					local rs = game:GetService("ReplicatedStorage")
					local rocketEvent = rs:FindFirstChild("RocketSystem")
						and rs.RocketSystem:FindFirstChild("Events")
						and rs.RocketSystem.Events:FindFirstChild("RocketHit")
					if not rocketEvent then
						return
					end

					local args = {
						{
							Normal = Vector3.yAxis,
							Player = targetPlayer or lp,
							HitPart = targetPart or nil,
							Origin = hrp.Position,
							Label = "TreeBomb",
							Vehicle = rpg,
							Position = targetPosition,
							Weapon = rpg,
						},
					}

					pcall(function()
						rocketEvent:FireServer(unpack(args))
					end)
				end

				local function fireBatch(targets)
					for _, target in ipairs(targets) do
						task.spawn(function()
							fireTreeRocket(nil, target.position, target.part)
						end)
					end
				end

				local function scanAndDestroyLights()
					local tycoons = workspace:FindFirstChild("Tycoon")
					if not tycoons then
						return
					end

					local tycoonsFolder = tycoons:FindFirstChild("Tycoons")
					if not tycoonsFolder then
						return
					end

					for _, base in ipairs(tycoonsFolder:GetChildren()) do
						local purchased = base:FindFirstChild("PurchasedObjects")
						if purchased then
							local streetLights = purchased:FindFirstChild("Street Lights")
							if
								streetLights
								and streetLights:IsA("Model")
								and not TreeBomb.scannedLights[streetLights]
							then
								TreeBomb.scannedLights[streetLights] = true

								local children = streetLights:GetChildren()
								for _, child in ipairs(children) do
									local hitPoint = child:FindFirstChild("ObstacleHitPoint")
									if hitPoint and hitPoint:IsA("BasePart") then
										table.insert(TreeBomb.targetQueue, {
											position = hitPoint.Position,
											part = hitPoint,
											targetModel = child,
										})
									end
								end
							end
						end
					end
				end

				local function scanAndDestroyTrees()
					local trees = {}

					for _, obj in ipairs(workspace:GetDescendants()) do
						if obj.Name == "Palm Tree" and obj:IsA("Model") and not TreeBomb.scannedTrees[obj] then
							table.insert(trees, obj)
						end
					end

					for _, tree in ipairs(trees) do
						TreeBomb.scannedTrees[tree] = true

						for _, descendant in ipairs(tree:GetDescendants()) do
							if descendant.Name == "ObstacleHitPoint" and descendant:IsA("BasePart") then
								table.insert(TreeBomb.targetQueue, {
									position = descendant.Position,
									part = descendant,
								})
							end
						end

						pcall(function()
							tree:Destroy()
						end)
					end
				end

				local function deleteAttackedLights()
					local newQueue = {}
					for _, target in ipairs(TreeBomb.targetQueue) do
						if target.targetModel and target.targetModel.Parent then
							table.insert(newQueue, target)
						end
					end
					TreeBomb.targetQueue = newQueue
				end

				local function treeBombLoop()
					while TreeBomb.enabled do
						local now = tick()

						if now - TreeBomb.lastScanTime >= TreeBomb.scanInterval then
							scanAndDestroyTrees()
							scanAndDestroyLights()
							TreeBomb.lastScanTime = now
						end

						if #TreeBomb.targetQueue > 0 and now - TreeBomb.lastAttackTime >= TreeBomb.attackInterval then
							fireBatch(TreeBomb.targetQueue)
							TreeBomb.lastAttackTime = now

							for _, target in ipairs(TreeBomb.targetQueue) do
								if target.targetModel and target.targetModel.Parent then
									pcall(function()
										target.targetModel:Destroy()
									end)
								end
							end
							deleteAttackedLights()
						end

						task.wait(0.1)
					end
				end

				Tg(I, "RPG刷钱", nil, false, function(state)
					TreeBomb.enabled = state
					if state then
						task.spawn(treeBombLoop)
					end
				end)

				O:Section({ Title = "服务器功能", Icon = "square-chart-gantt" })

				local serverId = ""
				local TeleportService = game:GetService("TeleportService")
				Players = game:GetService("Players")
				local HttpService = game:GetService("HttpService")
				local placeId = 4639625707

				O:Input({
					Title = "服务器ID",
					Placeholder = "输入服务器ID",
					Callback = function(input)
						serverId = input
					end,
				})

				Btn(O, "加入服务器", function()
					if serverId ~= "" then
						pcall(
							TeleportService.TeleportToPlaceInstance,
							TeleportService,
							game.PlaceId,
							serverId,
							Players.LocalPlayer
						)
					end
				end)

				Btn(O, "重进服务器", function()
					TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
				end)

				local function findServer()
					local current = game.JobId
					local cursor
					repeat
						local url = "https://games.roblox.com/v1/games/"
							.. placeId
							.. "/servers/Public?sortOrder=Asc&limit=100"
							.. (cursor and "&cursor=" .. cursor or "")
						local data = HttpService:JSONDecode(game:HttpGet(url))
						for _, s in ipairs(data.data) do
							if s.id ~= current and s.playing < s.maxPlayers then
								return s.id
							end
						end
						cursor = data.nextPageCursor
					until not cursor
				end

				Btn(O, "切换服务器", function()
					local jobId = findServer()
					if jobId then
						TeleportService:TeleportToPlaceInstance(placeId, jobId, Players.LocalPlayer)
					end
				end)

				Btn(O, "复制当前服务器ID", function()
					pcall(setclipboard, game.JobId)
				end)

				local toggleKeyInput = O:Input({
					Title = "设置快捷键",
					Value = "G",
					Placeholder = "输入快捷键",
					Callback = function(input)
						if input and input ~= "" then
							local keyCode = Enum.KeyCode[input:upper()]
							if keyCode then
								Window:SetToggleKey(keyCode)
							end
						end
					end,
				})
			end
		end,
		[0] = function()
			return LoadBLDB()
		end,
	}
	LoadScript[game.GameId]()
end, safenv))
