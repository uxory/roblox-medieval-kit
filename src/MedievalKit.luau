--!strict
-- MedievalKit: build medieval-style buildings from code, in Studio or at runtime.
-- Every building has its own frame: the front looks toward -Z and the floor is at Y = 0.
local MedievalKit = {}

export type Look = { material: Enum.Material, variant: string }
export type Builder = {
	parent: Instance,
	frame: CFrame,
	block: (self: Builder, name: string, size: Vector3, position: Vector3, look: Look, color: Color3, rotation: CFrame?) -> Part,
	window: (self: Builder, position: Vector3, width: number, height: number, options: WindowOptions?) -> (),
	bulbs: (self: Builder, from: Vector3, to: Vector3, count: number, sag: number?) -> (),
	lantern: (self: Builder, position: Vector3) -> (),
	sign: (self: Builder, position: Vector3, size: Vector3, text: string, options: SignOptions?) -> Part,
	battlements: (self: Builder, width: number, y: number, z: number, look: Look, color: Color3) -> (),
	gableRoof: (self: Builder, width: number, depth: number, y: number, pitch: number, color: Color3) -> (),
}
export type WindowOptions = { lit: boolean?, shutters: Color3?, frame: Color3? }
export type SignOptions = { background: Color3?, color: Color3?, font: Font? }

local PLAIN: Look = { material = Enum.Material.SmoothPlastic, variant = "" }
local NEON: Look = { material = Enum.Material.Neon, variant = "" }
local METAL: Look = { material = Enum.Material.Metal, variant = "" }

-- The variants are optional: without them Roblox shows the base material.
MedievalKit.Looks = {
	Brick = { material = Enum.Material.Brick, variant = "MkBrick" } :: Look,
	Paving = { material = Enum.Material.Pavement, variant = "MkPaving" } :: Look,
	Roof = { material = Enum.Material.RoofShingles, variant = "MkRoof" } :: Look,
	Boards = { material = Enum.Material.Wood, variant = "MkBoards" } :: Look,
	Plain = PLAIN,
	Neon = NEON,
	Metal = METAL,
}

local BASE = {
	Brick = { Enum.Material.Brick, 9 },
	Paving = { Enum.Material.Pavement, 14 },
	Roof = { Enum.Material.RoofShingles, 10 },
	Boards = { Enum.Material.Wood, 8 },
}

export type TextureIds = { color: string, normal: string, roughness: string }

-- Creates the MaterialVariants from textures that you uploaded to your own account.
-- Keys: Brick, Paving, Roof, Boards. Values: content ids such as "rbxassetid://123".
function MedievalKit.installMaterials(textures: { [string]: TextureIds })
	local service = game:GetService("MaterialService")
	for key, ids in textures do
		local base = (BASE :: any)[key]
		assert(base, `unknown material "{key}": use Brick, Paving, Roof or Boards`)
		local name = "Mk" .. key
		local variant = service:FindFirstChild(name) :: MaterialVariant? or Instance.new("MaterialVariant")
		assert(variant)
		variant.Name = name
		variant.BaseMaterial = base[1]
		variant.StudsPerTile = base[2]
		variant.ColorMap = ids.color
		variant.NormalMap = ids.normal
		variant.RoughnessMap = ids.roughness
		variant.Parent = service
	end
end

local Methods = {}
Methods.__index = Methods

-- Starts a building. The model is placed with its front on -Z of `frame`.
function MedievalKit.new(parent: Instance, name: string, frame: CFrame): Builder
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return setmetatable({ parent = model, frame = frame }, Methods) :: any
end

function Methods.block(self: any, name: string, size: Vector3, position: Vector3, look: Look, color: Color3, rotation: CFrame?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = self.frame * CFrame.new(position) * (rotation or CFrame.identity)
	part.Material = look.material
	part.MaterialVariant = look.variant
	part.Color = color
	part.Parent = self.parent
	return part
end

local function decoration(part: Part): Part
	part.CastShadow = false
	part.CanCollide = false
	return part
end

-- `position` is the centre of the glass, on the outer face of the wall.
function Methods.window(self: any, position: Vector3, width: number, height: number, options: WindowOptions?)
	local o: WindowOptions = options or {}
	local lit = o.lit ~= false
	local frame = o.frame or Color3.fromRGB(196, 182, 194)
	local function at(x: number, y: number, z: number): Vector3
		return position + Vector3.new(x, y, z)
	end
	decoration(self:block("Glass", Vector3.new(width, height, 0.3), at(0, 0, -0.1), if lit then NEON else PLAIN, if lit then Color3.fromRGB(214, 156, 112) else Color3.fromRGB(38, 44, 84)))
	for side = -1, 1, 2 do
		self:block("Jamb", Vector3.new(0.7, height + 0.5, 0.9), at(side * (width / 2 + 0.3), 0, -0.25), PLAIN, frame)
		if o.shutters then
			self:block("Shutter", Vector3.new(width * 0.52, height + 0.2, 0.3), at(side * (width * 0.78 + 0.5), 0, -0.35), MedievalKit.Looks.Boards, o.shutters, CFrame.Angles(0, math.rad(side * 14), 0))
		end
	end
	self:block("Lintel", Vector3.new(width + 2.2, 0.9, 1.1), at(0, height / 2 + 0.4, -0.3), PLAIN, frame)
	self:block("Sill", Vector3.new(width + 2.4, 0.6, 1.5), at(0, -height / 2 - 0.3, -0.45), PLAIN, frame)
	self:block("Bar", Vector3.new(0.28, height, 0.35), at(0, 0, -0.3), PLAIN, frame)
	self:block("Bar", Vector3.new(width, 0.28, 0.35), at(0, height * 0.12, -0.32), PLAIN, frame)
end

-- A string of small lamps between two points. `sag` is how far the middle hangs down.
function Methods.bulbs(self: any, from: Vector3, to: Vector3, count: number, sag: number?)
	assert(count >= 1, "count must be at least 1")
	local drop = sag or 0
	local last: Vector3? = nil
	for i = 0, count do
		local t = i / count
		local point = from:Lerp(to, t) - Vector3.new(0, drop * 4 * t * (1 - t), 0)
		local bulb = decoration(self:block("Bulb", Vector3.one * 0.62, point, NEON, Color3.fromRGB(255, 214, 128)))
		bulb.Shape = Enum.PartType.Ball
		if last then
			local step = point - last
			decoration(self:block("Wire", Vector3.new(0.12, 0.12, step.Magnitude), (point + last) / 2 + Vector3.new(0, 0.35, 0), PLAIN, Color3.fromRGB(40, 34, 40), CFrame.lookAt(Vector3.zero, step)))
		end
		last = point
	end
end

function Methods.lantern(self: any, position: Vector3)
	local dark = Color3.fromRGB(40, 36, 44)
	local glass = decoration(self:block("LanternGlass", Vector3.new(1.1, 1.7, 1.1), position, NEON, Color3.fromRGB(214, 146, 92)))
	self:block("LanternTop", Vector3.new(1.6, 0.4, 1.6), position + Vector3.new(0, 1, 0), METAL, dark)
	self:block("LanternBase", Vector3.new(1.5, 0.3, 1.5), position - Vector3.new(0, 1, 0), METAL, dark)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			self:block("LanternBar", Vector3.new(0.16, 1.8, 0.16), position + Vector3.new(x * 0.55, 0, z * 0.55), METAL, dark)
		end
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 176, 92)
	light.Range = 16
	light.Brightness = 0.8
	light.Parent = glass
end

function Methods.sign(self: any, position: Vector3, size: Vector3, text: string, options: SignOptions?): Part
	local o: SignOptions = options or {}
	local board = self:block("Sign", size, position, PLAIN, o.background or Color3.fromRGB(38, 92, 62))
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = math.clamp(110 / size.Y, 14, 60)
	gui.LightInfluence = 0
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0.08, 0.08)
	label.Size = UDim2.fromScale(0.84, 0.84)
	label.FontFace = o.font or Font.new("rbxasset://fonts/families/Balthazar.json")
	label.TextScaled = true
	label.TextColor3 = o.color or Color3.fromRGB(236, 224, 176)
	label.Text = text
	label.Parent = gui
	return board
end

-- A row of merlons centred on X = 0.
function Methods.battlements(self: any, width: number, y: number, z: number, look: Look, color: Color3)
	local count = math.max(1, math.floor(width / 5))
	for i = 0, count - 1 do
		self:block("Merlon", Vector3.new(3, 3.6, 1.6), Vector3.new((i - (count - 1) / 2) * 5, y + 1.8, z), look, color)
	end
end

-- Two slopes that meet over the middle of the building. `y` is the top of the walls,
-- `pitch` is in degrees. The walls run from Z = 0 to Z = depth.
function Methods.gableRoof(self: any, width: number, depth: number, y: number, pitch: number, color: Color3)
	assert(pitch > 0 and pitch < 80, "pitch must be between 0 and 80 degrees")
	local angle = math.rad(pitch)
	local overhang = 1.5
	local run = depth / 2 + overhang
	local rise = depth / 2 * math.tan(angle)
	for side = -1, 1, 2 do
		local middle = Vector3.new(0, y + rise - run / 2 * math.tan(angle), depth / 2 + side * run / 2)
		self:block("RoofSlope", Vector3.new(width + 3, 0.9, run / math.cos(angle)), middle, MedievalKit.Looks.Roof, color, CFrame.Angles(side * angle, 0, 0))
	end
	self:block("Ridge", Vector3.new(width + 3.4, 0.9, 1.2), Vector3.new(0, y + rise + 0.3, depth / 2), MedievalKit.Looks.Boards, Color3.fromRGB(110, 66, 56))
end

return MedievalKit
