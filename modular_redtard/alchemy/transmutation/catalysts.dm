/obj/item/alch/catalyst
	/// The base of the recipes this catalyst enables (data, alchemy/transmutation/data/catalysts.dm).
	var/rogue_recipe_base
	/// The item a lab turns into this catalyst; none - it cannot be made. Unique among catalysts.
	var/obj/item/rogue_seed_item
	/// Steps of its catalyzation puzzle.
	var/rogue_difficulty = 5

/obj/item/alch/catalyst/Initialize(mapload)
	. = ..()
	sellprice = 0
	static_price = TRUE

/// The catalyst a seed item makes, or null.
/proc/rogue_catalyst_for_seed(obj/item/seed)
	for(var/obj/item/alch/catalyst/path as anything in subtypesof(/obj/item/alch/catalyst))
		var/seed_path = initial(path.rogue_seed_item)
		if(seed_path && istype(seed, seed_path))
			return path
	return null

// Recipes with rules of their own.

/// Silver only at night.
/datum/transmutation_recipe/argyropoeia/execution_blocked(mob/user)
	. = ..()
	if(.)
		return
	if(GLOB.rockhill_time_of_day != ROCKHILL_NIGHT)
		return "This work of Noc may only be performed while His light shines."
	return FALSE

/// Ash from any bundle but teeth.
/datum/transmutation_recipe/nigredo/ash_bulk
	rogue_rule_only = TRUE

/datum/transmutation_recipe/nigredo/ash_bulk/validate_ingredient(obj/item/thing)
	return istype(thing, /obj/item/natural/bundle) && !istype(thing, /obj/item/natural/bundle/teeth)

/// The coal itself is the fire: one coal makes the ash.
/datum/transmutation_recipe/nigredo/ash_coal
	materia_aspects = list()

/// Anything that smelts into something else.
/datum/transmutation_recipe/nigredo/smelt_decomposition
	rogue_rule_only = TRUE

/datum/transmutation_recipe/nigredo/smelt_decomposition/validate_ingredient(obj/item/thing)
	return thing.smeltresult && thing.smeltresult != thing.type

/datum/transmutation_recipe/nigredo/smelt_decomposition/create_outputs(mob/living/user, list/ingredients, list/materia_ingredients, obj/structure/fluff/alch/lab)
	for(var/obj/item/used in materia_ingredients)
		rogue_consume_one(used)
	var/rank = user.rogue_learned_rank(ROGUE_ALCHEMY_SKILL)
	for(var/obj/item/used in ingredients)
		user.visible_message(span_notice("[user] decomposes [used] into its fundamental components!"), span_notice("I decompose [used], salvaging its component material!"))
		var/obj/item/made = new used.smeltresult(lab.loc)
		made.add_fingerprint(user)
		rogue_finish_output(made, rank)
		rogue_consume_one(used)

/datum/transmutation_recipe/nigredo/smelt_decomposition/build_display_cache()
	. = ..()
	cached_display_data["inputs"] = list("One of any smeltable item")
	cached_display_data["outputs"] = list("Its smelted form")
