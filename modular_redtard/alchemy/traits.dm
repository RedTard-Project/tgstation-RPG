// Potions of traits: a draught gives a trait while it is in the blood and takes it back with the last of it; the toxins of the
// same kind (negative) are harmful ones, an antidote purges them. The rate of both is alch_trait_rate(_negative). With them the
// potion of restoration (health and fatigue at once, on the engine of potions.dm) and the elixir of restoring, which mends what
// it is poured over (alch_trait_repair_step, alch_trait_repair_delay).

#define ROGUE_POTION_TRAIT "rogue_potion"
#define ROGUE_NITEVISION_EYE_COLOR "#ccd0fe"
#define ROGUE_NITEVISION_EYE_PRIORITY 35

/datum/reagent/medicine/trait
	abstract_type = /datum/reagent/medicine/trait
	/// The trait it gives while it is in the blood; null for a draught that does something else.
	var/rogue_trait
	/// What the one who drinks is told when it takes hold and when it lets go.
	var/rogue_add_message
	var/rogue_del_message
	/// Whether it has taken hold of the body it is in.
	var/rogue_applied = FALSE

/datum/reagent/medicine/trait/New()
	. = ..()
	metabolization_rate = (rogue_harmful ? rogue_value("alch_trait_rate_negative") : rogue_value("alch_trait_rate")) / ROGUE_REAGENT_TICK

/datum/reagent/medicine/trait/on_mob_metabolize(mob/living/affected_mob)
	. = ..()
	rogue_potion_on(affected_mob)

/datum/reagent/medicine/trait/on_mob_end_metabolize(mob/living/affected_mob, metabolization_ratio)
	. = ..()
	rogue_potion_off(affected_mob)

/datum/reagent/medicine/trait/on_mob_delete(mob/living/affected_mob)
	. = ..()
	rogue_potion_off(affected_mob)

/// It takes hold: the trait (unless the body has it already) and the message.
/datum/reagent/medicine/trait/proc/rogue_potion_on(mob/living/affected_mob)
	if(rogue_applied)
		return
	if(rogue_trait)
		if(HAS_TRAIT(affected_mob, rogue_trait))
			return
		ADD_TRAIT(affected_mob, rogue_trait, ROGUE_POTION_TRAIT)
	rogue_applied = TRUE
	if(rogue_add_message)
		to_chat(affected_mob, span_warning(rogue_add_message))
	rogue_potion_started(affected_mob)

/// It lets go: the trait it gave and the message.
/datum/reagent/medicine/trait/proc/rogue_potion_off(mob/living/affected_mob)
	if(!rogue_applied)
		return
	rogue_applied = FALSE
	if(rogue_trait)
		REMOVE_TRAIT(affected_mob, rogue_trait, ROGUE_POTION_TRAIT)
	if(rogue_del_message)
		to_chat(affected_mob, span_warning(rogue_del_message))
	rogue_potion_ended(affected_mob)

/// What a draught does besides the trait, when it takes hold and when it lets go.
/datum/reagent/medicine/trait/proc/rogue_potion_started(mob/living/affected_mob)
	return

/datum/reagent/medicine/trait/proc/rogue_potion_ended(mob/living/affected_mob)
	return

/// The silvery sight: the eyes glow while it lasts.
/datum/reagent/medicine/trait/nitevision
	name = "Nocsight Elixir"
	description = "Grants the eyes a silvery glow, Noc's light guiding one's gaze even in the darkest nites."
	taste_description = "shimmering moonlight"
	scent_description = "crisp nite air"
	color = "#ccd0fe"
	rogue_trait = TRAIT_DARKVISION
	rogue_add_message = "My eyes take on a silvery hue as the veil of darkness parts before me."
	rogue_del_message = "My nite-sight fades; darkness falls once more."

/datum/reagent/medicine/trait/nitevision/rogue_potion_started(mob/living/affected_mob)
	var/mob/living/carbon/human/glowing = affected_mob
	if(istype(glowing) && glowing.get_organ_slot(ORGAN_SLOT_EYES))
		glowing.add_eye_color(ROGUE_NITEVISION_EYE_COLOR, ROGUE_NITEVISION_EYE_PRIORITY)

/datum/reagent/medicine/trait/nitevision/rogue_potion_ended(mob/living/affected_mob)
	var/mob/living/carbon/human/glowing = affected_mob
	if(istype(glowing))
		glowing.remove_eye_color(ROGUE_NITEVISION_EYE_PRIORITY)

/datum/reagent/medicine/trait/sleepdraught
	name = "Restful Draught"
	description = "Calms yet invigorates the mind, maximizing the benefits of the next rest."
	taste_description = "chamomilesque herbs"
	scent_description = "calming florescence"
	color = "#8300ee"
	rogue_trait = TRAIT_BETTER_SLEEP
	rogue_add_message = "I feel calm, yet my mind races. I will surely dream furiously."
	rogue_del_message = "The surge of nocturnal inspiration fades."

/datum/reagent/medicine/trait/waterbreathing
	name = "Elixir of Hadal Grace"
	description = "Draws upon Abyssor's blessing, allowing one to persist without breath - for a time."
	taste_description = "abyssal saltiness"
	scent_description = "the sea"
	color = "#00255e"
	rogue_trait = TRAIT_NOBREATH
	rogue_add_message = "I choke momentarily as my lungs adjust; then, suddenly, I stop breathing entirely."
	rogue_del_message = "With a gasp, air floods my lungs once more."

/datum/reagent/medicine/trait/waterbreathing/rogue_potion_ended(mob/living/affected_mob)
	affected_mob.emote("gasp")

/datum/reagent/medicine/trait/nutrientslurry
	name = "Nourishing Draught"
	description = "Slows the metabolism, allaying hunger and thirst."
	taste_description = "frozen bird meat, inexplicably"
	scent_description = "frosty meatiness"
	color = "#5f3e00"
	rogue_trait = TRAIT_NOHUNGER
	rogue_add_message = "Hunger and thirst fade away, my focus shifts to more important things."
	rogue_del_message = "My hunger and thirst return; this reprieve just as temporary as every other."

/datum/reagent/medicine/trait/ravenous
	name = "Ravenous Elixir"
	description = "Taps into Dendor's feral nature, granting the ability to safely digest even the most dubious of foods. Won't save you from poisons, though."
	taste_description = "viscera and marrow"
	scent_description = "raw meat"
	color = "#d61d6a"
	rogue_trait = TRAIT_NASTY_EATER
	rogue_add_message = "I feel a ravenous hunger overtake me. After a mote, it fades to a manageable level."
	rogue_del_message = "My wyld hunger fades completely."

/datum/reagent/medicine/trait/antidepressants
	name = "Draught of Numbness"
	description = "Deadens the heart, protecting one from the ravages of stress - but dulling the joys of lyfe just as much."
	taste_description = "rapidly-fading melancholy"
	scent_description = "tingly absence"
	color = "#4d008b"
	rogue_trait = TRAIT_NOMOOD
	rogue_add_message = "I feel my stress drain away as all emotion dulls and fades."
	rogue_del_message = "The stresses - and joys - of the world return to me."

/datum/reagent/medicine/trait/negative
	abstract_type = /datum/reagent/medicine/trait/negative
	rogue_harmful = TRUE

/datum/reagent/medicine/trait/negative/prodepressants
	name = "Stress Toxin"
	description = "Inflicts the mind with paranoia, enhancing any and all stresses for the duration."
	taste_description = "a metallic tang"
	scent_description = "a foreboding odor"
	color = "#ff9f9f"
	rogue_trait = TRAIT_BAD_MOOD
	rogue_add_message = "What was in that? I feel awful, all my burdens weigh on me more heavily."
	rogue_del_message = "My stress returns to a manageable level."

/datum/reagent/medicine/trait/negative/evilcaffiene
	name = "Restless Toxin"
	description = "Energizes the mind and body, preventing restful sleep."
	taste_description = "an energetic sourness"
	scent_description = "a sharp clarity"
	color = "#e9e9e9"
	rogue_trait = TRAIT_NOSLEEP
	rogue_add_message = "I feel a sense of restlessness. I doubt I'll get much out of sleep, now."
	rogue_del_message = "The restless feeling fades."

/// What is said is said in the voice of a jester; the tree has no trait of the kind, so it is the draught that does it.
/datum/reagent/medicine/trait/negative/funnyvoice
	name = "Xylix's Bane"
	description = "Alters the vocal cords, inflicting a silly voice on the imbiber."
	taste_description = "a slight sweetness"
	scent_description = "sweetness"
	color = "#fff789"
	rogue_add_message = "I feel something in my throat shift."
	rogue_del_message = "My voice returns to normal."

/datum/reagent/medicine/trait/negative/funnyvoice/rogue_potion_started(mob/living/affected_mob)
	RegisterSignal(affected_mob, COMSIG_MOB_SAY, PROC_REF(rogue_handle_speech))

/datum/reagent/medicine/trait/negative/funnyvoice/rogue_potion_ended(mob/living/affected_mob)
	UnregisterSignal(affected_mob, COMSIG_MOB_SAY)

/datum/reagent/medicine/trait/negative/funnyvoice/proc/rogue_handle_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER
	speech_args[SPEECH_SPANS] |= SPAN_SANS

/// Health and fatigue at once, stronger than lifeblood and mana, weaker than the strong brews.
/datum/reagent/medicine/restoration
	parent_type = /datum/reagent/medicine/rogue_herbal
	name = "Restoration Potion"
	description = "Simultaneously regenerates health and energy. Inherits a higher potency than common lifeblood and manna, but remains inferior to stronger brews."
	color = "#ff8da1"
	taste_description = "reinvigorating creaminess"
	scent_description = "strawberries in liquor"
	rogue_key = "restoration"
	rogue_rate = "quick"
	rogue_channels = ROGUE_RG_BRUTE|ROGUE_RG_BURN|ROGUE_RG_OXY|ROGUE_RG_WOUNDS|ROGUE_RG_STAMINA
	rogue_ungated = ROGUE_RG_WOUNDS
	rogue_shed = TRUE

/// Poured over an object, it mends it step by step while the object lies on the ground or on a table.
/datum/reagent/repairelixir
	name = "Elixir of Restoring"
	description = "When poured over an object - anything from arms-and-armor to doors and walls - causes it to slowly repair itself for a short time. Items must be on the ground or a table. Larger quantities are more effective. Has no effect on lyving beings."
	taste_description = "sweet metal"
	scent_description = "cloying sweetness"
	color = "#70eaff"

/datum/reagent/repairelixir/expose_obj(obj/exposed_obj, reac_volume, methods = TOUCH, show_message = TRUE)
	. = ..()
	if(!exposed_obj.uses_integrity || QDELETED(exposed_obj))
		return
	exposed_obj.visible_message(span_warning("[exposed_obj] begins to knit itself back together under the effects of the elixir!"))
	rogue_repair_elixir_step(WEAKREF(exposed_obj), round(reac_volume))

/// One step of the elixir: a few points of integrity, then the next step, until the units are spent or the object is whole.
/proc/rogue_repair_elixir_step(datum/weakref/target_ref, steps)
	var/obj/target = target_ref.resolve()
	if(!target || QDELETED(target) || steps <= 0)
		return
	if(isitem(target) && !isturf(target.loc))
		target.visible_message(span_warning("The mending elixir spills off of [target]. It needs to be on a stable surface to mend!"))
		return
	target.repair_damage(rogue_value("alch_trait_repair_step"))
	if(target.get_integrity() >= target.max_integrity)
		return
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(rogue_repair_elixir_step), target_ref, steps - 1), rogue_value("alch_trait_repair_delay"))

#undef ROGUE_POTION_TRAIT
#undef ROGUE_NITEVISION_EYE_COLOR
#undef ROGUE_NITEVISION_EYE_PRIORITY
