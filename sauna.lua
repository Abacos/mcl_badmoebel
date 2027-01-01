local modname = mcl_badmoebel.modname

-- Warmes Saunaholz & Klarglas (ohne fehleranfällige Textur-Modifier)
local holz_tile = "default_wood.png"
local glas_tile = "mcl_badmoebel_klarglas.png"
local ofen_tile = "default_cobble.png"
local glut_tile = "default_lava.png"

local function rotate_offset(off, param2)
	local dir = minetest.facedir_to_dir(param2)
	local right = {x = dir.z, y = 0, z = -dir.x}
	return {
		x = right.x * off.x + dir.x * off.z,
		y = off.y,
		z = right.z * off.x + dir.z * off.z,
	}
end

local function rot_p2(base_p2, turn)
	return (base_p2 + turn) % 4
end

-- 1. MEHRSPIELER-POSE-ENTITY (Liegen & Sitzen auf unterer oder oberer Terrasse)
minetest.register_entity(modname .. ":sauna_pose_entity", {
	initial_properties = {
		visual = "sprite",
		textures = {"mcl_badmoebel_klarglas.png^[opacity:0"},
		physical = false,
		pointable = false,
		collisionbox = {0, 0, 0, 0, 0, 0},
	},
	on_step = function(self)
		if not self.user or not self.user:is_player() then
			self.object:remove()
			return
		end
		local ctrl = self.user:get_player_control()
		if ctrl.jump then
			local p = self.user
			self.user = nil
			p:set_detach()
			mcl_badmoebel.set_player_pose(p, "stand", 0)
			if self.exit_pos then p:set_pos(self.exit_pos) end
			self.object:remove()
		else
			mcl_badmoebel.set_player_pose(self.user, self.pose_name or "sit", self.y_off or 4.8)
		end
	end,
})

local function use_sauna_terrace(bank_pos, pose_name, y_attach, yaw, exit_pos, player)
	if not player or not player:is_player() then return end

	for _, obj in ipairs(minetest.get_objects_inside_radius(bank_pos, 0.45)) do
		local ent = obj:get_luaentity()
		if ent and ent.name == modname .. ":sauna_pose_entity" then
			if ent.user == player then
				ent.user = nil
				player:set_detach()
				mcl_badmoebel.set_player_pose(player, "stand", 0)
				if ent.exit_pos then player:set_pos(ent.exit_pos) end
				obj:remove()
			end
			return
		end
	end

	local ent_obj = minetest.add_entity(bank_pos, modname .. ":sauna_pose_entity")
	if ent_obj then
		ent_obj:set_yaw(yaw)
		local ent = ent_obj:get_luaentity()
		ent.user = player
		ent.pose_name = pose_name
		ent.y_off = y_attach
		ent.exit_pos = exit_pos
		player:set_attach(ent_obj, "", {x = 0, y = y_attach, z = 0}, {x = 0, y = 0, z = 0})
		mcl_badmoebel.set_player_pose(player, pose_name, y_attach)
	end
end

-- 2. SAUNA-BAUTEILE (Wände, Decke, Reisterrassen-Liege, Reisterrassen-Sitzbank, Ofen, Glastür)
minetest.register_node(modname .. ":sauna_wand", {
	description = "Sauna Holzwand",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 1.50, -0.38},
			{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

minetest.register_node(modname .. ":sauna_ecke", {
	description = "Sauna Holzecke",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 1.50, -0.38},
			{-0.50, -0.50, -0.50, -0.38, 1.50, 0.50},
			{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

minetest.register_node(modname .. ":sauna_decke_mitte", {
	description = "Sauna Decke",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

-- REISTERRASSEN-LIEGE (Bett-Schenkel: untere Stufe vorne +0.05..+0.50, obere Stufe versetzt dahinter -0.38..+0.05!)
minetest.register_node(modname .. ":sauna_liege_terrasse", {
	description = "Sauna Terrassen-Liege",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			-- Rückwand (-Z) & Decke
			{-0.50, -0.50, -0.50, 0.50, 1.50, -0.38},
			{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
			-- Untere Terrasse (vorne vorgezogen, Y = -0.50 .. -0.05)
			{-0.50, -0.15, 0.05, 0.50, -0.05, 0.50},
			{-0.50, -0.50, 0.40, 0.50, -0.15, 0.50},
			-- Obere Terrasse (stufenförmig dahinter an der Wand, Y = -0.05 .. +0.45)
			{-0.50, 0.35, -0.38, 0.50, 0.45, 0.05},
			{-0.50, -0.50, -0.03, 0.50, 0.35, 0.05},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

-- REISTERRASSEN-SITZBANK (L-Schenkel: untere Stufe vorne, obere Stufe versetzt dahinter!)
minetest.register_node(modname .. ":sauna_sitz_terrasse", {
	description = "Sauna Terrassen-Sitzbank",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			-- Seitenwand (-Z) & Decke
			{-0.50, -0.50, -0.50, 0.50, 1.50, -0.38},
			{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
			-- Untere Sitzterrasse (vorne vorgezogen)
			{-0.50, -0.15, 0.05, 0.50, -0.05, 0.48},
			{-0.50, -0.50, 0.38, 0.50, -0.15, 0.48},
			-- Obere Sitzterrasse (versetzt dahinter)
			{-0.50, 0.35, -0.38, 0.50, 0.45, 0.05},
			{-0.50, -0.50, -0.03, 0.50, 0.35, 0.05},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})
-- Saunaofen (neben der Tür, Klick = Aufguss-Dampf starten/stoppen)
for _, state in ipairs({"aus", "an"}) do
	local top_tile = (state == "an") and glut_tile or ofen_tile
	minetest.register_node(modname .. ":sauna_ofen_" .. state, {
		description = "Saunaofen (Klick = Aufguss-Dampf)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		light_source = (state == "an") and 9 or 3,
		tiles = {top_tile, ofen_tile, ofen_tile, ofen_tile, ofen_tile, ofen_tile},
		node_box = {
			type = "fixed",
			fixed = {
				-- Vorderwand (-Z) & Decke dahinter
				{-0.50, -0.50, -0.50, 0.50, 1.50, -0.38},
				{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
				-- Ofenkorpus vor der Vorderwand
				{-0.32, -0.50, -0.32, 0.32, 0.30, 0.22},
				-- Saunasteine oben
				{-0.26, 0.30, -0.26, 0.26, 0.42, 0.16},
				-- Holz-Schutzgitter rund um den Ofen
				{-0.40, 0.15, -0.36, 0.40, 0.23, -0.30},
				{-0.40, 0.15, 0.24, 0.40, 0.23, 0.30},
				{-0.40, 0.15, -0.36, -0.34, 0.23, 0.30},
				{0.34, 0.15, -0.36, 0.40, 0.23, 0.30},
			}
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
		drop = modname .. ":sauna_komplett",
		on_rightclick = function(pos, node, clicker)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			local main_p2 = meta:get_int("main_p2")
			local next_state = (state == "aus") and "an" or "aus"
			node.name = modname .. ":sauna_ofen_" .. next_state
			minetest.swap_node(pos, node)
			if main_str ~= "" then
				local m = minetest.get_meta(pos)
				m:set_string("main_pos", main_str)
				m:set_int("main_p2", main_p2)
			end
			if next_state == "an" and clicker and clicker:is_player() then
				minetest.chat_send_player(clicker:get_player_name(), "Sauna-Aufguss gestartet!")
			end
		end,
	})
end

-- Sauna-Glastür (gegenüber der Liege, neben dem Ofen)
for _, state in ipairs({"zu", "auf"}) do
	local door_box = (state == "zu")
		and {-0.50, -0.50, -0.46, 0.50, 1.38, -0.38}
		or {-0.50, -0.50, -0.38, -0.42, 1.38, 0.50}

	minetest.register_node(modname .. ":sauna_tuer_" .. state, {
		description = "Sauna Glastür (Klick = Auf/Zu)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		tiles = {holz_tile, holz_tile, glas_tile, glas_tile, glas_tile, glas_tile},
		node_box = {
			type = "fixed",
			fixed = {
				door_box,
				{-0.50, 1.38, -0.50, 0.50, 1.50, 0.50},
			}
		},
		groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
		drop = modname .. ":sauna_komplett",
		on_rightclick = function(pos, node)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			local main_p2 = meta:get_int("main_p2")
			local next_state = (state == "zu") and "auf" or "zu"
			node.name = modname .. ":sauna_tuer_" .. next_state
			minetest.swap_node(pos, node)
			if main_str ~= "" then
				local m = minetest.get_meta(pos)
				m:set_string("main_pos", main_str)
				m:set_int("main_p2", main_p2)
			end
		end,
	})
end

-- 3. KOMPLETT-BAUSATZ: 4x3 REISTERRASSEN-SAUNA (4 breit, 3 tief)
local function build_full_sauna(pos, p2)
	local layout = {
		-- Vordere Reihe (z = 0): Ecke links, Glastür, Saunaofen direkt neben der Tür, Ecke rechts
		{x = 0, z = 0, name = "sauna_ecke", turn = 0},
		{x = 1, z = 0, name = "sauna_tuer_zu", turn = 0},
		{x = 2, z = 0, name = "sauna_ofen_aus", turn = 0},
		{x = 3, z = 0, name = "sauna_ecke", turn = 3},

		-- Mittlere Reihe (z = 1): Links 2x Terrassen-Sitzbank (L-Schenkel), Mitte 2x Gang/Decke, Rechts Wand
		{x = 0, z = 1, name = "sauna_sitz_terrasse", turn = 1},
		{x = 1, z = 1, name = "sauna_decke_mitte", turn = 0},
		{x = 2, z = 1, name = "sauna_decke_mitte", turn = 0},
		{x = 3, z = 1, name = "sauna_wand", turn = 3},

		-- Hintere Reihe (z = 2): Links 2. Terrassen-Sitzbank (L-Schenkel), Rechts daneben 3x Terrassen-Liege (Bett)
		{x = 0, z = 2, name = "sauna_sitz_terrasse", turn = 1},
		{x = 1, z = 2, name = "sauna_liege_terrasse", turn = 2},
		{x = 2, z = 2, name = "sauna_liege_terrasse", turn = 2},
		{x = 3, z = 2, name = "sauna_liege_terrasse", turn = 2},
	}

	for _, item in ipairs(layout) do
		local p = vector.add(pos, rotate_offset({x = item.x, y = 0, z = item.z}, p2))
		minetest.set_node(p, {name = modname .. ":" .. item.name, param2 = rot_p2(p2, item.turn)})
		local meta = minetest.get_meta(p)
		meta:set_string("main_pos", minetest.pos_to_string(pos))
		meta:set_int("main_p2", p2)
	end
end

-- Master-Block im Inventar
minetest.register_node(modname .. ":sauna_komplett", {
	description = "4x3 Terrassen-Sauna (2 Stufen L-Bank, Liege, Ofen & Glastuer)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {{-0.50, -0.50, -0.50, 0.50, 0.50, 0.50}}
	},
	groups = {choppy = 2, hand = 1},
	after_place_node = function(pos)
		local node = minetest.get_node(pos)
		build_full_sauna(pos, node.param2)
	end,
})

-- Einheitlicher Abbau-Handler für alle 12 Sauna-Blöcke (inkl. Decke)
local function destroy_whole_sauna(pos)
	local meta = minetest.get_meta(pos)
	local main_str = meta:get_string("main_pos")
	if main_str == "" then return end
	meta:set_string("main_pos", "")
	local main_pos = minetest.string_to_pos(main_str)
	for dx = -3, 3 do
		for dz = -3, 3 do
			local p = {x = main_pos.x + dx, y = main_pos.y, z = main_pos.z + dz}
			local m = minetest.get_meta(p)
			if m:get_string("main_pos") == main_str then
				m:set_string("main_pos", "")
				minetest.remove_node(p)
			end
		end
	end
end

-- Klick auf Terrassen-Liege (Hinlegen: Klick = untere Terrasse, Shift+Klick = obere Terrasse)
minetest.override_item(modname .. ":sauna_liege_terrasse", {
	on_rightclick = function(pos, node, clicker)
		local meta = minetest.get_meta(pos)
		local main_str = meta:get_string("main_pos")
		if main_str == "" then return end
		local main_pos = minetest.string_to_pos(main_str)
		local main_p2 = meta:get_int("main_p2")
		local obere_terrasse = clicker and clicker:get_player_control().sneak

		local dir = minetest.facedir_to_dir(node.param2)
		-- Untere Terrasse liegt vorne (+dir * 0.25), obere Terrasse versetzt dahinter (-dir * 0.18)
		local tiefe = obere_terrasse and -0.18 or 0.25
		local hoehe = obere_terrasse and (pos.y + 0.45) or (pos.y - 0.05)
		local bank_p = {
			x = pos.x + dir.x * tiefe,
			y = hoehe,
			z = pos.z + dir.z * tiefe,
		}
		local yaw = minetest.dir_to_yaw(dir) + (math.pi / 2)
		local exit_p = vector.add(main_pos, rotate_offset({x = 1.5, y = 0.2, z = 1}, main_p2))
		use_sauna_terrace(bank_p, "lay", 2.0, yaw, exit_p, clicker)
	end,
	on_destruct = destroy_whole_sauna,
})

-- Klick auf Terrassen-Sitzbank im L-Schenkel (Klick = untere Terrasse, Shift+Klick = obere Terrasse)
minetest.override_item(modname .. ":sauna_sitz_terrasse", {
	on_rightclick = function(pos, node, clicker)
		local meta = minetest.get_meta(pos)
		local main_str = meta:get_string("main_pos")
		if main_str == "" then return end
		local main_pos = minetest.string_to_pos(main_str)
		local main_p2 = meta:get_int("main_p2")
		local obere_terrasse = clicker and clicker:get_player_control().sneak

		local dir = minetest.facedir_to_dir(node.param2)
		local tiefe = obere_terrasse and -0.18 or 0.25
		local hoehe = obere_terrasse and (pos.y - 0.05) or (pos.y - 0.55)
		local bank_p = {
			x = pos.x + dir.x * tiefe,
			y = hoehe,
			z = pos.z + dir.z * tiefe,
		}
		local yaw = minetest.dir_to_yaw(dir)
		local exit_p = vector.add(main_pos, rotate_offset({x = 1.5, y = 0.2, z = 1}, main_p2))
		use_sauna_terrace(bank_p, "sit", 4.8, yaw, exit_p, clicker)
	end,
	on_destruct = destroy_whole_sauna,
})

for _, part in ipairs({"sauna_wand", "sauna_ecke", "sauna_decke_mitte", "sauna_ofen_aus", "sauna_ofen_an", "sauna_tuer_zu", "sauna_tuer_auf"}) do
	minetest.override_item(modname .. ":" .. part, {
		on_destruct = destroy_whole_sauna,
	})
end

-- 4. AUFGUSS-DAMPF PARTIKEL-ABM (ohne Textur-Modifier, damit keine OpenGL-Warnung entsteht)
minetest.register_abm({
	label = "Sauna Aufguss Dampf",
	nodenames = {modname .. ":sauna_ofen_an"},
	interval = 0.5,
	chance = 1,
	action = function(pos)
		minetest.add_particlespawner({
			amount = 16,
			time = 0.5,
			minpos = {x = pos.x - 0.22, y = pos.y + 0.45, z = pos.z - 0.22},
			maxpos = {x = pos.x + 0.22, y = pos.y + 0.60, z = pos.z + 0.22},
			minvel = {x = -0.12, y = 0.40, z = -0.12},
			maxvel = {x = 0.12, y = 0.85, z = 0.12},
			minexptime = 0.8,
			maxexptime = 1.3,
			minsize = 1.8,
			maxsize = 3.2,
			texture = "mcl_badmoebel_blase.png",
		})
	end,
})
