local modname = mcl_badmoebel.modname
local register_water_overlay = mcl_badmoebel.register_water_overlay
local remove_overlays_near = mcl_badmoebel.remove_overlays_near
local set_player_pose = mcl_badmoebel.set_player_pose
local spawn_shower_particles = mcl_badmoebel.spawn_shower_particles

-- hallo git


-- Animierte Flusswasser-Oberfläche im weißen Keramik-Becken (2.56 x 2.56)    ok8876
minetest.register_node(modname .. ":mesh_wasser_whirlpool", {
	description = "Whirlpool Flusswasser Mesh",
	drawtype = "nodebox",
	paramtype = "light",
	sunlight_propagates = true,
	tiles = {
		{
			name = "mcl_badmoebel_flusswasser.png",
			animation = {
				type = "vertical_frames",
				aspect_w = 16,
				aspect_h = 16,
				length = 1.2,
			},
		},
	},
	use_texture_alpha = "blend",
	node_box = {
		type = "fixed",
		fixed = {{-1.28, -0.02, -1.28, 1.28, 0.02, 1.28}},
	},
	groups = {not_in_creative_inventory = 1},
})

register_water_overlay(modname .. ":whirlpool_wasser_overlay", modname .. ":mesh_wasser_whirlpool", 0.667, 0.667)

local function update_whirlpool_water(pos, param2, show)
	local fdir = minetest.facedir_to_dir(param2 or 0)
	local right = {x = fdir.z, y = 0, z = -fdir.x}
	local center = {
		x = pos.x + fdir.x + right.x,
		y = pos.y + 0.56,
		z = pos.z + fdir.z + right.z,
	}
	remove_overlays_near(center, 3.2, modname .. ":whirlpool_wasser_overlay")
	if show then
		local obj = minetest.add_entity(center, modname .. ":whirlpool_wasser_overlay")
		if obj then
			obj:set_yaw(minetest.dir_to_yaw(fdir))
		end
	end
end

-- Mehrspieler-Sitz-Entity im Whirlpool (jeder Sitzplatz hat eigenes Entity)
minetest.register_entity(modname .. ":whirlpool_sitz_entity", {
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
					local p = child:get_pos()
					child:set_detach()
					child:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
					set_player_pose(child, "stand", false)
					if p then
						child:set_pos({x = p.x, y = p.y + 0.55, z = p.z})
					end
					self.object:remove()
					return
				end
			end
		end
	end,
})

-- 5 Sitzplätze auf der umlaufenden Sitzbank im Whirlpool (lokale Koordinaten + Blickrichtung nach innen):
-- 1 = Hinten Mitte, 2 = Hinten Links, 3 = Hinten Rechts, 4 = Seite Links, 5 = Seite Rechts
local whirlpool_seats = {
	{lx = 1.00, lz = 1.98, look = "back"},
	{lx = 0.25, lz = 1.98, look = "back"},
	{lx = 1.75, lz = 1.98, look = "back"},
	{lx = 0.02, lz = 1.00, look = "left"},
	{lx = 1.98, lz = 1.00, look = "right"},
}

local function seat_player_in_whirlpool(pos, param2, clicker, lx, lz)
	local pname = clicker:get_player_name()
	-- Prüfen, ob Spieler schon sitzt
	if clicker:get_attach() then return true end

	local fdir = minetest.facedir_to_dir(param2 or 0)
	local right = {x = fdir.z, y = 0, z = -fdir.x}

	-- Nächstgelegenen freien Sitzplatz zum Klickpunkt (lx, lz) suchen
	local best_seat = nil
	local best_dist = 999

	for _, s in ipairs(whirlpool_seats) do
		local world_s = {
			x = pos.x + right.x * s.lx + fdir.x * s.lz,
			y = pos.y - 0.30,
			z = pos.z + right.z * s.lx + fdir.z * s.lz,
		}
		-- Prüfen, ob dieser Sitz schon von einem Spieler belegt ist
		local occupied = false
		for _, obj in ipairs(minetest.get_objects_inside_radius(world_s, 0.45)) do
			local ent = obj:get_luaentity()
			if ent and ent.name == modname .. ":whirlpool_sitz_entity" then
				occupied = true
				break
			end
		end
		if not occupied then
			local dx = (lx or 1.0) - s.lx
			local dz = (lz or 1.8) - s.lz
			local dist = dx * dx + dz * dz
			if dist < best_dist then
				best_dist = dist
				best_seat = {def = s, pos = world_s}
			end
		end
	end

	if not best_seat then
		minetest.chat_send_player(pname, "Alle 5 Sitzplätze im Whirlpool sind bereits belegt!")
		return true
	end

	local look_vec = {x = -fdir.x, y = 0, z = -fdir.z}
	if best_seat.def.look == "left" then
		look_vec = right
	elseif best_seat.def.look == "right" then
		look_vec = {x = -right.x, y = 0, z = -right.z}
	end

	local seat_ent = minetest.add_entity(best_seat.pos, modname .. ":whirlpool_sitz_entity")
	if seat_ent then
		local yaw = minetest.dir_to_yaw(look_vec)
		seat_ent:set_yaw(yaw + (math.pi / 2))
		clicker:set_look_horizontal(yaw)
		clicker:set_attach(seat_ent, "", {x = 0, y = 4.8, z = 0}, {x = 0, y = 0, z = 0})
		clicker:set_eye_offset({x = 0, y = -3, z = 0}, {x = 0, y = -3, z = 0})
		set_player_pose(clicker, "sit", true)
	end
	return true
end

local function get_whirlpool_local_hit(pos, param2, clicker, pointed_thing)
	local hit_world = nil
	if pointed_thing and minetest.pointed_thing_to_face_pos and clicker then
		hit_world = minetest.pointed_thing_to_face_pos(clicker, pointed_thing)
	end
	if not hit_world and pointed_thing and pointed_thing.above then
		hit_world = pointed_thing.above
	end
	if not hit_world then
		return 1.0, 0.5, 1.0
	end

	local fdir = minetest.facedir_to_dir(param2 or 0)
	local right = {x = fdir.z, y = 0, z = -fdir.x}
	local diff = vector.subtract(hit_world, pos)

	local local_x = diff.x * right.x + diff.z * right.z
	local local_y = diff.y
	local local_z = diff.x * fdir.x + diff.z * fdir.z
	return local_x, local_y, local_z
end

-- 3x3 Whirlpool-Duschkombi:
-- - Komplett weißes Keramik-Becken (Y = -0.50..0.72) inkl. aller 4 Außenwände!
-- - 2 weiße Außentreppenstufen (oberste 3. Stufe entfällt -> Türrahmen/Wannenrand bei Y = 0.72 ist die 3. Stufe!)
-- - Oberer Türsturz über der Glastür entfernt (Y = 0.72..2.50 komplett frei beim Öffnen -> kein Hängenbleiben!)
for _, door in ipairs({"zu", "auf"}) do
	for _, jets in ipairs({"aus", "an"}) do
		for _, shower in ipairs({"aus", "an"}) do
			local is_open = (door == "auf")
			local is_jets = (jets == "an")
			local is_shower = (shower == "an")
			local is_default = (not is_open and not is_jets and not is_shower)

			local boxes = {
				-- 1. Weißer Keramik-Wannenboden (3x3)
				{-0.50, -0.50, -0.50, 2.50, -0.25, 2.50},
				-- 2. Vier weiße Keramik-Beckenwände rundherum (Y = -0.25..0.72)
				{-0.50, -0.25, 2.28, 2.50, 0.72, 2.50},   -- Rückwand weiß
				{-0.50, -0.25, -0.50, -0.28, 0.72, 2.50},  -- Linke Beckenwand weiß
				{2.28, -0.25, -0.50, 2.50, 0.72, 2.50},    -- Rechte Beckenwand weiß
				{-0.50, -0.25, -0.50, 2.50, 0.72, -0.28},  -- Vorderwand weiß (inkl. Türschwelle als 3. Stufe!)
				-- 3. Umlaufende weiße Sitzbank innen im Becken (Y = -0.25..0.18)
				{-0.28, -0.25, 1.82, 2.28, 0.18, 2.28},    -- Sitzbank hinten
				{-0.28, -0.25, 0.15, 0.16, 0.18, 1.82},    -- Sitzbank links
				{1.84, -0.25, 0.15, 2.28, 0.18, 1.82},     -- Sitzbank rechts
				-- Einstiegsstufe innen direkt hinter dem Türrahmen (Y = -0.25..0.24)
				{0.50, -0.25, -0.28, 1.50, 0.24, 0.16},
				-- 4. Zwei weiße Außentreppenstufen vorne mittig (oberste 3. Stufe gestrichen -> Wannenrand/Türrahmen ist 3. Stufe!)
				{0.50, -0.50, -1.06, 1.50, -0.10, -0.78},  -- Stufe 1 (unten)
				{0.50, -0.50, -0.78, 1.50, 0.30, -0.50},   -- Stufe 2 (mitte, direkt vor dem Wannenrand Y = 0.72)
				-- 5. Klarglas-Umrandung oben auf dem weißen Beckenrand (Y = 0.72..2.50)
				{-0.46, 0.72, 2.42, 2.46, 2.50, 2.48},     -- Glasrückwand
				{-0.48, 0.72, -0.46, -0.42, 2.50, 2.46},   -- Glaswand links
				{2.42, 0.72, -0.46, 2.48, 2.50, 2.46},     -- Glaswand rechts
				{-0.46, 0.72, -0.48, 0.50, 2.50, -0.42},   -- Glasfront links neben Tür
				{1.50, 0.72, -0.48, 2.46, 2.50, -0.42},    -- Glasfront rechts neben Tür
				-- (Oberer Türsturz über der Tür komplett entfernt, damit der Spieler beim Einsteigen nicht hängenbleibt!)
				-- 6. Decken-Regenduschkopf mittig über dem Whirlpool
				{0.92, 2.44, 1.00, 1.08, 2.50, 2.42},      -- Zuleitung
				{0.62, 2.38, 0.62, 1.38, 2.44, 1.38},      -- Regenduschkopf
			}

			-- 7. Klarglastür vorne mittig über dem weißen Türrahmen (Y = 0.72..2.50)
			if not is_open then
				table.insert(boxes, {0.50, 0.72, -0.48, 1.50, 2.50, -0.42})
			else
				table.insert(boxes, {0.50, 0.72, -0.48, 0.56, 2.50, 0.48})
			end

			local nodename = modname .. ":whirlpool_" .. door .. "_" .. jets .. "_" .. shower
			minetest.register_node(nodename, {
				description = is_default and "3x3 Whirlpool-Duschkombi (Weißes Becken & 5 Sitzplätze)" or "3x3 Whirlpool-Duschkombi",
				drawtype = "nodebox",
				paramtype = "light",
				paramtype2 = "facedir",
				sunlight_propagates = true,
				use_texture_alpha = "blend",
				drop = modname .. ":whirlpool_zu_aus_aus",
				tiles = {
					"mcl_badmoebel_keramik.png",
					"mcl_badmoebel_keramik.png",
					{name = "mcl_badmoebel_klarglas.png", backface_culling = false},
					{name = "mcl_badmoebel_klarglas.png", backface_culling = false},
					{name = "mcl_badmoebel_klarglas.png", backface_culling = false},
					{name = "mcl_badmoebel_klarglas.png", backface_culling = false},
				},
				node_box = {type = "fixed", fixed = boxes},
				groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = is_default and 0 or 1},
				on_construct = function(pos)
					local node = minetest.get_node(pos)
					update_whirlpool_water(pos, node.param2, true)
				end,
				after_place_node = function(pos)
					local node = minetest.get_node(pos)
					update_whirlpool_water(pos, node.param2, true)
				end,
				on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
					if not clicker or not clicker:is_player() then return end
					local ctrl = clicker:get_player_control()
					local lx, ly, lz = get_whirlpool_local_hit(pos, node.param2, clicker, pointed_thing)

					-- 1. Hinsetzen (Mehrspieler-fähig, bis zu 5 Spieler gleichzeitig!):
					-- Shift + Rechtsklick ODER Klick unterhalb der Wasseroberfläche (ly < 0.65) im Innenbereich (lz > 0.20)
					if ctrl.sneak or (ly < 0.65 and lz > 0.20) then
						seat_player_in_whirlpool(pos, node.param2, clicker, lx, lz)
						return
					end

					local next_door = door
					local next_jets = jets
					local next_shower = shower

					-- 2. Klick nach oben (Y > 1.85) -> Regendusche an/aus
					if ly > 1.85 then
						next_shower = is_shower and "aus" or "an"
					-- 3. Klick vorne bei Treppe / Türrahmen / Glastür (lz <= -0.15) -> Glastür auf/zu
					elseif lz <= -0.15 then
						next_door = is_open and "zu" or "auf"
					-- 4. Klick auf weißen Beckenrand / Glaswände seitlich/hinten -> Whirlpool-Düsen an/aus
					else
						next_jets = is_jets and "aus" or "an"
					end

					node.name = modname .. ":whirlpool_" .. next_door .. "_" .. next_jets .. "_" .. next_shower
					minetest.swap_node(pos, node)
					update_whirlpool_water(pos, node.param2, true)
				end,
				on_destruct = function(pos)
					local node = minetest.get_node(pos)
					update_whirlpool_water(pos, node.param2, false)
				end,
			})
		end
	end
end

-- LBM: Stellt sicher, dass das Flusswasser-Overlay auch nach Neuladen der Welt sichtbar ist
local all_whirlpool_nodes = {}
for _, d in ipairs({"zu", "auf"}) do
	for _, j in ipairs({"aus", "an"}) do
		for _, s in ipairs({"aus", "an"}) do
			table.insert(all_whirlpool_nodes, modname .. ":whirlpool_" .. d .. "_" .. j .. "_" .. s)
		end
	end
end

minetest.register_lbm({
	label = "Whirlpool Flusswasser aktualisieren",
	name = modname .. ":refresh_whirlpool_water_v604",
	nodenames = all_whirlpool_nodes,
	run_at_every_load = true,
	action = function(pos, node)
		update_whirlpool_water(pos, node.param2, true)
	end,
})

-- ABM 1: Blubberbläschen
local active_jet_nodes = {}
for _, d in ipairs({"zu", "auf"}) do
	for _, s in ipairs({"aus", "an"}) do
		table.insert(active_jet_nodes, modname .. ":whirlpool_" .. d .. "_an_" .. s)
	end
end

minetest.register_abm({
	label = "Whirlpool Blubberblasen",
	nodenames = active_jet_nodes,
	interval = 0.4,
	chance = 1,
	action = function(pos)
		local node = minetest.get_node(pos)
		local fdir = minetest.facedir_to_dir(node.param2)
		local right = {x = fdir.z, y = 0, z = -fdir.x}
		local center = {
			x = pos.x + fdir.x + right.x,
			y = pos.y + 0.15,
			z = pos.z + fdir.z + right.z,
		}
		minetest.add_particlespawner({
			amount = 28,
			time = 0.4,
			minpos = {x = center.x - 1.05, y = center.y, z = center.z - 1.05},
			maxpos = {x = center.x + 1.05, y = center.y + 0.25, z = center.z + 1.05},
			minvel = {x = -0.15, y = 0.65, z = -0.15},
			maxvel = {x = 0.15, y = 1.25, z = 0.15},
			minexptime = 0.35,
			maxexptime = 0.55,
			minsize = 1.2,
			maxsize = 2.4,
			texture = "mcl_badmoebel_blase.png",
		})
	end,
})

-- ABM 2: Regendusche
local active_shower_nodes = {}
for _, d in ipairs({"zu", "auf"}) do
	for _, j in ipairs({"aus", "an"}) do
		table.insert(active_shower_nodes, modname .. ":whirlpool_" .. d .. "_" .. j .. "_an")
	end
end

minetest.register_abm({
	label = "Whirlpool Regendusche",
	nodenames = active_shower_nodes,
	interval = 0.5,
	chance = 1,
	action = function(pos)
		local node = minetest.get_node(pos)
		local fdir = minetest.facedir_to_dir(node.param2)
		local right = {x = fdir.z, y = 0, z = -fdir.x}
		local center = {
			x = pos.x + fdir.x + right.x,
			y = pos.y,
			z = pos.z + fdir.z + right.z,
		}
		spawn_shower_particles(center, 2.32, 0.34)
	end,
})
