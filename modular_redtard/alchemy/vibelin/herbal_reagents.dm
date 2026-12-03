// Written by modular_redtard/tools/port_vibelin_alchemy.py from Vibelin (Vanderlin); do not edit by hand.
// Values of vars only: the bases and every proc are the module's alchemy code (see BASES in the script).
// Herbal reagents and teas (Vibelin herbal_recipes.dm, Teas_and_Brews.dm): data; behaviour is alchemy/herbal.dm (VA2a).

/datum/reagent/buff/herbal
	description = "A mild herbal enhancement."

/datum/reagent/buff/herbal/alchemist_insight
	name = "Alchemist's Insight"
	description = "A brew that reveals the hidden properties of herbs and enhances alchemical knowledge."
	color = "#daa520"
	taste_description = "enlightening herbs"

/datum/reagent/buff/herbal/artemisia_luck
	name = "Artemisia Fortune Tea"
	description = "A tea that slightly improves fortune and speed."
	color = "#c0c0c0"
	taste_description = "wormwood"
	scent_description = "artemisia"

/datum/reagent/buff/herbal/battle_stim
	name = "Warrior's Battle Broth"
	description = "A combat stimulant that enhances physical prowess while maintaining mental clarity."
	color = "#8b0000"
	taste_description = "warrior's resolve"

/datum/reagent/buff/herbal/benedictus_vigor
	name = "Benedictus Vigor Tea"
	description = "An invigorating tea that enhances physical stamina and endurance."
	color = "#8b4513"
	taste_description = "earthy vigor"

/datum/reagent/buff/herbal/euphorbia_strength
	name = "Euphorbia Strength Tea"
	description = "A bitter tea that infuses the body with strength."
	color = "#6ca22a"
	taste_description = "latex"
	scent_description = "sharp herbs"

/datum/reagent/buff/herbal/moonwater_elixir
	name = "Moonwater Elixir"
	description = "A mystical elixir that enhances magical abilities and spiritual awareness."
	color = "#c0c0c0"
	taste_description = "moonlit magic"

/datum/reagent/buff/herbal/salvia_wisdom
	name = "Salvia Wisdom Tea"
	description = "A tea that slightly enhances constitution."
	color = "#9caf88"
	taste_description = "sage"
	scent_description = "wise herbs"

/datum/reagent/buff/herbal/scholar_focus
	name = "Scholar's Focus Tea"
	description = "A clarifying tea that sharpens the mind and enhances intellectual capabilities."
	color = "#40e0d0"
	taste_description = "minty clarity"

/datum/reagent/consumable/herbal/rosa_oil
	name = "Rosa Perfume Oil"
	description = "A fragrant oil with a beautiful rose scent, used for cosmetic purposes."
	color = "#ff69b4"
	taste_description = "floral perfume"
	taste_mult = 4

/datum/reagent/consumable/soup/oatmeal/sunreed
	name = "sweet-reed"
	color = "#aa9539"
	taste_description = "sweet and soft sunreed kernels"

/datum/reagent/consumable/soup/stew/borowiki
	name = "Borowiki Stew"
	description = "All manners of edible bits went into this."
	color = "#7c6b75"
	taste_description = "hearty borowiki"
	taste_mult = 4

/datum/reagent/consumable/soup/stew/gross
	name = "beggars stew"
	description = "All manners of edible bits went into this."
	color = "#3b4537"
	taste_description = "something gross"
	taste_mult = 4

/datum/reagent/consumable/soup/stew/solyanka
	name = "Solyanka"
	description = "All manners of edible bits went into this."
	color = "#b0432a"
	taste_description = "savory stewed meat and ollies"
	taste_mult = 4

/datum/reagent/consumable/soup/veggie/pompkaun
	name = "Pompkaun Soup"
	color = "#df7d0e"
	taste_description = "pompkaun soup"
	taste_mult = 4

/datum/reagent/consumable/soup/veggie/tamto
	name = "tamto soup"
	color = "#e2461f"
	taste_description = "tamto soup"
	taste_mult = 4

/datum/reagent/consumable/tea/badidea
	name = "westleach tar tea"
	description = "If you see this, stop using moondust"
	color = "#490100"
	taste_description = "HEROIC, amounts of westleach tar"
	taste_mult = 4

/datum/reagent/consumable/tea/compot
	name = "Compot"
	description = "If you see this, stop using moondust"
	color = "#b38838"
	taste_description = "strong berry taste, it's very sweet"
	taste_mult = 4

/datum/reagent/consumable/tea/fourtwenty
	name = "swampweed brew"
	description = "If you see this, stop using moondust"
	color = "#04750a"
	taste_description = "dirt, colors, future"
	taste_mult = 3

/datum/reagent/consumable/tea/manabloom
	name = "Manabloom tea"
	description = "If you see this, stop using moondust"
	color = "#5986b1"
	taste_description = "stinging, floral tones. Did it just cast something in your mouth?..."
	taste_mult = 2

/datum/reagent/consumable/tea/taraxamint
	name = "Taraxacum-Mentha tea"
	description = "If you see this, stop using moondust"
	color = "#acaf01"
	taste_description = "relaxing texture, minty aftertaste"
	taste_mult = 3

/datum/reagent/consumable/tea/tiefbloodtea
	name = "Tiefling Blood Tea"
	description = "If you see this, stop using moondust"
	color = "#bd201b"
	taste_description = "something delightfully sweet, with a smoky aftertaste"
	taste_mult = 4

/datum/reagent/consumable/tea/utricasalvia
	name = "Urtica-Salvia tea"
	description = "If you see this, stop using moondust"
	color = "#451853"
	taste_description = "tingling, sour fruits"
	taste_mult = 2

/datum/reagent/consumable/tea/waddle
	name = "Waddle tea"
	description = "If you see this, stop using moondust"
	color = "#b57232"
	taste_description = "slightly earthy, with a meaty aftertaste"
	taste_mult = 3

/datum/reagent/medicine/herbal
	name = "Medicine"
	description = "A simple herbal remedy."
	taste_description = "bitterness"

/datum/reagent/medicine/herbal/calendula_salve
	name = "Calendula Salve"
	description = "A soothing salve that promotes healing when applied to areas."
	color = "#ff8c00"
	taste_description = "bitter flowers"
	scent_description = "marigold"

/datum/reagent/medicine/herbal/euphrasia_eye_wash
	name = "Euphrasia Eye Wash"
	description = "An eye wash that slightly improves perception."
	color = "#e6e6fa"
	taste_description = "eyebright"
	scent_description = "clean herbs"

/datum/reagent/medicine/herbal/herbalist_panacea
	name = "Herbalist's Panacea"
	description = "A potent blend of multiple healing herbs that provides comprehensive restoration."
	color = "#228b22"
	taste_description = "complex herbal harmony"

/datum/reagent/medicine/herbal/hypericum_tonic
	name = "Hypericum Tonic"
	description = "A tonic that restores minor energy and stamina."
	color = "#ffff99"
	taste_description = "bitter herbs"
	scent_description = "St. John's wort"

/datum/reagent/medicine/herbal/mentha_oil
	name = "Mentha Cooling Oil"
	description = "A cooling oil that provides relief to sore muscles and joints."
	color = "#90ee90"
	taste_description = "cooling mint"

/datum/reagent/medicine/herbal/mentha_tea
	name = "Mentha Tea"
	description = "A refreshing mint tea that clears the mind."
	color = "#90ee90"
	taste_description = "cooling mint"
	scent_description = "mint"

/datum/reagent/medicine/herbal/paris_poultice
	name = "Paris Numbing Poultice"
	description = "A thick medicinal poultice that numbs pain when applied topically."
	color = "#556b2f"
	taste_description = "bitter numbness"

/datum/reagent/medicine/herbal/purification_draught
	name = "Purification Draught"
	description = "A powerful cleansing draught that removes toxins, diseases, and negative effects."
	color = "#f0f8ff"
	taste_description = "pure cleansing"

/datum/reagent/medicine/herbal/symphitum_tea
	name = "Symphitum Tea"
	description = "A mild healing tea made from symphitum leaves."
	color = "#8fbc8f"
	taste_description = "earthy herbs"
	scent_description = "green leaves"

/datum/reagent/medicine/herbal/taraxacum_extract
	name = "Taraxacum Extract"
	description = "A bitter extract that cleanses minor toxins."
	color = "#daa520"
	taste_description = "bitter dandelion"
	scent_description = "weeds"

/datum/reagent/medicine/herbal/urtica_brew
	name = "Urtica Brew"
	description = "A stinging nettle brew that restores blood and energy."
	color = "#4d6b3d"
	taste_description = "stinging greens"
	scent_description = "nettles"

/datum/reagent/medicine/herbal/valeriana_draught
	name = "Valeriana Sleep Draught"
	description = "A deeply relaxing herbal draught that promotes restful sleep and calms the mind."
	color = "#4a3c5f"
	taste_description = "deeply relaxing herbs"

/datum/reagent/medicine/herbal/witches_bane
	name = "Witch's Bane"
	description = "A purifying blend that neutralizes toxins and protects against poison."
	color = "#dc143c"
	taste_description = "floral purification"

/datum/reagent/medicine/rosawater
	name = "Rosa Water"
	description = "Simple rose petal water with very mild healing."
	color = "#ffb6c1"
	taste_description = "floral"
	scent_description = "roses"

/datum/reagent/poison/erratique
	name = "Erratique"
	description = "A specially crafted neurotoxin which targets perception and rational thought. Effectively causes temporary insanity."
	color = "#ffffff"
	taste_description = "bitter thoughts"

/datum/reagent/poison/gamble
	name = "Desgracia"
	description = "Concentrated demonic essence which purges luck from the consumer."
	color = "#8b0000"
	taste_description = "misfortune"

/datum/reagent/poison/herbal
	description = "A mildly irritating plant extract."

/datum/reagent/poison/herbal/atropa_concentrate
	name = "Atropa Death Draught"
	description = "A concentrated poison derived from deadly nightshade. Extremely lethal."
	color = "#2f1b2c"
	taste_description = "bitter death"

/datum/reagent/poison/herbal/ghoulpowder
	name = "Astuce"
	description = "A strong neurotoxin that slows metabolism to a death-like state."
	color = "#1b8600"
	taste_description = "fleeing life"

/datum/reagent/poison/herbal/matricaria_irritant
	name = "Matricaria Irritant"
	description = "Causes mild stomach upset and drowsiness."
	color = "#90ee90"
	taste_description = "bitter chamomile"
	scent_description = "sour flowers"

/datum/reagent/poison/herbal/pain
	name = "Souffrance"
	description = "Diluted neurotoxin designed to flay the nerves alive without causing harm. Very good for torture and interrogation."
	color = "#8b0000"
	taste_description = "deceptive sweetness, followed by burning"

/datum/reagent/poison/herbal/swamp_miasma
	name = "Swamp Miasma"
	description = "A noxious concoction that creates poisonous vapors in the surrounding area."
	color = "#556b2f"
	taste_description = "swamp rot"

/datum/reagent/poison/herbal/tranq
	name = "Liquid Tranquility"
	description = "A weaponized sleeping draught designed to knock the consumer unconcious."
	color = "#4a3c5f"
	taste_description = "exhaustion and bitter herbs"

/datum/reagent/poison/herbal/weak_atropa
	name = "Dilute Atropa Extract"
	description = "A very diluted extract that causes mild discomfort."
	color = "#8b0000"
	taste_description = "bitter nightshade"
	scent_description = "danger"

/datum/reagent/poison/kingsbane
	name = "Kingsbane"
	description = "A poison used by cultists of matthios, causing the afflicted to be disgusted by money. Some say this is only the dilute version, with the real, potent one capable of ruining ones mind."
	color = "#ffb300"
	taste_description = "cold gold"

/datum/reagent/poison/tear
	name = "Sunder Toxin"
	description = "Toxin used by orc raiding bands to weaken enemies for battle. Not very harmfull on it's own, but corrodes joints to limbs."
	color = "#9c5aa5"
	taste_description = "you just bit your cheek"

/datum/reagent/yuck/cursed_soup
	name = "cursed soup"
	description = "Vile smell."
	color = "#5b2b44"
	taste_description = "something truly vile"
	taste_mult = 4
