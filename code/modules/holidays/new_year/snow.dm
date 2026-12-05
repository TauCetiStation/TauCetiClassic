/obj/structure/snow
	name = "snow"
	desc = "It's just a pile of snow..."
	icon = 'icons/turf/snow.dmi'
	icon_state = "snow"
	anchored = TRUE
	density = FALSE
	var/health = 50
	layer = LOW_OBJ_LAYER

/obj/structure/snow/atom_init()
	. = ..()
	check_overlay()
	for(var/obj/structure/snow/O in range(1, src))
		O.check_overlay()

/obj/structure/snow/attackby(obj/item/W, mob/user)
	if(user.is_busy())
		return
	if(istype(W, /obj/item/weapon/shovel) && !user.is_busy(src))
		visible_message("<span class='notice'>[user] starts digging \the [src] with \the [W].</span>")
		if(W.use_tool(src, user, 30, volume = 50, particle_type = /particles/tool/digging/snow))
			for(var/i = 0 to 4)
				new /obj/item/weapon/reagent_containers/food/snacks/snowball(get_turf(src))
			health -= 5
			health_check()
	if(istype(W, /obj/item/weapon/reagent_containers/food/snacks/snowball) && !user.is_busy(src))
		visible_message("<span class='notice'>[user] валяет [CASE(W, ACCUSATIVE_CASE)] в снегу.</span>")
		if(!do_after(user, 2 SECONDS, TRUE, src, particle_type = /particles/tool/digging/snow))
			return
		var/obj/item/weapon/reagent_containers/food/snacks/snowball/snowball = W
		if(!snowball.gry_grow())
			return
		user.drop_from_inventory(snowball, get_turf(src))
		health -= 2
		health_check()
	return

/obj/structure/snow/attack_hand(mob/user)
	if(user.is_busy(src))
		return
	visible_message("<span class='notice'>[user] starts digging \the [src] by his hand.</span>")
	if(do_after(user, 10, target = src, particle_type = /particles/tool/digging/snow))
		new /obj/item/weapon/reagent_containers/food/snacks/snowball(get_turf(src))
		health -= 2
		health_check()
	return

/obj/structure/snow/proc/health_check()
	if(health <= 0)
		visible_message("<span class='notice'>[src] is cleared.</span>")
		for(var/obj/structure/snow/O in range(1, src))
			O.check_overlay()
		qdel(src)

/obj/structure/snow/proc/check_overlay()
	cut_overlays()
	for(var/direction_to_check in cardinal)
		var/turf/T = get_step(src, direction_to_check)
		if(!isspaceturf(T) && !iswallturf(T) && !locate(/obj/structure/snow, T))
			var/image/snow_side = image('icons/turf/snow.dmi', "[direction_to_check]")
			snow_side.layer = LOW_OBJ_LAYER
			switch(direction_to_check)
				if(NORTH)
					snow_side.pixel_y += 32
				if(SOUTH)
					snow_side.pixel_y += -32
				if(EAST)
					snow_side.pixel_x += 32
				if(WEST)
					snow_side.pixel_x += -32
			add_overlay(snow_side)

/obj/item/weapon/reagent_containers/food/snacks/snowball
	name = "snowball"
	cases = list("снежок", "снежка", "снежку", "снежок", "снежком", "снежке")
	desc = "Get ready for a snowball fight!"
	icon = 'icons/obj/items.dmi'
	icon_state = "snowball"
	volume = 7
	filling_color = "#ffffff"
	food_type = JUNK_FOOD
	food_moodlet = /datum/mood_event/junk_food
	bitesize = 1
	cookingThreshold = 7
	fire_act_result = /obj/item/weapon/reagent_containers/food/snacks/soup/wishsoup
	list_reagents = list("water" = 2)
	force = 0
	throwforce = 1

	w_class = SIZE_MINUSCULE

/obj/item/weapon/reagent_containers/food/snacks/snowball/on_reagent_change()
	..()
	if(reagents.total_volume <= 2)
		return

	filling_color = mix_color_from_reagents(reagents.reagent_list)
	color = filling_color

/obj/item/weapon/reagent_containers/food/snacks/snowball/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(..())
		return
	var/obj/effect/abstract/particle_holder/Holder = new /obj/effect/abstract/particle_holder(get_turf(hit_atom), /particles/tool/digging/snow, PARTICLE_FADEOUT|PARTICLE_FLICK)
	Holder.modify_particles_value("color", filling_color)
	Holder.modify_particles_value("count", w_class * 10)
	Holder.modify_particles_value("spawning", w_class * 10)
	reagents.standard_splash(hit_atom)
	qdel(src)

/obj/item/weapon/reagent_containers/food/snacks/snowball/ex_act(severity)
	qdel(src)

/obj/item/weapon/reagent_containers/food/snacks/snowball/proc/try_grow()
	if(w_class >= SIZE_HUMAN)
		return FALSE

	w_class++
	if((w_class % 2) == 1)
		throwforce++

	if(w_class >= SIZE_LARGE)
		density = TRUE

	reagents.maximum_volume += 2

	transform *= 1.2

	return TRUE
