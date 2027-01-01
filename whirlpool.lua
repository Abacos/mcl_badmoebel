local modname = mcl_badmoebel.modname

-- 1. TEXTUREN & HILFSFUNKTIONEN
local wasser_tile = {
	name = "mcl_badmoebel_flusswasser.png",
	animation = {
		type = "vertical_frames",
		aspect_w = 16,
		aspect_h = 16,
		length = 1.5,
	},
}

local function rotate_offset(off, param2)
	local dir = minetest.facedir_to_dir(param2)
	local right = {x = dir.z, y = 0, z = -dir.x}
	return {
		x = right.x * off.x + dir.x * off.z,
		y = off.y,
		z = right.z * off.x + dir.z * off.z,
	}
end

-- 2. UNTERE BECKENBLÖCKE: 100 % REIN WEISSE KERAMIK (KEIN WASSER AUF WANNE ODER TREPPE!)
minetest.register_node(modname .. ":whirlpool_unten_ecke", {
	description = "Whirlpool Becken-Ecke (Weiss)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			{-0.50, -0.35, -0.50, 0.50, 0.05, 0.50},
			{-0.50, 0.05, -0.50, 0.50, 0.50, -0.25},
			{-0.50, 0.05, -0.50, -0.25, 0.50, 0.50},
		}
	},
	groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":whirlpool_komplett",
})

minetest.register_node(modname .. ":whirlpool_unten_seite", {
	description = "Whirlpool Beckenwand (Weiss)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			{-0.50, -0.35, -0.50, 0.50, 0.05, 0.50},
			{-0.50, 0.05, -0.50, 0.50, 0.50, -0.25},
		}
	},
	groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":whirlpool_komplett",
})

minetest.register_node(modname .. ":whirlpool_unten_einstieg", {
	description = "Whirlpool Einstieg & Treppe (Weiss, beidseitig)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			{-0.50, -0.35, -0.50, 0.50, 0.05, 0.50},
			{-0.50, 0.05, -0.50, 0.50, 0.50, -0.25},
			{-0.45, -0.50, -1.25, 0.45, -0.15, -0.50},
			{-0.45, -0.15, -0.88, 0.45, 0.20, -0.50},
		}
	},
	groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":whirlpool_komplett",
})

-- Weiße Bodenfliese in der Mitte (unten weiß, darüber transparentes Wasser!)
for _, state in ipairs({"aus", "an"}) do
	minetest.register_node(modname .. ":whirlpool_mitte_" .. state, {
		description = "Whirlpool Mittelfliese",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		tiles = {"mcl_badmoebel_keramik.png"},
		node_box = {
			type = "fixed",
			fixed = {
				{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			}
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
		drop = modname .. ":whirlpool_komplett",
	})
end

-- 3. TRANSPARENTE WASSER-EBENE (sitzt auf Y = +1 als schwebende transparente Wasseroberfläche auf Y = -0.64 = exakt +0.36 im Becken!)
minetest.register_node(modname .. ":whirlpool_wasser_mitte", {
	description = "Whirlpool Transparentes Flusswasser",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	walkable = false,
	pointable = false,
	sunlight_propagates = true,
	use_texture_alpha = "blend",
	tiles = {wasser_tile},
	node_box = {
		type = "fixed",
		fixed = {
			-- Deckt das gesamte innere Becken (-1.25 .. +1.25) auf Höhe Y = +0.36 ab, ohne durch den weißen Rand zu schauen!
			{-1.25, -0.66, -1.25, 1.25, -0.64, 1.25},
		}
	},
	groups = {not_in_creative_inventory = 1},
	drop = "",
})

-- 4. OBERE GLAS-ELEMENTE (4x Glasecke, 3x Vorwand-Duschwand, 1x Glastür)
minetest.register_node(modname .. ":whirlpool_glas_ecke", {
	description = "Whirlpool Glas-Ecke",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	use_texture_alpha = "blend",
	sunlight_propagates = true,
	tiles = {"mcl_badmoebel_klarglas.png"},
	node_box = {
		type = "fixed",
		fixed = {
			{-0.50, -0.50, -0.50, 0.50, 1.50, -0.42},
			{-0.50, -0.50, -0.50, -0.42, 1.50, 0.50},
		}
	},
	groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":whirlpool_komplett",
})

for _, state in ipairs({"aus", "an"}) do
	minetest.register_node(modname .. ":whirlpool_wand_dusche_" .. state, {
		description = "Whirlpool Vorwand-Duschwand",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		tiles = {"mcl_badmoebel_klarglas.png"},
		node_box = {
			type = "fixed",
			fixed = {
				{-0.50, -0.50, -0.50, 0.50, 1.50, -0.42},
				{-0.15, 0.45, -0.42, 0.15, 0.70, -0.32},
				{-0.03, 0.70, -0.42, 0.03, 1.45, -0.37},
				{-0.03, 1.40, -0.42, 0.03, 1.46, 0.25},
				{-0.22, 1.35, 0.05, 0.22, 1.41, 0.45},
			}
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
		drop = modname .. ":whirlpool_komplett",
		on_rightclick = function(pos, node)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			local main_p2 = meta:get_int("main_p2")
			local next_state = (state == "aus") and "an" or "aus"
			node.name = modname .. ":whirlpool_wand_dusche_" .. next_state
			minetest.swap_node(pos, node)
			if main_str ~= "" then
				local new_meta = minetest.get_meta(pos)
				new_meta:set_string("main_pos", main_str)
				new_meta:set_int("main_p2", main_p2)
			end
		end,
	})
end

for _, state in ipairs({"zu", "auf"}) do
	local door_box = (state == "zu")
		and {-0.50, -0.50, -0.50, 0.50, 1.45, -0.42}
		or {-0.50, -0.50, -0.42, -0.42, 1.45, 0.48}

	minetest.register_node(modname .. ":whirlpool_wand_tuer_" .. state, {
		description = "Whirlpool Glastür",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		tiles = {"mcl_badmoebel_klarglas.png"},
		node_box = {
			type = "fixed",
			fixed = {door_box},
		},
		groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
		drop = modname .. ":whirlpool_komplett",
		on_rightclick = function(pos, node)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			local main_p2 = meta:get_int("main_p2")
			local next_state = (state == "zu") and "auf" or "zu"
			node.name = modname .. ":whirlpool_wand_tuer_" .. next_state
			minetest.swap_node(pos, node)
			if main_str ~= "" then
				local new_meta = minetest.get_meta(pos)
				new_meta:set_string("main_pos", main_str)
				new_meta:set_int("main_p2", main_p2)
			end
		end,
	})
end
-- 5. MEHRSPIELER-SITZ-ENTITY (Hinsetzen direkt auf die angeklickte Innen-Treppe)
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
			if self.exit_pos then p:set_pos(self.exit_pos) end
			self.object:remove()
		else
			mcl_badmoebel.set_player_pose(self.sitter, "sit", 4.8)
		end
	end,
})

local function sit_on_step(step_pos, step_param2, main_pos, main_p2, player)
	if not player or not player:is_player() then return end

	for _, obj in ipairs(minetest.get_objects_inside_radius(step_pos, 0.7)) do
		local ent = obj:get_luaentity()
		if ent and ent.name == modname .. ":whirlpool_sitz_entity" then
			if ent.sitter == player then
				ent.sitter = nil
				player:set_detach()
				mcl_badmoebel.set_player_pose(player, "stand", 0)
				if ent.exit_pos then player:set_pos(ent.exit_pos) end
				obj:remove()
			end
			return
		end
	end

	local center = vector.add(main_pos, rotate_offset({x = 1, y = 0, z = 1}, main_p2))
	local to_center = vector.subtract(center, step_pos)
	local yaw = minetest.dir_to_yaw(to_center)

	local sit_pos = {x = step_pos.x, y = step_pos.y - 0.35, z = step_pos.z}
	local exit_pos = {x = center.x, y = center.y + 0.85, z = center.z}
	local seat = minetest.add_entity(sit_pos, modname .. ":whirlpool_sitz_entity")
	if seat then
		seat:set_yaw(yaw)
		local ent = seat:get_luaentity()
		ent.sitter = player
		ent.exit_pos = exit_pos
		player:set_attach(seat, "", {x = 0, y = 4.8, z = 0}, {x = 0, y = 0, z = 0})
		mcl_badmoebel.set_player_pose(player, "sit", 4.8)
	end
end

-- 6. KOMPLETT-BAUSATZ: 1 BLOCK PLATZIEREN -> GANZER 3x3 WHIRLPOOL FERTIG!
local function rot_p2(base_p2, turn)
	return (base_p2 + turn) % 4
end

local function build_full_whirlpool(pos, p2)
	local layout_unten = {
		{x = 0, z = 0, name = "whirlpool_unten_ecke", turn = 0},
		{x = 1, z = 0, name = "whirlpool_unten_einstieg", turn = 0},
		{x = 2, z = 0, name = "whirlpool_unten_ecke", turn = 3},
		{x = 0, z = 1, name = "whirlpool_unten_seite", turn = 1},
		{x = 1, z = 1, name = "whirlpool_mitte_aus", turn = 0},
		{x = 2, z = 1, name = "whirlpool_unten_seite", turn = 3},
		{x = 0, z = 2, name = "whirlpool_unten_ecke", turn = 1},
		{x = 1, z = 2, name = "whirlpool_unten_seite", turn = 2},
		{x = 2, z = 2, name = "whirlpool_unten_ecke", turn = 2},
	}

	for _, item in ipairs(layout_unten) do
		local p = vector.add(pos, rotate_offset({x = item.x, y = 0, z = item.z}, p2))
		minetest.set_node(p, {name = modname .. ":" .. item.name, param2 = rot_p2(p2, item.turn)})
		local meta = minetest.get_meta(p)
		meta:set_string("main_pos", minetest.pos_to_string(pos))
		meta:set_int("main_p2", p2)
	end

	-- Obere Glasumrandung + schwebende transparente Wasserfläche in der Mitte (x=1, y=1, z=1)
	local layout_oben = {
		{x = 0, z = 0, name = "whirlpool_glas_ecke", turn = 0},
		{x = 1, z = 0, name = "whirlpool_wand_tuer_zu", turn = 0},
		{x = 2, z = 0, name = "whirlpool_glas_ecke", turn = 3},
		{x = 0, z = 1, name = "whirlpool_wand_dusche_aus", turn = 1},
		{x = 1, z = 1, name = "whirlpool_wasser_mitte", turn = 0},
		{x = 2, z = 1, name = "whirlpool_wand_dusche_aus", turn = 3},
		{x = 0, z = 2, name = "whirlpool_glas_ecke", turn = 1},
		{x = 1, z = 2, name = "whirlpool_wand_dusche_aus", turn = 2},
		{x = 2, z = 2, name = "whirlpool_glas_ecke", turn = 2},
	}

	for _, item in ipairs(layout_oben) do
		local p = vector.add(pos, rotate_offset({x = item.x, y = 1, z = item.z}, p2))
		minetest.set_node(p, {name = modname .. ":" .. item.name, param2 = rot_p2(p2, item.turn)})
		local meta = minetest.get_meta(p)
		meta:set_string("main_pos", minetest.pos_to_string(pos))
		meta:set_int("main_p2", p2)
	end
end

minetest.register_node(modname .. ":whirlpool_komplett", {
	description = "3x3 Whirlpool-Duschkombi (Komplett, Weiss/Klarglas, 8 Sitzplaetze)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {{-0.50, -0.50, -0.50, 0.50, 0.50, 0.50}}
	},
	groups = {pickaxey = 1, hand = 1},
	after_place_node = function(pos)
		local node = minetest.get_node(pos)
		build_full_whirlpool(pos, node.param2)
	end,
})

local function destroy_whole_whirlpool(pos)
	local meta = minetest.get_meta(pos)
	local main_str = meta:get_string("main_pos")
	if main_str == "" then return end
	meta:set_string("main_pos", "")
	local main_pos = minetest.string_to_pos(main_str)
	for dx = -2, 2 do
		for dz = -2, 2 do
			for dy = 0, 1 do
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

-- TREPPEN / SITZBÄNKE INNEN: Rechtsklick = Hinsetzen direkt auf diese Treppenstufe
for _, step_suffix in ipairs({"unten_ecke", "unten_seite", "unten_einstieg"}) do
	minetest.override_item(modname .. ":whirlpool_" .. step_suffix, {
		on_rightclick = function(pos, node, clicker)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			if main_str == "" then return end
			local main_pos = minetest.string_to_pos(main_str)
			local main_p2 = meta:get_int("main_p2")
			sit_on_step(pos, node.param2, main_pos, main_p2, clicker)
		end,
		on_destruct = destroy_whole_whirlpool,
	})
end

-- BODENFLIESE IN DER MITTE: Rechtsklick = Blubber an/aus
for _, mitte_suffix in ipairs({"mitte_aus", "mitte_an"}) do
	minetest.override_item(modname .. ":whirlpool_" .. mitte_suffix, {
		on_rightclick = function(pos, node)
			local meta = minetest.get_meta(pos)
			local saved_main = meta:get_string("main_pos")
			local saved_p2 = meta:get_int("main_p2")

			local next_name = (node.name == modname .. ":whirlpool_mitte_aus")
				and (modname .. ":whirlpool_mitte_an")
				or (modname .. ":whirlpool_mitte_aus")

			minetest.swap_node(pos, {name = next_name, param2 = node.param2})
			local new_meta = minetest.get_meta(pos)
			new_meta:set_string("main_pos", saved_main)
			new_meta:set_int("main_p2", saved_p2)
		end,
		on_destruct = destroy_whole_whirlpool,
	})
end

-- Abbau-Logik auch für alle 8 oberen Glas-Elemente
for _, glas_name in ipairs({
	"whirlpool_glas_ecke",
	"whirlpool_wand_dusche_aus", "whirlpool_wand_dusche_an",
	"whirlpool_wand_tuer_zu", "whirlpool_wand_tuer_auf",
}) do
	minetest.override_item(modname .. ":" .. glas_name, {
		on_destruct = destroy_whole_whirlpool,
	})
end

-- 6. PARTIKEL-ABM FÜR BLUBBERN UND DIE 3 REGENDUSCHEN
minetest.register_abm({
	label = "Whirlpool Komplett Effekte",
	nodenames = {
		modname .. ":whirlpool_mitte_an",
		modname .. ":whirlpool_wand_dusche_an",
	},
	interval = 0.4,
	chance = 1,
	action = function(pos, node)
		if node.name == modname .. ":whirlpool_mitte_an" then
			minetest.add_particlespawner({
				amount = 26,
				time = 0.4,
				minpos = {x = pos.x - 1.25, y = pos.y + 0.15, z = pos.z - 1.25},
				maxpos = {x = pos.x + 1.25, y = pos.y + 0.42, z = pos.z + 1.25},
				minvel = {x = -0.08, y = 0.8, z = -0.08},
				maxvel = {x = 0.08, y = 1.4, z = 0.08},
				minexptime = 0.4,
				maxexptime = 0.7,
				minsize = 1.2,
				maxsize = 2.3,
				texture = "mcl_badmoebel_blase.png",
			})
		elseif node.name == modname .. ":whirlpool_wand_dusche_an" then
			local dir = minetest.facedir_to_dir(node.param2)
			local dx = pos.x + dir.x * 0.25
			local dz = pos.z + dir.z * 0.25
			minetest.add_particlespawner({
				amount = 22,
				time = 0.4,
				minpos = {x = dx - 0.18, y = pos.y + 1.32, z = dz - 0.18},
				maxpos = {x = dx + 0.18, y = pos.y + 1.32, z = dz + 0.18},
				minvel = {x = 0, y = -2.8, z = 0},
				maxvel = {x = 0, y = -3.8, z = 0},
				minexptime = 0.45,
				maxexptime = 0.7,
				minsize = 1.0,
				maxsize = 1.6,
				texture = "mcl_badmoebel_wasser.png",
			})
		end
	end,
})
