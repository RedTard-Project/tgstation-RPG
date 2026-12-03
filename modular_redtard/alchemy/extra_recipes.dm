// Cauldron recipes on the bases of brewing.dm for the reagents the generated essence recipes do not make: the potions of traits,
// the potion of restoration, the elixir of restoring, and five brews of old that the essences took away. Each takes its own set
// of essences (no other recipe takes the same ones), the rank of Alchemy is that of the recipe of old, the units are one batch.

/datum/alch_cauldron_recipe/restoration_potion
	recipe_name = "Elixir of Restoration"
	smells_like = "fizzling berries"
	output_reagents = list(/datum/reagent/medicine/restoration = 25)
	required_essences = list(/datum/thaumaturgical_essence/life = 9, /datum/thaumaturgical_essence/energia = 9, /datum/thaumaturgical_essence/cycle = 5)
	skill_required = ROGUE_RANK_EXPERT

/datum/alch_cauldron_recipe/nitevision_elixir
	recipe_name = "Nocsight Elixir"
	smells_like = "crisp nite air"
	output_reagents = list(/datum/reagent/medicine/trait/nitevision = 25)
	required_essences = list(/datum/thaumaturgical_essence/light = 9, /datum/thaumaturgical_essence/void = 9, /datum/thaumaturgical_essence/magic = 5)
	skill_required = ROGUE_RANK_JOURNEYMAN

/datum/alch_cauldron_recipe/sleep_draught
	recipe_name = "Restful Draught"
	smells_like = "calming florescence"
	output_reagents = list(/datum/reagent/medicine/trait/sleepdraught = 25)
	required_essences = list(/datum/thaumaturgical_essence/life = 9, /datum/thaumaturgical_essence/cycle = 9, /datum/thaumaturgical_essence/void = 5)
	skill_required = ROGUE_RANK_JOURNEYMAN

/datum/alch_cauldron_recipe/waterbreathing_elixir
	recipe_name = "Elixir of Hadal Grace"
	smells_like = "the sea"
	output_reagents = list(/datum/reagent/medicine/trait/waterbreathing = 25)
	required_essences = list(/datum/thaumaturgical_essence/water = 12, /datum/thaumaturgical_essence/air = 9, /datum/thaumaturgical_essence/life = 5)
	skill_required = ROGUE_RANK_JOURNEYMAN

/datum/alch_cauldron_recipe/nutrient_draught
	recipe_name = "Nourishing Draught"
	smells_like = "fulfillment"
	output_reagents = list(/datum/reagent/medicine/trait/nutrientslurry = 25)
	required_essences = list(/datum/thaumaturgical_essence/life = 12, /datum/thaumaturgical_essence/water = 9, /datum/thaumaturgical_essence/energia = 5)
	skill_required = ROGUE_RANK_JOURNEYMAN

/datum/alch_cauldron_recipe/ravenous_elixir
	recipe_name = "Ravenous Elixir"
	smells_like = "raw meat"
	output_reagents = list(/datum/reagent/medicine/trait/ravenous = 25)
	required_essences = list(/datum/thaumaturgical_essence/life = 9, /datum/thaumaturgical_essence/chaos = 9, /datum/thaumaturgical_essence/death = 5)
	skill_required = ROGUE_RANK_JOURNEYMAN

/datum/alch_cauldron_recipe/numbness_draught
	recipe_name = "Draught of Numbness"
	smells_like = "tingly absence"
	output_reagents = list(/datum/reagent/medicine/trait/antidepressants = 25)
	required_essences = list(/datum/thaumaturgical_essence/void = 9, /datum/thaumaturgical_essence/order = 9, /datum/thaumaturgical_essence/life = 5)
	skill_required = ROGUE_RANK_JOURNEYMAN

/datum/alch_cauldron_recipe/stress_toxin
	recipe_name = "Stress Toxin"
	smells_like = "paranoia"
	output_reagents = list(/datum/reagent/medicine/trait/negative/prodepressants = 10)
	required_essences = list(/datum/thaumaturgical_essence/chaos = 9, /datum/thaumaturgical_essence/void = 9, /datum/thaumaturgical_essence/poison = 5)
	skill_required = ROGUE_RANK_EXPERT

/datum/alch_cauldron_recipe/restless_toxin
	recipe_name = "Restless Toxin"
	smells_like = "lightning"
	output_reagents = list(/datum/reagent/medicine/trait/negative/evilcaffiene = 10)
	required_essences = list(/datum/thaumaturgical_essence/energia = 12, /datum/thaumaturgical_essence/air = 9, /datum/thaumaturgical_essence/chaos = 5)
	skill_required = ROGUE_RANK_EXPERT

/datum/alch_cauldron_recipe/jesters_bane
	recipe_name = "Xylix's Bane"
	smells_like = "whimsy"
	output_reagents = list(/datum/reagent/medicine/trait/negative/funnyvoice = 10)
	required_essences = list(/datum/thaumaturgical_essence/chaos = 9, /datum/thaumaturgical_essence/air = 9, /datum/thaumaturgical_essence/magic = 5)
	skill_required = ROGUE_RANK_EXPERT

/datum/alch_cauldron_recipe/repair_elixir
	recipe_name = "Elixir of Restoring"
	smells_like = "mending"
	output_reagents = list(/datum/reagent/repairelixir = 25)
	required_essences = list(/datum/thaumaturgical_essence/order = 9, /datum/thaumaturgical_essence/earth = 9, /datum/thaumaturgical_essence/cycle = 5)

/datum/alch_cauldron_recipe/strong_antidote
	recipe_name = "Antidote (Strong)"
	smells_like = "purity"
	output_reagents = list(/datum/reagent/medicine/strong_antidote = 25)
	required_essences = list(/datum/thaumaturgical_essence/life = 12, /datum/thaumaturgical_essence/light = 9, /datum/thaumaturgical_essence/order = 5)

/datum/alch_cauldron_recipe/temp_potion
	recipe_name = "Potion of Equilibrium"
	smells_like = "spring time"
	output_reagents = list(/datum/reagent/buff/temperature_normalize = 25)
	required_essences = list(/datum/thaumaturgical_essence/fire = 9, /datum/thaumaturgical_essence/frost = 9, /datum/thaumaturgical_essence/order = 9)
	skill_required = ROGUE_RANK_EXPERT

/datum/alch_cauldron_recipe/fire_potion
	recipe_name = "Potion of Fire Warding"
	smells_like = "authority"
	output_reagents = list(/datum/reagent/fire_resist = 25)
	required_essences = list(/datum/thaumaturgical_essence/fire = 12, /datum/thaumaturgical_essence/order = 9, /datum/thaumaturgical_essence/magic = 9)
	skill_required = ROGUE_RANK_MASTER

/datum/alch_cauldron_recipe/deadite_rot
	recipe_name = "Concentrated Rot"
	smells_like = "rotten flesh"
	output_reagents = list(/datum/reagent/deaditerot = 10)
	required_essences = list(/datum/thaumaturgical_essence/death = 15, /datum/thaumaturgical_essence/cycle = 9, /datum/thaumaturgical_essence/poison = 5)
	skill_required = ROGUE_RANK_MASTER

/datum/alch_cauldron_recipe/aphrodisiac
	recipe_name = "Aphrodisiac Wine"
	smells_like = "ardent sweetness"
	output_reagents = list(/datum/reagent/consumable/ethanol/beer/emberwine = 15)
	required_essences = list(/datum/thaumaturgical_essence/fire = 9, /datum/thaumaturgical_essence/life = 5, /datum/thaumaturgical_essence/energia = 9)
