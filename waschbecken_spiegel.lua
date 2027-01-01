local modname = mcl_badmoebel.modname
local register_water_overlay = mcl_badmoebel.register_water_overlay
local remove_overlays_near = mcl_badmoebel.remove_overlays_near

minetest.register_node(modname .. ":mesh_wasser_waschbecken", {
	description = "Waschbecken Wasser Mesh",
	drawtype = "nodebox",
	paramtype = "light",
	tiles = {"mcl_badmoebel_wasser.png"},
	use_texture_alpha = "blend",
	node_box = {
		type = "fixed",
		fixed = {{-0.27, -0.05, -0.21, 0.27, 0.05, 0.21}},
	},
	groups = {not_in_creative_inventory = 1},
})

register_water_overlay(modname .. ":waschbecken_wasser_overlay", modname .. ":mesh_wasser_waschbecken", 0.667, 0.667)

local function update_sink_water(pos, param2, show)
	remove_overlays_near(pos, 0.8, modname .. ":waschbecken_wasser_overlay")
	if show then
		local fdir = minetest.facedir_to_dir(param2 or 0)
		local p = {
			x = pos.x + fdir.x * 0.04,
			y = pos.y + 0.34,
			z = pos.z + fdir.z * 0.04,
		}
		local obj = minetest.add_entity(p, modname .. ":waschbecken_wasser_overlay")
		if obj then
			obj:set_yaw(minetest.dir_to_yaw(fdir))
		end
	end
end

for _, state in ipairs({"leer", "voll"}) do
	local is_full = (state == "voll")
	minetest.register_node(modname .. ":waschbecken_" .. state, {
		description = is_full and "Waschbecken (Gefüllt)" or "Waschbecken",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		drop = modname .. ":waschbecken_leer",
		tiles = {
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
		},
		node_box = {
			type = "fixed",
			fixed = {
				{-0.14, -0.5, -0.05, 0.14, 0.22, 0.25},
				{-0.36, 0.22, -0.26, 0.36, 0.28, 0.34},
				{-0.36, 0.28, -0.26, 0.36, 0.46, -0.18},
				{-0.36, 0.28, 0.26, 0.36, 0.46, 0.34},
				{-0.36, 0.28, -0.18, -0.28, 0.46, 0.26},
				{0.28, 0.28, -0.18, 0.36, 0.46, 0.26},
				{-0.04, 0.46, 0.24, 0.04, 0.60, 0.32},
				{-0.03, 0.55, 0.08, 0.03, 0.60, 0.24},
			}
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = is_full and 1 or 0},
		on_rightclick = function(pos, node)
			local next_full = not is_full
			node.name = modname .. (next_full and ":waschbecken_voll" or ":waschbecken_leer")
			minetest.swap_node(pos, node)
			update_sink_water(pos, node.param2, next_full)
		end,
		on_destruct = function(pos)
			update_sink_water(pos, 0, false)
		end,
	})
end

minetest.register_node(modname .. ":mesh_spiegel_glas", {
	description = "Spiegelglas Mesh",
	drawtype = "nodebox",
	paramtype = "light",
	tiles = {"mcl_badmoebel_spiegel.png"},
	node_box = {
		type = "fixed",
		fixed = {{-0.38, -0.38, -0.01, 0.38, 0.39, 0.01}},
	},
	groups = {not_in_creative_inventory = 1},
})

register_water_overlay(modname .. ":spiegel_glas_overlay", modname .. ":mesh_spiegel_glas", 0.667, 0.667)

local function update_mirror_glass(pos, param2, show)
	remove_overlays_near(pos, 0.8, modname .. ":spiegel_glas_overlay")
	if show then
		local fdir = minetest.facedir_to_dir(param2 or 0)
		local p = {
			x = pos.x + fdir.x * 0.445,
			y = pos.y + 0.01,
			z = pos.z + fdir.z * 0.445,
		}
		local obj = minetest.add_entity(p, modname .. ":spiegel_glas_overlay")
		if obj then
			obj:set_yaw(minetest.dir_to_yaw(fdir))
		end
	end
end

minetest.register_node(modname .. ":spiegel", {
	description = "Badspiegel (Weißer Rahmen)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {
		"mcl_badmoebel_keramik.png",
		"mcl_badmoebel_keramik.png",
		"mcl_badmoebel_keramik.png",
		"mcl_badmoebel_keramik.png",
		"mcl_badmoebel_keramik.png",
		"mcl_badmoebel_keramik.png",
	},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.44, -0.44, 0.46, 0.44, 0.46, 0.50},
			{-0.44, 0.40, 0.42, 0.44, 0.46, 0.50},
			{-0.44, -0.44, 0.42, 0.44, -0.38, 0.50},
			{-0.44, -0.38, 0.42, -0.38, 0.40, 0.50},
			{0.38, -0.38, 0.42, 0.44, 0.40, 0.50},
		}
	},
	groups = {pickaxey = 1, hand = 1},
	on_construct = function(pos)
		local node = minetest.get_node(pos)
		update_mirror_glass(pos, node.param2, true)
	end,
	after_place_node = function(pos)
		local node = minetest.get_node(pos)
		update_mirror_glass(pos, node.param2, true)
	end,
	on_destruct = function(pos)
		update_mirror_glass(pos, 0, false)
	end,
})

minetest.register_lbm({
	label = "Badspiegel Glas-Overlay aktualisieren",
	name = modname .. ":refresh_mirror_glass_v544",
	nodenames = {modname .. ":spiegel"},
	run_at_every_load = true,
	action = function(pos, node)
		update_mirror_glass(pos, node.param2, true)
	end,
})
