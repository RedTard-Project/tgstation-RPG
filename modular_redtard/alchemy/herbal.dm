// Vibelin's herbal reagents (crafting/alchemy/herbal_recipes.dm) and teas (cooking/Teas_and_Brews.dm): what the pot of
// alchemy/herbal_pot.dm makes. Their names, descriptions, colours, tastes and scents are the generator's
// (tools/port_vibelin_alchemy.py, alchemy/vibelin/herbal_reagents.dm); this file is their behaviour, on the engine of
// alchemy/potions.dm: the channels (what a reagent adds to the body each tick), the chemical effects it keeps in the body, what
// it does to a limb under a bandage, and the oddity of its own (rogue_extra()). Vibelin counts a reagent once a Life tick of two
// seconds: a number is per tick, and a second does its share (ROGUE_REAGENT_TICK).
//
// The numbers: the channels, effects and extras are alch_herb_<key>_* (not the engine's alch_rg_<key>_*: the bases below read
// their own, rogue_herb_profile()); the classes of metabolism and overdose are the engine's alch_rg_rate_herb_* and
// alch_rg_overdose_herb_* (rogue_set_rates()). Vibelin's sign lives in the code (rogue_minus_*), the numbers are sizes.
//
// Left out, as the module has none of it: Vibelin's chemical effects of blockage and breathlessness (swamp miasma, the tar tea),
// the miasma's rot pollution, the curses of Zizo and Matthios (erratique is inert in Vibelin too: its procs are on a path no
// reagent has), the moonwater elixir's rune trait, the purification draught's shortening of Vibelin's debuffs (and Vibelin
// makes the draught in no pot: a second block of its recipe makes the transis potion). Vibelin's herbal rosa water is the
// module's rosa water (alchemy/potions.dm). The teas are TG's tea's subtypes, as Vibelin's are: TG's tea does its own on top.

/// A number of the herbal reagents (alch_herb_<name>), read once for each revision of the mechanics numbers.
/proc/rogue_herb(name)
	var/static/revision = -1
	var/static/list/numbers = list()
	var/now = rogue_mechanics_revision()
	if(revision != now)
		revision = now
		numbers.Cut()
	. = numbers[name]
	if(isnull(.))
		. = rogue_value("alch_herb_[name]")
		numbers[name] = .

/// The engine's rogue_profile() on the herbal numbers: the channels of the reagent with their numbers, once for each type and
/// revision.
/proc/rogue_herb_profile(datum/reagent/reagent, resist = FALSE)
	var/static/revision = -1
	var/static/list/profiles = list()
	var/static/list/resist_profiles = list()
	var/now = rogue_mechanics_revision()
	if(revision != now)
		revision = now
		profiles.Cut()
		resist_profiles.Cut()
	var/list/cache = resist ? resist_profiles : profiles
	var/list/profile = cache[reagent.type]
	if(!isnull(profile))
		return profile
	profile = list()
	var/list/channels = rogue_rg_channels()
	for(var/channel in channels)
		var/bit = channels[channel]
		if(!(reagent.rogue_channels & bit))
			continue
		var/suffix = (resist && (reagent.rogue_resist_channels & bit)) ? "_resist" : ""
		var/number = rogue_value("alch_herb_[reagent.rogue_key]_[channel][suffix]")
		profile[channel] = (reagent.rogue_minus_channels & bit) ? -abs(number) : number
	cache[reagent.type] = profile
	return profile

/// The engine's rogue_apply_effects() on the herbal numbers (<key>_ce_<effect>), and the mood of the reagent while it lasts.
/proc/rogue_herb_apply_effects(datum/reagent/reagent, mob/living/affected_mob, apply = TRUE)
	if(apply && reagent.rogue_herb_mood)
		affected_mob.add_mood_event("[reagent.rogue_herb_mood]", reagent.rogue_herb_mood)
	if(!reagent.rogue_effects)
		return
	var/list/effects = rogue_rg_effects()
	for(var/effect in effects)
		if(!(reagent.rogue_effects & effects[effect]))
			continue
		if(apply)
			var/power = rogue_herb("[reagent.rogue_key]_ce_[effect]")
			affected_mob.rogue_add_chem_effect(effect, (reagent.rogue_minus_effects & effects[effect]) ? -abs(power) : power, "[reagent.type]")
		else
			affected_mob.rogue_remove_chem_effect(effect, "[reagent.type]")

/datum/reagent
	/// The mood a herbal reagent gives when it comes into the blood (Vibelin add_stress()).
	var/datum/mood_event/rogue_herbal/rogue_herb_mood
	/// The buff a herbal reagent raises once alch_herb_status_volume of it is in the blood (Vibelin's weak potions).
	var/datum/status_effect/rogue_herb_status
	/// The class of a herbal drink's quenching (alch_herb_hydration_<class>; Vibelin hydration_factor).
	var/rogue_herb_hydration

/// Vibelin's "if the buff is not up and over two units are in the blood, raise it".
/datum/reagent/proc/rogue_herb_raise_status(mob/living/carbon/affected_mob)
	if(rogue_herb_status && volume > rogue_herb("status_volume") && !affected_mob.has_status_effect(rogue_herb_status))
		affected_mob.apply_status_effect(rogue_herb_status)

/// Vibelin's "no overhealing" of a tea: over alch_herb_tea_shed_volume units a tick sheds alch_herb_tea_shed.
/datum/reagent/proc/rogue_herb_shed(seconds_per_tick)
	if(holder && volume >= rogue_herb("tea_shed_volume"))
		holder.remove_reagent(type, rogue_herb("tea_shed") * seconds_per_tick / ROGUE_REAGENT_TICK)
		return TRUE
	return FALSE

// ---------------------------------------------------------------------------------------------------------------------------
// The bases (Vibelin's herbal medicine, herbal buff, herbal poison, herbal consumable): the engine's hooks on their numbers.

/datum/reagent/medicine/herbal
	abstract_type = /datum/reagent/medicine/herbal
	rogue_rate = "herb_medicine"
	rogue_overdose = "herb_medicine"
	rogue_gate = ROGUE_GATE_POTION
	rogue_minus_channels = ROGUE_RG_HEALS

/datum/reagent/medicine/herbal/New()
	. = ..()
	rogue_set_rates()

/datum/reagent/medicine/herbal/rogue_profile(resist = FALSE)
	return rogue_herb_profile(src, resist)

/datum/reagent/medicine/herbal/rogue_apply_effects(mob/living/affected_mob, apply = TRUE)
	rogue_herb_apply_effects(src, affected_mob, apply)

/datum/reagent/medicine/herbal/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	. |= rogue_tick(affected_mob, seconds_per_tick)
	rogue_herb_raise_status(affected_mob)

/datum/reagent/medicine/herbal/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	rogue_apply_effects(affected_mob)

/datum/reagent/medicine/herbal/on_mob_end_metabolize(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	rogue_apply_effects(affected_mob, FALSE)

/datum/reagent/medicine/herbal/on_mob_delete(mob/living/affected_mob)
	. = ..()
	rogue_apply_effects(affected_mob, FALSE)

/datum/reagent/buff/herbal
	abstract_type = /datum/reagent/buff/herbal
	rogue_rate = "herb_buff"
	rogue_overdose = "herb_buff"
	rogue_gate = ROGUE_GATE_POTION
	rogue_minus_channels = ROGUE_RG_HEALS

/datum/reagent/buff/herbal/rogue_profile(resist = FALSE)
	return rogue_herb_profile(src, resist)

/datum/reagent/buff/herbal/rogue_apply_effects(mob/living/affected_mob, apply = TRUE)
	rogue_herb_apply_effects(src, affected_mob, apply)

/datum/reagent/buff/herbal/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	. |= rogue_tick(affected_mob, seconds_per_tick)
	rogue_herb_raise_status(affected_mob)

/datum/reagent/buff/herbal/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	rogue_apply_effects(affected_mob)

/datum/reagent/buff/herbal/on_mob_end_metabolize(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	rogue_apply_effects(affected_mob, FALSE)

/datum/reagent/buff/herbal/on_mob_delete(mob/living/affected_mob)
	. = ..()
	rogue_apply_effects(affected_mob, FALSE)

// The module's /datum/reagent/poison already runs the engine (alchemy/poisons.dm); the herbal poisons read their own numbers.
/datum/reagent/poison/herbal
	abstract_type = /datum/reagent/poison/herbal
	rogue_rate = "herb_poison"
	rogue_overdose = "herb_poison"
	rogue_gate = ROGUE_GATE_POTION

/datum/reagent/poison/herbal/rogue_profile(resist = FALSE)
	return rogue_herb_profile(src, resist)

/datum/reagent/poison/herbal/rogue_apply_effects(mob/living/affected_mob, apply = TRUE)
	rogue_herb_apply_effects(src, affected_mob, apply)

/datum/reagent/poison/herbal/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	rogue_herb_raise_status(affected_mob)

/datum/reagent/consumable/herbal
	abstract_type = /datum/reagent/consumable/herbal

/datum/reagent/consumable/herbal/New()
	. = ..()
	rogue_set_rates()

/datum/reagent/consumable/herbal/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	rogue_herb_apply_effects(src, affected_mob)

// TG's tea is the parent of Vibelin's: the hooks run only for a tea with a key (Vibelin's), TG's own teas stay as they are.
/datum/reagent/consumable/tea/New()
	. = ..()
	if(!rogue_key)
		return
	rogue_set_rates()
	if(rogue_herb_hydration)
		rogue_hydration = rogue_value("alch_herb_hydration_[rogue_herb_hydration]")

/datum/reagent/consumable/tea/rogue_profile(resist = FALSE)
	return rogue_key ? rogue_herb_profile(src, resist) : ..()

/datum/reagent/consumable/tea/rogue_apply_effects(mob/living/affected_mob, apply = TRUE)
	if(rogue_key)
		rogue_herb_apply_effects(src, affected_mob, apply)

/datum/reagent/consumable/tea/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(rogue_key)
		. |= rogue_tick(affected_mob, seconds_per_tick)

/datum/reagent/consumable/tea/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	rogue_apply_effects(affected_mob)

/datum/reagent/consumable/tea/on_mob_end_metabolize(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	rogue_apply_effects(affected_mob, FALSE)

/datum/reagent/consumable/tea/on_mob_delete(mob/living/affected_mob)
	. = ..()
	rogue_apply_effects(affected_mob, FALSE)

// ---------------------------------------------------------------------------------------------------------------------------
// The herbal medicines.

/// Bruises and burns; now and then it closes a wound.
/datum/reagent/medicine/herbal/symphitum_tea
	rogue_key = "symphitum"
	rogue_channels = ROGUE_RG_BRUTE|ROGUE_RG_BURN

/datum/reagent/medicine/herbal/symphitum_tea/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(volume >= rogue_rg("gate_potion") && rogue_roll(rogue_herb("symphitum_wound_chance"), seconds_per_tick))
		affected_mob.rogue_heal_wounds(rogue_herb("symphitum_wound"))
	return NONE

/// Toxins and a little of bruises; it fights infection.
/datum/reagent/medicine/herbal/taraxacum_extract
	rogue_key = "taraxacum"
	rogue_channels = ROGUE_RG_TOX|ROGUE_RG_BRUTE
	rogue_effects = ROGUE_CEF_ANTIBIOTIC

/// Blood comes back and the step quickens; it restores stamina.
/datum/reagent/medicine/herbal/urtica_brew
	rogue_key = "urtica"
	rogue_channels = ROGUE_RG_STAMINA
	rogue_ungated = ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_BLOODRESTORE|ROGUE_CEF_STIMULANT

/// A salve: under a bandage it cleans and salves the wounds, mends them (fire ones more) and disinfects the limb.
/datum/reagent/medicine/herbal/calendula_salve
	rogue_key = "calendula"
	rogue_absorbs = ROGUE_ABS_INJURY_HEAL|ROGUE_ABS_INJURY_GERMS|ROGUE_ABS_SALVE|ROGUE_ABS_LIMB_GERMS|ROGUE_ABS_DISINFECT

/datum/reagent/medicine/herbal/calendula_salve/rogue_bodypart_absorb(mob/living/carbon/affected_mob, obj/item/bodypart/limb, amount)
	. = ..()
	var/fire_heal = rogue_herb("calendula_absorb_fire_heal")
	for(var/datum/rogue_injury/injury as anything in limb.rogue_injuries?.Copy())
		if(injury.can_heal() && injury.is_fire())
			injury.heal_damage(fire_heal)

/// Mana and stamina; the breath is easier.
/datum/reagent/medicine/herbal/hypericum_tonic
	rogue_key = "hypericum"
	rogue_channels = ROGUE_RG_MANA|ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_OXYGENATED

/// Settles the stomach and gives a little mana; energetic and steady.
/datum/reagent/medicine/herbal/mentha_tea
	rogue_key = "mentha"
	rogue_channels = ROGUE_RG_NAUSEA|ROGUE_RG_MANA
	rogue_minus_channels = ROGUE_RG_HEALS|ROGUE_RG_NAUSEA
	rogue_effects = ROGUE_CEF_ENERGETIC|ROGUE_CEF_STABLE

/// Eyes and stamina, easier breath; over two units it sharpens the eye a little.
/datum/reagent/medicine/herbal/euphrasia_eye_wash
	rogue_key = "euphrasia"
	rogue_channels = ROGUE_RG_EYES|ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_OXYGENATED
	rogue_herb_status = /datum/status_effect/rogue_potion/herbal/perception

/// Calm and sleep: it deepens a drowsiness that is there, and tires; too much knocks one out.
/datum/reagent/medicine/herbal/valeriana_draught
	rogue_key = "valeriana"
	rogue_rate = "herb_half"
	rogue_overdose = "herb_high"
	rogue_channels = ROGUE_RG_STAMINA
	rogue_ungated = ROGUE_RG_STAMINA
	rogue_minus_channels = ROGUE_RG_HEALS & ~ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_STABLE
	rogue_herb_mood = /datum/mood_event/rogue_herbal/calm

/datum/reagent/medicine/herbal/valeriana_draught/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	var/datum/status_effect/drowsiness = affected_mob.has_status_effect(/datum/status_effect/drowsiness)
	if(drowsiness && drowsiness.duration - world.time < rogue_herb("valeriana_sleep_power"))
		affected_mob.adjust_drowsiness_up_to(rogue_herb("valeriana_drowsy") * seconds_per_tick / ROGUE_REAGENT_TICK, rogue_herb("valeriana_drowsy_max"))
	return NONE

/datum/reagent/medicine/herbal/valeriana_draught/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	affected_mob.Unconscious(rogue_herb("valeriana_overdose_sleep"))

/// A poultice: under a bandage it heals the limb's bruises and burns and dulls its pain; in excess it poisons.
/datum/reagent/medicine/herbal/paris_poultice
	rogue_key = "paris"
	rogue_rate = "herb_trickle"
	rogue_absorbs = ROGUE_ABS_BRUTE|ROGUE_ABS_BURN

/datum/reagent/medicine/herbal/paris_poultice/rogue_bodypart_absorb(mob/living/carbon/affected_mob, obj/item/bodypart/limb, amount)
	. = ..()
	limb.rogue_add_pain(-amount * rogue_herb("paris_absorb_pain"))

/datum/reagent/medicine/herbal/paris_poultice/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(affected_mob.adjust_tox_loss(rogue_herb("paris_overdose_tox") * seconds_per_tick / ROGUE_REAGENT_TICK, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH
	if(rogue_roll(rogue_herb("paris_overdose_message_chance"), seconds_per_tick))
		to_chat(affected_mob, span_warning("You feel numbness spreading through your body..."))

/// Heals much of everything and tires; blood, organs, infection and breath; one feels wonderfully well.
/datum/reagent/medicine/herbal/herbalist_panacea
	rogue_key = "panacea"
	rogue_rate = "herb_brisk"
	rogue_overdose = "herb_strong"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_BRUTE|ROGUE_RG_BURN|ROGUE_RG_TOX|ROGUE_RG_OXY|ROGUE_RG_STAMINA
	rogue_minus_channels = ROGUE_RG_HEALS & ~ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_BLOODRESTORE|ROGUE_CEF_ORGAN_REGEN|ROGUE_CEF_ANTIBIOTIC|ROGUE_CEF_OXYGENATED
	rogue_herb_mood = /datum/mood_event/rogue_herbal/wellness

/// Toxins, and it purges the poisons in the blood.
/datum/reagent/medicine/herbal/witches_bane
	rogue_key = "witchesbane"
	rogue_rate = "herb_half"
	rogue_overdose = "herb_higher"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_TOX

/datum/reagent/medicine/herbal/witches_bane/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	var/purge = rogue_herb("witchesbane_purge") * seconds_per_tick / ROGUE_REAGENT_TICK
	for(var/datum/reagent/other as anything in affected_mob.reagents.reagent_list.Copy())
		if(istype(other, /datum/reagent/poison) || istype(other, /datum/reagent/toxin))
			affected_mob.reagents.remove_reagent(other.type, purge)
	return NONE

/// A cooling oil: under a bandage it dulls the limb's pain and goes in; it tires and cools the body.
/datum/reagent/medicine/herbal/mentha_oil
	rogue_key = "menthaoil"
	rogue_rate = "herb_tea"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_STAMINA
	rogue_minus_channels = ROGUE_RG_HEALS & ~ROGUE_RG_STAMINA

/datum/reagent/medicine/herbal/mentha_oil/rogue_bodypart_absorb(mob/living/carbon/affected_mob, obj/item/bodypart/limb, amount)
	limb.rogue_add_pain(-amount * rogue_herb("menthaoil_absorb_pain"))
	return ..()

/datum/reagent/medicine/herbal/mentha_oil/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	affected_mob.adjust_bodytemperature(-rogue_herb("menthaoil_cooling") * seconds_per_tick / ROGUE_REAGENT_TICK, affected_mob.get_body_temp_normal() - rogue_herb("menthaoil_cooling_floor"))
	return NONE

/// Toxins out, infection out, breath and steadiness.
/datum/reagent/medicine/herbal/purification_draught
	rogue_key = "purification"
	rogue_rate = "herb_quick"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_TOX
	rogue_effects = ROGUE_CEF_ANTIBIOTIC|ROGUE_CEF_OXYGENATED|ROGUE_CEF_STABLE

// ---------------------------------------------------------------------------------------------------------------------------
// The herbal buffs.

/// The brain and a little toughness; the pulse quickens; over two units the body is a little hardier.
/datum/reagent/buff/herbal/salvia_wisdom
	rogue_key = "salvia"
	rogue_channels = ROGUE_RG_BRAIN|ROGUE_RG_BRUTE
	rogue_effects = ROGUE_CEF_PULSE
	rogue_herb_status = /datum/status_effect/rogue_potion/herbal/constitution

/// A little of bruises and stamina, quick and easy breath; over two units luck and speed.
/datum/reagent/buff/herbal/artemisia_luck
	rogue_key = "artemisia"
	rogue_channels = ROGUE_RG_BRUTE|ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_STIMULANT|ROGUE_CEF_OXYGENATED
	rogue_herb_status = /datum/status_effect/rogue_potion/herbal/artemisia

/// It turns the stomach and quickens the pulse; over two units a little strength.
/datum/reagent/buff/herbal/euphorbia_strength
	rogue_key = "euphorbia"
	rogue_channels = ROGUE_RG_NAUSEA
	rogue_effects = ROGUE_CEF_STIMULANT|ROGUE_CEF_PULSE
	rogue_herb_status = /datum/status_effect/rogue_potion/herbal/strength

/// Vigour: it feeds, tires (as Vibelin's does), mends a little now and then; over two units a little willpower.
/datum/reagent/buff/herbal/benedictus_vigor
	rogue_key = "benedictus"
	rogue_rate = "herb_mild"
	rogue_overdose = "herb_highest"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_STAMINA
	rogue_minus_channels = ROGUE_RG_HEALS & ~ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_ENERGETIC|ROGUE_CEF_OXYGENATED|ROGUE_CEF_BLOODRESTORE
	rogue_herb_mood = /datum/mood_event/rogue_herbal/vigor
	rogue_herb_status = /datum/status_effect/rogue_potion/herbal/willpower

/datum/reagent/buff/herbal/benedictus_vigor/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	. = NONE
	if(affected_mob.nutrition < NUTRITION_LEVEL_FULL)
		affected_mob.adjust_nutrition(rogue_herb("benedictus_nutrition") * seconds_per_tick / ROGUE_REAGENT_TICK)
	if(rogue_roll(rogue_herb("benedictus_heal_chance"), seconds_per_tick) && affected_mob.heal_bodypart_damage(rogue_herb("benedictus_heal"), 0, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH

/// A sharp mind: it wakes the drowsy; breath and steadiness.
/datum/reagent/buff/herbal/scholar_focus
	rogue_key = "scholar"
	rogue_rate = "herb_mild"
	rogue_overdose = "herb_high"
	rogue_effects = ROGUE_CEF_OXYGENATED|ROGUE_CEF_STABLE
	rogue_herb_mood = /datum/mood_event/rogue_herbal/focus

/datum/reagent/buff/herbal/scholar_focus/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(affected_mob.has_status_effect(/datum/status_effect/drowsiness))
		affected_mob.adjust_drowsiness(-rogue_herb("scholar_wake") * seconds_per_tick / ROGUE_REAGENT_TICK)
	if(rogue_roll(rogue_herb("scholar_message_chance"), seconds_per_tick))
		to_chat(affected_mob, span_notice("Your mind feels sharp and focused."))
	return NONE

/// In tune with the arcane: easier breath and a lifted mood.
/datum/reagent/buff/herbal/moonwater_elixir
	rogue_key = "moonwater"
	rogue_rate = "herb_tea"
	rogue_overdose = "herb_strong"
	rogue_effects = ROGUE_CEF_OXYGENATED
	rogue_herb_mood = /datum/mood_event/rogue_herbal/mystical

/datum/reagent/buff/herbal/moonwater_elixir/on_mob_add(mob/living/affected_mob, amount)
	. = ..()
	to_chat(affected_mob, span_notice("Your understanding of magical runes deepens!"))

/// Ready for battle: stamina, quick and strong, energetic; it mends a little now and then.
/datum/reagent/buff/herbal/battle_stim
	rogue_key = "battlestim"
	rogue_rate = "herb_half"
	rogue_overdose = "herb_higher"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_STIMULANT|ROGUE_CEF_OXYGENATED|ROGUE_CEF_PULSE|ROGUE_CEF_ENERGETIC
	rogue_herb_mood = /datum/mood_event/rogue_herbal/battle

/datum/reagent/buff/herbal/battle_stim/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	. = NONE
	if(rogue_roll(rogue_herb("battlestim_heal_chance"), seconds_per_tick) && affected_mob.heal_bodypart_damage(rogue_herb("battlestim_heal"), 0, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH

/// The eye of a master alchemist while it lasts (TRAIT_LEGENDARY_ALCHEMIST: the smell of a mix, the essences of a thing).
/datum/reagent/buff/herbal/alchemist_insight
	rogue_key = "insight"
	rogue_rate = "herb_mild"
	rogue_overdose = "herb_strong"

/datum/reagent/buff/herbal/alchemist_insight/on_mob_add(mob/living/affected_mob, amount)
	. = ..()
	to_chat(affected_mob, span_notice("Your understanding of herbal properties deepens!"))
	ADD_TRAIT(affected_mob, TRAIT_LEGENDARY_ALCHEMIST, "[type]")

/datum/reagent/buff/herbal/alchemist_insight/on_mob_delete(mob/living/affected_mob)
	. = ..()
	REMOVE_TRAIT(affected_mob, TRAIT_LEGENDARY_ALCHEMIST, "[type]")

// ---------------------------------------------------------------------------------------------------------------------------
// The herbal poisons.

/// Mild: it turns the stomach and poisons a little.
/datum/reagent/poison/herbal/weak_atropa
	rogue_key = "weakatropa"
	rogue_channels = ROGUE_RG_NAUSEA|ROGUE_RG_TOX

/// An irritant: sick and tired, the pulse slows and the pain is sharper; over two units the eye is keener.
/datum/reagent/poison/herbal/matricaria_irritant
	rogue_key = "matricaria"
	rogue_channels = ROGUE_RG_NAUSEA|ROGUE_RG_STAMINA
	rogue_effects = ROGUE_CEF_PULSE|ROGUE_CEF_PAINKILLER
	rogue_minus_effects = ROGUE_CEF_PULSE|ROGUE_CEF_PAINKILLER
	rogue_herb_status = /datum/status_effect/rogue_potion/herbal/perception

/// Deadly: much poison, and the sight blurs and the head swims; in excess one vomits and faints.
/datum/reagent/poison/herbal/atropa_concentrate
	rogue_key = "atropa"
	rogue_rate = "herb_dull"
	rogue_overdose = "herb_low"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_TOX

/datum/reagent/poison/herbal/atropa_concentrate/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(rogue_roll(rogue_herb("atropa_blur_chance"), seconds_per_tick))
		affected_mob.set_eye_blur_if_lower(rogue_herb("atropa_blur"))
		affected_mob.set_confusion_if_lower(rogue_herb("atropa_confusion"))
	return NONE

/datum/reagent/poison/herbal/atropa_concentrate/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	if(affected_mob.adjust_tox_loss(rogue_herb("atropa_overdose_tox") * seconds_per_tick / ROGUE_REAGENT_TICK, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH
	if(iscarbon(affected_mob))
		var/mob/living/carbon/body = affected_mob
		body.vomit()
	if(rogue_roll(rogue_herb("atropa_overdose_faint_chance"), seconds_per_tick))
		affected_mob.Unconscious(rogue_herb("atropa_overdose_faint"))

/// A miasma: poison and coughing.
/datum/reagent/poison/herbal/swamp_miasma
	rogue_key = "miasma"
	rogue_rate = "herb_brisk"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_TOX

/datum/reagent/poison/herbal/swamp_miasma/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(rogue_roll(rogue_herb("miasma_cough_chance"), seconds_per_tick))
		affected_mob.emote("cough")
	return NONE

/// A tranquilliser: drowsy up to a long sleep, and weary; too much at once knocks one out.
/datum/reagent/poison/herbal/tranq
	rogue_key = "tranq"
	rogue_rate = "herb_fast"
	rogue_overdose = "herb_buff"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_STAMINA
	rogue_herb_mood = /datum/mood_event/rogue_herbal/calm

/datum/reagent/poison/herbal/tranq/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	affected_mob.adjust_drowsiness_up_to(rogue_herb("tranq_drowsy") * seconds_per_tick / ROGUE_REAGENT_TICK, rogue_herb("tranq_drowsy_max"))
	return NONE

/datum/reagent/poison/herbal/tranq/overdose_start(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	affected_mob.Unconscious(rogue_herb("tranq_overdose_sleep"))

/// Ghoul powder: a little poison and blurred sight; in excess one seems dead.
/datum/reagent/poison/herbal/ghoulpowder
	rogue_key = "ghoul"
	rogue_rate = "herb_dull"
	rogue_overdose = "herb_low"
	rogue_gate = ROGUE_GATE_NONE
	rogue_channels = ROGUE_RG_TOX

/datum/reagent/poison/herbal/ghoulpowder/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(rogue_roll(rogue_herb("ghoul_blur_chance"), seconds_per_tick))
		affected_mob.set_eye_blur_if_lower(rogue_herb("ghoul_blur"))
		affected_mob.set_confusion_if_lower(rogue_herb("ghoul_confusion"))
	return NONE

/datum/reagent/poison/herbal/ghoulpowder/overdose_start(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	affected_mob.fakedeath("[type]")

/datum/reagent/poison/herbal/ghoulpowder/on_mob_end_metabolize(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	affected_mob.cure_fakedeath("[type]")

/datum/reagent/poison/herbal/ghoulpowder/on_mob_delete(mob/living/affected_mob)
	. = ..()
	affected_mob.cure_fakedeath("[type]")

/// Souffrance: the body suffers (less willpower) and the mind with it.
/datum/reagent/poison/herbal/pain
	rogue_key = "pain"
	rogue_rate = "herb_half"
	rogue_herb_mood = /datum/mood_event/rogue_herbal/suffering

/datum/reagent/poison/herbal/pain/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	affected_mob.apply_status_effect(/datum/status_effect/rogue_potion/herbal/pain)

/// Inert, as Vibelin's is (its procs are on a path no reagent has).
/datum/reagent/poison/erratique
	rogue_rate = "herb_dull"

/// The devil's luck: bad luck and a bad feeling.
/datum/reagent/poison/gamble
	rogue_rate = "herb_half"
	rogue_herb_mood = /datum/mood_event/rogue_herbal/gambling

/datum/reagent/poison/gamble/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	affected_mob.apply_status_effect(/datum/status_effect/rogue_potion/herbal/cards)
	rogue_herb_apply_effects(src, affected_mob)

/// Loose at the joints: limbs come off easily.
/datum/reagent/poison/tear
	rogue_rate = "herb_quick"

/datum/reagent/poison/tear/on_mob_add(mob/living/affected_mob, amount)
	. = ..()
	to_chat(affected_mob, span_notice("You suddenly feel loose at the joints!"))
	ADD_TRAIT(affected_mob, TRAIT_EASYDISMEMBER, "[type]")

/datum/reagent/poison/tear/on_mob_delete(mob/living/affected_mob)
	. = ..()
	REMOVE_TRAIT(affected_mob, TRAIT_EASYDISMEMBER, "[type]")

/// Kingsbane: an itch for coins (Vibelin's curse of Matthios, which the module has not).
/datum/reagent/poison/kingsbane
	rogue_rate = "herb_trace"

/datum/reagent/poison/kingsbane/on_mob_add(mob/living/affected_mob, amount)
	. = ..()
	to_chat(affected_mob, span_notice("You suddenly become itchy at the thought of coins!"))

/// A perfume oil: one smells wonderful.
/datum/reagent/consumable/herbal/rosa_oil
	rogue_rate = "herb_dull"
	rogue_herb_mood = /datum/mood_event/rogue_herbal/scent

// ---------------------------------------------------------------------------------------------------------------------------
// The teas (each keeps Vibelin's tea's blood restoring besides its own).

/// Pain and steadiness; wounds, burns, the brain and toxins; no overhealing.
/datum/reagent/consumable/tea/taraxamint
	rogue_key = "taraxamint"
	rogue_rate = "herb_tea"
	rogue_herb_hydration = "tea"
	rogue_gate = ROGUE_GATE_POTION
	rogue_channels = ROGUE_RG_WOUNDS|ROGUE_RG_BURN|ROGUE_RG_BRAIN|ROGUE_RG_TOX
	rogue_ungated = ROGUE_RG_WOUNDS
	rogue_minus_channels = ROGUE_RG_HEALS
	rogue_effects = ROGUE_CEF_BLOODRESTORE|ROGUE_CEF_STABLE|ROGUE_CEF_PAINKILLER

/datum/reagent/consumable/tea/taraxamint/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	rogue_herb_shed(seconds_per_tick)
	return NONE

/// Blood and organs; while there are wounds it closes them and heals bruises and burns; no overhealing.
/datum/reagent/consumable/tea/utricasalvia
	rogue_key = "utricasalvia"
	rogue_rate = "herb_full"
	rogue_herb_hydration = "tea"
	rogue_effects = ROGUE_CEF_BLOODRESTORE|ROGUE_CEF_ORGAN_REGEN

/datum/reagent/consumable/tea/utricasalvia/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	. = NONE
	rogue_herb_shed(seconds_per_tick)
	if(!length(affected_mob.all_wounds))
		return
	var/ticks = seconds_per_tick / ROGUE_REAGENT_TICK
	affected_mob.rogue_heal_wounds(rogue_herb("utricasalvia_wounds") * ticks)
	if(affected_mob.adjust_brute_loss(-rogue_herb("utricasalvia_brute") * ticks, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH
	if(affected_mob.adjust_fire_loss(-rogue_herb("utricasalvia_burn") * ticks, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH

/// Westleach tar tea: a bad idea. Over five units it sickens and poisons (the dwarves less); it does not quench.
/datum/reagent/consumable/tea/badidea
	rogue_key = "badidea"
	rogue_rate = "herb_double"
	rogue_herb_hydration = "none"
	rogue_effects = ROGUE_CEF_BLOODRESTORE

/datum/reagent/consumable/tea/badidea/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	. = NONE
	if(volume <= rogue_herb("badidea_volume"))
		return
	var/ticks = seconds_per_tick / ROGUE_REAGENT_TICK
	var/suffix = rogue_poison_resilient(affected_mob) ? "_resist" : ""
	affected_mob.adjust_disgust(rogue_herb("badidea_nausea[suffix]") * ticks * ROGUE_NAUSEA_TO_DISGUST)
	if(affected_mob.adjust_tox_loss(rogue_herb("badidea_tox[suffix]") * ticks, updating_health = FALSE))
		. = UPDATE_MOB_HEALTH

/// A quick pulse and much energy; over ten units the head goes strange.
/datum/reagent/consumable/tea/fourtwenty
	rogue_key = "fourtwenty"
	rogue_rate = "herb_full"
	rogue_herb_hydration = "rich"
	rogue_effects = ROGUE_CEF_BLOODRESTORE|ROGUE_CEF_PULSE|ROGUE_CEF_ENERGETIC

/datum/reagent/consumable/tea/fourtwenty/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(volume > rogue_herb("fourtwenty_volume"))
		affected_mob.reagents.add_reagent(/datum/reagent/drug/space_drugs, rogue_herb("fourtwenty_drug") * seconds_per_tick / ROGUE_REAGENT_TICK)
	return NONE

/// A trickle of mana, long; gulped, it burns the stomach.
/datum/reagent/consumable/tea/manabloom
	rogue_key = "manabloomtea"
	rogue_rate = "herb_trickle"
	rogue_herb_hydration = "rich"
	rogue_gate = ROGUE_GATE_POTION
	rogue_channels = ROGUE_RG_MANA
	rogue_effects = ROGUE_CEF_BLOODRESTORE

/datum/reagent/consumable/tea/manabloom/rogue_extra(mob/living/carbon/affected_mob, seconds_per_tick)
	if(rogue_herb_shed(seconds_per_tick))
		affected_mob.adjust_disgust(rogue_herb("manabloomtea_nausea") * seconds_per_tick / ROGUE_REAGENT_TICK * ROGUE_NAUSEA_TO_DISGUST)
		to_chat(affected_mob, span_danger("It feels as if someone just conjured fireball in my stomach!"))
	return NONE

/// A compote of raisins: it quenches well.
/datum/reagent/consumable/tea/compot
	rogue_key = "compot"
	rogue_rate = "herb_trickle"
	rogue_herb_hydration = "compot"
	rogue_effects = ROGUE_CEF_BLOODRESTORE

/// Tiefling blood tea: steadiness and much blood.
/datum/reagent/consumable/tea/tiefbloodtea
	rogue_key = "tiefblood"
	rogue_rate = "herb_brisk"
	rogue_herb_hydration = "tea"
	rogue_effects = ROGUE_CEF_STABLE|ROGUE_CEF_BLOODRESTORE

/// Waddle tea.
/datum/reagent/consumable/tea/waddle
	rogue_key = "waddle"
	rogue_rate = "herb_half"
	rogue_herb_hydration = "tea"
	rogue_effects = ROGUE_CEF_BLOODRESTORE

// ---------------------------------------------------------------------------------------------------------------------------
// The buffs and debuffs of the herbs (Vibelin potionbuffs.dm: the weak potions, artemisia's luck, souffrance, the bad luck).

/datum/status_effect/rogue_potion/herbal
	id = "rogue_herbal"
	/// Stat -> the name of its number (alch_herb_<name>); a debuff lowers the stats instead.
	var/list/rogue_herb_stats
	var/rogue_herb_debuff = FALSE
	/// How long it lasts (alch_herb_<name>).
	var/rogue_herb_time = "weak_time"

/datum/status_effect/rogue_potion/herbal/rogue_linger()
	return rogue_herb(rogue_herb_time)

/datum/status_effect/rogue_potion/herbal/on_apply()
	var/list/stats = list()
	for(var/stat in rogue_herb_stats)
		var/size = abs(rogue_herb(rogue_herb_stats[stat]))
		stats[stat] = rogue_herb_debuff ? -size : size
	if(length(stats))
		owner.attributes?.set_variable_attribute_modifier(id, stats)
	return TRUE

/datum/status_effect/rogue_potion/herbal/on_remove()
	owner.attributes?.remove_attribute_modifier(id)
	return ..()

/datum/status_effect/rogue_potion/herbal/constitution
	id = "rogue_herb_constitution"
	rogue_alert_name = "Constitution"
	rogue_herb_stats = list(ROGUE_STAT_CONSTITUTION = "weak_stat")

/datum/status_effect/rogue_potion/herbal/strength
	id = "rogue_herb_strength"
	rogue_alert_name = "Strength"
	rogue_herb_stats = list(ROGUE_STAT_STRENGTH = "weak_stat")

/datum/status_effect/rogue_potion/herbal/perception
	id = "rogue_herb_perception"
	rogue_alert_name = "Perception"
	rogue_herb_stats = list(ROGUE_STAT_PERCEPTION = "weak_stat")

/// Vibelin's weak endurance potion: the module's endurance potions raise willpower (alchemy/buffs.dm).
/datum/status_effect/rogue_potion/herbal/willpower
	id = "rogue_herb_willpower"
	rogue_alert_name = "Willpower"
	rogue_herb_stats = list(ROGUE_STAT_WILLPOWER = "weak_stat")

/datum/status_effect/rogue_potion/herbal/artemisia
	id = "rogue_herb_artemisia"
	rogue_alert_name = "Artemisia Fortune"
	rogue_herb_stats = list(ROGUE_STAT_SPEED = "weak_stat", ROGUE_STAT_FORTUNE = "weak_stat")

/datum/status_effect/rogue_potion/herbal/pain
	id = "rogue_herb_pain"
	rogue_alert_name = "SUFFERING"
	rogue_herb_debuff = TRUE
	rogue_herb_time = "debuff_time"
	rogue_herb_stats = list(ROGUE_STAT_WILLPOWER = "debuff_stat")

/datum/status_effect/rogue_potion/herbal/cards
	id = "rogue_herb_cards"
	rogue_alert_name = "Bad luck!"
	rogue_herb_debuff = TRUE
	rogue_herb_time = "debuff_time"
	rogue_herb_stats = list(ROGUE_STAT_FORTUNE = "debuff_stat")

// ---------------------------------------------------------------------------------------------------------------------------
// The moods of the herbs (Vibelin's stress events): the size and time are alch_herb_mood_<key> and alch_herb_mood_<key>_time;
// whether it is good or bad is the code's.

/datum/mood_event/rogue_herbal
	/// The key of its numbers.
	var/rogue_herb_key
	var/rogue_herb_good = TRUE

/datum/mood_event/rogue_herbal/New(category)
	. = ..()
	if(rogue_herb_key)
		var/size = abs(rogue_herb("mood_[rogue_herb_key]")) * ROGUE_STRESS_TO_MOOD
		mood_change = rogue_herb_good ? size : -size
		timeout = rogue_herb("mood_[rogue_herb_key]_time")

/datum/mood_event/rogue_herbal/calm
	description = "I feel deeply relaxed and at peace."
	rogue_herb_key = "calm"

/datum/mood_event/rogue_herbal/vigor
	description = "I feel energized and vigorous!"
	rogue_herb_key = "vigor"

/datum/mood_event/rogue_herbal/wellness
	description = "I feel wonderfully healthy and restored."
	rogue_herb_key = "wellness"

/datum/mood_event/rogue_herbal/focus
	description = "My mind is sharp and focused."
	rogue_herb_key = "focus"

/datum/mood_event/rogue_herbal/scent
	description = "I smell wonderful!"
	rogue_herb_key = "scent"

/datum/mood_event/rogue_herbal/mystical
	description = "I feel in tune with mystical forces."
	rogue_herb_key = "mystical"

/datum/mood_event/rogue_herbal/suffering
	description = "I FEEL DEEPLY WRONG, EVERYTHING ITCHES!!!"
	rogue_herb_key = "suffering"
	rogue_herb_good = FALSE

/datum/mood_event/rogue_herbal/battle
	description = "I feel ready for battle!"
	rogue_herb_key = "battle"

/datum/mood_event/rogue_herbal/gambling
	description = "I feel like my chances of making it big have decreased..."
	rogue_herb_key = "gambling"
	rogue_herb_good = FALSE
