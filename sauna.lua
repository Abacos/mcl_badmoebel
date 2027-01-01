local modname = mcl_badmoebel.modname

-- Echte VoxeLibre-Texturen (Fichtenholz, Klarglas, Bruchstein & rote Glut)
local holz_tile = "mcl_core_planks_spruce.png"
local holz_decke_tile = "mcl_core_planks_oak.png"
local glas_tile = "mcl_badmoebel_klarglas.png"
local ofen_tile = "mcl_core_cobble.png"
local glut_tile = "mcl_core_redstone_block.png"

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

-- 1. MEHRSPIELER-POSE-ENTITY (Tagsüber entspannt liegen/sitzen, nachts schlafen!)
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

local function use_sauna_spot(spot_pos, pose_name, y_attach, yaw, exit_pos, player, can_sleep)
	if not player or not player:is_player() then return end

	-- Prüfen, ob Spieler schon liegt/sitzt -> aufstehen
	for _, obj in ipairs(minetest.get_objects_inside_radius(spot_pos, 0.55)) do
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

	local ent_obj = minetest.add_entity(spot_pos, modname .. ":sauna_pose_entity")
	if ent_obj then
		ent_obj:set_yaw(yaw)
		local ent = ent_obj:get_luaentity()
		ent.user = player
		ent.pose_name = pose_name
		ent.y_off = y_attach
		ent.exit_pos = exit_pos
		player:set_attach(ent_obj, "", {x = 0, y = y_attach, z = 0}, {x = 0, y = 0, z = 0})
		mcl_badmoebel.set_player_pose(player, pose_name, y_attach)

		-- Wenn es Nacht ist und es eine Holzliege ist -> Nacht bis zum Morgen überspringen!
		if can_sleep then
			local tod = minetest.get_timeofday()
			if tod < 0.2 or tod > 0.8 then
				minetest.chat_send_player(player:get_player_name(), "Gute Nacht in der Sauna! Du schlaefst bis zum Morgen...")
				minetest.after(2.5, function()
					if ent.user and ent.user:is_player() then
						minetest.set_timeofday(0.23)
						minetest.chat_send_player(ent.user:get_player_name(), "Guten Morgen! Die Nacht ist vorbei.")
					end
				end)
			end
		end
	end
end

-- 2. SAUNA-WÄNDE & DECKE (für 3 Blöcke Raumhöhe: Y=0, Y=1, Y=2)
minetest.register_node(modname .. ":sauna_wand", {
	description = "Sauna Holzwand",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_tile},
	node_box = {
		type = "fixed",
		fixed = {{-0.50, -0.50, -0.50, 0.50, 0.50, -0.38}}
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
			{-0.50, -0.50, -0.50, 0.50, 0.50, -0.38},
			{-0.50, -0.50, -0.50, -0.38, 0.50, 0.50},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

-- Obere Wand mit geschlossener Decke (Ebene Y = 2, Gesamthöhe 3 Blöcke)
minetest.register_node(modname .. ":sauna_wand_decke", {
	description = "Sauna Wand mit Decke",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_decke_tile, holz_decke_tile, holz_tile, holz_tile, holz_tile, holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 0.50, -0.38},
			{-0.50, 0.38, -0.50, 0.50, 0.50, 0.50},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

minetest.register_node(modname .. ":sauna_ecke_decke", {
	description = "Sauna Ecke mit Decke",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_decke_tile, holz_decke_tile, holz_tile, holz_tile, holz_tile, holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 0.50, -0.38},
			{-0.50, -0.50, -0.50, -0.38, 0.50, 0.50},
			{-0.50, 0.38, -0.50, 0.50, 0.50, 0.50},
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
	tiles = {holz_decke_tile},
	node_box = {
		type = "fixed",
		fixed = {{-0.50, 0.38, -0.50, 0.50, 0.50, 0.50}}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

-- 3. ECHTE HOLZ-LIEGEN (2 BLÖCKE LANG: KOPFTEIL MIT HOLZKISSEN + FUSSTEIL) & SITZBANK
minetest.register_node(modname .. ":sauna_bett_kopf", {
	description = "Sauna Holzbett (Kopfteil mit Kissen)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_decke_tile, holz_tile, holz_tile, holz_tile, holz_tile, holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			-- Liegefläche auf Y = 0.06
			{-0.50, -0.06, -0.50, 0.50, 0.06, 0.50},
			-- Beine unten
			{-0.50, -0.50, -0.50, -0.36, -0.06, -0.36},
			{-0.50, -0.50, 0.36, -0.36, -0.06, 0.50},
			-- Ergonomisches Holz-Kopfkissen
			{-0.42, 0.06, -0.35, -0.08, 0.16, 0.35},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

minetest.register_node(modname .. ":sauna_bett_fuss", {
	description = "Sauna Holzbett (Fussteil)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_decke_tile, holz_tile, holz_tile, holz_tile, holz_tile, holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.06, -0.50, 0.50, 0.06, 0.50},
			{0.36, -0.50, -0.50, 0.50, -0.06, -0.36},
			{0.36, -0.50, 0.36, 0.50, -0.06, 0.50},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})

-- Reisterrassen-Sitzbank für den L-Schenkel (mit Wand dahinter)
minetest.register_node(modname .. ":sauna_sitz_bank", {
	description = "Sauna Holz-Sitzbank",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {holz_decke_tile, holz_tile, holz_tile, holz_tile, holz_tile, holz_tile},
	node_box = {
		type = "fixed",
		fixed = {
			-- Wand dahinter (-Z)
			{-0.50, -0.50, -0.50, 0.50, 0.50, -0.38},
			-- Sitzfläche auf Y = 0.06
			{-0.50, -0.06, -0.38, 0.50, 0.06, 0.45},
			{-0.50, -0.50, 0.32, 0.50, -0.06, 0.45},
		}
	},
	groups = {choppy = 2, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":sauna_komplett",
})
-- 4. SAUNAOFEN & 2-BLOCK-HOHE SAUNA-GLASTÜR
for _, state in ipairs({"aus", "an"}) do
	local top_tile = (state == "an") and glut_tile or ofen_tile
	minetest.register_node(modname .. ":sauna_ofen_" .. state, {
		description = "Saunaofen (Klick = Aufguss-Dampf)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		light_source = (state == "an") and 10 or 4,
		tiles = {top_tile, ofen_tile, ofen_tile, ofen_tile, ofen_tile, ofen_tile},
		node_box = {
			type = "fixed",
			fixed = {
				-- Vorderwand (-Z)
				{-0.50, -0.50, -0.50, 0.50, 0.50, -0.38},
				-- Ofenkorpus vor der Wand
				{-0.32, -0.50, -0.32, 0.32, 0.30, 0.25},
				-- Glühende Saunasteine oben
				{-0.26, 0.30, -0.26, 0.26, 0.42, 0.19},
				-- Holz-Schutzgitter rundherum
				{-0.40, 0.16, 0.27, 0.40, 0.24, 0.33},
				{-0.40, 0.16, -0.35, -0.34, 0.24, 0.33},
				{0.34, 0.16, -0.35, 0.40, 0.24, 0.33},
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

for _, state in ipairs({"zu", "auf"}) do
	local door_box = (state == "zu")
		and {-0.50, -0.50, -0.46, 0.50, 1.50, -0.38}
		or {-0.50, -0.50, -0.38, -0.42, 1.50, 0.50}

	minetest.register_node(modname .. ":sauna_tuer_" .. state, {
		description = "Sauna Glastür (2 Bloecke hoch, Klick = Auf/Zu)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		tiles = {holz_tile, holz_tile, glas_tile, glas_tile, glas_tile, glas_tile},
		node_box = {
			type = "fixed",
			fixed = {door_box},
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

-- 5. KOMPLETT-BAUSATZ: 4x3x3 REISTERRASSEN-SAUNA (4 breit, 3 tief, 3 hoch!)
local function set_sauna_part(main_pos, main_p2, off, name, turn)
	local p = vector.add(main_pos, rotate_offset(off, main_p2))
	minetest.set_node(p, {name = modname .. ":" .. name, param2 = rot_p2(main_p2, turn)})
	local meta = minetest.get_meta(p)
	meta:set_string("main_pos", minetest.pos_to_string(main_pos))
	meta:set_int("main_p2", main_p2)
end

local function build_full_sauna(pos, p2)
	-- === EBENE 0 (Y = 0, Boden): Untere Reisterrasse (L-Sitzbank links + 2-Block-Holzbett vorne) + Tür & Ofen ===
	set_sauna_part(pos, p2, {x = 0, y = 0, z = 0}, "sauna_ecke", 0)
	set_sauna_part(pos, p2, {x = 1, y = 0, z = 0}, "sauna_tuer_zu", 0)    -- Glastür (2 Blöcke hoch)
	set_sauna_part(pos, p2, {x = 2, y = 0, z = 0}, "sauna_ofen_aus", 0)   -- Saunaofen direkt neben Tür
	set_sauna_part(pos, p2, {x = 3, y = 0, z = 0}, "sauna_ecke", 3)

	set_sauna_part(pos, p2, {x = 0, y = 0, z = 1}, "sauna_sitz_bank", 1)  -- L-Schenkel Sitzplatz 1 (unten)
	set_sauna_part(pos, p2, {x = 1, y = 0, z = 1}, "sauna_bett_kopf", 0)  -- Untere Terrasse: Echtes 2-Block-Holzbett (Kopf)
	set_sauna_part(pos, p2, {x = 2, y = 0, z = 1}, "sauna_bett_fuss", 0)  -- Untere Terrasse: Echtes 2-Block-Holzbett (Fuß)
	set_sauna_part(pos, p2, {x = 3, y = 0, z = 1}, "sauna_wand", 3)

	set_sauna_part(pos, p2, {x = 0, y = 0, z = 2}, "sauna_ecke", 1)
	set_sauna_part(pos, p2, {x = 1, y = 0, z = 2}, "sauna_wand", 2)       -- Unterbau unter oberer Terrasse
	set_sauna_part(pos, p2, {x = 2, y = 0, z = 2}, "sauna_wand", 2)
	set_sauna_part(pos, p2, {x = 3, y = 0, z = 2}, "sauna_ecke", 2)

	-- === EBENE 1 (Y = 1, Mitte): Obere Reisterrasse (versetzt dahinter an der Wand, mit freier Stehhöhe!) ===
	set_sauna_part(pos, p2, {x = 0, y = 1, z = 0}, "sauna_ecke", 0)
	-- (1, 1, 0) bleibt frei für die 2 Blöcke hohe Glastür!
	set_sauna_part(pos, p2, {x = 2, y = 1, z = 0}, "sauna_wand", 0)
	set_sauna_part(pos, p2, {x = 3, y = 1, z = 0}, "sauna_ecke", 3)

	set_sauna_part(pos, p2, {x = 0, y = 1, z = 1}, "sauna_wand", 1)
	set_sauna_part(pos, p2, {x = 3, y = 1, z = 1}, "sauna_wand", 3)

	set_sauna_part(pos, p2, {x = 0, y = 1, z = 2}, "sauna_sitz_bank", 1)  -- L-Schenkel Sitzplatz 2 (obere Terrasse)
	set_sauna_part(pos, p2, {x = 1, y = 1, z = 2}, "sauna_bett_kopf", 0)  -- Obere Terrasse: Echtes 2-Block-Holzbett (Kopf)
	set_sauna_part(pos, p2, {x = 2, y = 1, z = 2}, "sauna_bett_fuss", 0)  -- Obere Terrasse: Echtes 2-Block-Holzbett (Fuß)
	set_sauna_part(pos, p2, {x = 3, y = 1, z = 2}, "sauna_ecke", 2)

	-- === EBENE 2 (Y = 2, Gesamthöhe 3 Blöcke): Obere Wände + komplett geschlossene Holzdecke ===
	set_sauna_part(pos, p2, {x = 0, y = 2, z = 0}, "sauna_ecke_decke", 0)
	set_sauna_part(pos, p2, {x = 1, y = 2, z = 0}, "sauna_wand_decke", 0)
	set_sauna_part(pos, p2, {x = 2, y = 2, z = 0}, "sauna_wand_decke", 0)
	set_sauna_part(pos, p2, {x = 3, y = 2, z = 0}, "sauna_ecke_decke", 3)

	set_sauna_part(pos, p2, {x = 0, y = 2, z = 1}, "sauna_wand_decke", 1)
	set_sauna_part(pos, p2, {x = 1, y = 2, z = 1}, "sauna_decke_mitte", 0)
	set_sauna_part(pos, p2, {x = 2, y = 2, z = 1}, "sauna_decke_mitte", 0)
	set_sauna_part(pos, p2, {x = 3, y = 2, z = 1}, "sauna_wand_decke", 3)

	set_sauna_part(pos, p2, {x = 0, y = 2, z = 2}, "sauna_ecke_decke", 1)
	set_sauna_part(pos, p2, {x = 1, y = 2, z = 2}, "sauna_wand_decke", 2)
	set_sauna_part(pos, p2, {x = 2, y = 2, z = 2}, "sauna_wand_decke", 2)
	set_sauna_part(pos, p2, {x = 3, y = 2, z = 2}, "sauna_ecke_decke", 2)
end

-- Master-Block im Inventar
minetest.register_node(modname .. ":sauna_komplett", {
	description = "4x3x3 Terrassen-Sauna (2 Ebenen Holzbetten, L-Bank, Ofen & Glastuer)",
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

-- Einheitlicher Abbau-Handler für alle 3 Ebenen (Y = 0, 1, 2)
local function destroy_whole_sauna(pos)
	local meta = minetest.get_meta(pos)
	local main_str = meta:get_string("main_pos")
	if main_str == "" then return end
	meta:set_string("main_pos", "")
	local main_pos = minetest.string_to_pos(main_str)
	for dx = -3, 3 do
		for dz = -3, 3 do
			for dy = 0, 2 do
				local p = {x = main_pos.x + dx, y = main_pos.y + dy, z = main_pos.z + dz}
				local m = minetest.get_meta(p)
				if m:get_string("main_pos") == main_str then
					m:set_string("main_pos", "")
					minetest.remove_node(p)
				end
			end
		end
	end
end

-- Klick auf Holzbett (Kopfteil oder Fußteil): Tagsüber entspannt hinlegen, nachts schlafen!
for _, bed_part in ipairs({"sauna_bett_kopf", "sauna_bett_fuss"}) do
	minetest.override_item(modname .. ":" .. bed_part, {
		on_rightclick = function(pos, node, clicker)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			if main_str == "" then return end
			local main_pos = minetest.string_to_pos(main_str)
			local main_p2 = meta:get_int("main_p2")

			local dir = minetest.facedir_to_dir(node.param2)
			local yaw = minetest.dir_to_yaw(dir) - (math.pi / 2)
			local exit_p = vector.add(main_pos, rotate_offset({x = 1.5, y = 0.2, z = 0.5}, main_p2))
			use_sauna_spot({x = pos.x, y = pos.y + 0.08, z = pos.z}, "lay", 2.0, yaw, exit_p, clicker, true)
		end,
		on_destruct = destroy_whole_sauna,
	})
end

-- Klick auf L-Sitzbank (unten oder obere Terrasse): Hinsetzen
minetest.override_item(modname .. ":sauna_sitz_bank", {
	on_rightclick = function(pos, node, clicker)
		local meta = minetest.get_meta(pos)
		local main_str = meta:get_string("main_pos")
		if main_str == "" then return end
		local main_pos = minetest.string_to_pos(main_str)
		local main_p2 = meta:get_int("main_p2")

		local dir = minetest.facedir_to_dir(node.param2)
		local yaw = minetest.dir_to_yaw(dir)
		local exit_p = vector.add(main_pos, rotate_offset({x = 1.5, y = 0.2, z = 0.5}, main_p2))
		use_sauna_spot({x = pos.x, y = pos.y - 0.42, z = pos.z}, "sit", 4.8, yaw, exit_p, clicker, false)
	end,
	on_destruct = destroy_whole_sauna,
})

for _, part in ipairs({
	"sauna_wand", "sauna_ecke", "sauna_wand_decke", "sauna_ecke_decke", "sauna_decke_mitte",
	"sauna_ofen_aus", "sauna_ofen_an", "sauna_tuer_zu", "sauna_tuer_auf"
}) do
	minetest.override_item(modname .. ":" .. part, {
		on_destruct = destroy_whole_sauna,
	})
end

-- 6. AUFGUSS-DAMPF PARTIKEL-ABM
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
