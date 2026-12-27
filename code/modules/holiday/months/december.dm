/datum/holiday/human_rights
	name = "Human-Rights Day"
	begin_day = 10
	begin_month = DECEMBER

/datum/holiday/monkey
	name = MONKEYDAY
	begin_day = 14
	begin_month = DECEMBER

/datum/holiday/xmas
	name = "Catolic Christmas"
	begin_day = 23
	begin_month = DECEMBER
	end_day = 27

	// Order is important. SW_ADMINS, SW_MENTORS, SW_XENOVISORS, SW_DEVELOPERS
	staffwho_group_name = list("Elf-Admins", "Snowmans", "Beastvisors", "Reindeers")
	staffwho_prefixs = list("Angelic", "Chilly", "Freezing", "Snowy", "Fun filled", "Icy", "Triumphant", "Whimsical", "Chilling", "Warmhearted", "Charming", "Beautiful", "Adorable", "Elegant", "Lovely", "Elf", "Deer")
	staffwho_no_staff = "Santa`s sleigh is nowhere to be seen"

/datum/holiday/xmas/greet()
	return "Have a merry Christmas!"

/datum/holiday/new_year
	name = NEW_YEAR
	begin_day = 25
	begin_month = DECEMBER
	end_day = 9
	end_month = JANUARY

	wall_decorations = list(
		/obj/item/decoration/garland = 75,
		/obj/item/decoration/snowflake = 20,
		/obj/item/decoration/wreath = 5,
	)

	window_decorations = list(
		/obj/item/decoration/garland = 100,
	)

	table_decorations = list(
		/obj/item/decoration/snowman = 5,
		/obj/item/device/flashlight/lamp/fir_small = 15,
		/obj/item/weapon/cracker = 40,
		/obj/item/weapon/sparkler = 40,
	)

	tinsel_decorations = list(
		/obj/effect/ebeam/tinsel = 80,
		/obj/effect/ebeam/tinsel/fluffy = 5,
		/obj/effect/ebeam/tinsel/fluffy/red = 5,
		/obj/effect/ebeam/tinsel/fluffy/blue = 5,
		/obj/effect/ebeam/tinsel/fluffy/yellow = 5,
	)

/datum/holiday/new_year/getStationPrefix()
	return pick("Party","New","Hangover","Resolution", "Auld")

/datum/holiday/new_year/celebrate()
	for(var/obj/structure/flora/tree/pine/xmas in tree_xmas_list)
		if(!is_station_level(xmas.z))
			continue
		for(var/turf/simulated/floor/T in orange(1, xmas))
			for(var/i = 1, i <= rand(1, 5), i++)
				new /obj/item/weapon/a_gift(T)

	for(var/mob/living/carbon/ian/Ian in carbon_list)
		Ian.equip_to_slot_if_possible(new /obj/item/clothing/head/helmet/space/santahat(Ian), SLOT_HEAD)

/datum/holiday/boxing
	name = "Boxing Day"
	begin_day = 26
	begin_month = DECEMBER
