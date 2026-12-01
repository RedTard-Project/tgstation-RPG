// Vibelin's container crafting (datums/components/container_craft/: _container_craft.dm, craft_operation_datum.dm,
// recipes/_base.dm, recipes/cooking_pot/_cooking_pot.dm) on the module's pot only (block VA2, contract A2). The recipes are data:
// tools/port_vibelin_alchemy.py writes them under /datum/container_craft/cooking (alchemy/vibelin/pot_recipes.dm), this file
// declares the bases and does the cooking.
//
// The module's pot is no storage, as Vibelin's is: a thing goes into it from the hearth by the same act as into a stew
// (survival/stews.dm pot_interaction() asks rogue_container_craft_try() first) and lies in its contents; a right click on the
// pot (off the hearth) takes the things back. A pot recipe is tried whenever a thing goes in and whenever the pot grows hot
// enough for a recipe (COMSIG_REAGENTS_TEMP_CHANGE), and cooks on a timer, with no process(). Taken off the hearth, the pot
// stops every cooking in it, as Vibelin's stops when it cools. Ratwood's stews, tallow and frying stay as they are: a thing
// they take goes into the pot only when a pot recipe starts with it there and then (an exact set at its heat).
//
// Medieval maps only (rogue_survival_enabled()): elsewhere rogue_container_craft_try() does nothing and no pot gets the component.

/// Vibelin's numbers of the pot (alch_herb_*), read once and again only when the mechanics revision moves (survival/sleep.dm).
/proc/rogue_herb_numbers()
	RETURN_TYPE(/datum/rogue_herb_numbers)
	var/static/datum/rogue_herb_numbers/numbers
	if(!numbers)
		numbers = new
	if(numbers.revision != rogue_mechanics_revision())
		numbers.read()
	return numbers

/datum/rogue_herb_numbers
	var/revision = -1
	/// How many things the pot holds (Vibelin's pot storage, a grid of three by three).
	var/capacity
	/// Experience of the skill of a recipe per point of intelligence (Vibelin add_sleep_experience(INT * 0.5)).
	var/xp_per_int
	/// Vibelin's quality_calculator/cooking: the weight of the skill, of the quality of the reagents in the pot, of the
	/// recipe's quality_modifier, and the highest quality.
	var/quality_skill
	var/quality_reagent
	var/quality_recipe
	var/quality_max

/datum/rogue_herb_numbers/proc/read()
	revision = rogue_mechanics_revision()
	capacity = rogue_value("alch_herb_pot_capacity")
	xp_per_int = rogue_value("alch_herb_xp_per_int")
	quality_skill = rogue_value("alch_herb_quality_skill")
	quality_reagent = rogue_value("alch_herb_quality_reagent")
	quality_recipe = rogue_value("alch_herb_quality_recipe")
	quality_max = rogue_value("alch_herb_quality_max")

// ---------------------------------------------------------------------------------------------------------------------------
// The recipes.

GLOBAL_LIST_INIT(container_craft_to_singleton, init_container_crafts())

/// Vibelin init_container_crafts(): every concrete recipe type -> its one instance.
/proc/init_container_crafts()
	var/list/recipes = list()
	for(var/datum/container_craft/craft as anything in subtypesof(/datum/container_craft))
		if(initial(craft.abstract_type) == craft)
			continue
		recipes[craft] = new craft
	return recipes

/datum/container_craft
	abstract_type = /datum/container_craft
	var/name = "container recipe"
	/// An item made by the recipe (an item recipe), output_amount of them.
	var/atom/output
	var/output_amount = 1
	var/category
	/// The recipe starts only when nothing but its things lies in the container.
	var/isolation_craft = FALSE
	/// Item type -> how many, of that exact type.
	var/list/requirements
	/// Reagent type -> how much.
	var/list/reagent_requirements
	/// The share of the reagents required that the recipe uses up.
	var/reagent_consume_mod = 1
	/// Item type -> how many, of that type or its subtypes.
	var/list/wildcard_requirements
	/// What the recipe takes besides if it is there (it is up to the recipe what it does with them).
	var/list/optional_requirements
	var/list/optional_wildcard_requirements
	var/list/optional_reagent_requirements
	/// The reagents required may be of a subtype.
	var/subtype_reagents_allowed = FALSE
	/// At most this many optional things a craft; 0 for no limit.
	var/max_optionals = 0
	var/crafting_time = 0
	/// FALSE: tried after the rest (Vibelin's fallback recipes).
	var/craft_priority = TRUE
	/// What the container is (Vibelin's guides; the module's pot takes the recipes of the pot only, see the generator).
	var/atom/movable/required_container
	var/craft_verb
	var/complete_message = "Something smells good!"
	/// The skill the cook learns by it.
	var/datum/attribute/skill/used_skill = /datum/attribute/skill/craft/cooking
	var/quality_modifier = 1

/// Every item type the recipe can take (exact or a wildcard's root), for the hearth to know whether a thing goes into the pot.
/datum/container_craft/proc/takes_item(obj/item/thing)
	if(LAZYACCESS(requirements, thing.type) || LAZYACCESS(optional_requirements, thing.type))
		return TRUE
	for(var/wildcard in wildcard_requirements)
		if(istype(thing, wildcard))
			return TRUE
	for(var/wildcard in optional_wildcard_requirements)
		if(istype(thing, wildcard))
			return TRUE
	return FALSE

/// Whether the reagents required are in the container.
/datum/container_craft/proc/reagents_met(obj/item/crafter)
	for(var/reagent_type in reagent_requirements)
		if(!crafter.reagents.has_reagent(reagent_type, reagent_requirements[reagent_type], check_subtypes = subtype_reagents_allowed))
			return FALSE
	return TRUE

/// Vibelin try_craft() without starting anything: how many times the recipe can be made of these item types (type -> count) in
/// the container now; 0 when it cannot.
/datum/container_craft/proc/craft_multiplier(obj/item/crafter, list/pathed_items)
	if(!reagents_met(crafter))
		return 0
	var/highest_multiplier = 0
	var/list/available_items = pathed_items.Copy()
	for(var/requirement_path in requirements)
		var/needed = requirements[requirement_path]
		if(available_items[requirement_path] < needed)
			return 0
		var/potential = FLOOR(available_items[requirement_path] / needed, 1)
		highest_multiplier = highest_multiplier ? min(highest_multiplier, potential) : potential
		available_items[requirement_path] -= needed
		if(available_items[requirement_path] <= 0)
			available_items -= requirement_path
	for(var/wildcard in wildcard_requirements)
		var/needed = wildcard_requirements[wildcard]
		var/found = 0
		for(var/path in available_items)
			if(!ispath(path, wildcard))
				continue
			var/can_use = min(available_items[path], needed - found)
			found += can_use
			available_items[path] -= can_use
			if(available_items[path] <= 0)
				available_items -= path
			if(found >= needed)
				break
		if(found < needed)
			return 0
		var/potential = FLOOR(found / needed, 1)
		highest_multiplier = highest_multiplier ? min(highest_multiplier, potential) : potential
	if(isolation_craft && length(available_items))
		return 0
	return highest_multiplier

/// Vibelin check_failure(): TRUE when the craft fails at its end.
/datum/container_craft/proc/check_failure(obj/item/crafter, mob/living/user)
	return FALSE

/datum/container_craft/proc/start_message(obj/item/crafter)
	crafter.visible_message(span_notice("The [LOWER_TEXT(name)] starts to cook."))

/datum/container_craft/proc/fail_message(obj/item/crafter)
	crafter.visible_message(span_warning("The [LOWER_TEXT(name)] stops cooking."))

/// Vibelin execute_craft_completion(): each time of the multiplier, the things and reagents of one craft are used up and the
/// product made.
/datum/container_craft/proc/execute_craft_completion(obj/item/crafter, mob/living/initiator, estimated_multiplier)
	var/datum/rogue_herb_numbers/numbers = rogue_herb_numbers()
	for(var/i in 1 to estimated_multiplier)
		var/list/stored_items = list()
		for(var/obj/item/item in crafter.contents)
			stored_items[item.type]++
		var/list/items_to_remove = list()
		var/list/obj/item/items_to_delete = list()
		var/list/passed_reagents = list()
		var/list/found_optional_requirements = list()
		var/list/found_optional_wildcards = list()
		var/list/found_optional_reagents = list()
		for(var/reagent in reagent_requirements)
			var/datum/reagent/reagent_found = crafter.reagents.has_reagent(reagent, reagent_requirements[reagent], check_subtypes = subtype_reagents_allowed)
			if(!reagent_found)
				return FALSE
			passed_reagents[reagent_found.type] = reagent_requirements[reagent] * reagent_consume_mod
		for(var/item_type in requirements)
			if(stored_items[item_type] < requirements[item_type])
				return FALSE
			items_to_remove[item_type] = requirements[item_type]
		for(var/wildcard in wildcard_requirements)
			var/items_found = 0
			var/amount_needed = wildcard_requirements[wildcard]
			for(var/obj/item/candidate in crafter.contents)
				if(items_found >= amount_needed)
					break
				if(istype(candidate, wildcard) && !(candidate in items_to_delete))
					items_to_delete += candidate
					items_found++
			if(items_found < amount_needed)
				return FALSE
		// The optionals, up to max_optionals: exact ones, then wildcards, then reagents (Vibelin's order).
		var/list/potential_optionals = list()
		for(var/opt_req in optional_requirements)
			if(stored_items[opt_req] >= optional_requirements[opt_req])
				potential_optionals += list(list("type" = "requirement", "path" = opt_req, "amount" = optional_requirements[opt_req]))
		for(var/opt_wildcard in optional_wildcard_requirements)
			var/remaining = optional_wildcard_requirements[opt_wildcard]
			for(var/obj/item/candidate in crafter.contents)
				if(remaining <= 0)
					break
				if(istype(candidate, opt_wildcard) && !(candidate in items_to_delete))
					potential_optionals += list(list("type" = "wildcard", "wildcard_type" = opt_wildcard, "item" = candidate))
					remaining--
		for(var/opt_reagent in optional_reagent_requirements)
			if(crafter.reagents.has_reagent(opt_reagent, optional_reagent_requirements[opt_reagent], check_subtypes = subtype_reagents_allowed))
				potential_optionals += list(list("type" = "reagent", "reagent" = opt_reagent, "amount" = optional_reagent_requirements[opt_reagent] * reagent_consume_mod))
		var/optionals_used = 0
		for(var/list/optional as anything in potential_optionals)
			if(max_optionals > 0 && optionals_used >= max_optionals)
				break
			switch(optional["type"])
				if("requirement")
					var/opt_req = optional["path"]
					found_optional_requirements[opt_req] = optional["amount"]
					items_to_remove[opt_req] += optional["amount"]
				if("wildcard")
					var/opt_wildcard = optional["wildcard_type"]
					var/obj/item/candidate = optional["item"]
					if(candidate in items_to_delete)
						continue
					if(!islist(found_optional_wildcards[opt_wildcard]))
						found_optional_wildcards[opt_wildcard] = list()
					found_optional_wildcards[opt_wildcard] += candidate
					items_to_delete += candidate
				if("reagent")
					found_optional_reagents[optional["reagent"]] = optional["amount"]
			optionals_used++
		for(var/reagent in passed_reagents)
			crafter.reagents.remove_reagent(reagent, passed_reagents[reagent])
		for(var/opt_reagent in found_optional_reagents)
			crafter.reagents.remove_reagent(opt_reagent, found_optional_reagents[opt_reagent], include_subtypes = subtype_reagents_allowed)
		for(var/item_type in items_to_remove)
			var/amount_to_remove = items_to_remove[item_type]
			for(var/obj/item/candidate in crafter.contents)
				if(amount_to_remove <= 0)
					break
				if(candidate.type == item_type && !(candidate in items_to_delete))
					items_to_delete += candidate
					amount_to_remove--
		create_item(crafter, initiator, found_optional_requirements, found_optional_wildcards, found_optional_reagents, items_to_delete)
		if(isliving(initiator) && used_skill)
			initiator.rogue_craft_experience(used_skill, initiator.rogue_stat(ROGUE_STAT_INTELLIGENCE) * numbers.xp_per_int)
		for(var/obj/item/used as anything in items_to_delete)
			qdel(used)
	var/turf/spot = get_turf(crafter)
	spot?.visible_message(span_green(complete_message))
	return TRUE

/// Vibelin create_item(): output_amount of the output, by the container. The module's food has no quality nor freshness of
/// Vibelin's, so an item comes as its type makes it.
/datum/container_craft/proc/create_item(obj/item/crafter, mob/living/initiator, list/found_optional_requirements, list/found_optional_wildcards, list/found_optional_reagents, list/removing_items)
	if(!output)
		return
	var/turf/spot = get_turf(crafter)
	for(var/j in 1 to output_amount)
		var/atom/created_output = new output(spot)
		after_craft(created_output, crafter, initiator, found_optional_requirements, found_optional_wildcards, found_optional_reagents, removing_items)

/// What a recipe does besides, with the optionals it found (Vibelin's extension point).
/datum/container_craft/proc/after_craft(atom/created_output, obj/item/crafter, mob/living/initiator, list/found_optional_requirements, list/found_optional_wildcards, list/found_optional_reagents, list/removing_items)
	return

// ---------------------------------------------------------------------------------------------------------------------------
// The recipes of the pot: boiling water (or what the recipe names) at the recipe's heat makes a reagent.

/datum/container_craft/cooking
	abstract_type = /datum/container_craft/cooking
	category = "Soups"
	crafting_time = 5 SECONDS
	reagent_requirements = list(/datum/reagent/water = 25)
	craft_verb = "cooking "
	required_container = /obj/item/reagent_containers/glass/bucket/pot
	/// The reagent the recipe makes.
	var/datum/reagent/created_reagent
	/// Units of the product per unit of the first reagent required.
	var/water_conversion = 1
	/// Units of the product when no reagent is required.
	var/created_amount = 0
	/// The heat of the pot the recipe needs, kelvin.
	var/required_chem_temp = 374
	/// The words before the optional things in the product's name ("with chunks of ...").
	var/wording_choice = "chunks of"

/datum/container_craft/cooking/craft_multiplier(obj/item/crafter, list/pathed_items)
	if(crafter.reagents.chem_temp < required_chem_temp)
		return 0
	return ..()

/datum/container_craft/cooking/check_failure(obj/item/crafter, mob/living/user)
	return crafter.reagents.chem_temp < required_chem_temp

/datum/container_craft/cooking/create_item(obj/item/crafter, mob/living/initiator, list/found_optional_requirements, list/found_optional_wildcards, list/found_optional_reagents, list/removing_items)
	if(!created_reagent)
		return ..()
	var/amount = created_amount
	if(length(reagent_requirements))
		var/first = reagent_requirements[1]
		amount = reagent_requirements[first] * water_conversion
	var/list/quality_data = list("quality" = calculate_reagent_quality(crafter, initiator))
	for(var/j in 1 to output_amount)
		crafter.reagents.add_reagent(created_reagent, amount, quality_data.Copy(), reagtemp = crafter.reagents.chem_temp)
		after_craft(null, crafter, initiator, found_optional_requirements, found_optional_wildcards, found_optional_reagents, removing_items)
	playsound(crafter, 'sound/effects/bubbles/bubbles.ogg', 30, TRUE)

/// Vibelin calculate_reagent_quality() (quality_calculator/cooking): the cook's skill, the best quality among the reagents in
/// the pot and the recipe's modifier, no higher than one over the skill; Vibelin's ingredient quality and freshness are none
/// here (the module's food has neither). COOK_QUALITY_NORMAL (1) at the least.
/datum/container_craft/cooking/proc/calculate_reagent_quality(obj/item/crafter, mob/living/initiator)
	var/datum/rogue_herb_numbers/numbers = rogue_herb_numbers()
	var/reagent_quality = 0
	for(var/datum/reagent/present as anything in crafter.reagents.reagent_list)
		if(present.volume > 0 && present.data && isnum(present.data["quality"]))
			reagent_quality = max(reagent_quality, present.data["quality"])
	var/skill = isliving(initiator) && used_skill ? initiator.rogue_skill_rank(used_skill) : 0
	var/quality = 1 + skill / ROGUE_RANK_LEGENDARY * numbers.quality_skill + reagent_quality * numbers.quality_reagent + quality_modifier * numbers.quality_recipe
	quality = min(numbers.quality_max, 1 + skill, quality)
	return clamp(quality, 1, numbers.quality_max)

/// Vibelin cooking after_craft(): the product is named after the optional things that went into it.
/datum/container_craft/cooking/after_craft(atom/created_output, obj/item/crafter, mob/living/initiator, list/found_optional_requirements, list/found_optional_wildcards, list/found_optional_reagents, list/removing_items)
	. = ..()
	if(!created_reagent || !length(found_optional_wildcards))
		return
	var/datum/reagent/found_product = crafter.reagents.has_reagent(created_reagent)
	if(!found_product)
		return
	var/list/names = list()
	for(var/wildcard_type in found_optional_wildcards)
		for(var/obj/item/ingredient as anything in found_optional_wildcards[wildcard_type])
			names += ingredient.name
	if(!length(names))
		return
	var/joined = jointext(names, " and ")
	found_product.name += " with [wording_choice] [joined]"
	found_product.taste_description += " with hints of [joined]"
	LAZYSET(found_product.data, "custom_name", found_product.name)
	LAZYSET(found_product.data, "custom_tastes", found_product.taste_description)

// ---------------------------------------------------------------------------------------------------------------------------
// One craft in progress (Vibelin's container_craft_operation), on a timer instead of SSprocessing.

/datum/container_craft_operation
	var/obj/item/crafter
	var/datum/container_craft/recipe
	var/mob/living/initiator
	var/estimated_multiplier = 1
	/// The things of the container this craft keeps for itself.
	var/list/obj/item/stored_items
	var/timer_id
	var/aborted = FALSE

/datum/container_craft_operation/New(obj/item/crafter, datum/container_craft/recipe, mob/living/initiator, estimated_multiplier, list/obj/item/reserved_items)
	src.crafter = crafter
	src.recipe = recipe
	src.initiator = initiator
	src.estimated_multiplier = estimated_multiplier
	stored_items = list()
	var/list/wildcard_paths = list()
	for(var/path in recipe.wildcard_requirements)
		wildcard_paths[path] = recipe.wildcard_requirements[path]
	for(var/path in recipe.optional_wildcard_requirements)
		wildcard_paths[path] = recipe.optional_wildcard_requirements[path]
	var/list/all_requirements = list()
	for(var/path in recipe.requirements)
		all_requirements[path] = recipe.requirements[path]
	for(var/path in recipe.optional_requirements)
		all_requirements[path] += recipe.optional_requirements[path]
	for(var/path in wildcard_paths)
		all_requirements[path] += wildcard_paths[path]
	for(var/requirement_path in all_requirements)
		var/needed = all_requirements[requirement_path] * estimated_multiplier
		var/reserved = 0
		var/is_wildcard = !isnull(wildcard_paths[requirement_path])
		for(var/obj/item/item in crafter.contents)
			if(reserved >= needed)
				break
			if((item in reserved_items) || (item in stored_items))
				continue
			if(is_wildcard ? istype(item, requirement_path) : item.type == requirement_path)
				stored_items += item
				reserved++
	recipe.start_message(crafter)
	timer_id = addtimer(CALLBACK(src, PROC_REF(complete_craft)), max(recipe.crafting_time, 1), TIMER_STOPPABLE)

/datum/container_craft_operation/proc/complete_craft()
	timer_id = null
	var/datum/component/container_craft/component = crafter?.GetComponent(/datum/component/container_craft)
	component?.operations -= src
	if(QDELETED(crafter))
		qdel(src)
		return
	for(var/obj/item/item as anything in stored_items)
		if(QDELETED(item) || item.loc != crafter)
			recipe.fail_message(crafter)
			qdel(src)
			return
	if(QDELETED(crafter) || recipe.check_failure(crafter, initiator))
		if(!QDELETED(crafter))
			recipe.fail_message(crafter)
		qdel(src)
		return
	var/mob/living/cook = initiator
	recipe.execute_craft_completion(crafter, cook, estimated_multiplier)
	qdel(src)
	component?.attempt_crafts(cook)

/datum/container_craft_operation/proc/abort_craft()
	if(aborted)
		return
	aborted = TRUE
	if(!QDELETED(crafter))
		recipe.fail_message(crafter)
	qdel(src)

/datum/container_craft_operation/Destroy()
	if(timer_id)
		deltimer(timer_id)
		timer_id = null
	var/datum/component/container_craft/component = crafter?.GetComponent(/datum/component/container_craft)
	component?.operations -= src
	crafter = null
	recipe = null
	initiator = null
	stored_items = null
	return ..()

// ---------------------------------------------------------------------------------------------------------------------------
// The component on the pot.

/datum/component/container_craft
	/// Recipe types tried first, then the fallbacks (craft_priority FALSE).
	var/list/viable_recipe_types
	var/list/fallback_recipe_types
	/// The heats at which some recipe can start, kelvin, lowest first: a change of the pot's heat over one of them tries again.
	var/list/start_temperatures
	/// The crafts cooking in the container now.
	var/list/datum/container_craft_operation/operations

/datum/component/container_craft/Initialize(list/recipes, temperature_listener = TRUE)
	if(!isitem(parent) || !length(recipes))
		return COMPONENT_INCOMPATIBLE
	viable_recipe_types = list()
	fallback_recipe_types = list()
	operations = list()
	var/list/temperatures = list()
	for(var/recipe in recipes)
		var/datum/container_craft/singleton = GLOB.container_craft_to_singleton[recipe]
		if(!singleton)
			continue
		if(singleton.craft_priority)
			viable_recipe_types += recipe
		else
			fallback_recipe_types += recipe
		if(istype(singleton, /datum/container_craft/cooking))
			var/datum/container_craft/cooking/cooking = singleton
			temperatures |= cooking.required_chem_temp
	start_temperatures = sortTim(temperatures, GLOBAL_PROC_REF(cmp_numeric_asc))
	var/obj/item/host = parent
	if(temperature_listener && host.reagents)
		RegisterSignal(host.reagents, COMSIG_REAGENTS_TEMP_CHANGE, PROC_REF(on_temperature))

/datum/component/container_craft/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND_SECONDARY, PROC_REF(on_secondary))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(parent, COMSIG_QDELETING, PROC_REF(on_deleting))

/datum/component/container_craft/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_ATOM_ATTACK_HAND_SECONDARY, COMSIG_ATOM_EXAMINE, COMSIG_QDELETING))
	var/obj/item/host = parent
	if(host.reagents)
		UnregisterSignal(host.reagents, COMSIG_REAGENTS_TEMP_CHANGE)

/datum/component/container_craft/Destroy(force)
	stop_all()
	return ..()

/datum/component/container_craft/proc/stop_all()
	for(var/datum/container_craft_operation/operation as anything in operations.Copy())
		operation.abort_craft()
	operations.Cut()

/// The things of the container that no craft keeps: type -> count.
/datum/component/container_craft/proc/free_items(obj/item/extra)
	var/obj/item/host = parent
	var/list/reserved = list()
	for(var/datum/container_craft_operation/operation as anything in operations)
		reserved |= operation.stored_items
	var/list/pathed = list()
	for(var/obj/item/item in host.contents)
		if(!(item in reserved))
			pathed[item.type]++
	if(extra)
		pathed[extra.type]++
	return pathed

/// The first recipe (priority ones first) that can be made of these things now, and how many times: list(recipe, multiplier).
/datum/component/container_craft/proc/find_recipe(list/pathed_items)
	var/obj/item/host = parent
	for(var/recipe in viable_recipe_types + fallback_recipe_types)
		var/datum/container_craft/singleton = GLOB.container_craft_to_singleton[recipe]
		var/multiplier = singleton?.craft_multiplier(host, pathed_items)
		if(multiplier >= 1)
			return list(singleton, multiplier)
	return null

/// Whether any recipe of the container takes this thing.
/datum/component/container_craft/proc/takes_item(obj/item/thing)
	for(var/recipe in viable_recipe_types + fallback_recipe_types)
		var/datum/container_craft/singleton = GLOB.container_craft_to_singleton[recipe]
		if(singleton?.takes_item(thing))
			return TRUE
	return FALSE

/// Vibelin attempt_crafts(): starts the first recipe the free things of the container make, if any.
/datum/component/container_craft/proc/attempt_crafts(mob/living/user)
	var/obj/item/host = parent
	if(QDELETED(host) || !length(host.contents) || !istype(host.loc, /obj/machinery/light/rogue/hearth))
		return
	var/list/found = find_recipe(free_items())
	if(!found)
		return
	var/datum/container_craft/recipe = found[1]
	if(!isliving(user))
		user = get_mob_by_ckey(host.fingerprintslast)
	var/list/reserved = list()
	for(var/datum/container_craft_operation/operation as anything in operations)
		reserved |= operation.stored_items
	operations += new /datum/container_craft_operation(host, recipe, user, found[2], reserved)

/datum/component/container_craft/proc/on_temperature(datum/reagents/source, new_temperature, old_temperature)
	SIGNAL_HANDLER
	if(isnull(old_temperature) || new_temperature <= old_temperature)
		return
	for(var/threshold in start_temperatures)
		if(threshold > new_temperature)
			return
		if(threshold > old_temperature)
			INVOKE_ASYNC(src, PROC_REF(attempt_crafts))
			return

/// Taken off the hearth, the pot stops cooking (Vibelin's cools and fails); set back on it, it tries again.
/datum/component/container_craft/proc/on_moved(atom/movable/source, atom/old_loc, dir, forced, list/old_locs)
	SIGNAL_HANDLER
	if(!istype(source.loc, /obj/machinery/light/rogue/hearth))
		stop_all()
	else if(source.loc != old_loc)
		INVOKE_ASYNC(src, PROC_REF(attempt_crafts))

/// A right click on the pot takes back what lies in it, the last thing first.
/datum/component/container_craft/proc/on_secondary(atom/source, mob/living/user, list/modifiers)
	SIGNAL_HANDLER
	var/obj/item/host = parent
	var/list/things = list()
	for(var/obj/item/item in host.contents)
		things += item
	if(!length(things) || !isliving(user) || !user.Adjacent(host))
		return NONE
	var/obj/item/taken = things[length(things)]
	for(var/datum/container_craft_operation/operation as anything in operations.Copy())
		if(taken in operation.stored_items)
			operation.abort_craft()
	if(!user.put_in_hands(taken))
		taken.forceMove(host.drop_location())
	to_chat(user, span_notice("I take [taken] out of [host]."))
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/container_craft/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	var/obj/item/host = parent
	var/list/names = list()
	for(var/obj/item/item in host.contents)
		names += item.name
	if(length(names))
		examine_list += span_notice("In it: [english_list(names)]. Right click to take a thing out.")
	if(length(operations))
		examine_list += span_notice("Something is cooking in it.")

/// The things in a destroyed pot fall out instead of going with it.
/datum/component/container_craft/proc/on_deleting(datum/source, force)
	SIGNAL_HANDLER
	stop_all()
	var/obj/item/host = parent
	var/atom/spot = host.drop_location()
	for(var/obj/item/item in host.contents)
		item.forceMove(spot)

/// The hearth's offer of a thing (rogue_container_craft_try()): a thing no pot recipe takes is not taken (NONE); a thing Ratwood's
/// stew, tallow or frying would take goes in only when a pot recipe starts with it there and then; any other goes in while the
/// pot has room, and the pot tries its recipes.
/datum/component/container_craft/proc/offer(mob/living/user, obj/item/tool)
	var/obj/item/host = parent
	if(!takes_item(tool))
		return NONE
	if(rogue_hearth_takes(tool) && !find_recipe(free_items(tool)))
		return NONE
	var/count = 0
	for(var/obj/item/item in host.contents)
		count++
	if(count >= rogue_herb_numbers().capacity)
		to_chat(user, span_warning("[host] is full."))
		return ITEM_INTERACT_BLOCKING
	if(!user.transferItemToLoc(tool, host))
		return ITEM_INTERACT_BLOCKING
	user.visible_message(span_info("[user] puts [tool] into [host]."), span_info("I put [tool] into [host]."))
	playsound(host, 'modular_redtard/survival/sound/fish_out.ogg', 20, TRUE)
	attempt_crafts(user)
	return ITEM_INTERACT_SUCCESS

/// Whether Ratwood's pot on the hearth already does something with the thing (survival/stews.dm pot_interaction(): tallow,
/// frying, a stew).
/proc/rogue_hearth_takes(obj/item/tool)
	var/obj/item/reagent_containers/food/food = tool
	if(istype(food) && (food.rogue_fat_yield || food.rogue_deep_fried_type))
		return TRUE
	return !!rogue_stew_recipe_for(tool)

/// The pot's recipes (Vibelin's pot takes every concrete recipe of /datum/container_craft/cooking whose container is a pot).
/proc/rogue_pot_recipes()
	var/static/list/recipes
	if(isnull(recipes))
		recipes = list()
		for(var/recipe in GLOB.container_craft_to_singleton)
			var/datum/container_craft/singleton = GLOB.container_craft_to_singleton[recipe]
			if(istype(singleton, /datum/container_craft/cooking) && ispath(singleton.required_container, /obj/item/reagent_containers/glass/bucket/pot))
				recipes += recipe
	return recipes

/// The hearth's way into the pot recipes (contract A2, survival/stews.dm pot_interaction() asks it first): NONE when the thing goes
/// into no recipe of the pot, so the hearth goes on to tallow, frying and stews as before.
/obj/item/reagent_containers/glass/bucket/pot/proc/rogue_container_craft_try(mob/living/user, obj/item/tool)
	if(!rogue_survival_enabled() || !istype(tool) || !isliving(user))
		return NONE
	var/datum/component/container_craft/crafter = GetComponent(/datum/component/container_craft)
	if(!crafter)
		var/list/recipes = rogue_pot_recipes()
		if(!length(recipes))
			return NONE
		crafter = AddComponent(/datum/component/container_craft, recipes, TRUE)
		if(!crafter)
			return NONE
	return crafter.offer(user, tool)

/// Vibelin's teas: sugar and milk that went in are in the tea's name.
/datum/container_craft/cooking/tea/after_craft(atom/created_output, obj/item/crafter, mob/living/initiator, list/found_optional_requirements, list/found_optional_wildcards, list/found_optional_reagents, list/removing_items)
	if(!length(found_optional_requirements) && !length(found_optional_reagents))
		return
	var/datum/reagent/found_product = crafter.reagents.has_reagent(created_reagent)
	if(!found_product)
		return
	var/list/extras = list()
	if(length(found_optional_requirements))
		extras += "sugar"
	if(length(found_optional_reagents))
		extras += "milk"
	found_product.name += " with [jointext(extras, " and ")]"
	LAZYSET(found_product.data, "custom_name", found_product.name)
