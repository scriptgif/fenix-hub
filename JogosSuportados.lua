-- Ajuste conforme o seu ambiente (loadstring/readfile ou require no Studio)
local SteelFighters = loadstring(readfile("https://raw.githubusercontent.com/scriptgif/fenix-hub/refs/heads/main/SteelFighters.lua"))()

return {
	{
		Name = SteelFighters.Name,
		Id = SteelFighters.PlaceId,
		Module = SteelFighters,
	},
}
