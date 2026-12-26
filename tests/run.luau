-- Studio checks. Returns a report; use: require(run)(MedievalKit, Shop)
return function(Kit: any, Shop: any): string
	local root = Instance.new("Folder")
	root.Name = "MedievalKitTest"
	root.Parent = workspace
	local passed, failed = 0, {}
	local function check(name: string, value: boolean)
		if value then passed += 1 else table.insert(failed, name) end
	end
	local function named(model: Instance, name: string): { any }
		local list = {}
		for _, d in model:GetDescendants() do if d.Name == name then table.insert(list, d) end end
		return list
	end

	local ok, err = pcall(function()
		local frame = CFrame.new(0, 2000, 0) * CFrame.Angles(0, math.rad(90), 0)
		local b = Kit.new(root, "Unit", frame)
		local p = b:block("P", Vector3.new(1, 2, 3), Vector3.new(4, 5, 6), Kit.Looks.Brick, Color3.new(1, 0, 0))
		check("block uses the frame", (p.Position - frame:PointToWorldSpace(Vector3.new(4, 5, 6))).Magnitude < 0.01)
		check("block is anchored", p.Anchored)
		check("block has material and variant", p.Material == Enum.Material.Brick and p.MaterialVariant == "MkBrick")

		b:bulbs(Vector3.zero, Vector3.new(10, 0, 0), 5, 2)
		check("bulbs: count + 1", #named(b.parent, "Bulb") == 6)
		check("wires: count", #named(b.parent, "Wire") == 5)
		check("bulbs refuses 0", not pcall(b.bulbs, b, Vector3.zero, Vector3.one, 0))

		b:battlements(25, 10, 0, Kit.Looks.Brick, Color3.new(1, 1, 1))
		check("battlements count", #named(b.parent, "Merlon") == 5)

		b:gableRoof(20, 16, 10, 30, Color3.new(1, 1, 1))
		local slopes = named(b.parent, "RoofSlope")
		check("two slopes", #slopes == 2)
		for _, s in slopes do
			-- the inner edge of each slope must be the high one, at the ridge
			local a = frame:PointToObjectSpace(s.CFrame * Vector3.new(0, 0, s.Size.Z / 2))
			local c = frame:PointToObjectSpace(s.CFrame * Vector3.new(0, 0, -s.Size.Z / 2))
			local inner, outer = if math.abs(a.Z - 8) < math.abs(c.Z - 8) then a else c, if math.abs(a.Z - 8) < math.abs(c.Z - 8) then c else a
			check("slope rises to the ridge", inner.Y > outer.Y and math.abs(inner.Z - 8) < 0.1)
		end
		check("roof refuses a bad pitch", not pcall(b.gableRoof, b, 20, 16, 10, 90, Color3.new()))
		check("installMaterials refuses unknown keys", not pcall(Kit.installMaterials, { Lava = {} }))

		local s = b:sign(Vector3.zero, Vector3.new(8, 2, 0.5), "Hello")
		check("sign shows its text", s:FindFirstChildWhichIsA("TextLabel", true).Text == "Hello")

		local shop = Shop(Kit, root, frame * CFrame.new(100, 0, 0))
		check("example builds", #shop:GetDescendants() > 50)
		for _, d in shop:GetDescendants() do if d:IsA("BasePart") and not d.Anchored then check("example anchored", false) end end
	end)
	root:Destroy()
	if not ok then table.insert(failed, "error: " .. tostring(err)) end
	return if #failed == 0 then `{passed} passed, 0 failed` else `{passed} passed, {#failed} failed: ` .. table.concat(failed, "; ")
end
