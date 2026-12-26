# Roblox Medieval Kit

Build medieval-style buildings in Roblox Studio from code, with four original tileable materials.

![Example shop](examples/shop.png)

- `src/MedievalKit.luau`: walls, windows with shutters, signs, lanterns, string lights, battlements and gable roofs.
- `tools/generate_textures.py`: generates bricks, paving, roof tiles and boards (color, normal and roughness maps).
- `textures/`: the generated maps at 1024×1024, ready to upload.
- `examples/Shop.luau`: the small market shop in the picture.

This is an early project: names and arguments may still change.

## Use

1. In Studio, create a ModuleScript named `MedievalKit` in `ReplicatedStorage` and paste `src/MedievalKit.luau` into it.
2. Build something:

```lua
local Kit = require(game.ReplicatedStorage.MedievalKit)
local house = Kit.new(workspace, "House", CFrame.new(0, 0, 0))

house:block("Wall", Vector3.new(20, 12, 1), Vector3.new(0, 6, 0), Kit.Looks.Brick, Color3.fromRGB(158, 92, 76))
house:window(Vector3.new(0, 6, -0.5), 4, 5, { shutters = Color3.fromRGB(46, 104, 76) })
house:gableRoof(20, 16, 12, 30, Color3.fromRGB(112, 74, 108))
```

Every building has its own frame: the front looks toward -Z and the floor is at Y = 0.

## Materials (optional)

Without this step the kit uses the standard Roblox materials.

1. Upload the images in `textures/` to your own Roblox account.
2. Run this once in Studio with your own ids:

```lua
Kit.installMaterials({
	Brick = { color = "rbxassetid://ID", normal = "rbxassetid://ID", roughness = "rbxassetid://ID" },
	-- also: Paving, Roof, Boards
})
```

To generate them again, or at another size:

```
pip install -r requirements.txt
python tools/generate_textures.py textures --size 1024 --seed 5
```

## Tests

`python tools/bundle.py test > bundle.luau` joins the module, the example and the checks into one script. Run it in Studio: it builds in a temporary folder, removes it and prints a report.

## How it was made

The code was written with Claude Code while building a Roblox lobby. No third-party assets are included.

## License

MIT, see [LICENSE](LICENSE). It covers the code and the textures.

---

**In italiano:** un kit per costruire edifici medievali in Roblox Studio con il codice, più quattro materiali originali generati in Python. Copia `src/MedievalKit.luau` in un ModuleScript e segui gli esempi qui sopra.
