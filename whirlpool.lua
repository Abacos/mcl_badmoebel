local modname = mcl_badmoebel.modname

-- 1. UNSICHTBARES WASSER-OVERLAY (animiertes Flusswasser)
mcl_badmoebel.register_water_overlay(
	modname .. ":mesh_wasser_whirlpool",
	"mcl_badmoebel_flusswasser.png",
	{-1.38, -0.02, -1.38, 1.38, 0.02, 1.38}
)

-- 2. HILFSBLÖCKE FÜR REIN WEISSE AUSSENWANNE & KOLLISION (3x3-Raster)
minetest.register_node(modname .. ":whirlpool_sockel_wand", {
	description = "Whirlpool Keramik-Sockel (Wand)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 0.72, 0.50},
		}
	},
	collision_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 2.50, 0.50},
		}
	},
	selection_box = {
		type = "fixed",
		fixed = {-0.50, -0.50, -0.50, 0.50, 0.72, 0.50}
	},
	groups = {not_in_creative_inventory = 1},
	drop = "",
	on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
		local meta = minetest.get_meta(pos)
		local main_str = meta:get_string("main_pos")
		if main_str ~= "" then
			local main_pos = minetest.string_to_pos(main_str)
			local main_node = minetest.get_node(main_pos)
			local def = minetest.registered_nodes[main_node.name]
			if def and def.on_rightclick then
				return def.on_rightclick(main_pos, main_node, clicker, itemstack, pointed_thing)
			end
		end
	end,
})

minetest.register_node(modname .. ":whirlpool_sockel_einstieg", {
	description = "Whirlpool Keramik-Sockel (Einstieg & Stufen)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 0.72, 0.50},
			{-0.45, -0.50, -1.30, 0.45, -0.10, -0.50},
			{-0.45, -0.10, -0.90, 0.45, 0.30, -0.50},
		}
	},
	collision_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 0.72, 0.50},
			{-0.45, -0.50, -1.30, 0.45, -0.10, -0.50},
			{-0.45, -0.10, -0.90, 0.45, 0.30, -0.50},
		}
	},
	selection_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 0.72, 0.50},
			{-0.45, -0.50, -1.30, 0.45, 0.30, -0.50},
		}
	},
	groups = {not_in_creative_inventory = 1},
	drop = "",
	on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
		local meta = minetest.get_meta(pos)
		local main_str = meta:get_string("main_pos")
		if main_str ~= "" then
			local main_pos = minetest.string_to_pos(main_str)
			local main_node = minetest.get_node(main_pos)
			local def = minetest.registered_nodes[main_node.name]
			if def and def.on_rightclick then
				return def.on_rightclick(main_pos, main_node, clicker, itemstack, pointed_thing)
			end
		end
	end,
})

minetest.register_node(modname .. ":whirlpool_innen", {
	description = "Whirlpool Innenboden & Sitzbank",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			{-0.50, -0.35, -0.50, 0.50, 0.12, 0.50},
		}
	},
	groups = {not_in_creative_inventory = 1},
	drop = "",
	on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
		local meta = minetest.get_meta(pos)
		local main_str = meta:get_string("main_pos")
		if main_str ~= "" then
			local main_pos = minetest.string_to_pos(main_str)
			local main_node = minetest.get_node(main_pos)
			local def = minetest.registered_nodes[main_node.name]
			if def and def.on_rightclick then
				return def.on_rightclick(main_pos, main_node, clicker, itemstack, pointed_thing)
			end
		end
	end,
})
minetest.register_node(modname .. ":whirlpool_wasser", {
	description = "Whirlpool Flusswasser",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	walkable = false,
	pointable = false,
	sunlight_propagates = true,
	use_texture_alpha = "blend",
	tiles = {
		{
			name = "mcl_badmoebel_flusswasser.png",
			animation = {
				type = "vertical_frames",
				aspect_w = 16,
				aspect_h = 16,
				length = 1.5,
			},
		},
	},
	node_box = {
		type = "fixed",
		fixed = {
			-- Wannenboden + Sitzbank unten + animierte Wasseroberfläche oben auf Y = 0.58
			{-0.50, -0.50, -0.50, 0.50, 0.12, 0.50},
		}
	},
	groups = {not_in_creative_inventory = 1},
	drop = "",
})

-- 3. MEHRSPIELER-SITZ-ENTITY (5 Sitzplätze im Whirlpool)
local sitz_offsets = {
	{x = 1.0, y = -0.38, z = 1.85},
	{x = 0.25, y = -0.38, z = 1.85},
	{x = 1.75, y = -0.38, z = 1.85},
	{x = 0.25, y = -0.38, z = 1.0},
	{x = 1.75, y = -0.38, z = 1.0},
}

minetest.register_entity(modname .. ":whirlpool_sitz_entity", {
	initial_properties = {
		visual = "sprite",
		textures = {"mcl_badmoebel_klarglas.png^[opacity:0"},
		physical = false,
		pointable = false,
		collisionbox = {0, 0, 0, 0, 0, 0},
	},
	on_step = function(self)
		if not self.sitter or not self.sitter:is_player() then
			self.object:remove()
			return
		end
		local ctrl = self.sitter:get_player_control()
		if ctrl.jump then
			local p = self.sitter
			self.sitter = nil
			p:set_detach()
			mcl_badmoebel.set_player_pose(p, "stand", 0)
			if self.exit_pos then
				p:set_pos(self.exit_pos)
			end
			self.object:remove()
		else
			mcl_badmoebel.set_player_pose(self.sitter, "sit", 4.8)
		end
	end,
})

local function rotate_offset(off, param2)
	local dir = minetest.facedir_to_dir(param2)
	local right = {x = -dir.z, y = 0, z = -dir.x}
	return {
		x = right.x * off.x + dir.x * off.z,
		y = off.y,
		z = right.z * off.x + dir.z * off.z,
	}
end

local function toggle_whirlpool_sit(pos, param2, player)
	if not player or not player:is_player() then return end
	local pname = player:get_player_name()
	local center = vector.add(pos, rotate_offset({x = 1.0, y = 0.5, z = 1.0}, param2))

	for _, obj in ipairs(minetest.get_objects_inside_radius(center, 2.5)) do
		local ent = obj:get_luaentity()
		if ent and ent.name == modname .. ":whirlpool_sitz_entity" and ent.sitter == player then
			ent.sitter = nil
			player:set_detach()
			mcl_badmoebel.set_player_pose(player, "stand", 0)
			if ent.exit_pos then player:set_pos(ent.exit_pos) end
			obj:remove()
			return
		end
	end

	local belegt = {}
	for _, obj in ipairs(minetest.get_objects_inside_radius(center, 2.5)) do
		local ent = obj:get_luaentity()
		if ent and ent.name == modname .. ":whirlpool_sitz_entity" and ent.slot then
			belegt[ent.slot] = true
		end
	end

	local frei = nil
	for i = 1, #sitz_offsets do
		if not belegt[i] then
			frei = i
			break
		end
	end

	if not frei then
		minetest.chat_send_player(pname, "Alle 5 Sitzplätze im Whirlpool sind belegt.")
		return
	end

	local sit_pos = vector.add(pos, rotate_offset(sitz_offsets[frei], param2))
	local exit_pos = vector.add(pos, rotate_offset({x = 1.0, y = 0.85, z = 0.8}, param2))
	local seat = minetest.add_entity(sit_pos, modname .. ":whirlpool_sitz_entity")
	if seat then
		local dir = minetest.facedir_to_dir(param2)
		local yaw = minetest.dir_to_yaw(dir)
		seat:set_yaw(yaw + math.pi)
		local ent = seat:get_luaentity()
		ent.sitter = player
		ent.slot = frei
		ent.exit_pos = exit_pos
		player:set_attach(seat, "", {x = 0, y = 4.8, z = 0}, {x = 0, y = 0, z = 0})
		mcl_badmoebel.set_player_pose(player, "sit", 4.8)
	end
end

-- 4. HILFSFUNKTIONEN FÜR SOCKEL-RASTER & WASSER-OVERLAY
local function get_whirlpool_center(pos, param2)
	return vector.add(pos, rotate_offset({x = 1.0, y = 0.56, z = 1.0}, param2))
end

local function ensure_water_overlay(pos, param2)
	local wpos = get_whirlpool_center(pos, param2)
	mcl_badmoebel.remove_overlays_near(wpos, 1.5, "mesh_wasser_whirlpool")
	local obj = minetest.add_entity(wpos, modname .. ":mesh_wasser_whirlpool")
	if obj then
		obj:set_yaw(minetest.dir_to_yaw(minetest.facedir_to_dir(param2)))
	end
end

local function build_whirlpool_structure(pos, param2)
	for gx = 0, 2 do
		for gz = 0, 2 do
			if not (gx == 0 and gz == 0) then
				local p = vector.add(pos, rotate_offset({x = gx, y = 0, z = gz}, param2))
				local node_to_place = modname .. ":whirlpool_innen"
				if gx == 1 and gz == 0 then
					node_to_place = modname .. ":whirlpool_sockel_einstieg"
				elseif gx == 0 or gx == 2 or gz == 0 or gz == 2 then
					node_to_place = modname .. ":whirlpool_sockel_wand"
				end
				minetest.set_node(p, {name = node_to_place, param2 = param2})
				local meta = minetest.get_meta(p)
				meta:set_string("main_pos", minetest.pos_to_string(pos))
			end
		end
	end
	ensure_water_overlay(pos, param2)
end

local function clear_whirlpool_structure(pos, param2)
	local wpos = get_whirlpool_center(pos, param2)
	mcl_badmoebel.remove_overlays_near(wpos, 2.0, "mesh_wasser_whirlpool")
	for gx = 0, 2 do
		for gz = 0, 2 do
			if not (gx == 0 and gz == 0) then
				local p = vector.add(pos, rotate_offset({x = gx, y = 0, z = gz}, param2))
				local n = minetest.get_node(p)
				if n.name:find(modname .. ":whirlpool_") then
					minetest.remove_node(p)
				end
			end
		end
	end
end
-- 5. ZUSTANDS-REGISTRIERUNG (Tür zu/auf, Blubber aus/an, Dusche aus/an)
local function get_whirlpool_boxes(tuer_offen, dusche_an)
	local boxes = {
		{-0.50, -0.50, -0.50, 0.50, 0.72, 0.50},
		{-0.50, 0.72, -0.50, 0.50, 2.50, -0.42},
		{-0.50, 0.72, -0.50, -0.42, 2.50, 2.50},
		{2.42, 0.72, -0.50, 2.50, 2.50, 2.50},
		{1.50, 0.72, -0.50, 2.50, 2.50, -0.42},
		{-0.50, 0.72, 2.42, 2.50, 2.50, 2.50},

		-- DUSCH-ARMATUR AN DER RÜCKWAND AUF AUGENHÖHE
		{0.82, 1.25, 2.30, 1.18, 1.55, 2.42},
		{0.96, 1.55, 2.36, 1.04, 2.45, 2.42},
		{0.96, 2.40, 1.00, 1.04, 2.48, 2.42},
		{0.65, 2.34, 0.65, 1.35, 2.42, 1.35},
	}

	if tuer_offen then
		table.insert(boxes, {0.50, 0.72, -0.42, 0.58, 2.35, 0.48})
	else
		table.insert(boxes, {0.50, 0.72, -0.50, 1.50, 2.35, -0.42})
	end

	return boxes
end

local tuer_zustande = {"zu", "auf"}
local schalter_zustande = {"aus", "an"}

for i = 1, 2 do
	local tuer = tuer_zustande[i]
	for j = 1, 2 do
		local blubber = schalter_zustande[j]
		for k = 1, 2 do
			local dusche = schalter_zustande[k]
			local node_name = string.format("%s:whirlpool_%s_%s_%s", modname, tuer, blubber, dusche)
			local is_default = (tuer == "zu" and blubber == "aus" and dusche == "aus")

			local groups = {pickaxey = 1, hand = 1}
			if not is_default then
				groups.not_in_creative_inventory = 1
			end

			minetest.register_node(node_name, {
				description = "3x3 Whirlpool-Duschkombi (Treppe, Klarglas, 5 Sitze)",
				drawtype = "nodebox",
				paramtype = "light",
				paramtype2 = "facedir",
				use_texture_alpha = "blend",
				sunlight_propagates = true,
				drop = modname .. ":whirlpool_zu_aus_aus",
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
					fixed = get_whirlpool_boxes(tuer == "auf", dusche == "an"),
				},
				collision_box = {
					type = "fixed",
					fixed = {
						{-0.50, -0.50, -0.50, 0.50, 2.50, 0.50},
					}
				},
				selection_box = {
					type = "fixed",
					fixed = {
						{-0.50, -0.50, -0.50, 2.50, 2.50, 2.50},
					}
				},
				groups = groups,

				after_place_node = function(pos, placer)
					local node = minetest.get_node(pos)
					build_whirlpool_structure(pos, node.param2)
				end,

				on_destruct = function(pos)
					for p2 = 0, 3 do
						clear_whirlpool_structure(pos, p2)
					end
				end,

				on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
					if not clicker or not clicker:is_player() then return end

					if clicker:get_player_control().sneak then
						toggle_whirlpool_sit(pos, node.param2, clicker)
						return
					end

					local hit_world = pointed_thing and minetest.pointed_thing_to_face_pos(clicker, pointed_thing)
					local dir = minetest.facedir_to_dir(node.param2)
					local right = {x = -dir.z, y = 0, z = dir.x}

					local lx, ly, lz = 1.0, 0.5, 1.0
					if hit_world then
						local rel = vector.subtract(hit_world, pos)
						lx = rel.x * right.x + rel.z * right.z
						ly = rel.y
						lz = rel.x * dir.x + rel.z * dir.z
					end

					local next_tuer = tuer
					local next_blubber = blubber
					local next_dusche = dusche

					if lz < 0.25 and lx >= 0.40 and lx <= 1.60 then
						next_tuer = (tuer == "zu") and "auf" or "zu"
					elseif (lz > 1.85 and lx >= 0.55 and lx <= 1.45 and ly > 0.85) or ly > 1.65 then
						next_dusche = (dusche == "aus") and "an" or "aus"
					elseif ly < 0.58 and lx > -0.25 and lx < 2.25 and lz > 0.15 and lz < 2.25 then
						toggle_whirlpool_sit(pos, node.param2, clicker)
						return
					else
						next_blubber = (blubber == "aus") and "an" or "aus"
					end

					local target_name = string.format("%s:whirlpool_%s_%s_%s", modname, next_tuer, next_blubber, next_dusche)
					if target_name ~= node.name then
						node.name = target_name
						minetest.swap_node(pos, node)
						ensure_water_overlay(pos, node.param2)
					end
				end,
			})
		end
	end
end

-- 6. PARTIKEL-EFFEKTE (Blubberbläschen & Regendusche)
minetest.register_abm({
	label = "Whirlpool Effekte",
	nodenames = {
		modname .. ":whirlpool_zu_an_aus", modname .. ":whirlpool_zu_an_an",
		modname .. ":whirlpool_auf_an_aus", modname .. ":whirlpool_auf_an_an",
		modname .. ":whirlpool_zu_aus_an", modname .. ":whirlpool_auf_aus_an",
	},
	interval = 0.4,
	chance = 1,
	action = function(pos, node)
		local center = get_whirlpool_center(pos, node.param2)

		if node.name:find("_an_aus") or node.name:find("_an_an") then
			minetest.add_particlespawner({
				amount = 24,
				time = 0.4,
				minpos = {x = center.x - 1.15, y = center.y - 0.35, z = center.z - 1.15},
				maxpos = {x = center.x + 1.15, y = center.y - 0.10, z = center.z + 1.15},
				minvel = {x = -0.1, y = 0.8, z = -0.1},
				maxvel = {x = 0.1, y = 1.5, z = 0.1},
				minexptime = 0.4,
				maxexptime = 0.7,
				minsize = 1.2,
				maxsize = 2.4,
				texture = "mcl_badmoebel_blase.png",
			})
		end

		if node.name:find("_an$") then
			minetest.add_particlespawner({
				amount = 35,
				time = 0.4,
				minpos = {x = center.x - 0.32, y = pos.y + 2.30, z = center.z - 0.32},
				maxpos = {x = center.x + 0.32, y = pos.y + 2.30, z = center.z + 0.32},
				minvel = {x = 0, y = -3.0, z = 0},
				maxvel = {x = 0, y = -4.2, z = 0},
				minexptime = 0.5,
				maxexptime = 0.75,
				minsize = 1.0,
				maxsize = 1.8,
				texture = "mcl_badmoebel_wasser.png",
			})
		end
	end,
})

-- 7. LBM ZUM WIEDERHERSTELLEN DES WASSERS BEIM WELTLADEN
minetest.register_lbm({
	label = "Whirlpool Wasser wiederherstellen",
	name = modname .. ":restore_whirlpool_water",
	nodenames = {
		modname .. ":whirlpool_zu_aus_aus", modname .. ":whirlpool_zu_aus_an",
		modname .. ":whirlpool_zu_an_aus", modname .. ":whirlpool_zu_an_an",
		modname .. ":whirlpool_auf_aus_aus", modname .. ":whirlpool_auf_aus_an",
		modname .. ":whirlpool_auf_an_aus", modname .. ":whirlpool_auf_an_an",
	},
	run_at_every_load = true,
	action = function(pos, node)
		ensure_water_overlay(pos, node.param2)
	end,
})
