// The alchemical lab is the transmutation table on medieval maps: catalysts are stored in it (right click opens them), a
// click opens the window (RogueTransmutation.tsx) of transmutation and, while a seed item is clamped on it, of catalyzation.
// It stays the station of alchemy crafting as it was.

/obj/structure/fluff/alch
	/// The seed item clamped for catalyzation, held out of the world until the catalyst is made or the seed taken back.
	var/obj/item/rogue_seed
	/// The catalyst the seed is becoming.
	var/obj/item/alch/catalyst/rogue_seed_catalyst
	/// Who clamped the seed: only they work the puzzle while they are about.
	var/datum/weakref/rogue_seed_owner
	/// The steps set so far, 0 for an empty one.
	var/list/rogue_steps
	/// The last tried steps, for the hints.
	var/list/rogue_last_attempt
	/// Which recipes can be done from the window's last look around, and what was around.
	var/list/rogue_craftability
	var/rogue_craft_cache_key

/obj/structure/fluff/alch/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL || !rogue_survival_enabled())
		return
	create_storage(max_slots = rogue_value("trans_catalyst_slots"), max_specific_storage = WEIGHT_CLASS_TINY, canhold = list(/obj/item/alch/catalyst))
	atom_storage.attack_hand_interact = FALSE
	atom_storage.insert_on_attack = FALSE

/obj/structure/fluff/alch/Destroy()
	if(rogue_seed)
		rogue_seed.forceMove(drop_location())
		rogue_seed = null
	return ..()

/// For maps that place a lab made for transmutation; on Rockhill every alchemical lab is one.
/obj/structure/fluff/alch/trans
	name = "transmutation lab"
	icon = 'modular_redtard/items_azure/icons/roguetown/misc/alchemy.dmi'
	icon_state = "transgender"
	desc = "Metal and glass, porcelain and gilbranze, copper and bronze - a chorus for works, Great and Lesser."

/obj/structure/fluff/alch/examine(mob/user)
	. = ..()
	if(!atom_storage || !rogue_can_transmute(user))
		return
	. += span_info("Click to open the transmutation window. Catalysts stored here enable their recipes; right click shows them.")
	. += span_info("Use a seed item on it to start making a catalyst, then a catalyzing reagent once the steps are set.")

/// A click (TG attack_hand() -> interact()) opens the window for a transmuter; off medieval maps it stays TG's (nothing).
/obj/structure/fluff/alch/interact(mob/user)
	if(!atom_storage)
		return ..()
	add_fingerprint(user)
	if(!rogue_can_transmute(user))
		to_chat(user, span_warning("I have no idea how to use this."))
		return TRUE
	ui_interact(user)
	return TRUE

/obj/structure/fluff/alch/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!atom_storage)
		return NONE
	if(istype(tool, /obj/item/alch/catalyst))
		return atom_storage.attempt_insert(tool, user) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING
	if(!rogue_can_transmute(user))
		return NONE
	var/is_reagent = istype(tool, /obj/item/alch/catalyzation_reagent)
	var/obj/item/alch/catalyst/made = rogue_seed ? null : rogue_catalyst_for_seed(tool)
	if(!is_reagent && !made)
		return NONE
	if(user.rogue_learned_rank(ROGUE_ALCHEMY_SKILL) < min(rogue_value("trans_catalyst_rank"), ROGUE_RANK_LEGENDARY))
		to_chat(user, span_warning("I'm not quite skilled enough to create my own catalysts. It takes an alchemical expert to do so safely."))
		return ITEM_INTERACT_BLOCKING
	if(is_reagent)
		if(!rogue_seed)
			to_chat(user, span_warning("There is nothing clamped on [src] to work on."))
			return ITEM_INTERACT_BLOCKING
		if(!rogue_seed_worker(user))
			return ITEM_INTERACT_BLOCKING
		rogue_try_catalyst(user, tool)
		return ITEM_INTERACT_SUCCESS
	if(HAS_TRAIT(tool, TRAIT_NODROP))
		to_chat(user, span_warning("I can't get [tool] onto [src] for processing!"))
		return ITEM_INTERACT_BLOCKING
	var/obj/item/stack/pile = isstack(tool) ? tool : null
	if(pile?.amount > 1)
		tool = pile.split_stack(1)
		if(!tool)
			return ITEM_INTERACT_BLOCKING
	else if(!user.temporarilyRemoveItemFromInventory(tool))
		to_chat(user, span_warning("I can't get [tool] onto [src] for processing!"))
		return ITEM_INTERACT_BLOCKING
	tool.moveToNullspace()
	rogue_seed = tool
	rogue_seed_owner = WEAKREF(user)
	rogue_seed_catalyst = made
	rogue_steps = list()
	rogue_last_attempt = list()
	for(var/i in 1 to max(initial(made.rogue_difficulty), 1))
		rogue_steps += 0
		rogue_last_attempt += 0
	user.visible_message(span_notice("[user] places [tool] on [src], preparing to work!"), span_notice("I place [tool] on [src] and clamp it in place, preparing to work."))
	ui_interact(user)
	return ITEM_INTERACT_SUCCESS

/// Sprinkles a catalyzing reagent: right steps make the catalyst, wrong ones only light the hints.
/obj/structure/fluff/alch/proc/rogue_try_catalyst(mob/living/user, obj/item/reagent)
	if(rogue_steps.Find(0))
		to_chat(user, span_warning("I don't think this is the right number of steps for this..."))
		return
	var/list/answer = rogue_catalyst_answer(rogue_seed_catalyst)
	rogue_last_attempt = rogue_steps.Copy()
	var/matches = TRUE
	for(var/i in 1 to length(rogue_steps))
		if(rogue_steps[i] != answer[i])
			matches = FALSE
	qdel(reagent)
	if(!matches)
		to_chat(user, span_warning("I sprinkle the reagent over the catalyzation equipment, causing some of it to glow. Seems this setup won't do what I want..."))
		SStgui.update_uis(src)
		return
	var/list/titles = GLOB.rogue_catalyst_step_titles
	var/steps_desc = titles[rogue_steps[1]]
	for(var/i in 2 to length(rogue_steps))
		steps_desc += (i == length(rogue_steps) ? ", and " : ", ") + titles[rogue_steps[i]]
	var/obj/item/alch/catalyst/result = new rogue_seed_catalyst(loc)
	user.visible_message(span_notice("[user] transforms [rogue_seed] into [result]!"), span_notice("The reagent glows softly as I apply it. I carefully [steps_desc] [rogue_seed], transforming it into [result]!"))
	QDEL_NULL(rogue_seed)
	rogue_reset_catalyzation()

/// The puzzle is worked by whoever clamped the seed while they are about and alive; else by anyone.
/obj/structure/fluff/alch/proc/rogue_seed_worker(mob/living/user)
	var/mob/living/owner = rogue_seed_owner?.resolve()
	if(!owner || owner == user || owner.stat == DEAD || !(owner in viewers(src)))
		rogue_seed_owner = WEAKREF(user)
		return TRUE
	to_chat(user, span_warning("[owner] is working on [src]; best not meddle with it."))
	return FALSE

/obj/structure/fluff/alch/proc/rogue_reset_catalyzation()
	rogue_seed_owner = null
	rogue_seed_catalyst = null
	rogue_steps = null
	rogue_last_attempt = null
	SStgui.update_uis(src)

/// Hints of the last try, by step: 1 right, 0 used elsewhere, -1 not in the answer at all.
/obj/structure/fluff/alch/proc/rogue_attempt_marks()
	var/list/marks = new /list(length(rogue_last_attempt))
	var/list/answer = rogue_catalyst_answer(rogue_seed_catalyst)
	for(var/i in 1 to length(rogue_last_attempt))
		var/step = rogue_last_attempt[i]
		if(step)
			marks[i] = answer[i] == step ? 1 : (answer.Find(step) ? 0 : -1)
	return marks

/obj/structure/fluff/alch/ui_interact(mob/user, datum/tgui/ui)
	if(!atom_storage)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RogueTransmutation", name)
		ui.open()

/obj/structure/fluff/alch/ui_static_data(mob/user)
	var/list/data = list()
	var/list/recipes = list()
	for(var/datum/transmutation_recipe/recipe as anything in rogue_transmutation_recipes())
		if(!recipe.snowflake_hidden)
			recipes += list(recipe.cached_display_data)
	data["recipes"] = recipes
	data["step_titles"] = GLOB.rogue_catalyst_step_titles
	var/list/catalyst_info = list()
	for(var/obj/item/alch/catalyst/path as anything in subtypesof(/obj/item/alch/catalyst))
		var/obj/item/seed = initial(path.rogue_seed_item)
		catalyst_info += list(list("name" = initial(path.name), "seed" = seed ? initial(seed.name) : null, "difficulty" = initial(path.rogue_difficulty)))
	data["catalyst_info"] = catalyst_info
	data["lang"] = rogue_ui_lang(user.client)
	return data

/obj/structure/fluff/alch/ui_data(mob/user)
	var/list/data = list()
	var/list/catalysts = list()
	for(var/obj/item/alch/catalyst/stored in contents)
		catalysts |= stored.name
	data["catalysts"] = catalysts
	data["seed"] = rogue_seed?.name
	if(rogue_seed)
		data["catalyst"] = initial(rogue_seed_catalyst.name)
		data["steps"] = rogue_steps
		data["history"] = rogue_last_attempt
		data["marks"] = rogue_attempt_marks()
	if(isliving(user))
		data["craftability"] = rogue_craftability_for(user)
	return data

/// Which recipes the user could do with what is around them now; looked again only when that changes.
/obj/structure/fluff/alch/proc/rogue_craftability_for(mob/living/user)
	var/list/around = rogue_transmutation_environment(user)
	var/list/refs = list(REF(user))
	for(var/obj/item/thing as anything in around)
		refs += REF(thing)
	for(var/obj/item/alch/catalyst/stored in contents)
		refs += REF(stored)
	var/key = jointext(refs, ",")
	if(key == rogue_craft_cache_key && rogue_craftability)
		return rogue_craftability
	var/list/craftability = list()
	for(var/datum/transmutation_recipe/recipe as anything in rogue_transmutation_recipes())
		var/list/ingredients = rogue_gather_ingredients(recipe, around)
		craftability["[recipe.type]"] = islist(ingredients) && islist(rogue_gather_materia(recipe, ingredients, around)) && !!rogue_stored_catalyst(recipe)
	rogue_craft_cache_key = key
	rogue_craftability = craftability
	return craftability

/obj/structure/fluff/alch/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/living/user = usr
	if(!istype(user) || !rogue_can_transmute(user))
		return
	switch(action)
		if("craft")
			var/path = text2path(params["path"])
			var/amount = clamp(text2num(params["amount"]) || 1, 1, max(rogue_value("trans_auto_limit"), 1))
			INVOKE_ASYNC(src, PROC_REF(rogue_transmute), user, path, amount, !!params["auto"])
			return TRUE
		if("add_step")
			var/step = text2num(params["id"])
			if(rogue_seed && step >= 1 && step <= length(GLOB.rogue_catalyst_step_titles) && rogue_seed_worker(user))
				var/index = rogue_steps.Find(0)
				if(index)
					rogue_steps[index] = step
			return TRUE
		if("del_step")
			var/index = text2num(params["id"])
			if(rogue_seed && index >= 1 && index <= length(rogue_steps) && rogue_seed_worker(user))
				rogue_steps[index] = 0
			return TRUE
		if("detach")
			if(rogue_seed && user.Adjacent(src) && rogue_seed_worker(user))
				var/obj/item/seed = rogue_seed
				rogue_seed = null
				seed.forceMove(drop_location())
				user.put_in_hands(seed)
				to_chat(user, span_notice("I carefully detach [seed] from [src]."))
				rogue_reset_catalyzation()
			return TRUE

/// Transmutes a recipe amount times, or until it fails with auto.
/obj/structure/fluff/alch/proc/rogue_transmute(mob/living/user, path, amount, auto)
	if(!ispath(path, /datum/transmutation_recipe) || !user.Adjacent(src))
		return
	var/datum/transmutation_recipe/recipe
	for(var/datum/transmutation_recipe/candidate as anything in rogue_transmutation_recipes())
		if(candidate.type == path)
			recipe = candidate
			break
	if(!recipe)
		return
	var/limit = auto ? rogue_value("trans_auto_limit") : amount
	for(var/i in 1 to limit)
		if(!rogue_transmute_once(user, recipe, auto))
			return

/obj/structure/fluff/alch/proc/rogue_stored_catalyst(datum/transmutation_recipe/recipe)
	return locate(recipe.catalyst) in contents

/// One transmutation; auto (until it fails) never takes a recipe's rule-taken item from the transmuter's hands or pockets.
/obj/structure/fluff/alch/proc/rogue_transmute_once(mob/living/user, datum/transmutation_recipe/recipe, auto = FALSE)
	if(!rogue_stored_catalyst(recipe))
		var/obj/item/catalyst_path = recipe.catalyst
		to_chat(user, span_warning("Lacking \a [initial(catalyst_path.name)] to craft!"))
		return FALSE
	if(HAS_TRAIT(user, TRAIT_CURSE_MALUM))
		to_chat(user, span_warning("Your cursed hands tremble and fail to craft... Malum forbids it."))
		return FALSE
	if(DOING_INTERACTION(user, "rogue_transmute"))
		return FALSE
	if(!rogue_can_transmute(user) || user.rogue_learned_rank(ROGUE_ALCHEMY_SKILL) < recipe.skill_required)
		to_chat(user, span_warning("I'm not experienced enough with transmutation to craft this!"))
		return FALSE
	var/blocked = recipe.execution_blocked(user)
	if(blocked)
		to_chat(user, span_warning(blocked))
		return FALSE
	var/list/around = rogue_transmutation_environment(user)
	var/list/ingredients = rogue_gather_ingredients(recipe, around, auto)
	if(!ingredients)
		to_chat(user, span_warning("Not enough items to craft!"))
		return FALSE
	if(!rogue_gather_materia(recipe, ingredients, around))
		to_chat(user, span_warning("Missing <i>prima materia</i> to craft!"))
		return FALSE
	playsound(loc, 'sound/items/paper_flip.ogg', 50, TRUE)
	if(!do_after(user, rogue_value("trans_craft_time"), src, interaction_key = "rogue_transmute"))
		to_chat(user, span_warning("Must stay still to craft!"))
		return FALSE
	around = rogue_transmutation_environment(user)
	ingredients = rogue_gather_ingredients(recipe, around, auto)
	if(!ingredients)
		to_chat(user, span_warning("Not enough items to craft!"))
		return FALSE
	var/list/materia = rogue_gather_materia(recipe, ingredients, around)
	if(!materia)
		to_chat(user, span_warning("Missing <i>prima materia</i> to craft!"))
		return FALSE
	recipe.create_outputs(user, ingredients, materia, src)
	var/experience = user.rogue_stat(ROGUE_STAT_INTELLIGENCE) * rogue_value("trans_xp_per_int") + recipe.skill_required * rogue_value("trans_xp_per_rank")
	if(experience > 0)
		user.rogue_craft_experience(ROGUE_ALCHEMY_SKILL, experience)
	return TRUE

/// What the transmuter can use: held items, pockets and the loose items on the turfs next to them; not catalysts.
/obj/structure/fluff/alch/proc/rogue_transmutation_environment(mob/living/user)
	. = list()
	for(var/obj/item/held in user.held_items)
		. += held
	for(var/slot in list(ITEM_SLOT_LPOCKET, ITEM_SLOT_RPOCKET))
		var/obj/item/pocket = user.get_item_by_slot(slot)
		if(pocket)
			. += pocket
	if(isturf(user.loc))
		for(var/turf/near in RANGE_TURFS(1, user))
			if(!near.Adjacent(user))
				continue
			for(var/obj/item/thing in near)
				. += thing
	for(var/obj/item/thing as anything in .)
		if(istype(thing, /obj/item/alch/catalyst) || (thing.flags_1 & HOLOGRAM_1) || (thing.item_flags & ABSTRACT) || thing.anchored)
			. -= thing

/// The input path an item counts as, or null.
/obj/structure/fluff/alch/proc/rogue_find_in_reqs(obj/item/thing, list/reqs, subtypes)
	for(var/path in reqs)
		if(subtypes ? istype(thing, path) : thing.type == path)
			return path
		if(ispath(path, /obj/item/rogueore/gold) && istype(thing, /obj/item/goldslag))
			return path

/// The inputs of a recipe from what is around, items without the recipe's aspects first; null if short. Loose_only takes
/// a rule-taken item only off the floor.
/obj/structure/fluff/alch/proc/rogue_gather_ingredients(datum/transmutation_recipe/recipe, list/around, loose_only = FALSE)
	var/list/needed = list()
	for(var/path in recipe.input_items)
		needed[path] = recipe.input_items[path] || 1
	var/list/candidates = list()
	for(var/obj/item/thing as anything in around)
		if(recipe.validate_ingredient(thing) && (!loose_only || isturf(thing.loc)))
			return list(thing)
		if(!recipe.rogue_rule_only && rogue_find_in_reqs(thing, needed, recipe.subtype_reqs))
			candidates += thing
	if(recipe.rogue_rule_only)
		return null
	var/list/ingredients = list()
	var/list/with_materia = list()
	for(var/obj/item/thing as anything in candidates)
		var/used_as = rogue_find_in_reqs(thing, needed, recipe.subtype_reqs)
		if(needed[used_as] <= 0)
			continue
		var/list/aspects = rogue_materia_of(thing)
		if(length(aspects & recipe.materia_aspects))
			with_materia += thing
			continue
		ingredients += thing
		needed[used_as] -= 1
	for(var/obj/item/thing as anything in with_materia)
		var/used_as = rogue_find_in_reqs(thing, needed, recipe.subtype_reqs)
		if(needed[used_as] <= 0)
			continue
		ingredients += thing
		needed[used_as] -= 1
	for(var/path in needed)
		if(needed[path] > 0)
			return null
	return ingredients

/// Items around, other than the inputs, that bear every aspect the recipe needs; null if one is missing.
/obj/structure/fluff/alch/proc/rogue_gather_materia(datum/transmutation_recipe/recipe, list/ingredients, list/around)
	var/list/wanted = recipe.materia_aspects.Copy()
	var/list/used = list()
	if(!length(wanted))
		return used
	for(var/obj/item/thing as anything in (around - ingredients))
		if(!recipe.allow_output_materia && recipe.output_items[thing.type])
			continue
		var/list/aspects = rogue_materia_of(thing)
		if(!length(aspects & wanted))
			continue
		used |= thing
		wanted -= aspects
		if(!length(wanted))
			return used
	return null
