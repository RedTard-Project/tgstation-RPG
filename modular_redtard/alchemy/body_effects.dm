// Three chemical effects of the alchemy's reagents (ROGUE_CE_*, combat/chem_effects.dm) as the body feels them, on medieval
// maps: energetic eases the fatigue of every effort, a stimulant quickens the hands, bouncy throws one back off whatever one
// walks into (and, strong, the one walked into as well).

/// The numbers of these effects (alch_drink_ce_*), read once and again only when the mechanics revision moves.
/proc/rogue_body_effect_numbers()
	RETURN_TYPE(/datum/rogue_body_effect_numbers)
	var/static/datum/rogue_body_effect_numbers/numbers
	if(!numbers)
		numbers = new
	if(numbers.revision != rogue_mechanics_revision())
		numbers.read()
	return numbers

/datum/rogue_body_effect_numbers
	var/revision = -1
	/// The share of fatigue each point of energetic takes away, and the least share left however energetic one is.
	var/energetic_share
	var/energetic_least
	/// How much quicker the hands are per point of stimulant (TG's action speed), and the least share of an action's time left.
	var/stimulant_speed
	var/stimulant_least
	/// Tiles one bounces per point of bouncy, and the power above which the one walked into is thrown too.
	var/bounce_range
	var/bounce_push
	/// How fast one bounces (TG throw speed).
	var/bounce_speed

/datum/rogue_body_effect_numbers/proc/read()
	revision = rogue_mechanics_revision()
	energetic_share = rogue_value("alch_drink_ce_energetic_share")
	energetic_least = rogue_value("alch_drink_ce_energetic_least")
	stimulant_speed = rogue_value("alch_drink_ce_stimulant_speed")
	stimulant_least = rogue_value("alch_drink_ce_stimulant_least")
	bounce_range = rogue_value("alch_drink_ce_bounce_range")
	bounce_push = rogue_value("alch_drink_ce_bounce_push")
	bounce_speed = rogue_value("alch_drink_ce_bounce_speed")

/// Energetic: the fatigue of an effort (TG stamina damage, which the module's energy follows) is less.
/mob/living/adjust_stamina_loss(amount, updating_stamina = TRUE, forced = FALSE, required_biotype = ALL)
	if(amount > 0 && rogue_chem_effects)
		var/energetic = rogue_get_chem_effect(ROGUE_CE_ENERGETIC)
		if(energetic > 0 && rogue_medieval_map())
			var/datum/rogue_body_effect_numbers/numbers = rogue_body_effect_numbers()
			amount *= clamp(1 - energetic * numbers.energetic_share, min(numbers.energetic_least, 1), 1)
	return ..()

/// A stimulant: the hands are quicker while it lasts, the more of it the quicker.
/datum/actionspeed_modifier/rogue_stimulant
	variable = TRUE

/mob/living/rogue_add_chem_effect(effect, power, source)
	. = ..()
	if(effect == ROGUE_CE_STIMULANT)
		rogue_update_stimulant()

/mob/living/rogue_remove_chem_effect(effect, source)
	. = ..()
	if(effect == ROGUE_CE_STIMULANT)
		rogue_update_stimulant()

/mob/living/proc/rogue_update_stimulant()
	var/power = rogue_get_chem_effect(ROGUE_CE_STIMULANT)
	if(power > 0 && rogue_medieval_map())
		var/datum/rogue_body_effect_numbers/numbers = rogue_body_effect_numbers()
		var/quicker = min(power * numbers.stimulant_speed, 1 - clamp(numbers.stimulant_least, 0, 1))
		add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/rogue_stimulant, multiplicative_slowdown = -quicker)
	else
		remove_actionspeed_modifier(/datum/actionspeed_modifier/rogue_stimulant)

/// Bouncy: one walking into a wall, a thing or someone is thrown back off it, gently; a strong dose throws the other too.
/mob/living/Bump(atom/A)
	var/was_thrown = !!throwing
	. = ..()
	if(was_thrown || !rogue_chem_effects || buckled || QDELETED(A) || get_dist(src, A) > 1)
		return
	var/bounce = rogue_get_chem_effect(ROGUE_CE_BOUNCY)
	if(bounce <= 0 || !rogue_medieval_map())
		return
	var/datum/rogue_body_effect_numbers/numbers = rogue_body_effect_numbers()
	visible_message(span_warning("[src] bounces off [A]!"))
	throw_at(get_edge_target_turf(src, get_dir(A, src)), bounce * numbers.bounce_range, numbers.bounce_speed, force = MOVE_FORCE_NONE, gentle = TRUE)
	if(bounce > numbers.bounce_push && isliving(A))
		var/mob/living/other = A
		if(!other.anchored)
			other.throw_at(get_edge_target_turf(other, get_dir(src, other)), bounce * numbers.bounce_range, numbers.bounce_speed, force = MOVE_FORCE_NONE, gentle = TRUE)
