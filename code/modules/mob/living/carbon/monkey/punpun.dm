/mob/living/carbon/monkey/punpun //except for a few special persistence features, pun pun is just a normal monkey
	name = "Pun Pun" //C A N O N
	icon_state = "punpun1"
	var/ancestor_name
	var/ancestor_chain = 1
	var/list/pet_monkey_names = list("Pun Pun", "Bubbles", "Mojo", "George", "Darwin", "Aldo", "Caeser", "Kanzi", "Kong", "Terk", "Grodd", "Mala", "Bojangles", "Coco", "Able", "Baker", "Scatter", "Norbit", "Travis")
	var/list/rare_pet_monkey_names = list("Professor Bobo", "Deempisi's Revenge", "Furious George", "King Louie", "Dr. Zaius", "Jimmy Rustles", "Dinner", "Lanky")
	holder_type = /obj/item/weapon/holder/monkey/punpun

/mob/living/carbon/monkey/punpun/atom_init(mapload)

	if(mapload)
		SScontinuity.register(src, key = "[type]", version = 1)

	if(prob(5))
		name = pick(rare_pet_monkey_names)
	else
		name = pick(pet_monkey_names)

	gender = pick(MALE, FEMALE)

	. = ..()

/mob/living/carbon/monkey/punpun/continuity_scheme()
	// move monkey to the new round if alive
	// if dead but body exists - create successor with new number
	// no body (gibbed / deleted) - new monkey next round

	return new /datum/validated_set(list(
			"ancestor_name" = new /datum/validator/text/lname,
			"ancestor_chain" = new /datum/validator/num(
				min = 1
			),
			"relic_mask" = new /datum/validator/typepath(
				subtypeof = /obj/item/clothing/mask,
			),
			"gender" = new /datum/validator/one_of/gender,
	))

/mob/living/carbon/monkey/punpun/continuity_save(datum/validated_set/data)
	data.set_raw_value("ancestor_name", ancestor_name ? ancestor_name : name)
	data.set_raw_value("ancestor_chain", stat == DEAD ? ancestor_chain + 1 : ancestor_chain)
	data.set_raw_value("relic_mask", astype(wear_mask, /obj/item/clothing/mask)?.type)
	data.set_raw_value("gender", gender)

	return data

/mob/living/carbon/monkey/punpun/continuity_load(datum/validated_set/data)
	ancestor_name = data.get_value("ancestor_name") || ancestor_name
	ancestor_chain = data.get_value("ancestor_chain") || ancestor_chain
	gender = data.get_value("gender") || gender

	var/mask_type = data.get_value("relic_mask")
	if(mask_type)
		var/obj/item/mask = new mask_type
		equip_to_slot_or_del(mask, SLOT_WEAR_MASK)

	if(ancestor_name)
		name = ancestor_name
		if(ancestor_chain > 1)
			name += " [num2roman(ancestor_chain)]"
