local modname = mcl_badmoebel.modname

function mcl_badmoebel.spawn_shower_particles(pos, offset_y, radius)
	minetest.add_particlespawner({
		amount = 18,
		time = 0.5,
		minpos = {x = pos.x - radius, y = pos.y + offset_y, z = pos.z - radius},
		maxpos = {x = pos.x + radius, y = pos.y + offset_y, z = pos.z + radius},
		minvel = {x = 0, y = -2.6, z = 0},
		maxvel = {x = 0, y = -3.4, z = 0},
		minexptime = 0.55,
		maxexptime = 0.75,
		minsize = 1.1,
		maxsize = 2.0,
		texture = "mcl_badmoebel_wasser.png",
	})
end

function mcl_badmoebel.register_water_overlay(entity_name, mesh_node, sx, sy)
	minetest.register_entity(entity_name, {
		initial_properties = {
			visual = "wielditem",
			wield_item = mesh_node,
			visual_size = {x = sx or 0.667, y = sy or 0.667},
			physical = false,
			pointable = false,
			static_save = true,
		},
	})
end

function mcl_badmoebel.remove_overlays_near(pos, radius, entity_name)
	for _, obj in ipairs(minetest.get_objects_inside_radius(pos, radius)) do
		local ent = obj:get_luaentity()
		if ent and ent.name == entity_name then
			obj:remove()
		end
	end
end

function mcl_badmoebel.set_player_pose(player, anim_name, is_attached)
	if not player or not player:is_player() then return end
	if minetest.global_exists("mcl_player") then
		if mcl_player.player_attached then
			mcl_player.player_attached[player:get_player_name()] = is_attached
		end
		if mcl_player.player_set_animation then
			mcl_player.player_set_animation(player, anim_name, 30)
		end
	end
end
