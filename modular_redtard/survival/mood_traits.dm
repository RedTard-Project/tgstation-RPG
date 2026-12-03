// Mood traits on medieval maps: TRAIT_NOMOOD leaves the mood flat, TRAIT_BAD_MOOD makes a bad mood weigh more.

/datum/mood/New(mob/living/mob_to_make_moody)
	. = ..()
	if(QDELETED(src) || !mob_parent)
		return
	RegisterSignals(mob_parent, list(SIGNAL_ADDTRAIT(TRAIT_NOMOOD), SIGNAL_REMOVETRAIT(TRAIT_NOMOOD), SIGNAL_ADDTRAIT(TRAIT_BAD_MOOD), SIGNAL_REMOVETRAIT(TRAIT_BAD_MOOD)), PROC_REF(rogue_on_mood_trait))

/datum/mood/proc/rogue_on_mood_trait(datum/source)
	SIGNAL_HANDLER
	update_mood()

/datum/mood/update_mood()
	if(QDELETED(mob_parent) || !rogue_medieval_map())
		return ..()
	var/old_modifier = mood_modifier
	var/old_negative = negative_mood_modifier
	if(HAS_TRAIT(mob_parent, TRAIT_NOMOOD))
		mood_modifier = 0
	if(HAS_TRAIT(mob_parent, TRAIT_BAD_MOOD))
		negative_mood_modifier *= rogue_value("mood_bad_mood_negative")
	. = ..()
	mood_modifier = old_modifier
	negative_mood_modifier = old_negative
