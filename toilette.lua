local modname = mcl_badmoebel.modname
local register_water_overlay = mcl_badmoebel.register_water_overlay
local remove_overlays_near = mcl_badmoebel.remove_overlays_near
local set_player_pose = mcl_badmoebel.set_player_pose

minetest.register_node(modname .. ":mesh_wasser_toilette", {
	description = "Toilette Wasser Mesh",
	drawtype = "nodebox",
	paramtype = "light",
	tiles = {"mcl_badmoebel_wasser.png"},
	use_texture_alpha = "blend",
	node_box = {
		type = "fixed",
		fixed = {{-0.13, -0.03, -0.16, 0.13, 0.03, 0.16}},
	},
	groups = {not_in_creative_inventory = 1},
})

register_water_overlay(modname .. ":toilette_wasser_overlay", modname .. ":mesh_wasser_toilette", 0.667, 0.667)

minetest.register_entity(modname .. ":toilette_sitz_entity", {
	initial_properties = {
		visual = "sprite",
		textures = {"mcl_badmoebel_klarglas.png"},
		visual_size = {x = 0.01, y = 0.01},
		physical = false,
		pointable = false,
		static_save = false,
	},
	on_step = function(self)
		local children = self.object:get_children()
		if not children or #children == 0 then
			self.object:remove()
			return
		end
		for _, child in ipairs(children) do
			if child:is_player() then
				set_player_pose(child, "sit", true)
				local ctrl = child:get_player_control()
				if ctrl.jump or ctrl.sneak then
					child:set_detach()
					child:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
					set_player_pose(child, "stand", false)
					self.object:remove()
					return
				end
			end
		end
	end,
})

local function update_toilet_water(pos, param2, show)
	remove_overlays_near(pos, 0.8, modname .. ":toilette_wasser_overlay")
	if show then
		local fdir = minetest.facedir_to_dir(param2 or 0)
		local p = {
			x = pos.x - fdir.x * 0.06,
			y = pos.y - 0.14,
			z = pos.z - fdir.z * 0.06,
		}
		local obj = minetest.add_entity(p, modname .. ":toilette_wasser_overlay")
		if obj then
			obj:set_yaw(minetest.dir_to_yaw(fdir))
		end
	end
end

for _, lid in ipairs({"zu", "offen"}) do
	local is_open = (lid == "offen")
	local boxes = {
		{-0.18, -0.5, -0.15, 0.18, -0.22, 0.25},
		{-0.22, -0.22, -0.32, 0.22, -0.16, 0.22},
		{-0.22, -0.16, -0.32, 0.22, -0.02, -0.24},
		{-0.22, -0.16, 0.14, 0.22, -0.02, 0.22},
		{-0.22, -0.16, -0.24, -0.14, -0.02, 0.14},
		{0.14, -0.16, -0.24, 0.22, -0.02, 0.14},
		{-0.24, -0.02, 0.20, 0.24, 0.48, 0.42},
	}
	if not is_open then
		table.insert(boxes, {-0.23, -0.02, -0.33, 0.23, 0.04, 0.20})
	else
		table.insert(boxes, {-0.23, 0.02, 0.14, 0.23, 0.52, 0.20})
	end

	minetest.register_node(modname .. ":toilette_" .. lid, {
		description = is_open and "Toilette (Geöffnet)" or "Toilette (Sitzbar)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		drop = modname .. ":toilette_zu",
		tiles = {
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
			"mcl_badmoebel_keramik.png",
		},
		node_box = {type = "fixed", fixed = boxes},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = is_open and 1 or 0},
		on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
			if not clicker or not clicker:is_player() then return end
			local ctrl = clicker:get_player_control()

			if not is_open then
				node.name = modname .. ":toilette_offen"
				minetest.swap_node(pos, node)
				update_toilet_water(pos, node.param2, true)
				return
			end

			if ctrl.sneak then
				minetest.add_particlespawner({
					amount = 20,
					time = 0.6,
					minpos = {x = pos.x - 0.12, y = pos.y - 0.10, z = pos.z - 0.12},
					maxpos = {x = pos.x + 0.12, y = pos.y - 0.05, z = pos.z + 0.12},
					minvel = {x = -0.2, y = -0.3, z = -0.2},
					maxvel = {x = 0.2, y = -0.1, z = 0.2},
					minexptime = 0.4,
					maxexptime = 0.7,
					minsize = 1.0,
					maxsize = 1.8,
					texture = "mcl_badmoebel_wasser.png",
				})
				return
			end

			if pointed_thing and pointed_thing.above and (pointed_thing.above.y - pos.y) > 0.20 then
				node.name = modname .. ":toilette_zu"
				minetest.swap_node(pos, node)
				update_toilet_water(pos, node.param2, false)
				return
			end

			local fdir = minetest.facedir_to_dir(node.param2)
			local seat_pos = {x = pos.x - fdir.x * 0.05, y = pos.y - 0.50, z = pos.z - fdir.z * 0.05}
			local seat = minetest.add_entity(seat_pos, modname .. ":toilette_sitz_entity")
			if seat then
				local yaw = minetest.dir_to_yaw({x = -fdir.x, y = 0, z = -fdir.z})
				seat:set_yaw(yaw + (math.pi / 2))
				clicker:set_look_horizontal(yaw)
				clicker:set_attach(seat, "", {x = 0, y = 4.8, z = 0}, {x = 0, y = 0, z = 0})
				clicker:set_eye_offset({x = 0, y = -5, z = 0}, {x = 0, y = -5, z = 0})
				set_player_pose(clicker, "sit", true)
			end
		end,
		on_destruct = function(pos)
			update_toilet_water(pos, 0, false)
		end,
	})
end
