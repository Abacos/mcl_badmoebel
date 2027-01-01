local modname = mcl_badmoebel.modname

-- 1. WASSER-OVERLAY (1x1 animiertes Flusswasser für Becken-Mitte und Treppen)
mcl_badmoebel.register_water_overlay(
	modname .. ":mesh_wasser_whirlpool",
	"mcl_badmoebel_flusswasser.png",
	{-0.50, -0.02, -0.50, 0.50, 0.02, 0.50}
)

local function set_water_at(pos, show)
	local wpos = {x = pos.x, y = pos.y + 0.56, z = pos.z}
	mcl_badmoebel.remove_overlays_near(wpos, 0.45, "mesh_wasser_whirlpool")
	if show then
		minetest.add_entity(wpos, modname .. ":mesh_wasser_whirlpool")
	end
end

-- Helper: Schaltet alle benachbarten Whirlpool-Mittelplatten im 3x3-Umkreis um
local function toggle_whirlpool_bubbles(pos)
	local found_an = false
	for dx = -2, 2 do
		for dz = -2, 2 do
			local p = {x = pos.x + dx, y = pos.y, z = pos.z + dz}
			local n = minetest.get_node(p)
			if n.name == modname .. ":whirlpool_mitte_an" then
				found_an = true
			end
		end
	end
	local target = found_an and (modname .. ":whirlpool_mitte_aus") or (modname .. ":whirlpool_mitte_an")
	for dx = -2, 2 do
		for dz = -2, 2 do
			local p = {x = pos.x + dx, y = pos.y, z = pos.z + dz}
			local n = minetest.get_node(p)
			if n.name == modname .. ":whirlpool_mitte_aus" or n.name == modname .. ":whirlpool_mitte_an" then
				minetest.swap_node(p, {name = target, param2 = n.param2})
				set_water_at(p, true)
			end
		end
	end
end

-- 2. MEHRSPIELER-SITZ-ENTITY (auf jeder Mittelplatte nutzbar)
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
			p:set_pos({x = self.exit_pos.x, y = self.exit_pos.y + 0.75, z = self.exit_pos.z})
			self.object:remove()
		else
			mcl_badmoebel.set_player_pose(self.sitter, "sit", 4.8)
		end
	end,
})

local function sit_in_whirlpool(pos, param2, player)
	if not player or not player:is_player() then return end
	for _, obj in ipairs(minetest.get_objects_inside_radius(pos, 0.8)) do
		local ent = obj:get_luaentity()
		if ent and ent.name == modname .. ":whirlpool_sitz_entity" then
			if ent.sitter == player then
				ent.sitter = nil
				player:set_detach()
				mcl_badmoebel.set_player_pose(player, "stand", 0)
				obj:remove()
			end
			return
		end
	end
	local seat = minetest.add_entity({x = pos.x, y = pos.y - 0.35, z = pos.z}, modname .. ":whirlpool_sitz_entity")
	if seat then
		local dir = minetest.facedir_to_dir(param2)
		seat:set_yaw(minetest.dir_to_yaw(dir) + math.pi)
		local ent = seat:get_luaentity()
		ent.sitter = player
		ent.exit_pos = pos
		player:set_attach(seat, "", {x = 0, y = 4.8, z = 0}, {x = 0, y = 0, z = 0})
		mcl_badmoebel.set_player_pose(player, "sit", 4.8)
	end
end

-- 3. BAUSTEIN A: WEISSE WHIRLPOOL-TREPPE / BECKENRAND (unten ringsum)
minetest.register_node(modname .. ":whirlpool_treppe", {
	description = "Whirlpool Beckenrand / Treppe (Weiss, Klick = Blubber)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	tiles = {"mcl_badmoebel_keramik.png"},
	node_box = {
		type = "fixed",
		fixed = {
			-- Wannenboden
			{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			-- Innere Sitzstufe (Wasserbereich)
			{-0.50, -0.35, 0.00, 0.50, 0.05, 0.50},
			-- Äußerer hoher Wannenrand / Stufe (-Z = außen)
			{-0.50, -0.35, -0.50, 0.50, 0.50, 0.00},
		}
	},
	groups = {pickaxey = 1, hand = 1},
	after_place_node = function(pos)
		set_water_at(pos, true)
	end,
	on_destruct = function(pos)
		set_water_at(pos, false)
	end,
	on_rightclick = function(pos, node, clicker)
		if clicker and clicker:get_player_control().sneak then
			sit_in_whirlpool(pos, node.param2, clicker)
		else
			toggle_whirlpool_bubbles(pos)
		end
	end,
})

-- 4. BAUSTEIN B: WEISSE MITTELFLIESE MIT FLUSSWASSER & BLUBBER
for _, state in ipairs({"aus", "an"}) do
	local groups = {pickaxey = 1, hand = 1}
	if state == "an" then
		groups.not_in_creative_inventory = 1
	end

	minetest.register_node(modname .. ":whirlpool_mitte_" .. state, {
		description = "Whirlpool Mittelfliese (Weiss, Klick = Blubber, Shift+Klick = Sitzen)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		tiles = {"mcl_badmoebel_keramik.png"},
		drop = modname .. ":whirlpool_mitte_aus",
		node_box = {
			type = "fixed",
			fixed = {
				-- Weiße Bodenfliese
				{-0.50, -0.50, -0.50, 0.50, -0.35, 0.50},
			}
		},
		groups = groups,
		after_place_node = function(pos)
			set_water_at(pos, true)
		end,
		on_destruct = function(pos)
			set_water_at(pos, false)
		end,
		on_rightclick = function(pos, node, clicker)
			if clicker and clicker:get_player_control().sneak then
				sit_in_whirlpool(pos, node.param2, clicker)
			else
				toggle_whirlpool_bubbles(pos)
			end
		end,
	})
end

-- 5. BAUSTEIN C: GLÄSERNES ECKELEMENT (für die 4 Ecken oben auf den Treppen)
minetest.register_node(modname .. ":whirlpool_glas_ecke", {
	description = "Whirlpool Glas-Eckelement (90 Grad)",
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "facedir",
	use_texture_alpha = "blend",
	sunlight_propagates = true,
	tiles = {
		"mcl_badmoebel_klarglas.png",
		"mcl_badmoebel_klarglas.png",
		"mcl_badmoebel_klarglas.png",
		"mcl_badmoebel_klarglas.png",
		"mcl_badmoebel_klarglas.png",
		"mcl_badmoebel_klarglas.png",
	},
	node_box = {
		type = "fixed",
		fixed = {
			-- Vorderer Schenkel (-Z)
			{-0.50, -0.50, -0.50, 0.50, 1.50, -0.42},
			-- Linker Schenkel (-X)
			{-0.50, -0.50, -0.50, -0.42, 1.50, 0.50},
		}
	},
	groups = {pickaxey = 1, hand = 1},
})

-- 6. BAUSTEIN D: VORWAND-DUSCHWAND MIT REGENDUSCHE (3x auf den Treppen)
for _, state in ipairs({"aus", "an"}) do
	local groups = {pickaxey = 1, hand = 1}
	if state == "an" then
		groups.not_in_creative_inventory = 1
	end

	minetest.register_node(modname .. ":whirlpool_wand_dusche_" .. state, {
		description = "Whirlpool Vorwand-Duschwand (Klick = Dusche an/aus)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		drop = modname .. ":whirlpool_wand_dusche_aus",
		tiles = {
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
		},
		node_box = {
			type = "fixed",
			fixed = {
				-- Rückwärtige Klarglas-Wand (+Z = außen)
				{-0.50, -0.50, 0.42, 0.50, 1.50, 0.50},
				-- Duscharmatur auf Augenhöhe
				{-0.15, 0.45, 0.32, 0.15, 0.70, 0.42},
				{-0.03, 0.70, 0.37, 0.03, 1.45, 0.42},
				-- Ausleger & Regenduschkopf nach innen (-Z)
				{-0.03, 1.40, -0.25, 0.03, 1.46, 0.42},
				{-0.22, 1.35, -0.45, 0.22, 1.41, -0.05},
			}
		},
		groups = groups,
		on_rightclick = function(pos, node)
			local next_state = (state == "aus") and "an" or "aus"
			node.name = modname .. ":whirlpool_wand_dusche_" .. next_state
			minetest.swap_node(pos, node)
		end,
	})
end

-- 7. BAUSTEIN E: VORWAND-GLASTÜR (1x über Kreuz, ohne oberen Türsturz)
for _, state in ipairs({"zu", "auf"}) do
	local groups = {pickaxey = 1, hand = 1}
	if state == "auf" then
		groups.not_in_creative_inventory = 1
	end

	local door_box = (state == "zu")
		and {-0.50, -0.50, -0.50, 0.50, 1.45, -0.42}
		or {-0.50, -0.50, -0.42, -0.42, 1.45, 0.48}

	minetest.register_node(modname .. ":whirlpool_wand_tuer_" .. state, {
		description = "Whirlpool Glastür (Klick = Auf/Zu)",
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		drop = modname .. ":whirlpool_wand_tuer_zu",
		tiles = {
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
			"mcl_badmoebel_klarglas.png",
		},
		node_box = {
			type = "fixed",
			fixed = {door_box},
		},
		groups = groups,
		on_rightclick = function(pos, node)
			local next_state = (state == "zu") and "auf" or "zu"
			node.name = modname .. ":whirlpool_wand_tuer_" .. next_state
			minetest.swap_node(pos, node)
		end,
	})
end

-- 8. PARTIKEL-ABM FÜR BLUBBERN UND DUSCHWASSER
minetest.register_abm({
	label = "Whirlpool Modular Effekte",
	nodenames = {
		modname .. ":whirlpool_mitte_an",
		modname .. ":whirlpool_wand_dusche_an",
	},
	interval = 0.4,
	chance = 1,
	action = function(pos, node)
		if node.name == modname .. ":whirlpool_mitte_an" then
			minetest.add_particlespawner({
				amount = 14,
				time = 0.4,
				minpos = {x = pos.x - 0.42, y = pos.y - 0.30, z = pos.z - 0.42},
				maxpos = {x = pos.x + 0.42, y = pos.y + 0.10, z = pos.z + 0.42},
				minvel = {x = -0.08, y = 0.8, z = -0.08},
				maxvel = {x = 0.08, y = 1.4, z = 0.08},
				minexptime = 0.4,
				maxexptime = 0.7,
				minsize = 1.2,
				maxsize = 2.2,
				texture = "mcl_badmoebel_blase.png",
			})
		elseif node.name == modname .. ":whirlpool_wand_dusche_an" then
			local dir = minetest.facedir_to_dir(node.param2)
			local dx = pos.x - dir.x * 0.25
			local dz = pos.z - dir.z * 0.25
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

-- 9. LBM ZUM WIEDERHERSTELLEN DES WASSERS BEIM WELTLADEN
minetest.register_lbm({
	label = "Whirlpool Modular Wasser wiederherstellen",
	name = modname .. ":restore_whirlpool_modular_water",
	nodenames = {
		modname .. ":whirlpool_treppe",
		modname .. ":whirlpool_mitte_aus",
		modname .. ":whirlpool_mitte_an",
	},
	run_at_every_load = true,
	action = function(pos)
		set_water_at(pos, true)
	end,
})
