local modname = mcl_badmoebel.modname
local spawn_shower_particles = mcl_badmoebel.spawn_shower_particles

for _, state in ipairs({"aus", "an"}) do
	local is_on = (state == "an")
	minetest.register_node(modname .. ":nasszelle_" .. state, {
		description = is_on and "Nasszellen-Duschmodul (Aktiv)" or "Nasszellen-Duschmodul (Boden)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		use_texture_alpha = "blend",
		drop = modname .. ":nasszelle_aus",
		tiles = {
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
		},
		node_box = {
			type = "fixed",
			fixed = {
				{-0.5, -0.5, -0.5, 0.5, -0.42, 0.5},
				{-0.5, -0.42, 0.44, 0.5, 1.5, 0.5},
				{-0.06, 1.38, 0.12, 0.06, 1.44, 0.44},
				{-0.14, 1.32, 0.04, 0.14, 1.38, 0.24},
			}
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = is_on and 1 or 0},
		on_rightclick = function(pos, node)
			node.name = modname .. (is_on and ":nasszelle_aus" or ":nasszelle_an")
			minetest.swap_node(pos, node)
		end,
	})
end

minetest.register_abm({
	label = "Nasszelle Duschwasser",
	nodenames = {modname .. ":nasszelle_an"},
	interval = 0.5,
	chance = 1,
	action = function(pos)
		spawn_shower_particles(pos, 1.30, 0.16)
	end,
})

for _, state in ipairs({"aus", "an"}) do
	local is_on = (state == "an")
	minetest.register_node(modname .. ":wanddusche_" .. state, {
		description = is_on and "Wand-Duschmodul (Aktiv)" or "Wand-Duschmodul (Vorwand)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		use_texture_alpha = "blend",
		drop = modname .. ":wanddusche_aus",
		tiles = {
			"mcl_badmoebel_chrom.png",
			"mcl_badmoebel_chrom.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
		},
		node_box = {
			type = "fixed",
			fixed = {
				{-0.5, -0.5, 0.45, 0.5, 1.5, 0.5},
				{-0.12, 0.15, 0.38, 0.12, 0.30, 0.45},
				{-0.03, 0.30, 0.41, 0.03, 1.44, 0.45},
				{-0.03, 1.38, 0.10, 0.03, 1.44, 0.45},
				{-0.15, 1.33, 0.02, 0.15, 1.38, 0.24},
			}
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = is_on and 1 or 0},
		on_rightclick = function(pos, node)
			node.name = modname .. (is_on and ":wanddusche_aus" or ":wanddusche_an")
			minetest.swap_node(pos, node)
		end,
	})
end

minetest.register_abm({
	label = "Wanddusche Duschwasser",
	nodenames = {modname .. ":wanddusche_an"},
	interval = 0.5,
	chance = 1,
	action = function(pos)
		spawn_shower_particles(pos, 1.31, 0.16)
	end,
})

for _, door in ipairs({"geschlossen", "offen"}) do
	for _, water in ipairs({"aus", "an"}) do
		local is_open = (door == "offen")
		local is_on = (water == "an")
		local boxes = {
			{-0.5, -0.5, -0.5, 0.5, -0.42, 0.5},
			{-0.5, -0.42, 0.44, 0.5, 1.5, 0.5},
			{-0.5, -0.42, -0.5, -0.44, 1.5, 0.5},
			{0.44, -0.42, -0.5, 0.5, 1.5, 0.5},
			{-0.44, 1.42, -0.5, 0.44, 1.5, -0.44},
			{-0.08, 1.36, 0.14, 0.08, 1.44, 0.44},
		}
		if not is_open then
			table.insert(boxes, {-0.44, -0.42, -0.5, 0.44, 1.42, -0.44})
		else
			table.insert(boxes, {-0.43, -0.42, -0.5, -0.37, 1.42, 0.36})
		end

		minetest.register_node(modname .. ":kabine1_" .. door .. "_" .. water, {
			description = (not is_open and not is_on) and "1x1 Duschkabine (Innentür)" or "1x1 Duschkabine",
			drawtype = "nodebox",
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			use_texture_alpha = "blend",
			drop = modname .. ":kabine1_geschlossen_aus",
			tiles = {
				"mcl_badmoebel_keramik.png",
				"mcl_badmoebel_keramik.png",
				"mcl_badmoebel_klarglas.png",
				"mcl_badmoebel_klarglas.png",
				"mcl_badmoebel_klarglas.png",
				"mcl_badmoebel_klarglas.png",
			},
			node_box = {type = "fixed", fixed = boxes},
			groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = (not is_open and not is_on) and 0 or 1},
			on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
				local toggle_water = false
				if clicker and clicker:get_player_control().sneak then
					toggle_water = true
				elseif pointed_thing and pointed_thing.above and (pointed_thing.above.y - pos.y) > 0.85 then
					toggle_water = true
				end
				local next_door = toggle_water and door or (is_open and "geschlossen" or "offen")
				local next_water = toggle_water and (is_on and "aus" or "an") or water
				node.name = modname .. ":kabine1_" .. next_door .. "_" .. next_water
				minetest.swap_node(pos, node)
			end,
		})
	end
end

minetest.register_abm({
	label = "1x1 Duschkabine Wasser",
	nodenames = {modname .. ":kabine1_geschlossen_an", modname .. ":kabine1_offen_an"},
	interval = 0.5,
	chance = 1,
	action = function(pos)
		spawn_shower_particles(pos, 1.32, 0.15)
	end,
})

for _, door in ipairs({"geschlossen", "offen"}) do
	for _, water in ipairs({"aus", "an"}) do
		local is_open = (door == "offen")
		local is_on = (water == "an")
		local boxes = {
			{-0.5, -0.5, -0.5, 1.5, -0.42, 1.5},
			{-0.5, -0.42, 1.44, 1.5, 1.5, 1.5},
			{-0.5, -0.42, -0.5, -0.44, 1.5, 1.5},
			{1.44, -0.42, -0.5, 1.5, 1.5, 1.5},
			{-0.44, 1.42, -0.5, 1.44, 1.5, -0.44},
			{0.42, 1.42, 0.5, 0.58, 1.5, 1.44},
			{0.25, 1.34, 0.25, 0.75, 1.42, 0.75},
		}
		if not is_open then
			table.insert(boxes, {-0.44, -0.42, -0.5, 0.49, 1.42, -0.44})
			table.insert(boxes, {0.51, -0.42, -0.5, 1.44, 1.42, -0.44})
		else
			table.insert(boxes, {-0.43, -0.42, -0.5, -0.37, 1.42, 0.42})
			table.insert(boxes, {1.37, -0.42, -0.5, 1.43, 1.42, 0.42})
		end

		minetest.register_node(modname .. ":kabine2x2_" .. door .. "_" .. water, {
			description = (not is_open and not is_on) and "2x2 Luxus-Duschkabine (Geteilte Innentür)" or "2x2 Luxus-Duschkabine",
			drawtype = "nodebox",
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			use_texture_alpha = "blend",
			drop = modname .. ":kabine2x2_geschlossen_aus",
			tiles = {
				"mcl_badmoebel_keramik.png",
				"mcl_badmoebel_keramik.png",
				"mcl_badmoebel_klarglas.png",
				"mcl_badmoebel_klarglas.png",
				"mcl_badmoebel_klarglas.png",
				"mcl_badmoebel_klarglas.png",
			},
			node_box = {type = "fixed", fixed = boxes},
			groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = (not is_open and not is_on) and 0 or 1},
			on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
				local toggle_water = false
				if clicker and clicker:get_player_control().sneak then
					toggle_water = true
				elseif pointed_thing and pointed_thing.above and (pointed_thing.above.y - pos.y) > 0.85 then
					toggle_water = true
				end
				local next_door = toggle_water and door or (is_open and "geschlossen" or "offen")
				local next_water = toggle_water and (is_on and "aus" or "an") or water
				node.name = modname .. ":kabine2x2_" .. next_door .. "_" .. next_water
				minetest.swap_node(pos, node)
			end,
		})
	end
end

minetest.register_abm({
	label = "2x2 Luxus-Duschkabine Wasser",
	nodenames = {modname .. ":kabine2x2_geschlossen_an", modname .. ":kabine2x2_offen_an"},
	interval = 0.5,
	chance = 1,
	action = function(pos)
		local node = minetest.get_node(pos)
		local fdir = minetest.facedir_to_dir(node.param2)
		local right = {x = fdir.z, y = 0, z = -fdir.x}
		local center = {
			x = pos.x + (fdir.x + right.x) * 0.5,
			y = pos.y,
			z = pos.z + (fdir.z + right.z) * 0.5,
		}
		spawn_shower_particles(center, 1.32, 0.28)
	end,
})
