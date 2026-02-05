-- Syndrix Hub | Compact MM2 Script with Wind UI + Spawner Feature

if game.CoreGui:FindFirstChild("SyndrixHub") then
	game.CoreGui.SyndrixHub:Destroy()
end

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "SyndrixHub"
gui.IgnoreGuiInset = true

------------------------------------------------
-- LOADING BAR (10s)
------------------------------------------------
local loader = Instance.new("Frame", gui)
loader.Size = UDim2.new(0,300,0,100)
loader.Position = UDim2.new(0.5,0,0.5,0)
loader.AnchorPoint = Vector2.new(0.5,0.5)
loader.BackgroundColor3 = Color3.fromRGB(15,15,15)
Instance.new("UICorner", loader).CornerRadius = UDim.new(0,12)

local ltitle = Instance.new("TextLabel", loader)
ltitle.Size = UDim2.new(1,0,0,30)
ltitle.Position = UDim2.new(0,0,0,10)
ltitle.BackgroundTransparency = 1
ltitle.Text = "Loading Syndrix Hub..."
ltitle.Font = Enum.Font.GothamBold
ltitle.TextSize = 16
ltitle.TextColor3 = Color3.fromRGB(255,70,70)

local barBG = Instance.new("Frame", loader)
barBG.Position = UDim2.new(0.05,0,0.7,0)
barBG.Size = UDim2.new(0.9,0,0,10)
barBG.BackgroundColor3 = Color3.fromRGB(40,40,40)
Instance.new("UICorner", barBG)

local bar = Instance.new("Frame", barBG)
bar.Size = UDim2.new(0,0,1,0)
bar.BackgroundColor3 = Color3.fromRGB(255,70,70)
Instance.new("UICorner", bar)

-- Animate loading bar 10 seconds
TweenService:Create(bar, TweenInfo.new(10), {Size=UDim2.new(1,0,1,0)}):Play()
task.wait(10)
loader:Destroy()

------------------------------------------------
-- MAIN HUB FRAME (Compact + Wind UI Background)
------------------------------------------------
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,300,0,400)
main.Position = UDim2.new(0.5,0,0.5,0)
main.AnchorPoint = Vector2.new(0.5,0.5)
main.BackgroundTransparency = 1 -- Wind UI style

-- Gradient + Stroke for Wind UI
local gradient = Instance.new("UIGradient", main)
gradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(30,40,55)), ColorSequenceKeypoint.new(1, Color3.fromRGB(18,18,18))})
gradient.Rotation = 45

local bg = Instance.new("Frame", main)
bg.Size = UDim2.new(1,0,1,0)
bg.BackgroundColor3 = Color3.fromRGB(18,18,18)
bg.BackgroundTransparency = 0.2
Instance.new("UICorner", bg).CornerRadius = UDim.new(0,16)

local stroke = Instance.new("UIStroke", bg)
stroke.Color = Color3.fromRGB(255,70,70)
stroke.Thickness = 1
stroke.Transparency = 0.3

-- Title
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,-40,0,30)
title.BackgroundTransparency = 1
title.Text = "SYNDRIX HUB"
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = Color3.fromRGB(255,70,70)

------------------------------------------------
-- SCROLLABLE TOGGLES PANEL
------------------------------------------------
local scrollFrame = Instance.new("ScrollingFrame", main)
scrollFrame.Position = UDim2.new(0.05,0,0.08,0)
scrollFrame.Size = UDim2.new(0.9,0,0.4,0)
scrollFrame.CanvasSize = UDim2.new(0,0,1,0)
scrollFrame.ScrollBarThickness = 6
scrollFrame.BackgroundTransparency = 1
local layout = Instance.new("UIListLayout", scrollFrame)
layout.Padding = UDim.new(0,4)

local function createToggle(text, callback)
	local f = Instance.new("Frame", scrollFrame)
	f.Size = UDim2.new(1,0,0,30)
	f.BackgroundColor3 = Color3.fromRGB(30,30,30)
	Instance.new("UICorner", f)

	local l = Instance.new("TextLabel", f)
	l.Size = UDim2.new(0.7,0,1,0)
	l.Position = UDim2.new(0,8,0,0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.TextColor3 = Color3.new(1,1,1)
	l.TextXAlignment = Enum.TextXAlignment.Left

	local b = Instance.new("TextButton", f)
	b.Size = UDim2.new(0,40,0,18)
	b.Position = UDim2.new(1,-48,0.5,-9)
	b.BackgroundColor3 = Color3.fromRGB(70,70,70)
	b.Text = ""
	Instance.new("UICorner", b).CornerRadius = UDim.new(1,0)

	local state = false
	b.MouseButton1Click:Connect(function()
		state = not state
		b.BackgroundColor3 = state and Color3.fromRGB(255,70,70) or Color3.fromRGB(70,70,70)
		if callback then callback(state) end
	end)
end

-- Original toggles
local autoAccept, freezeTrade, declineOff, fastTrade = false,false,false,false
createToggle("Auto Accept Trade", function(on) autoAccept=on end)
createToggle("Freeze Trade", function(on) freezeTrade=on end)
createToggle("Decline Trade OFF", function(on) declineOff=on end)
createToggle("Fast Trade", function(on) fastTrade=on end)

------------------------------------------------
-- ITEM PANEL (Spawner)
------------------------------------------------
local rarityColors = {Godly=Color3.fromRGB(255,70,70), Ancient=Color3.fromRGB(255,190,70), Unique=Color3.fromRGB(70,200,255)}
local itemDatabase = {
	{n="Gingerscope", r="Godly", i="🔫"},
	{n="Harvester", r="Ancient", i="🪓"},
	{n="Evergreen", r="Godly", i="🎄"},
	{n="Snow Dagger", r="Unique", i="❄️"},
	{n="Icepiercer", r="Ancient", i="🧊"},
	{n="Traveler's Gun", r="Godly", i="🌍"},
	{n="Celestial Set", r="Ancient", i="✨"},
	{n="Ornament", r="Unique", i="🎁"},
}
local selectedItems = {}

local itemFrame = Instance.new("Frame", main)
itemFrame.Size = UDim2.new(0.9,0,0.45,0)
itemFrame.Position = UDim2.new(0.05,0,0.5,0)
itemFrame.BackgroundTransparency = 1

-- Search bar
local search = Instance.new("TextBox", itemFrame)
search.Size = UDim2.new(0.9,0,0,22)
search.Position = UDim2.new(0.05,0,0,6)
search.PlaceholderText = "Spawner Item"
search.Font = Enum.Font.Gotham
search.TextSize = 12
search.BackgroundColor3 = Color3.fromRGB(35,35,35)
search.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", search)

-- Context label (shows original item warning)
local context = Instance.new("TextLabel", itemFrame)
context.Size = UDim2.new(0.9,0,0,18)
context.Position = UDim2.new(0.05,0,0,32)
context.BackgroundTransparency = 1
context.Font = Enum.Font.GothamBold
context.TextSize = 10
context.TextColor3 = Color3.fromRGB(255,70,70)

-- Scrolling item list
local list = Instance.new("ScrollingFrame", itemFrame)
list.Position = UDim2.new(0.05,0,0,50)
list.Size = UDim2.new(0.9,0,0,90)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 6
local listLayout = Instance.new("UIListLayout", list)
listLayout.Padding = UDim.new(0,4)

-- Trade slots
local slotFrame = Instance.new("Frame", itemFrame)
slotFrame.Size = UDim2.new(0.9,0,0,36)
slotFrame.Position = UDim2.new(0.05,0,1,-44)
slotFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
Instance.new("UICorner", slotFrame)
local slots = {}
for i=1,4 do
	local s = Instance.new("TextLabel", slotFrame)
	s.Size = UDim2.new(0.23,0,0.8,0)
	s.Position = UDim2.new((i-1)*0.25+0.01,0,0.1,0)
	s.BackgroundColor3 = Color3.fromRGB(40,40,40)
	s.Text = "+"
	s.Font = Enum.Font.GothamBold
	s.TextSize = 12
	s.TextColor3 = Color3.fromRGB(120,120,120)
	Instance.new("UICorner", s)
	slots[i] = s
end

local function refreshSlots()
	for i=1,4 do
		if selectedItems[i] then
			local it = selectedItems[i]
			slots[i].Text = it.i.." "..it.n
			slots[i].TextColor3 = rarityColors[it.r]
		else
			slots[i].Text = "+"
			slots[i].TextColor3 = Color3.fromRGB(120,120,120)
		end
	end
end

local function refreshList(filter)
	for _,c in ipairs(list:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local count = 0
	for _,it in ipairs(itemDatabase) do
		if not filter or it.n:lower():find(filter:lower()) then
			count += 1
			local b = Instance.new("TextButton", list)
			b.Size = UDim2.new(1,0,0,22)
			b.Text = it.i.." "..it.n.." ["..it.r.."]"
			b.Font = Enum.Font.GothamBold
			b.TextSize = 10
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.BackgroundColor3 = Color3.fromRGB(38,38,38)
			b.TextColor3 = rarityColors[it.r]
			Instance.new("UICorner", b)
			b.MouseButton1Click:Connect(function()
				context.Text = "Original item first so you can spawn"
				if #selectedItems < 4 then
					table.insert(selectedItems, it)
					refreshSlots()
				end
			end)
		end
	end
	list.CanvasSize = UDim2.new(0,0,0,count*26)
end

search:GetPropertyChangedSignal("Text"):Connect(function()
	refreshList(search.Text)
end)
refreshList()

------------------------------------------------
-- CLICKABLE UI TOGGLE BUTTON
------------------------------------------------
local toggleButton = Instance.new("TextButton", gui)
toggleButton.Size = UDim2.new(0,40,0,40)
toggleButton.Position = UDim2.new(0,10,0.5,-20)
toggleButton.Text = "≡"
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 20
toggleButton.BackgroundColor3 = Color3.fromRGB(255,70,70)
toggleButton.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", toggleButton)

toggleButton.MouseButton1Click:Connect(function()
	main.Visible = not main.Visible
end)

------------------------------------------------
-- KEYBIND (RightShift)
------------------------------------------------
UserInputService.InputBegan:Connect(function(i,g)
	if not g and i.KeyCode == Enum.KeyCode.RightShift then
		main.Visible = not main.Visible
	end
end)
