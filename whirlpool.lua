local modname = mcl_badmoebel.modname

-- 1. WASSER-OVERLAY (1x1 animiertes Flusswasser für alle 9 Felder)
mcl_badmoebel.register_water_overlay(
	modname .. ":mesh_wasser_whirlpool",
	"mcl_badmoebel_flusswasser.png",
	{-0.50, -0.02, -0.50, 0.50, 0.02, 0.50}
)

local function set_water_at(pos, show)
	-- pos.y + 0.85 ergibt durch das 0.5-Wielditem-Offset exakt Y = +0.35 im Block (unterhalb des 0.50-Rands, oberhalb der 0.05-Sitzstufe!)
	local wpos = {x = pos.x, y = pos.y + 0.85, z = pos.z}
	mcl_badmoebel.remove_overlays_near(wpos, 0.55, "mesh_wasser_whirlpool")
	if show then
		minetest.add_entity(wpos, modname .. ":mesh_wasser_whirlpool")
	end
end

local function rotate_offset(off, param2)
	local dir = minetest.facedir_to_dir(param2)
	local right = {x = dir.z, y = 0, z = -dir.x}
	return {
		x = right.x * off.x + dir.x * off.z,
		y = off.y,
		z = right.z * off.x + dir.z * off.z,
	}
end

-- 2. HILFSBLÖCKE FÜR UNTEREN WEISSEN BECKENRAND (INKL. ECKE & BEIDSEITIGER TREPPE)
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
	after_place_node = function(pos) set_water_at(pos, true) end,
	on_destruct = function(pos) set_water_at(pos, false) end,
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
	after_place_node = function(pos) set_water_at(pos, true) end,
	on_destruct = function(pos) set_water_at(pos, false) end,
})

-- Einstieg vorne mittig: Von außen Treppe hoch UND von innen Treppe runter (kein Klotz mehr!)
minetest.register_node(modname .. ":whirlpool_unten_einstieg", {
	description = "Whirlpool Einstieg & Treppe (Weiss, beidseitig)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			-- Bodenplatte durchgehend
			{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			-- Innere Einstiegs-/Sitzstufe (+Z = ins Becken)
			{-0.50, -0.35, -0.50, 0.50, 0.05, 0.50},
			-- Schmale obere Türschwelle außen (-Z), bündig mit dem Beckenrand
			{-0.50, 0.05, -0.50, 0.50, 0.50, -0.25},
			-- 2 Außentreppenstufen vorne (-Z) zum bequemen Hochsteigen
			{-0.45, -0.50, -1.25, 0.45, -0.15, -0.50},
			{-0.45, -0.15, -0.88, 0.45, 0.20, -0.50},
		}
	},
	groups = {pickaxey = 1, hand = 1, not_in_creative_inventory = 1},
	drop = modname .. ":whirlpool_komplett",
	after_place_node = function(pos) set_water_at(pos, true) end,
	on_destruct = function(pos) set_water_at(pos, false) end,
})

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
		after_place_node = function(pos) set_water_at(pos, true) end,
		on_destruct = function(pos) set_water_at(pos, false) end,
	})
end

-- 3. OBERE GLAS-ELEMENTE (4x Glasecke, 3x Vorwand-Duschwand, 1x Glastür)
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
-- 4. MEHRSPIELER-SITZ-ENTITY (5 Sitzplätze im fertigen 3x3 Whirlpool)
local sitz_offsets = {
	{x = 1, y = -0.35, z = 2},
	{x = 0, y = -0.35, z = 2},
	{x = 2, y = -0.35, z = 2},
	{x = 0, y = -0.35, z = 1},
	{x = 2, y = -0.35, z = 1},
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
			if self.exit_pos then p:set_pos(self.exit_pos) end
			self.object:remove()
		else
			mcl_badmoebel.set_player_pose(self.sitter, "sit", 4.8)
		end
	end,
})

local function sit_in_whirlpool(main_pos, param2, player)
	if not player or not player:is_player() then return end
	local center = vector.add(main_pos, rotate_offset({x = 1, y = 0.5, z = 1}, param2))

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
		if not belegt[i] then frei = i break end
	end
	if not frei then
		minetest.chat_send_player(player:get_player_name(), "Alle 5 Sitzplätze im Whirlpool sind belegt.")
		return
	end

	local sit_pos = vector.add(main_pos, rotate_offset(sitz_offsets[frei], param2))
	local exit_pos = vector.add(main_pos, rotate_offset({x = 1, y = 0.85, z = 1}, param2))
	local seat = minetest.add_entity(sit_pos, modname .. ":whirlpool_sitz_entity")
	if seat then
		seat:set_yaw(minetest.dir_to_yaw(minetest.facedir_to_dir(param2)) + math.pi)
		local ent = seat:get_luaentity()
		ent.sitter = player
		ent.slot = frei
		ent.exit_pos = exit_pos
		player:set_attach(seat, "", {x = 0, y = 4.8, z = 0}, {x = 0, y = 0, z = 0})
		mcl_badmoebel.set_player_pose(player, "sit", 4.8)
	end
end

-- 5. KOMPLETT-BAUSATZ: 1 BLOCK PLATZIEREN -> GANZER 3x3 WHIRLPOOL FERTIG!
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
		set_water_at(p, true)
		local meta = minetest.get_meta(p)
		meta:set_string("main_pos", minetest.pos_to_string(pos))
		meta:set_int("main_p2", p2)
	end

	local layout_oben = {
		{x = 0, z = 0, name = "whirlpool_glas_ecke", turn = 0},
		{x = 1, z = 0, name = "whirlpool_wand_tuer_zu", turn = 0},
		{x = 2, z = 0, name = "whirlpool_glas_ecke", turn = 3},
		{x = 0, z = 1, name = "whirlpool_wand_dusche_aus", turn = 1},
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

-- Master-Block im Inventar (setzt sofort den kompletten 3x3 Whirlpool)
minetest.register_node(modname .. ":whirlpool_komplett", {
	description = "3x3 Whirlpool-Duschkombi (Komplett, Weiss/Klarglas, 5 Sitze)",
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

-- Einheitlicher Abbau-Handler: Egal welcher der 17 Blöcke abgebaut wird, der gesamte Whirlpool verschwindet
local function destroy_whole_whirlpool(pos)
	set_water_at(pos, false)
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
					set_water_at(p, false)
					minetest.remove_node(p)
				end
			end
		end
	end
end

-- Klick- & Abbau-Logik für alle 9 unteren Beckenblöcke
for _, suffix in ipairs({"unten_ecke", "unten_seite", "unten_einstieg", "mitte_aus", "mitte_an"}) do
	minetest.override_item(modname .. ":whirlpool_" .. suffix, {
		on_rightclick = function(pos, node, clicker)
			local meta = minetest.get_meta(pos)
			local main_str = meta:get_string("main_pos")
			if main_str == "" then return end
			local main_pos = minetest.string_to_pos(main_str)
			local main_p2 = meta:get_int("main_p2")

			if clicker and clicker:get_player_control().sneak then
				sit_in_whirlpool(main_pos, main_p2, clicker)
				return
			end

			local mitte_pos = vector.add(main_pos, rotate_offset({x = 1, y = 0, z = 1}, main_p2))
			local mn = minetest.get_node(mitte_pos)
			local m_meta = minetest.get_meta(mitte_pos)
			local saved_main = m_meta:get_string("main_pos")
			local saved_p2 = m_meta:get_int("main_p2")

			if mn.name == modname .. ":whirlpool_mitte_aus" then
				minetest.swap_node(mitte_pos, {name = modname .. ":whirlpool_mitte_an", param2 = mn.param2})
			elseif mn.name == modname .. ":whirlpool_mitte_an" then
				minetest.swap_node(mitte_pos, {name = modname .. ":whirlpool_mitte_aus", param2 = mn.param2})
			end
			local new_meta = minetest.get_meta(mitte_pos)
			new_meta:set_string("main_pos", saved_main)
			new_meta:set_int("main_p2", saved_p2)

			-- Alle 9 Wasser-Overlays auffrischen
			for gx = 0, 2 do
				for gz = 0, 2 do
					local wp = vector.add(main_pos, rotate_offset({x = gx, y = 0, z = gz}, main_p2))
					set_water_at(wp, true)
				end
			end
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
				minpos = {x = pos.x - 1.25, y = pos.y - 0.30, z = pos.z - 1.25},
				maxpos = {x = pos.x + 1.25, y = pos.y + 0.15, z = pos.z + 1.25},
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

-- 7. LBM ZUM WIEDERHERSTELLEN DES WASSERS BEIM WELTLADEN
minetest.register_lbm({
	label = "Whirlpool Komplett Wasser wiederherstellen",
	name = modname .. ":restore_whirlpool_komplett_water",
	nodenames = {
		modname .. ":whirlpool_unten_ecke",
		modname .. ":whirlpool_unten_seite",
		modname .. ":whirlpool_unten_einstieg",
		modname .. ":whirlpool_mitte_aus",
		modname .. ":whirlpool_mitte_an",
	},
	run_at_every_load = true,
	action = function(pos)
		set_water_at(pos, true)
	end,
})
