/obj/effect/spawner/holiday_tinsel
	name = "tinsel spawner"
	icon = 'icons/effects/tinsel_spawner.dmi'
	icon_state = "4_4"

	layer = TALL_STRUCTURE

	var/offset_x = 0
	var/offset_y = 0

/obj/effect/spawner/holiday_tinsel/atom_init()
	..()

	if(!offset_x && !offset_y)
		return INITIALIZE_HINT_QDEL

	var/tinsel_type = pickweight(SSholiday.decorations[TINSEL_DECOR])
	var/atom/tinsel = tinsel_type
	if(!ispath(tinsel_type))
		return INITIALIZE_HINT_QDEL

	var/turf/L = get_turf(src)
	var/turf/T = locate(src.x + offset_x, src.y + offset_y, src.z)

	if(!L || !T)
		return INITIALIZE_HINT_QDEL

	var/additional_offset_x = offset_x ? 8 : 0

	L.Beam(T, tinsel::icon_state, tinsel::icon, time=INFINITY, maxdistance=10, beam_type=tinsel_type, loose_factor = 0.7, dense_beam = FALSE, origin_additional_pixel_x = additional_offset_x + pixel_w, origin_additional_pixel_y = 16 + pixel_z, target_additional_pixel_x = pixel_w - additional_offset_x, target_additional_pixel_y = 16 + pixel_z)

	return INITIALIZE_HINT_QDEL



/obj/effect/spawner/holiday_tinsel/tinsel_0_4
	icon_state = "0_4"

	offset_x = 0
	offset_y = 4

/obj/effect/spawner/holiday_tinsel/tinsel_1_4
	icon_state = "1_4"

	offset_x = 1
	offset_y = 4

/obj/effect/spawner/holiday_tinsel/tinsel_2_4
	icon_state = "2_4"

	offset_x = 2
	offset_y = 4

/obj/effect/spawner/holiday_tinsel/tinsel_3_4
	icon_state = "3_4"

	offset_x = 3
	offset_y = 4

/obj/effect/spawner/holiday_tinsel/tinsel_4_4
	icon_state = "4_4"

	offset_x = 4
	offset_y = 4

/obj/effect/spawner/holiday_tinsel/tinsel_4_3
	icon_state = "4_3"

	offset_x = 4
	offset_y = 3

/obj/effect/spawner/holiday_tinsel/tinsel_4_2
	icon_state = "4_2"

	offset_x = 4
	offset_y = 2

/obj/effect/spawner/holiday_tinsel/tinsel_4_1
	icon_state = "4_1"

	offset_x = 4
	offset_y = 1

/obj/effect/spawner/holiday_tinsel/tinsel_4_0
	icon_state = "4_0"

	offset_x = 4
	offset_y = 0

/obj/effect/spawner/holiday_tinsel/tinsel_4_m1
	icon_state = "4_-1"

	offset_x = 4
	offset_y = -1

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_4_m2
	icon_state = "4_-2"

	offset_x = 4
	offset_y = -2

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_4_m3
	icon_state = "4_-3"

	offset_x = 4
	offset_y = -3

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_4_m4
	icon_state = "4_-4"

	offset_x = 4
	offset_y = -4

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_3_m4
	icon_state = "3_-4"

	offset_x = 3
	offset_y = -4

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_2_m4
	icon_state = "2_-4"

	offset_x = 2
	offset_y = -4

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_1_m4
	icon_state = "1_-4"

	offset_x = 1
	offset_y = -4

	pixel_y = -128



/obj/effect/spawner/holiday_tinsel/tinsel_0_3
	icon_state = "0_3"

	offset_x = 0
	offset_y = 3

/obj/effect/spawner/holiday_tinsel/tinsel_1_3
	icon_state = "1_3"

	offset_x = 1
	offset_y = 3

/obj/effect/spawner/holiday_tinsel/tinsel_2_3
	icon_state = "2_3"

	offset_x = 2
	offset_y = 3

/obj/effect/spawner/holiday_tinsel/tinsel_3_3
	icon_state = "3_3"

	offset_x = 3
	offset_y = 3

/obj/effect/spawner/holiday_tinsel/tinsel_3_2
	icon_state = "3_2"

	offset_x = 3
	offset_y = 2

/obj/effect/spawner/holiday_tinsel/tinsel_3_1
	icon_state = "3_1"

	offset_x = 3
	offset_y = 1

/obj/effect/spawner/holiday_tinsel/tinsel_3_0
	icon_state = "3_0"

	offset_x = 3
	offset_y = 0

/obj/effect/spawner/holiday_tinsel/tinsel_3_m1
	icon_state = "3_-1"

	offset_x = 3
	offset_y = -1

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_3_m2
	icon_state = "3_-2"

	offset_x = 3
	offset_y = -2

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_3_m3
	icon_state = "3_-3"

	offset_x = 3
	offset_y = -3

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_2_m3
	icon_state = "2_-3"

	offset_x = 2
	offset_y = -3

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_1_m3
	icon_state = "1_-3"

	offset_x = 1
	offset_y = -3

	pixel_y = -128



/obj/effect/spawner/holiday_tinsel/tinsel_0_2
	icon_state = "0_2"

	offset_x = 0
	offset_y = 2

/obj/effect/spawner/holiday_tinsel/tinsel_1_2
	icon_state = "1_2"

	offset_x = 1
	offset_y = 2

/obj/effect/spawner/holiday_tinsel/tinsel_2_2
	icon_state = "2_2"

	offset_x = 2
	offset_y = 2

/obj/effect/spawner/holiday_tinsel/tinsel_2_1
	icon_state = "2_1"

	offset_x = 2
	offset_y = 1

/obj/effect/spawner/holiday_tinsel/tinsel_2_0
	icon_state = "2_0"

	offset_x = 2
	offset_y = 0

/obj/effect/spawner/holiday_tinsel/tinsel_2_m1
	icon_state = "2_-1"

	offset_x = 2
	offset_y = -1

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_2_m2
	icon_state = "2_-2"

	offset_x = 2
	offset_y = -2

	pixel_y = -128

/obj/effect/spawner/holiday_tinsel/tinsel_1_m2
	icon_state = "1_-2"

	offset_x = 1
	offset_y = -2

	pixel_y = -128



/obj/effect/spawner/holiday_tinsel/tinsel_0_1
	icon_state = "0_1"

	offset_x = 0
	offset_y = 1

/obj/effect/spawner/holiday_tinsel/tinsel_1_1
	icon_state = "1_1"

	offset_x = 1
	offset_y = 1

/obj/effect/spawner/holiday_tinsel/tinsel_1_0
	icon_state = "1_0"

	offset_x = 1
	offset_y = 0

/obj/effect/spawner/holiday_tinsel/tinsel_1_m1
	icon_state = "1_-1"

	offset_x = 1
	offset_y = -1

	pixel_y = -128
