/obj/structure/preservation_barrel
	name = "wooden barrel"
	cases = list("деревянная бочка", "деревянной бочки", "деревянной бочке", "деревянную бочку", "деревянной бочкой", "деревянной бочке")
	desc = "Бочка для заготовления жидкостей."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "preservation_barrel"

	density = TRUE
	anchored = TRUE

	var/obj/item/weapon/storage/internal/visible/internal_storage

/obj/structure/preservation_barrel/examine(mob/user)
	. = ..()

	if(Adjacent(user) && reagents.reagent_list.len)
		to_chat(user, "ѕахнет как: [reagents.get_master_reagent_name()]")

/obj/structure/preservation_barrel/atom_init(mapload)
	. = ..()
	create_reagents(200)

	internal_storage = new(src)
	internal_storage.set_slots(slots = 1, slot_size = SIZE_BIG)

	if(mapload)
		SScontinuity.register(src, key = "[type]", version = 1, map_specific = TRUE)

/obj/structure/preservation_barrel/continuity_scheme()
	return new /datum/validated_set(list(
			"item" = new /datum/validator/typepath(
					subtypeof = /obj/item/weapon/reagent_containers/food/snacks,
				),
			"reagents" = new /datum/validator/array(
				key_validator = new /datum/validator/one_of(
					allowed_values = global.chemical_reagents_list,
				),
				element_validator = new /datum/validator/num(
					min = 0,
					max = 200,
				),
			),
	))

/obj/structure/preservation_barrel/continuity_save(datum/validated_set/data)
	var/list/preserved_reagents = list()

	if(internal_storage.contents.len)
		var/obj/item/I = internal_storage.contents[1]
		if(istype(I, /obj/item/weapon/reagent_containers/food/snacks))
			data.set_raw_value("item", I.type)

	for(var/datum/reagent/R in reagents.reagent_list)
		preserved_reagents[R.id] = R.volume

	data.set_raw_value("reagents", preserved_reagents)
	return data

/obj/structure/preservation_barrel/continuity_load(datum/validated_set/data)
	var/preserved_item = data.get_value("item")
	if(preserved_item)
		new preserved_item(internal_storage)

	var/list/preserved_reagents = data.get_value("reagents") || list()

	for(var/reagentid in preserved_reagents)
		reagents.add_reagent("[reagentid]", text2num(preserved_reagents[reagentid]))

/obj/structure/preservation_barrel/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/weapon/reagent_containers))
		var/obj/item/weapon/reagent_containers/C = I
		if(C.is_open_container())
			try_transfer_reagents(I, user)
			return
	if(internal_storage.can_be_inserted(I))
		internal_storage.handle_item_insertion(I)

	return ..()

/obj/structure/preservation_barrel/proc/try_transfer_reagents(obj/item/weapon/reagent_containers/I, mob/user)
	var/transfer_amount = I.amount_per_transfer_from_this

	var/list/liquids = list()
	var/static/radial_pour_in = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_increase")
	var/static/radial_pour_out = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_decrease")
	liquids["¬лить"] = radial_pour_in
	liquids["—лить"] = radial_pour_out

	var/selection = show_radial_menu(user, src, liquids, require_near = TRUE, tooltips = TRUE)

	if(!selection)
		return

	switch(selection)
		if("—лить")
			if(I.reagents.total_volume >= I.reagents.maximum_volume)
				to_chat(user, "<span class = 'rose'>[I] is full.</span>")
				return
			if(!reagents.total_volume && reagents)
				to_chat(user, "<span class = 'rose'>[src] is empty.</span>")
				return
			reagents.trans_to(I, transfer_amount)
		if("¬лить")
			if(src.reagents.total_volume >= src.reagents.maximum_volume)
				to_chat(user, "<span class = 'rose'>[src] is full.</span>")
				return
			if(!I.reagents.total_volume && I.reagents)
				to_chat(user, "<span class = 'rose'>[I] is empty.</span>")
				return
			I.reagents.trans_to(src, transfer_amount)

/obj/structure/preservation_barrel/attack_hand(mob/user)
	user.SetNextMove(CLICK_CD_MELEE)
	internal_storage.open(user)
	..()


/obj/structure/preservation_table
	name = "preservation table"
	cases = list("стол для заготовки", "стола для заготовки", "столу для заготовки", "стол для заготовки", "столом для заготовки", "столе для заготовки")
	desc = "Стол для заготовления еды."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "preservation_table"

	density = TRUE
	anchored = TRUE

	var/obj/item/weapon/storage/internal/visible/internal_storage

	var/mutable_appearance/foods_inside

	var/foods_offsets = list(list(-6, 10), list(6, 10), list(-6, -4), list(6, -4))

/obj/structure/preservation_table/atom_init(mapload)
	. = ..()

	internal_storage = new(src)
	internal_storage.set_slots(slots = 4, slot_size = SIZE_BIG)

	foods_inside = mutable_appearance('icons/effects/32x32.dmi', "blank")
	foods_inside.appearance_flags = KEEP_TOGETHER | RESET_COLOR

	if(mapload)
		SScontinuity.register(src, key = "[type]", version = 1, map_specific = TRUE)

/obj/structure/preservation_table/continuity_scheme()
	return new /datum/validated_set(list(
			"foods" = new /datum/validator/array(
				key_validator = new /datum/validator/typepath(
					subtypeof = /obj/item/weapon/reagent_containers/food/snacks,
					blacklist = typesof(/obj/item/weapon/reagent_containers/food/snacks/grown),
				),
				max_length = 4,
			),
	))

/obj/structure/preservation_table/continuity_save(datum/validated_set/data)
	var/list/preserved_items = list()

	for(var/obj/item/I in internal_storage.contents)
		if(I.type in (subtypesof(/obj/item/weapon/reagent_containers/food/snacks) - typesof(/obj/item/weapon/reagent_containers/food/snacks/grown)))
			preserved_items += I.type

	data.set_raw_value("foods", preserved_items)
	return data

/obj/structure/preservation_table/continuity_load(datum/validated_set/data)
	var/list/preserved_items = data.get_value("foods") || list()

	for(var/item_type in preserved_items)
		new item_type(internal_storage)

	update_icon()

/obj/structure/preservation_table/attackby(obj/item/I, mob/user, params)
	if(internal_storage.can_be_inserted(I))
		internal_storage.handle_item_insertion(I)

	return ..()

/obj/structure/preservation_table/attack_hand(mob/user)
	user.SetNextMove(CLICK_CD_MELEE)
	internal_storage.open(user)
	..()

/obj/structure/preservation_table/update_icon()
	cut_overlay(foods_inside)
	foods_inside.cut_overlays()

	var/i = 1
	for(var/obj/item/F in internal_storage.contents)
		var/list/offsets = foods_offsets[i]
		F.pixel_x = offsets[1]
		F.pixel_y = offsets[2]
		foods_inside.add_overlay(F)
		i++

	add_overlay(foods_inside)


/obj/structure/preservation_box
	name = "preservation box"
	cases = list("ящик для овощей", "ящика для овощей", "ящику для овощей", "ящик для овощей", "ящиком для овощей", "ящике для овощей")
	desc = "Ящик для заготовления овощей."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "preservation_box"

	density = TRUE
	anchored = TRUE

	var/obj/item/weapon/storage/internal/visible/internal_storage

	var/mutable_appearance/vegs_inside

/obj/structure/preservation_box/atom_init(mapload)
	. = ..()

	internal_storage = new(src)
	internal_storage.set_slots(slots = 14, slot_size = SIZE_BIG)

	vegs_inside = mutable_appearance('icons/effects/32x32.dmi', "blank")
	vegs_inside.add_filter("vegs_mask", 1, alpha_mask_filter(icon = icon('icons/obj/kitchen.dmi', "preservation_box_mask")))
	vegs_inside.appearance_flags = KEEP_TOGETHER | RESET_COLOR

	if(mapload)
		SScontinuity.register(src, key = "[type]", version = 1, map_specific = TRUE)

/obj/structure/preservation_box/continuity_scheme()
	return new /datum/validated_set(list(
			"vegetables" = new /datum/validator/array(
				key_validator = new /datum/validator/typepath(
					subtypeof = /obj/item/weapon/reagent_containers/food/snacks/grown,
				),
				max_length = 14,
			),
	))

/obj/structure/preservation_box/continuity_save(datum/validated_set/data)
	var/list/preserved_items = list()

	for(var/obj/item/I in internal_storage.contents)
		if(istype(I, /obj/item/weapon/reagent_containers/food/snacks/grown))
			preserved_items += I.type

	data.set_raw_value("vegetables", preserved_items)
	return data

/obj/structure/preservation_box/continuity_load(datum/validated_set/data)
	var/list/preserved_items = data.get_value("vegetables") || list()

	for(var/item_type in preserved_items)
		new item_type(internal_storage)

	update_icon()

/obj/structure/preservation_box/attackby(obj/item/I, mob/user, params)
	if(internal_storage.can_be_inserted(I))
		internal_storage.handle_item_insertion(I)

	return ..()

/obj/structure/preservation_box/attack_hand(mob/user)
	user.SetNextMove(CLICK_CD_MELEE)
	internal_storage.open(user)
	..()

/obj/structure/preservation_box/update_icon()
	cut_overlay(vegs_inside)
	vegs_inside.cut_overlays()

	for(var/obj/item/V in internal_storage.contents)
		V.pixel_x = rand(-4, 4)
		V.pixel_y = rand(-4, 4)
		vegs_inside.add_overlay(V)

	add_overlay(vegs_inside)
