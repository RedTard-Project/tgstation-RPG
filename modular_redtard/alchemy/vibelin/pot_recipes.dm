// Written by modular_redtard/tools/port_vibelin_alchemy.py from Vibelin (Vanderlin); do not edit by hand.
// Values of vars only: the bases and every proc are the module's alchemy code (see BASES in the script).
// Pot recipes (Vibelin container_craft cooking_pot/: herbal, oils, poisons, and the pot dishes of block H2) on the base of alchemy/herbal_pot.dm.

/datum/container_craft/cooking/borowiki_stew
	name = "Borowiki Stew"
	created_reagent = /datum/reagent/consumable/soup/stew/borowiki
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/mushroom/borowiki = 1)
	optional_wildcard_requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/vegetable = 3)
	max_optionals = 3
	crafting_time = 400

/datum/container_craft/cooking/deep_fry
	abstract_type = /datum/container_craft/cooking/deep_fry

/datum/container_craft/cooking/deep_fry/cutlet
	name = "Tender Birdmeat"
	output = /obj/item/reagent_containers/food/snacks/rogue/meat/chickentender
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/meat/poultry/cutlet/coated = 1)
	reagent_requirements = list(/datum/reagent/consumable/oil/tallow = 100)
	reagent_consume_mod = 0.1
	category = "Deep Frying"
	craft_verb = "fries "

/datum/container_craft/cooking/herbal_oil
	abstract_type = /datum/container_craft/cooking/herbal_oil

/datum/container_craft/cooking/herbal_oil/mentha_oil
	name = "Mentha Cooling Oil"
	created_reagent = /datum/reagent/medicine/herbal/mentha_oil
	output_amount = 25
	water_conversion = 1
	requirements = list(/obj/item/alch/mentha = 2, /obj/item/alch/euphrasia = 1)
	reagent_requirements = list(/datum/reagent/consumable/ethanol = 30)
	subtype_reagents_allowed = TRUE
	crafting_time = 250
	required_chem_temp = 300
	category = "Herbal Oils"
	complete_message = "The oil glistens with herbal essence!"
	wording_choice = "essence of"
	craft_verb = "infusing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 1

/datum/container_craft/cooking/herbal_oil/rosa_oil
	name = "Rosa Perfume Oil"
	created_reagent = /datum/reagent/consumable/herbal/rosa_oil
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/alch/rosa = 3)
	reagent_requirements = list(/datum/reagent/consumable/ethanol = 30)
	subtype_reagents_allowed = TRUE
	crafting_time = 250
	required_chem_temp = 300
	category = "Herbal Oils"
	complete_message = "The oil glistens with herbal essence!"
	wording_choice = "essence of"
	craft_verb = "infusing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 1

/datum/container_craft/cooking/herbal_salve
	abstract_type = /datum/container_craft/cooking/herbal_salve

/datum/container_craft/cooking/herbal_salve/calendula_salve
	name = "Calendula Salve"
	created_reagent = /datum/reagent/medicine/herbal/calendula_salve
	water_conversion = 1
	requirements = list(/obj/item/alch/calendula = 3)
	reagent_requirements = list(/datum/reagent/consumable/ethanol = 20)
	subtype_reagents_allowed = TRUE
	crafting_time = 150
	required_chem_temp = 320
	category = "Herbal Remedies"
	complete_message = "The herbal salve looks ready!"
	wording_choice = "petals of"
	craft_verb = "preparing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.9

/datum/container_craft/cooking/herbal_salve/paris_poultice
	name = "Paris Numbing Poultice"
	created_reagent = /datum/reagent/medicine/herbal/paris_poultice
	water_conversion = 1
	requirements = list(/obj/item/alch/paris = 2, /obj/item/alch/calendula = 1)
	reagent_requirements = list(/datum/reagent/consumable/ethanol = 20)
	subtype_reagents_allowed = TRUE
	crafting_time = 180
	required_chem_temp = 320
	category = "Herbal Remedies"
	complete_message = "The poultice looks thick and medicinal."
	wording_choice = "petals of"
	craft_verb = "preparing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.9

/datum/container_craft/cooking/herbal_tea
	abstract_type = /datum/container_craft/cooking/herbal_tea

/datum/container_craft/cooking/herbal_tea/alchemist_insight
	name = "Alchemist's Insight"
	created_reagent = /datum/reagent/buff/herbal/alchemist_insight
	water_conversion = 1
	requirements = list(/obj/item/alch/salvia = 1, /obj/item/alch/mentha = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/golddust = 1)
	max_optionals = 1
	crafting_time = 140
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The insight brew swirls with hidden knowledge!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/artemisia_luck
	name = "Artemisia Fortune Tea"
	created_reagent = /datum/reagent/buff/herbal/artemisia_luck
	water_conversion = 1
	requirements = list(/obj/item/alch/artemisia = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/silverdust = 1)
	max_optionals = 1
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/atropa_concentrate
	name = "Atropa Death Draught"
	created_reagent = /datum/reagent/poison/herbal/atropa_concentrate
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/alch/atropa = 2, /obj/item/alch/matricaria = 1)
	reagent_requirements = list(/datum/reagent/poison/herbal/weak_atropa = 20)
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The draught reeks of death and malice..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/battle_stim
	name = "Warrior's Battle Broth"
	created_reagent = /datum/reagent/buff/herbal/battle_stim
	water_conversion = 1
	requirements = list(/obj/item/alch/benedictus = 1, /obj/item/alch/valeriana = 1, /obj/item/alch/urtica = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/irondust = 1)
	max_optionals = 1
	crafting_time = 160
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/benedictus_vigor
	name = "Benedictus Vigor Tea"
	created_reagent = /datum/reagent/buff/herbal/benedictus_vigor
	water_conversion = 1
	requirements = list(/obj/item/alch/benedictus = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/irondust = 1)
	max_optionals = 1
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/euphorbia_strength
	name = "Euphorbia Strength Tea"
	created_reagent = /datum/reagent/buff/herbal/euphorbia_strength
	water_conversion = 1
	requirements = list(/obj/item/alch/euphorbia = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/irondust = 1)
	max_optionals = 1
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/euphrasia_wash
	name = "Euphrasia Eye Wash"
	created_reagent = /datum/reagent/medicine/herbal/euphrasia_eye_wash
	water_conversion = 1
	requirements = list(/obj/item/alch/euphrasia = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/ghoulpowder
	name = "Astuce paralytic"
	created_reagent = /datum/reagent/poison/herbal/ghoulpowder
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/alch/calendula = 1)
	reagent_requirements = list(/datum/reagent/toxin/spidervenom_inert = 10)
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/herbalist_panacea
	name = "Herbalist's Panacea"
	created_reagent = /datum/reagent/medicine/herbal/herbalist_panacea
	water_conversion = 1
	requirements = list(/obj/item/alch/symphitum = 1, /obj/item/alch/calendula = 1, /obj/item/alch/urtica = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/rosa = 1)
	max_optionals = 1
	crafting_time = 200
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The panacea glows with herbal potency!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/hypericum_tonic
	name = "Hypericum Tonic"
	created_reagent = /datum/reagent/medicine/herbal/hypericum_tonic
	water_conversion = 1
	requirements = list(/obj/item/alch/hypericum = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/golddust = 1)
	max_optionals = 1
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/matricaria_irritant
	name = "Matricaria Irritant"
	created_reagent = /datum/reagent/poison/herbal/matricaria_irritant
	water_conversion = 1
	requirements = list(/obj/item/alch/matricaria = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/mentha_tea
	name = "Mentha Tea"
	created_reagent = /datum/reagent/medicine/herbal/mentha_tea
	water_conversion = 1
	requirements = list(/obj/item/alch/mentha = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 60
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/moonwater_elixir
	name = "Moonwater Elixir"
	created_reagent = /datum/reagent/buff/herbal/moonwater_elixir
	water_conversion = 1
	requirements = list(/obj/item/alch/artemisia = 1, /obj/item/alch/hypericum = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/silverdust = 1, /obj/item/alch/waterdust = 1)
	max_optionals = 2
	crafting_time = 300
	required_chem_temp = 320
	category = "Herbal Remedies"
	complete_message = "The elixir glows faintly with moonlight!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/pain
	name = "Souffrance interrogation agent"
	created_reagent = /datum/reagent/poison/herbal/pain
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/alch/salvia = 2, /obj/item/alch/euphorbia = 1)
	reagent_requirements = list(/datum/reagent/toxin/spidervenom_inert = 10)
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The fumes from the pot smell of sweetness and deception..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/paralytic
	name = "Impuissance paralytic"
	created_reagent = /datum/reagent/toxin/spidervenom_paralytic
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/mushroom/drowsbane = 1)
	reagent_requirements = list(/datum/reagent/toxin/spidervenom_inert = 10)
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The fumes from the pot smell of helplessness and suffering..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

// a Ratwood stew takes /obj/item/alch/viscera: the pot takes it only for the exact set at heat
/datum/container_craft/cooking/herbal_tea/purification_draught
	name = "Transis Potion"
	created_reagent = /datum/reagent/medicine/gender_potion
	water_conversion = 0.5
	requirements = list(/obj/item/alch/transisdust = 1, /obj/item/alch/silverdust = 1, /obj/item/alch/viscera = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/silverdust = 1, /obj/item/alch/waterdust = 1)
	max_optionals = 2
	crafting_time = 300
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The brew radiates heat and a sweet smell."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/rosa_water
	name = "Rosa Water"
	created_reagent = /datum/reagent/medicine/rosawater
	water_conversion = 1
	requirements = list(/obj/item/alch/rosa = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 40
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/salvia_wisdom
	name = "Salvia Wisdom Tea"
	created_reagent = /datum/reagent/buff/herbal/salvia_wisdom
	water_conversion = 1
	requirements = list(/obj/item/alch/salvia = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/bonemeal = 1)
	max_optionals = 1
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/scholar_focus
	name = "Scholar's Focus Tea"
	created_reagent = /datum/reagent/buff/herbal/scholar_focus
	water_conversion = 1
	requirements = list(/obj/item/alch/euphrasia = 1)
	reagent_requirements = list(/datum/reagent/buff/herbal/alchemist_insight = 20)
	crafting_time = 120
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The tea shimmers with intellectual clarity!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/swamp_miasma
	name = "Swamp Miasma"
	created_reagent = /datum/reagent/poison/herbal/swamp_miasma
	output_amount = 30
	water_conversion = 1
	requirements = list(/obj/item/alch/swampdust = 2, /obj/item/alch/paris = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "Noxious vapors rise from the mixture..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/symphitum_tea
	name = "Symphitum Tea"
	created_reagent = /datum/reagent/medicine/herbal/symphitum_tea
	water_conversion = 1
	requirements = list(/obj/item/alch/symphitum = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/taraxacum_extract
	name = "Taraxacum Extract"
	created_reagent = /datum/reagent/medicine/herbal/taraxacum_extract
	water_conversion = 1
	requirements = list(/obj/item/alch/taraxacum = 3)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 120
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "roots of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/tranq
	name = "Liquid tranquility"
	created_reagent = /datum/reagent/poison/herbal/tranq
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/alch/paris = 1, /obj/item/alch/valeriana = 1, /obj/item/alch/mentha = 1)
	reagent_requirements = list(/datum/reagent/medicine/herbal/valeriana_draught = 20)
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The brew smells of oblivion and bitterness..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/urtica_brew
	name = "Urtica Brew"
	created_reagent = /datum/reagent/medicine/herbal/urtica_brew
	water_conversion = 1
	requirements = list(/obj/item/alch/urtica = 2)
	reagent_requirements = list(/datum/reagent/water = 20)
	optional_requirements = list(/obj/item/alch/irondust = 1)
	max_optionals = 1
	crafting_time = 80
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/valeriana_draught
	name = "Valeriana Sleep Draught"
	created_reagent = /datum/reagent/medicine/herbal/valeriana_draught
	water_conversion = 1
	requirements = list(/obj/item/alch/valeriana = 2, /obj/item/alch/mentha = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 100
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The draught smells deeply relaxing..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/weak_atropa
	name = "Diluted Atropa Extract"
	created_reagent = /datum/reagent/poison/herbal/weak_atropa
	water_conversion = 1
	requirements = list(/obj/item/alch/atropa = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 50
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The extract smells dangerous..."
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/weak_paralytic
	name = "Paralytic preblend"
	created_reagent = /datum/reagent/toxin/spidervenom_inert
	output_amount = 20
	water_conversion = 1
	requirements = list(/obj/item/reagent_containers/spidervenom_inert = 1)
	reagent_requirements = list(/datum/reagent/water = 20)
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The fumes from the pot smell of potential and hatred"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/herbal_tea/witches_bane
	name = "Witch's Bane"
	created_reagent = /datum/reagent/medicine/herbal/witches_bane
	water_conversion = 1
	requirements = list(/obj/item/alch/rosa = 1, /obj/item/alch/hypericum = 1)
	reagent_requirements = list(/datum/reagent/medicine/rosawater = 20)
	optional_requirements = list(/obj/item/alch/silverdust = 1)
	max_optionals = 1
	crafting_time = 150
	required_chem_temp = 350
	category = "Herbal Remedies"
	complete_message = "The herbal brew smells soothing!"
	wording_choice = "leaves of"
	craft_verb = "brewing "
	used_skill = /datum/attribute/skill/craft/alchemy
	quality_modifier = 0.8

/datum/container_craft/cooking/pompkaun_soup
	name = "Pompkaun Soup"
	created_reagent = /datum/reagent/consumable/soup/veggie/pompkaun
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/fruit/pompkaun_goo = 1)
	optional_wildcard_requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/vegetable = 2)
	max_optionals = 2
	crafting_time = 400

/datum/container_craft/cooking/questionable_stew
	name = "Questionable Stew"
	created_reagent = /datum/reagent/consumable/soup/stew/gross
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/meat/strange = 1)
	optional_wildcard_requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/vegetable = 3)
	max_optionals = 3
	crafting_time = 450

// a Ratwood stew takes /obj/item/reagent_containers/food/snacks/grown/fruit/lemon, /obj/item/reagent_containers/food/snacks/rogue/meat/coppiette: the pot takes it only for the exact set at heat
/datum/container_craft/cooking/solyanka
	name = "Solyanka"
	created_reagent = /datum/reagent/consumable/soup/stew/solyanka
	requirements = list(/obj/item/reagent_containers/food/snacks/rogue/meat/coppiette = 1, /obj/item/reagent_containers/food/snacks/vibelin/produce/fruit/tamto = 1, /obj/item/reagent_containers/food/snacks/grown/fruit/lemon = 1, /obj/item/reagent_containers/food/snacks/vibelin/fruit/cured_ollie = 1)
	reagent_requirements = list(/datum/reagent/water = 100)
	crafting_time = 450

/datum/container_craft/cooking/sweet_sunreed
	name = "Sweet Sunreed"
	created_reagent = /datum/reagent/consumable/soup/oatmeal/sunreed
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/grain/sunreed = 1)
	optional_wildcard_requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/vegetable = 3)
	max_optionals = 3
	crafting_time = 350
	wording_choice = "mashed"

/datum/container_craft/cooking/tamto_soup
	name = "Tamto Soup"
	created_reagent = /datum/reagent/consumable/soup/veggie/tamto
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/fruit/tamto_slice = 1)
	optional_wildcard_requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/vegetable = 2)
	max_optionals = 2
	crafting_time = 400

// Vibelin's step; its procs: after_craft
/datum/container_craft/cooking/tea
	abstract_type = /datum/container_craft/cooking/tea

/datum/container_craft/cooking/tea/badidea
	name = "Westleach Tar Tea"
	created_reagent = /datum/reagent/consumable/tea/badidea
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/produce/dry_westleach = 3)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 300
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/compot
	name = "Compot"
	created_reagent = /datum/reagent/consumable/tea/compot
	requirements = list(/obj/item/reagent_containers/food/snacks/rogue/raisins = 2)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 600
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/fourtwenty
	name = "Swampweed Brew"
	created_reagent = /datum/reagent/consumable/tea/fourtwenty
	requirements = list(/obj/item/reagent_containers/food/snacks/grown/rogue/swampweeddry = 2)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 300
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/manabloom
	name = "Manabloom tea"
	created_reagent = /datum/reagent/consumable/tea/manabloom
	requirements = list(/obj/item/reagent_containers/food/snacks/grown/manabloom = 2)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 300
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/taraxamint
	name = "Taraxacum-Mentha tea"
	created_reagent = /datum/reagent/consumable/tea/taraxamint
	requirements = list(/obj/item/alch/taraxacum = 1, /obj/item/alch/mentha = 1)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 500
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/tiefbloodtea
	name = "Tiefing Blood Tea"
	created_reagent = /datum/reagent/consumable/tea/tiefbloodtea
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/tiefsugar = 1)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 800
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/utricasalvia
	name = "Urtica-Salvia tea"
	created_reagent = /datum/reagent/consumable/tea/utricasalvia
	requirements = list(/obj/item/alch/urtica = 1, /obj/item/alch/salvia = 1)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 500
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/tea/waddle
	name = "Waddle tea"
	created_reagent = /datum/reagent/consumable/tea/waddle
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/waddle_dried = 2)
	optional_requirements = list(/obj/item/reagent_containers/food/snacks/sugar = 1)
	optional_reagent_requirements = list(/datum/reagent/consumable/milk = 5)
	max_optionals = 2
	crafting_time = 300
	category = "Teas"
	used_skill = /datum/attribute/skill/craft/cooking

/datum/container_craft/cooking/yuck_soup
	abstract_type = /datum/container_craft/cooking/yuck_soup

/datum/container_craft/cooking/yuck_soup/rotten_food
	name = "Yuck Soup"
	created_reagent = /datum/reagent/yuck/cursed_soup
	requirements = list(/obj/item/reagent_containers/food/snacks/vibelin/rotten = 1)
	max_optionals = 0
	crafting_time = 300
