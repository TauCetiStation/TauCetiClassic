/* Kitchen tools
 * Contains:
 *		Utensils
 *		Spoons
 *		Forks
 *		Knives
 *		Kitchen knives
 *		Butcher's cleaver
 *		Rolling Pins
 *		Trays
 */

/obj/item/weapon/kitchen
	icon = 'icons/obj/kitchen.dmi'

/*
 * Utensils
 */
/obj/item/weapon/kitchen/utensil
	force = 0
	w_class = SIZE_MINUSCULE
	throwforce = 0
	throw_speed = 3
	throw_range = 5
	flags = CONDUCT
	origin_tech = "materials=1"
	attack_verb = list("attacked", "stabbed", "poked")
	var/max_contents = 1
	var/overlay_food_string = "loaded_food"

/obj/item/weapon/kitchen/utensil/atom_init()
	. = ..()
	if (prob(60))
		pixel_y = rand(0, 4)

/obj/item/weapon/kitchen/utensil/proc/create_food_overlay(filling_color)
	cut_overlays()
	var/image/IM = new(icon, overlay_food_string)
	IM.color = filling_color
	add_overlay(IM)

/obj/item/weapon/kitchen/utensil/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(!istype(M))
		return ..()

	if(user.a_intent != INTENT_HELP)
		if(user.get_targetzone() == "head" || user.get_targetzone() == "eyes")
			if(user.ClumsyProbabilityCheck(50))
				M = user
			return eyestab(M,user)
		else
			return ..()

	if(contents.len)
		var/obj/item/weapon/reagent_containers/food/snacks/toEat = contents[1]
		if(istype(toEat))
			if(CanEat(user, M, toEat, "eat"))
				toEat.attack(M, user, user.get_targetzone(), TRUE)
				if(toEat)
					qdel(toEat)
				cut_overlays()
				return

/*
 * Spoons
 */
/obj/item/weapon/kitchen/utensil/spoon
	name = "spoon"
	desc = "SPOON!"
	icon_state = "spoon"
	attack_verb = list("attacked", "poked")
	overlay_food_string = "food_spoon"
	m_amt = 250

/obj/item/weapon/kitchen/utensil/pspoon
	name = "plastic spoon"
	desc = "Super dull action!"
	icon_state = "pspoon"
	attack_verb = list("attacked", "poked")
	overlay_food_string = "food_spoon"

/*
 * Forks
 */
/obj/item/weapon/kitchen/utensil/fork
	name = "fork"
	desc = "Pointy."
	force = 3
	hitsound = list('sound/items/tools/screwdriver-stab.ogg')
	icon_state = "fork"
	overlay_food_string = "food_fork"
	m_amt = 300

/obj/item/weapon/kitchen/utensil/fork/afterattack(atom/target, mob/user, proximity, params)
	if(istype(target,/obj/item/weapon/reagent_containers/food/snacks))	return // fork is not only for cleanning
	if(!proximity) return
	//I couldn't feasibly  fix the overlay bugs caused by cleaning items we are wearing.
	//So this is a workaround. This also makes more sense from an IC standpoint. ~Carn
	if(istype(target,/obj/effect/decal/cleanable) && !user.is_busy(target))
		user.visible_message("<span class='warning'>[user] begins to clean \the [target.name].</span>","<span class='notice'>You begin to clean \the [target.name].</span>")
		if(do_after(user, 60, target = target))
			user.visible_message("<span class='warning'>[user] scrub \the [target.name] out.</span>","<span class='notice'>You scrub \the [target.name] out.</span>")
			qdel(target)

/obj/item/weapon/kitchen/utensil/fork/sticks
	name = "wooden chopsticks"
	desc = "How do people even hold this?"
	force = 2
	icon_state = "sticks"
	overlay_food_string = "food_sticks"

/obj/item/weapon/kitchen/utensil/pfork
	name = "plastic fork"
	desc = "Yay, no washing up to do."
	icon_state = "pfork"
	force = 0
	overlay_food_string = "food_fork"

/obj/item/weapon/kitchen/utensil/pfork/afterattack(atom/target, mob/user, proximity, params)  //make them useful or some slow soap for plastic. Just copy-paste from usual fork
	if(istype(target,/obj/item/weapon/reagent_containers/food/snacks))	return // fork is not only for cleanning
	if(!proximity) return
	//I couldn't feasibly  fix the overlay bugs caused by cleaning items we are wearing.
	//So this is a workaround. This also makes more sense from an IC standpoint. ~Carn
	if(istype(target,/obj/effect/decal/cleanable) && !user.is_busy(target))
		user.visible_message("<span class='warning'>[user] begins to clean \the [target.name].</span>","<span class='notice'>You begin to clean \the [target.name].</span>")
		if(do_after(user, 60, target = target))
			user.visible_message("<span class='warning'>[user] scrub \the [target.name] out.</span>","<span class='notice'>You scrub \the [target.name] out.</span>")
			qdel(target)

/*
 * Kitchen knives
 */
/obj/item/weapon/kitchenknife
	name = "kitchen knife"
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "knife"
	desc = "A general purpose Chef's Knife made by SpaceCook Incorporated. Guaranteed to stay sharp for years to come."
	flags = CONDUCT
	sharp = 1
	edge = 1
	force = 10.0
	hitsound = list('sound/weapons/bladeslice.ogg')
	w_class = SIZE_TINY
	throwforce = 6.0
	throw_speed = 3
	throw_range = 6
	m_amt = 12000
	origin_tech = "materials=1"
	attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	qualities = list(
		QUALITY_CUTTING = 1
		)
	sweep_step = 2

/obj/item/weapon/kitchenknife/atom_init()
	. = ..()
	var/datum/swipe_component_builder/SCB = new
	SCB.interupt_on_sweep_hit_types = list(/turf, /obj/effect/effect/weapon_sweep)
	SCB.can_sweep = TRUE
	SCB.can_spin = TRUE
	AddComponent(/datum/component/swiping, SCB)

/obj/item/weapon/kitchenknife/suicide_act(mob/user)
	to_chat(viewers(user), pick("<span class='warning'><b>[user] is slitting \his wrists with the [src.name]! It looks like \he's trying to commit suicide.</b></span>", \
						"<span class='warning'><b>[user] is slitting \his throat with the [src.name]! It looks like \he's trying to commit suicide.</b></span>", \
						"<span class='warning'><b>[user] is slitting \his stomach open with the [src.name]! It looks like \he's trying to commit seppuku.</b></span>"))
	return (BRUTELOSS)

/obj/item/weapon/kitchenknife/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(user.a_intent == INTENT_HELP && M.attempt_harvest(src, user))
		return
	return ..()

/obj/item/weapon/kitchenknife/plastic
	name = "plastic knife"
	desc = "The bluntest of blades."
	icon_state = "pknife"
	force = 0
	throwforce = 0

/obj/item/weapon/kitchenknife/ritual
	name = "ritual knife"
	desc = "The unearthly energies that once powered this blade are now dormant."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "render"

/obj/item/weapon/kitchenknife/combat
	name = "combat knife"
	desc = "It's a combat knife, used galaxywide by military, mercenaries and wannabe survivialists."
	force = 13
	throwforce = 10
	icon = 'icons/obj/weapons.dmi'
	icon_state = "combat_knife"
	origin_tech = "materials=1;combat=1"

/obj/item/weapon/kitchenknife/combat/atom_init()
	. = ..()
	AddComponent(/datum/component/serial_number)

/obj/item/weapon/kitchenknife/throwing
	name = "throwing knife"
	desc = "A blade designed to be apparently useless for normal melee combat, but very useful for throwing."
	force = 5
	throwforce = 18
	throw_speed = 6
	icon = 'icons/obj/weapons.dmi'
	icon_state = "throwing_knife"

/obj/item/weapon/kitchenknife/makeshift_shiv
	name = "glass shiv"
	desc = "A shard of sharp glass with a rag tied around"
	force = 9
	throwforce = 5
	icon = 'icons/obj/weapons.dmi'
	icon_state = "glass"

/obj/item/weapon/kitchenknife/makeshift_shiv/phoron
	name = "phoron glass shiv"
	desc = "A shard of sharp glass with a rag tied around. Considerably tougher than regular glass shiv."
	force = 13
	throwforce = 9
	icon_state = "pglass"


/*
 * Bucher's cleaver
 */
/obj/item/weapon/kitchenknife/butch
	name = "butcher's cleaver"
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "butch"
	desc = "A huge thing used for chopping and chopping up meat. This includes clowns and clown-by-products."
	force = 15.0
	w_class = SIZE_SMALL
	throwforce = 8.0
	throw_speed = 3
	throw_range = 6
	m_amt = 12000
	sweep_step = 2

/*
 * Rolling Pins
 */

/obj/item/weapon/kitchen/rollingpin
	name = "rolling pin"
	desc = "Used to knock out the Bartender."
	icon_state = "rolling_pin"
	force = 8.0
	hitsound = list('sound/effects/woodhit.ogg')
	throwforce = 10.0
	throw_speed = 2
	throw_range = 7
	w_class = SIZE_SMALL
	attack_verb = list("bashed", "battered", "bludgeoned", "thrashed", "whacked") //I think the rollingpin attackby will end up ignoring this anyway.

/obj/item/weapon/kitchen/rollingpin/attack(mob/living/M, mob/living/user)
	if (user.ClumsyProbabilityCheck(50))
		to_chat(user, "<span class='warning'>The [src] slips out of your hand and hits your head.</span>")
		user.take_bodypart_damage(10)
		user.Paralyse(2)
		return

	M.log_combat(user, "attacked with [name]")
	SEND_SIGNAL(user, COMSIG_HUMAN_HARMED_OTHER, M)

	var/t = user.get_targetzone()
	if (t == BP_HEAD)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if (H.stat < DEAD && H.health < 50 && prob(90))
				// ******* Check
				if (istype(H, /obj/item/clothing/head) && H.flags & 8 && prob(80))
					to_chat(H, "<span class='warning'>The helmet protects you from being hit hard in the head!</span>")
					return
				var/time = rand(2, 6)
				if (prob(75))
					H.Paralyse(time)
				else
					H.Stun(time)
				if(H.stat != DEAD)	H.stat = UNCONSCIOUS
				user.visible_message("<span class='warning'><B>[H] has been knocked unconscious!</B></span>", "<span class='warning'><B>You knock [H] unconscious!</B></span>")
				return
			else
				H.visible_message("<span class='warning'>[user] tried to knock [H] unconscious!</span>", "<span class='warning'>[user] tried to knock you unconscious!</span>")
				H.blurEyes(3)
	return ..()

/obj/item/weapon/storage/visuals/tray
	name = "tray"
	icon = 'icons/obj/food.dmi'
	icon_state = "tray"
	desc = "A metal tray to lay food on."
	force = 8
	throwforce = 12.0
	throw_range = 5
	w_class = SIZE_SMALL
	flags = CONDUCT
	m_amt = 3000
	max_w_class = SIZE_SMALL
	opened = TRUE
	max_storage_space = 18
	var/cooldown = 0

	var/datum/recipe/available_recipe

/obj/item/weapon/storage/visuals/tray/handle_reagents_change()
	. = ..()
	if(.)
		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/grill], src)

/obj/item/weapon/storage/visuals/tray/handle_item_insertion(obj/item/I, prevent_warning = FALSE, NoUpdate = FALSE)
	. = ..()
	if(.)
		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/grill], src)

/obj/item/weapon/storage/visuals/tray/remove_from_storage(obj/item/I, atom/new_location, NoUpdate = FALSE)
	. = ..()
	if(.)
		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/grill], src)

/obj/item/weapon/storage/visuals/tray/attack_self(mob/user)
	toggle_gathering_mode(user)
	return

/obj/item/weapon/storage/visuals/tray/toggle_open()
	return

/obj/item/weapon/storage/visuals/tray/toggle_gathering_mode(mob/user)
	collection_mode = !collection_mode
	to_chat(user, "<span class='notice'>You change gathering mode to [collection_mode?"load":"unload"]</span>")

/obj/item/weapon/storage/visuals/tray/update_overlays(mob/user)
	cut_overlays()
	for(var/obj/item/I in contents)
		var/image/IO = item_overlays[I]
		IO.plane = plane
		IO.layer = layer + 0.05
		add_overlay(IO)

/obj/item/weapon/storage/visuals/tray/gen_item_overlay(obj/item/I)
	var/image/IO = image(I.icon, I.icon_state)
	IO.pixel_x = rand(-8, 8)
	IO.pixel_y = rand(-8, 8)
	IO.loc = src
	return IO

/obj/item/weapon/storage/visuals/tray/attack(mob/living/carbon/M, mob/living/carbon/user, def_zone)
	dropitems(user, target = M, scatter = TRUE)
	playsound(M, pick('sound/items/trayhit1.ogg', 'sound/items/trayhit2.ogg'), VOL_EFFECTS_MASTER)
	return ..()

/obj/item/weapon/storage/visuals/tray/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/weapon/kitchen/rollingpin) && !contents.len && cooldown < world.time - 25 && user.a_intent == INTENT_HARM)
		user.visible_message("<span class='warning'>[user] bashes [src] with [I]!</span>")
		playsound(user, 'sound/effects/shieldbash.ogg', VOL_EFFECTS_MASTER)
		cooldown = world.time
	else
		return ..()

/obj/item/weapon/storage/visuals/tray/afterattack(atom/target, mob/user, proximity, params)
	if(!target)
		return
	if(!proximity)
		return
	if(target.is_open_container() && reagents.total_volume)
		return ..()
	if(collection_mode)
		gather_all(get_turf(target), user)
	else
		dropitems(user = user, target = target, scatter = FALSE)
	return

/obj/item/weapon/storage/visuals/tray/proc/dropitems(mob/living/user, atom/target, scatter = FALSE)
	for(var/obj/item/I in contents)
		var/turf/T = get_turf(target)
		remove_from_storage(I, new_location = T)
		if(scatter)
			T = get_turf(target)
			T = locate(T.x + rand(-2, 2), T.y + rand(-2, 2), T.z)
			I.throw_at(T, rand(1, 2), 1, user)

/obj/item/weapon/storage/visuals/tray/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, parabola = TRUE, datum/callback/callback)
	..()
	dropitems(user = thrower, target = target, scatter = TRUE)

/obj/item/weapon/storage/visuals/tray/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(!available_recipe)
		for(var/obj/item/I in contents)
			I.fire_act(air, exposed_temperature, exposed_volume)
		return

	else if(available_recipe && prob(10))
		var/turf/T = get_turf(src)
		var/byproduct = available_recipe.get_byproduct()
		var/obj/item/I = available_recipe.make_food(src)
		if(I)
			I.forceMove(T)
		if(byproduct)
			byproduct = new byproduct(T)

		update_overlays()

		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/grill], src)

		SSStatistics.score.meals++

/obj/item/weapon/storage/visuals/casserole
	name = "casserole pan"
	desc = "Для запекания предметов в печи."

	def_icon_state = "case-surgery"
	icon_state = "case-surgery_closed"
	item_state = "case-surgery"

	use_sound = 'sound/items/surgery_tray_use.ogg'

	flags = CONDUCT
	force = 8.0
	throw_speed = 1
	throw_range = 4
	w_class = SIZE_NORMAL

	max_storage_space = 18
	max_w_class = SIZE_SMALL

	require_opened = TRUE

	var/datum/recipe/available_recipe

/obj/item/weapon/storage/visuals/casserole/handle_reagents_change()
	. = ..()
	if(.)
		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/oven], src)

/obj/item/weapon/storage/visuals/casserole/handle_item_insertion(obj/item/I, prevent_warning = FALSE, NoUpdate = FALSE)
	. = ..()
	if(.)
		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/oven], src)

/obj/item/weapon/storage/visuals/casserole/remove_from_storage(obj/item/I, atom/new_location, NoUpdate = FALSE)
	. = ..()
	if(.)
		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/oven], src)

/obj/item/weapon/storage/visuals/casserole/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(opened)
		for(var/obj/item/I in contents)
			I.fire_act(air, exposed_temperature, exposed_volume)
		return

	else if(available_recipe && prob(10))
		var/turf/T = get_turf(src)
		var/byproduct = available_recipe.get_byproduct()
		var/obj/item/I = available_recipe.make_food(src)
		if(I)
			I.forceMove(T)
		if(byproduct)
			byproduct = new byproduct(T)

		available_recipe = select_recipe(global.cooking_recipes[/datum/recipe/oven], src)
		toggle_open()

		SSStatistics.score.meals++


///////////////////NEW//////////////////////

/obj/item/weapon/kitchen/mould
	name = "generic candy mould"
	desc = "You aren't sure what it's supposed to be."
	icon_state = "mould"
	force = 5
	throwforce = 5
	throw_speed = 3
	throw_range = 3
	w_class = SIZE_TINY
	attack_verb = list("bashed", "battered", "bludgeoned", "thrashed", "smashed")

/obj/item/weapon/kitchen/mould/bear
	name = "bear-shaped candy mould"
	desc = "It has the shape of a small bear imprinted into it."
	icon_state = "mould_bear"

/obj/item/weapon/kitchen/mould/worm
	name = "worm-shaped candy mould"
	desc = "It has the shape of a worm imprinted into it."
	icon_state = "mould_worm"

/obj/item/weapon/kitchen/mould/bean
	name = "bean-shaped candy mould"
	desc = "It has the shape of a bean imprinted into it."
	icon_state = "mould_bean"

/obj/item/weapon/kitchen/mould/ball
	name = "ball-shaped candy mould"
	desc = "It has a small sphere imprinted into it."
	icon_state = "mould_ball"

/obj/item/weapon/kitchen/mould/cane
	name = "cane-shaped candy mould"
	desc = "It has the shape of a cane imprinted into it."
	icon_state = "mould_cane"

/obj/item/weapon/kitchen/mould/cash
	name = "cash-shaped candy mould"
	desc = "It has the shape and design of fake money imprinted into it."
	icon_state = "mould_cash"

/obj/item/weapon/kitchen/mould/coin
	name = "coin-shaped candy mould"
	desc = "It has the shape of a coin imprinted into it."
	icon_state = "mould_coin"

/obj/item/weapon/kitchen/mould/loli
	name = "sucker mould"
	desc = "It has the shape of a sucker imprinted into it."
	icon_state = "mould_loli"
