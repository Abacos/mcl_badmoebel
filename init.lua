local modname = minetest.get_current_modname()
local modpath = minetest.get_modpath(modname)

mcl_badmoebel = {
	modname = modname,
	modpath = modpath,
	version = "6.2",
}

dofile(modpath .. "/common.lua")
dofile(modpath .. "/dusche.lua")
dofile(modpath .. "/whirlpool.lua")
dofile(modpath .. "/toilette.lua")
dofile(modpath .. "/waschbecken_spiegel.lua")
dofile(modpath .. "/sauna.lua")
