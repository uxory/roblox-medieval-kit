-- A small market shop. Use: require(Shop)(MedievalKit, workspace, CFrame.new(0, 0, 0))
return function(Kit: any, parent: Instance, frame: CFrame): Instance
	local L = Kit.Looks
	local b = Kit.new(parent, "Shop", frame)
	local red, wood, green = Color3.fromRGB(158, 92, 76), Color3.fromRGB(150, 98, 74), Color3.fromRGB(46, 104, 76)
	local W, H, D = 26, 13, 18

	b:block("Floor", Vector3.new(W + 4, 0.8, D + 6), Vector3.new(0, -0.1, D / 2 - 2), L.Paving, Color3.fromRGB(170, 156, 150))
	b:block("Back", Vector3.new(W, H, 1), Vector3.new(0, H / 2, D), L.Brick, red)
	for side = -1, 1, 2 do
		b:block("Side", Vector3.new(1, H, D), Vector3.new(side * W / 2, H / 2, D / 2), L.Brick, red)
		b:block("Front", Vector3.new(7, H, 1), Vector3.new(side * 9.5, H / 2, 0), L.Brick, red)
		b:window(Vector3.new(side * 9.5, 6.4, -0.5), 2.8, 4, { shutters = green })
	end
	b:block("AboveCounter", Vector3.new(12, 3, 1), Vector3.new(0, H - 1.5, 0), L.Brick, red)
	b:block("BelowCounter", Vector3.new(12, 3.4, 1), Vector3.new(0, 1.7, 0), L.Boards, wood)
	b:block("Counter", Vector3.new(13, 0.6, 2.6), Vector3.new(0, 3.7, -0.4), L.Boards, wood)
	b:sign(Vector3.new(0, 10.3, -0.8), Vector3.new(12, 2.2, 0.5), "Market", { background = green })
	b:gableRoof(W, D, H, 32, Color3.fromRGB(112, 74, 108))
	b:bulbs(Vector3.new(-13, 12.4, -2.4), Vector3.new(13, 12.4, -2.4), 12, 0.5)
	b:lantern(Vector3.new(-5.2, 7.4, -1.6))
	b:lantern(Vector3.new(5.2, 7.4, -1.6))
	return b.parent
end
