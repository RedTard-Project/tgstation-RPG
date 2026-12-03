// Transmutation at the alchemical lab: a stored catalyst enables a family of recipes; a recipe turns input items into
// output items and needs, besides the inputs, nearby items that bear its aspects of prima materia. The recipes, the aspects,
// the catalysts' data and the aspects of item types are data (alchemy/transmutation/data/, written by
// tools/port_transmutation.py); this file holds the bases, the lab is alchemy/transmutation/table.dm.

/// Rank names of the alchemy skill, by rank + 1 (ROGUE_RANK_*), as the window and the guide show them.
GLOBAL_LIST_INIT(rogue_transmutation_rank_names, list("None", "Novice", "Apprentice", "Journeyman", "Expert", "Master", "Legendary"))

/// Item type -> list of /datum/materia_aspect paths, for the types that set them; a type inherits its nearest parent's entry
/// (rogue_materia_of()). Built by the data file (rogue_build_materia_table()).
GLOBAL_LIST_INIT(rogue_materia_table, rogue_build_materia_table())
/// Clothing type -> aspects, by exact type, where the clothing rule of rogue_materia_of() would give others.
GLOBAL_LIST_INIT(rogue_clothing_materia_table, rogue_build_clothing_materia_table())
/// Resolved aspects by item type, the walk up the parents done once a type.
GLOBAL_LIST_EMPTY(rogue_materia_cache)
/// Every transmutation recipe, one instance a type (rogue_transmutation_recipes()).
GLOBAL_LIST(rogue_transmutation_recipe_list)
/// The five kinds of step of a catalyzation puzzle, as the message names them.
GLOBAL_LIST_INIT(rogue_catalyst_step_titles, list("harmonize", "sanguinate", "raefy", "platonize", "distill"))
/// Catalyst type -> the steps of its catalyzation puzzle this round, rolled the first time it is asked.
GLOBAL_LIST_EMPTY(rogue_catalyst_answers)

/// An aspect of prima materia: a name and a description; an item bears aspects by its type (GLOB.rogue_materia_table).
/datum/materia_aspect
	var/name = "Prima Materia"
	var/desc = ""
	/// The cheapest known source of the aspect, for the guide.
	var/obj/item/cheapest_known_source

/datum/transmutation_recipe
	abstract_type = /datum/transmutation_recipe
	var/name = ""
	/// A line of special conditions for the guide and the window (a recipe only done at night).
	var/snowflake_desc
	/// The window's group; one a catalyst.
	var/category = "Basic Transmutation"
	/// The catalyst that must be stored in the lab; it is not consumed.
	var/obj/item/catalyst = /obj/item/alch/catalyst
	/// The alchemy rank the recipe needs, ROGUE_RANK_*: a hard requirement.
	var/skill_required = ROGUE_RANK_JOURNEYMAN
	/// Aspects some other nearby item must bear, one item may cover several; it is consumed.
	var/list/materia_aspects = list()
	/// Inputs, path = count.
	var/list/input_items = list()
	/// Outputs, path = count.
	var/list/output_items = list()
	/// Subtypes of an input path count as that input.
	var/subtype_reqs = TRUE
	/// Not listed in the window.
	var/snowflake_hidden = FALSE
	/// The outputs keep their worth; otherwise transmuted things sell for nothing.
	var/unique_sellable = FALSE
	/// Outputs may be eaten for their aspects (stone to coal may not eat coal for its earth, unless this is set).
	var/allow_output_materia = FALSE
	/// Takes only what validate_ingredient() accepts, never its inputs by path.
	var/rogue_rule_only = FALSE
	/// A mechanics number that sets the count of every output instead of output_items (gold and silver: 0 turns the recipe off).
	var/rogue_output_value
	/// The name of the first output, for the message.
	var/result_name
	/// What the window shows of the recipe, built once.
	var/list/cached_display_data

/datum/transmutation_recipe/New()
	. = ..()
	if(!result_name && length(output_items))
		var/obj/item/path = output_items[1]
		result_name = initial(path.name)

/// Every recipe, one instance a type, display data built.
/proc/rogue_transmutation_recipes()
	if(!GLOB.rogue_transmutation_recipe_list)
		var/list/made = list()
		for(var/path in subtypesof(/datum/transmutation_recipe))
			var/datum/transmutation_recipe/recipe = path
			if(initial(recipe.abstract_type) == path)
				continue
			recipe = new path
			if(!recipe.name)
				qdel(recipe)
				continue
			recipe.build_display_cache()
			made += recipe
		GLOB.rogue_transmutation_recipe_list = made
	return GLOB.rogue_transmutation_recipe_list

/// The steps of a catalyst's puzzle this round: its difficulty in steps, each one of five, no two in a row alike.
/proc/rogue_catalyst_answer(obj/item/alch/catalyst/path)
	var/list/answer = GLOB.rogue_catalyst_answers[path]
	if(!answer)
		answer = list()
		var/last = 0
		for(var/i in 1 to max(initial(path.rogue_difficulty), 1))
			var/picked
			do
				picked = rand(1, length(GLOB.rogue_catalyst_step_titles))
			while(picked == last)
			answer += picked
			last = picked
		GLOB.rogue_catalyst_answers[path] = answer
	return answer

/// The aspects of prima materia an item bears: its type's entry in GLOB.rogue_materia_table or its nearest parent's; clothing
/// with none takes its row of GLOB.rogue_clothing_materia_table, else defense if a smith mends it, plant if sewn, else animal.
/proc/rogue_materia_of(obj/item/thing)
	if(!istype(thing))
		return list()
	var/list/found = GLOB.rogue_materia_cache[thing.type]
	if(found)
		return found
	var/path = thing.type
	while(path && path != /obj/item)
		found = GLOB.rogue_materia_table[path]
		if(found)
			break
		var/text = "[path]"
		path = text2path(copytext(text, 1, findlasttext(text, "/")))
	if(!found)
		found = GLOB.rogue_clothing_materia_table[thing.type]
	if(!found)
		found = list()
		if(istype(thing, /obj/item/clothing))
			if(thing.anvilrepair)
				found = list(/datum/materia_aspect/defense)
			else if(thing.sewrepair)
				found = list(/datum/materia_aspect/plant)
			else
				found = list(/datum/materia_aspect/animal)
	GLOB.rogue_materia_cache[thing.type] = found
	return found

/// Who may transmute: an alchemy expert who is also a magic user.
/proc/rogue_can_transmute(mob/user)
	return isliving(user) && HAS_TRAIT(user, TRAIT_ALCHEMY_EXPERT) && HAS_TRAIT(user, TRAIT_ARCYNE)

/// A transmuter sees the aspects of what they examine.
/obj/item/examine(mob/user)
	. = ..()
	if(!rogue_survival_enabled() || !rogue_can_transmute(user))
		return
	var/list/aspects = rogue_materia_of(src)
	if(!length(aspects))
		return
	var/list/names = list()
	for(var/datum/materia_aspect/aspect as anything in aspects)
		names += initial(aspect.name)
	. += span_info("Prima materia: [english_list(names)].")

/// FALSE lets the recipe go on; a message fails it with that message.
/datum/transmutation_recipe/proc/execution_blocked(mob/user)
	if(rogue_output_value && rogue_value(rogue_output_value) <= 0)
		return "This work cannot be done in these lands."
	return FALSE

/// TRUE for an item this recipe takes by a rule of its own instead of its inputs.
/datum/transmutation_recipe/proc/validate_ingredient(obj/item/thing)
	return FALSE

/// The count of an output path.
/datum/transmutation_recipe/proc/output_count(path)
	return rogue_output_value ? max(round(rogue_value(rogue_output_value)), 0) : output_items[path]

/obj/item
	/// Made by transmutation: sells for nothing, nor does what it is smelted, ground or melted into.
	var/rogue_transmuted = FALSE

/// Marks the thing as transmuted: it sells for nothing.
/obj/item/proc/rogue_mark_transmuted()
	sellprice = 0
	static_price = TRUE
	rogue_transmuted = TRUE

/// Passes a transmuted thing's worthlessness on to what it is turned into.
/obj/item/proc/rogue_pass_transmuted(obj/item/made)
	if(rogue_transmuted && istype(made))
		made.rogue_mark_transmuted()

/// Uses up one of a thing: one off a pile, or the whole thing.
/proc/rogue_consume_one(obj/item/used)
	if(isstack(used))
		var/obj/item/stack/pile = used
		if(pile.amount > 1)
			pile.use(1)
			return
	qdel(used)

/// Deletes the inputs and the materia (one off a pile) and makes the outputs at the lab.
/datum/transmutation_recipe/proc/create_outputs(mob/living/user, list/ingredients, list/materia_ingredients, obj/structure/fluff/alch/lab)
	for(var/obj/item/used in (ingredients | materia_ingredients))
		rogue_consume_one(used)
	var/rank = user.rogue_learned_rank(ROGUE_ALCHEMY_SKILL)
	var/plural = FALSE
	for(var/path in output_items)
		for(var/i in 1 to output_count(path))
			var/obj/item/made = new path(lab.loc)
			plural = plural || made.gender == PLURAL
			made.add_fingerprint(user)
			rogue_finish_output(made, rank)
	user.visible_message(span_notice("[user] transmutes [plural ? "some" : "a"] [result_name]!"), span_notice("I transmute [plural ? "some" : "a"] [result_name]!"))

/// A made thing takes a quality by the transmuter's rank and, unless the recipe is sellable, sells for nothing.
/datum/transmutation_recipe/proc/rogue_finish_output(obj/item/made, rank)
	if(made.rogue_has_quality)
		made.rogue_apply_craft_quality(rogue_roll_tier(GLOB.rogue_craft_quality_odds, rank))
	if(!unique_sellable)
		made.rogue_mark_transmuted()

/// What the window shows of the recipe.
/datum/transmutation_recipe/proc/build_display_cache()
	var/list/data = list()
	data["name"] = name
	data["path"] = "[type]"
	data["category"] = category
	var/obj/item/catalyst_path = catalyst
	data["catalyst"] = initial(catalyst_path.name)
	var/list/inputs = list()
	for(var/obj/item/path as anything in input_items)
		inputs += "[input_items[path] || 1] [initial(path.name)]"
	data["inputs"] = inputs
	var/list/outputs = list()
	for(var/obj/item/path as anything in output_items)
		outputs += "[rogue_output_value ? "?" : output_items[path]] [initial(path.name)]"
	data["outputs"] = outputs
	var/list/materia = list()
	for(var/datum/materia_aspect/aspect as anything in materia_aspects)
		materia += list(list("name" = initial(aspect.name), "desc" = initial(aspect.desc)))
	data["materia"] = materia
	data["skill"] = GLOB.rogue_transmutation_rank_names[clamp(skill_required, ROGUE_RANK_NONE, ROGUE_RANK_LEGENDARY) + 1]
	data["note"] = snowflake_desc
	data["sellable"] = unique_sellable
	cached_display_data = data
