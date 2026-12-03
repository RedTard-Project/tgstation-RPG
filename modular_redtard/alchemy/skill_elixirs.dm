// Elixirs of skills: the reagent of the class skill_elixir (medicines.dm; its data are generated) puts a status
// effect on the body while it is in the blood, and the status effect a modifier of the skills for alch_elixir_time. The sizes of
// the modifier are alch_elixir_skill_major, _main and _minor. Written from one template: change the template, not this file.

/datum/reagent/skill_elixir
	/// The status effect it puts on the body while it is in the blood.
	var/rogue_status

/datum/reagent/skill_elixir/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	if(rogue_status)
		affected_mob.apply_status_effect(rogue_status)

/datum/reagent/skill_elixir/on_mob_end_metabolize(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	if(rogue_status)
		affected_mob.remove_status_effect(rogue_status)

/datum/reagent/skill_elixir/on_mob_delete(mob/living/affected_mob)
	. = ..()
	if(rogue_status)
		affected_mob.remove_status_effect(rogue_status)

/// The skills an elixir raises, list(skill = size class); made fresh for each body, so the numbers are read when it is drunk.
/datum/attribute_modifier/rogue_skill_elixir
	variable = TRUE
	var/list/rogue_skills

/datum/attribute_modifier/rogue_skill_elixir/New()
	. = ..()
	attribute_list = list()
	for(var/skill_type in rogue_skills)
		switch(rogue_skills[skill_type])
			if("major")
				attribute_list[skill_type] = rogue_value("alch_elixir_skill_major")
			if("main")
				attribute_list[skill_type] = rogue_value("alch_elixir_skill_main")
			if("minor")
				attribute_list[skill_type] = rogue_value("alch_elixir_skill_minor")

/// The effect of an elixir: it lasts alch_elixir_time from the moment it is raised, and has no alert.
/datum/status_effect/rogue_potion/skill
	id = "rogue_potion_skill"
	alert_type = null
	var/datum/attribute_modifier/rogue_modifier

/datum/status_effect/rogue_potion/skill/rogue_linger()
	return rogue_value("alch_elixir_time")

/datum/status_effect/rogue_potion/skill/on_apply()
	. = ..()
	owner.attributes?.add_attribute_modifier(rogue_modifier)

/datum/status_effect/rogue_potion/skill/on_remove()
	owner.attributes?.remove_attribute_modifier(rogue_modifier)
	return ..()

/datum/attribute_modifier/rogue_skill_elixir/blade_arts
	id = "rogue_skill_elixir_blade_arts"
	rogue_skills = list(
		/datum/attribute/skill/combat/knives = "main",
		/datum/attribute/skill/combat/swords = "main",
	)

/datum/status_effect/rogue_potion/skill/blade_arts
	id = "rogue_potion_skill_blade_arts"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/blade_arts

/datum/reagent/skill_elixir/blade_arts
	rogue_status = /datum/status_effect/rogue_potion/skill/blade_arts

/datum/attribute_modifier/rogue_skill_elixir/heavy_arms
	id = "rogue_skill_elixir_heavy_arms"
	rogue_skills = list(
		/datum/attribute/skill/combat/polearms = "main",
		/datum/attribute/skill/combat/axes = "main",
		/datum/attribute/skill/combat/maces = "main",
		/datum/attribute/skill/combat/wrestling = "minor",
		/datum/attribute/skill/combat/unarmed = "minor",
	)

/datum/status_effect/rogue_potion/skill/heavy_arms
	id = "rogue_potion_skill_heavy_arms"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/heavy_arms

/datum/reagent/skill_elixir/heavy_arms
	rogue_status = /datum/status_effect/rogue_potion/skill/heavy_arms

/datum/attribute_modifier/rogue_skill_elixir/whip_hand
	id = "rogue_skill_elixir_whip_hand"
	rogue_skills = list(
		/datum/attribute/skill/combat/whipsflails = "major",
	)

/datum/status_effect/rogue_potion/skill/whip_hand
	id = "rogue_potion_skill_whip_hand"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/whip_hand

/datum/reagent/skill_elixir/whip_hand
	rogue_status = /datum/status_effect/rogue_potion/skill/whip_hand

/datum/attribute_modifier/rogue_skill_elixir/marksmans_eye
	id = "rogue_skill_elixir_marksmans_eye"
	rogue_skills = list(
		/datum/attribute/skill/combat/bows = "main",
		/datum/attribute/skill/combat/crossbows = "main",
		/datum/attribute/skill/combat/firearms = "main",
	)

/datum/status_effect/rogue_potion/skill/marksmans_eye
	id = "rogue_potion_skill_marksmans_eye"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/marksmans_eye

/datum/reagent/skill_elixir/marksmans_eye
	rogue_status = /datum/status_effect/rogue_potion/skill/marksmans_eye

/datum/attribute_modifier/rogue_skill_elixir/shield_bearer
	id = "rogue_skill_elixir_shield_bearer"
	rogue_skills = list(
		/datum/attribute/skill/combat/shields = "major",
	)

/datum/status_effect/rogue_potion/skill/shield_bearer
	id = "rogue_potion_skill_shield_bearer"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/shield_bearer

/datum/reagent/skill_elixir/shield_bearer
	rogue_status = /datum/status_effect/rogue_potion/skill/shield_bearer

/datum/attribute_modifier/rogue_skill_elixir/craftsmans_wit
	id = "rogue_skill_elixir_craftsmans_wit"
	rogue_skills = list(
		/datum/attribute/skill/craft/crafting = "main",
		/datum/attribute/skill/craft/engineering = "main",
	)

/datum/status_effect/rogue_potion/skill/craftsmans_wit
	id = "rogue_potion_skill_craftsmans_wit"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/craftsmans_wit

/datum/reagent/skill_elixir/craftsmans_wit
	rogue_status = /datum/status_effect/rogue_potion/skill/craftsmans_wit

/datum/attribute_modifier/rogue_skill_elixir/smelters_patience
	id = "rogue_skill_elixir_smelters_patience"
	rogue_skills = list(
		/datum/attribute/skill/craft/smelting = "major",
	)

/datum/status_effect/rogue_potion/skill/smelters_patience
	id = "rogue_potion_skill_smelters_patience"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/smelters_patience

/datum/reagent/skill_elixir/smelters_patience
	rogue_status = /datum/status_effect/rogue_potion/skill/smelters_patience

/datum/attribute_modifier/rogue_skill_elixir/builders_draught
	id = "rogue_skill_elixir_builders_draught"
	rogue_skills = list(
		/datum/attribute/skill/craft/carpentry = "main",
		/datum/attribute/skill/craft/masonry = "main",
	)

/datum/status_effect/rogue_potion/skill/builders_draught
	id = "rogue_potion_skill_builders_draught"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/builders_draught

/datum/reagent/skill_elixir/builders_draught
	rogue_status = /datum/status_effect/rogue_potion/skill/builders_draught

/datum/attribute_modifier/rogue_skill_elixir/trappers_sense
	id = "rogue_skill_elixir_trappers_sense"
	rogue_skills = list(
		/datum/attribute/skill/misc/hunting = "major",
	)

/datum/status_effect/rogue_potion/skill/trappers_sense
	id = "rogue_potion_skill_trappers_sense"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/trappers_sense

/datum/reagent/skill_elixir/trappers_sense
	rogue_status = /datum/status_effect/rogue_potion/skill/trappers_sense

/datum/attribute_modifier/rogue_skill_elixir/alchemists_clarity
	id = "rogue_skill_elixir_alchemists_clarity"
	rogue_skills = list(
		/datum/attribute/skill/craft/alchemy = "main",
	)

/datum/status_effect/rogue_potion/skill/alchemists_clarity
	id = "rogue_potion_skill_alchemists_clarity"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/alchemists_clarity

/datum/reagent/skill_elixir/alchemists_clarity
	rogue_status = /datum/status_effect/rogue_potion/skill/alchemists_clarity

/datum/attribute_modifier/rogue_skill_elixir/smiths_blood
	id = "rogue_skill_elixir_smiths_blood"
	rogue_skills = list(
		/datum/attribute/skill/craft/blacksmithing = "main",
		/datum/attribute/skill/craft/weaponsmithing = "minor",
		/datum/attribute/skill/craft/armorsmithing = "minor",
	)

/datum/status_effect/rogue_potion/skill/smiths_blood
	id = "rogue_potion_skill_smiths_blood"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/smiths_blood

/datum/reagent/skill_elixir/smiths_blood
	rogue_status = /datum/status_effect/rogue_potion/skill/smiths_blood

/datum/attribute_modifier/rogue_skill_elixir/skinners_elixir
	id = "rogue_skill_elixir_skinners_elixir"
	rogue_skills = list(
		/datum/attribute/skill/craft/tanning = "main",
	)

/datum/status_effect/rogue_potion/skill/skinners_elixir
	id = "rogue_potion_skill_skinners_elixir"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/skinners_elixir

/datum/reagent/skill_elixir/skinners_elixir
	rogue_status = /datum/status_effect/rogue_potion/skill/skinners_elixir

/datum/attribute_modifier/rogue_skill_elixir/locksmiths_oil
	id = "rogue_skill_elixir_locksmiths_oil"
	rogue_skills = list(
		/datum/attribute/skill/misc/lockpicking = "major",
	)

/datum/status_effect/rogue_potion/skill/locksmiths_oil
	id = "rogue_potion_skill_locksmiths_oil"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/locksmiths_oil

/datum/reagent/skill_elixir/locksmiths_oil
	rogue_status = /datum/status_effect/rogue_potion/skill/locksmiths_oil

/datum/attribute_modifier/rogue_skill_elixir/cooks_brine
	id = "rogue_skill_elixir_cooks_brine"
	rogue_skills = list(
		/datum/attribute/skill/craft/cooking = "main",
	)

/datum/status_effect/rogue_potion/skill/cooks_brine
	id = "rogue_potion_skill_cooks_brine"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/cooks_brine

/datum/reagent/skill_elixir/cooks_brine
	rogue_status = /datum/status_effect/rogue_potion/skill/cooks_brine

/datum/attribute_modifier/rogue_skill_elixir/prep_hands_tonic
	id = "rogue_skill_elixir_prep_hands_tonic"
	rogue_skills = list(
		/datum/attribute/skill/craft/cooking = "minor",
	)

/datum/status_effect/rogue_potion/skill/prep_hands_tonic
	id = "rogue_potion_skill_prep_hands_tonic"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/prep_hands_tonic

/datum/reagent/skill_elixir/prep_hands_tonic
	rogue_status = /datum/status_effect/rogue_potion/skill/prep_hands_tonic

/datum/attribute_modifier/rogue_skill_elixir/brewers_wort
	id = "rogue_skill_elixir_brewers_wort"
	rogue_skills = list(
		/datum/attribute/skill/craft/cooking = "minor",
	)

/datum/status_effect/rogue_potion/skill/brewers_wort
	id = "rogue_potion_skill_brewers_wort"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/brewers_wort

/datum/reagent/skill_elixir/brewers_wort
	rogue_status = /datum/status_effect/rogue_potion/skill/brewers_wort

/datum/attribute_modifier/rogue_skill_elixir/seamstress_thimble_drop
	id = "rogue_skill_elixir_seamstress_thimble_drop"
	rogue_skills = list(
		/datum/attribute/skill/craft/sewing = "main",
	)

/datum/status_effect/rogue_potion/skill/seamstress_thimble_drop
	id = "rogue_potion_skill_seamstress_thimble_drop"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/seamstress_thimble_drop

/datum/reagent/skill_elixir/seamstress_thimble_drop
	rogue_status = /datum/status_effect/rogue_potion/skill/seamstress_thimble_drop

/datum/attribute_modifier/rogue_skill_elixir/miners_heart
	id = "rogue_skill_elixir_miners_heart"
	rogue_skills = list(
		/datum/attribute/skill/labor/mining = "main",
		/datum/attribute/skill/labor/lumberjacking = "main",
		/datum/attribute/skill/labor/butchering = "minor",
	)

/datum/status_effect/rogue_potion/skill/miners_heart
	id = "rogue_potion_skill_miners_heart"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/miners_heart

/datum/reagent/skill_elixir/miners_heart
	rogue_status = /datum/status_effect/rogue_potion/skill/miners_heart

/datum/attribute_modifier/rogue_skill_elixir/farmers_almanac
	id = "rogue_skill_elixir_farmers_almanac"
	rogue_skills = list(
		/datum/attribute/skill/labor/farming = "main",
	)

/datum/status_effect/rogue_potion/skill/farmers_almanac
	id = "rogue_potion_skill_farmers_almanac"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/farmers_almanac

/datum/reagent/skill_elixir/farmers_almanac
	rogue_status = /datum/status_effect/rogue_potion/skill/farmers_almanac

/datum/attribute_modifier/rogue_skill_elixir/beastwhisper
	id = "rogue_skill_elixir_beastwhisper"
	rogue_skills = list(
		/datum/attribute/skill/labor/fishing = "main",
	)

/datum/status_effect/rogue_potion/skill/beastwhisper
	id = "rogue_potion_skill_beastwhisper"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/beastwhisper

/datum/reagent/skill_elixir/beastwhisper
	rogue_status = /datum/status_effect/rogue_potion/skill/beastwhisper

/datum/attribute_modifier/rogue_skill_elixir/miracle_water
	id = "rogue_skill_elixir_miracle_water"
	rogue_skills = list(
		/datum/attribute/skill/magic/holy = "major",
	)

/datum/status_effect/rogue_potion/skill/miracle_water
	id = "rogue_potion_skill_miracle_water"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/miracle_water

/datum/reagent/skill_elixir/miracle_water
	rogue_status = /datum/status_effect/rogue_potion/skill/miracle_water

/datum/attribute_modifier/rogue_skill_elixir/vital_ichor
	id = "rogue_skill_elixir_vital_ichor"
	rogue_skills = list(
		/datum/attribute/skill/magic/blood = "major",
	)

/datum/status_effect/rogue_potion/skill/vital_ichor
	id = "rogue_potion_skill_vital_ichor"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/vital_ichor

/datum/reagent/skill_elixir/vital_ichor
	rogue_status = /datum/status_effect/rogue_potion/skill/vital_ichor

/datum/attribute_modifier/rogue_skill_elixir/arcane_solvent
	id = "rogue_skill_elixir_arcane_solvent"
	rogue_skills = list(
		/datum/attribute/skill/magic/arcane = "major",
	)

/datum/status_effect/rogue_potion/skill/arcane_solvent
	id = "rogue_potion_skill_arcane_solvent"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/arcane_solvent

/datum/reagent/skill_elixir/arcane_solvent
	rogue_status = /datum/status_effect/rogue_potion/skill/arcane_solvent

/datum/attribute_modifier/rogue_skill_elixir/wild_draught
	id = "rogue_skill_elixir_wild_draught"
	rogue_skills = list(
		/datum/attribute/skill/magic/druidic = "major",
	)

/datum/status_effect/rogue_potion/skill/wild_draught
	id = "rogue_potion_skill_wild_draught"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/wild_draught

/datum/reagent/skill_elixir/wild_draught
	rogue_status = /datum/status_effect/rogue_potion/skill/wild_draught

/datum/attribute_modifier/rogue_skill_elixir/athletes_brine
	id = "rogue_skill_elixir_athletes_brine"
	rogue_skills = list(
		/datum/attribute/skill/misc/athletics = "main",
		/datum/attribute/skill/misc/swimming = "main",
		/datum/attribute/skill/misc/climbing = "main",
		/datum/attribute/skill/misc/riding = "minor",
	)

/datum/status_effect/rogue_potion/skill/athletes_brine
	id = "rogue_potion_skill_athletes_brine"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/athletes_brine

/datum/reagent/skill_elixir/athletes_brine
	rogue_status = /datum/status_effect/rogue_potion/skill/athletes_brine

/datum/attribute_modifier/rogue_skill_elixir/shadow_tonic
	id = "rogue_skill_elixir_shadow_tonic"
	rogue_skills = list(
		/datum/attribute/skill/misc/sneaking = "main",
		/datum/attribute/skill/misc/stealing = "main",
		/datum/attribute/skill/misc/lockpicking = "main",
	)

/datum/status_effect/rogue_potion/skill/shadow_tonic
	id = "rogue_potion_skill_shadow_tonic"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/shadow_tonic

/datum/reagent/skill_elixir/shadow_tonic
	rogue_status = /datum/status_effect/rogue_potion/skill/shadow_tonic

/datum/attribute_modifier/rogue_skill_elixir/scholars_ink
	id = "rogue_skill_elixir_scholars_ink"
	rogue_skills = list(
		/datum/attribute/skill/misc/reading = "main",
		/datum/attribute/skill/misc/music = "minor",
		/datum/attribute/skill/misc/medicine = "main",
	)

/datum/status_effect/rogue_potion/skill/scholars_ink
	id = "rogue_potion_skill_scholars_ink"
	rogue_modifier = /datum/attribute_modifier/rogue_skill_elixir/scholars_ink

/datum/reagent/skill_elixir/scholars_ink
	rogue_status = /datum/status_effect/rogue_potion/skill/scholars_ink
