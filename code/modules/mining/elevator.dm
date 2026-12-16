/obj/structure/elevator
	name = "elevator"
	cases = list("элеватор", "элеватора", "элеватору", "элеватор", "элеватором", "элеваторе")
	desc = "Большое хранилище для чего-то маленького и сыпучего."

	icon = 'icons/obj/elevator.dmi'
	icon_state = "elevator"

	density = FALSE
	anchored = TRUE

	max_integrity = 500
	resistance_flags = CAN_BE_HIT

	layer = TALL_STRUCTURE

	var/contents_type
	var/contents_amount = 0
	var/contents_max_amount = 500
	var/mutable_appearance/contents_image

	var/save_id = "commonid"

/obj/structure/elevator/atom_init(mapload)
	. = ..()

	if(mapload)
		SScontinuity.register(src, key = "[type][save_id]", version = 1, map_specific = TRUE)

/obj/structure/elevator/continuity_scheme()
	return new /datum/validated_set(list(
			"contents_type" = new /datum/validator/one_of(
				allowed_values = global.elevator_saveables_list
			),
			"contents_amount" = new /datum/validator/num(
				min = 0,
				max = contents_max_amount
			)
	))

/obj/structure/elevator/continuity_save(datum/validated_set/data)
	data.set_value("contents_type", contents_type)
	data.set_raw_value("contents_amount", contents_amount)
	return data

/obj/structure/elevator/continuity_load(datum/validated_set/data)
	contents_type = data.get_value("compost_amount") || null
	contents_amount = data.get_value("contents_amount") || 0

	update_icon()

/obj/structure/elevator/Destroy()
	unload_ore(contents_amount)
	..()

/obj/structure/elevator/examine(mob/user)
	..()
	to_chat(user, "<span class='notice'>[C_CASE(src, NOMINATIVE_CASE)] заполнен на [round((contents_amount / contents_max_amount) * 100)]%</span>")

/obj/structure/elevator/update_icon()
	cut_overlay(contents_image)

	if(contents_type)
		var/obj/item/I = contents_type
		contents_image = mutable_appearance(I::icon, I::item_state_world ? I::item_state_world : I::icon_state)
		contents_image.pixel_y = 18

		add_overlay(contents_image)

/obj/structure/elevator/attack_hand(mob/user)
	var/list/choices = list()
	choices["Загрузить"] = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_increase")
	choices["Выгрузить (x25)"] = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_decrease")
	choices["Выгрузить (x50)"] = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_decrease")

	var/obj/item/selection = show_radial_menu(user, src, choices, require_near = TRUE, tooltips = TRUE)

	if(!selection)
		return

	switch(selection)
		if("Загрузить")
			if(contents_amount >= contents_max_amount)
				to_chat(user, "<span class='notice'>[C_CASE(src, NOMINATIVE_CASE)] полон</span>")
				return

			load_ore()

		if("Выгрузить (x25)")
			if(contents_amount <= 0)
				to_chat(user, "<span class='notice'>[C_CASE(src, NOMINATIVE_CASE)] пуст</span>")
			unload_ore(25)

		if("Выгрузить (x50)")
			if(contents_amount <= 0)
				to_chat(user, "<span class='notice'>[C_CASE(src, NOMINATIVE_CASE)] пуст</span>")
			unload_ore(50)

	update_icon()

/obj/structure/elevator/proc/load_ore()
	if(!contents_type)
		var/list/possible_types = list()
		for(var/obj/item/I in loc.contents)
			if(I.type in global.elevator_saveables_list)
				possible_types += I.type

		if(!possible_types.len)
			return

		contents_type = pick(possible_types)
		load_ore()
		return

	for(var/obj/item/I in loc.contents)
		if(istype(I, contents_type))
			qdel(I)
			contents_amount++
			if(contents_amount >= contents_max_amount)
				break

	update_icon()

/obj/structure/elevator/proc/unload_ore(amount)
	if(!contents_type)
		return

	for(var/i in 1 to min(contents_amount, amount))
		new contents_type(loc)
		contents_amount--

	if(!contents_amount)
		contents_type = null

	update_icon()
