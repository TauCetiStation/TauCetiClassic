/datum/xgm_temperature_overlay/cold
	id = "cold"

	icon_state = "snowfloor"

	temperature_range = list(0, T0C)

/datum/xgm_temperature_overlay/verycold
	id = "verycold"

	temperature_range = list(0, T0C - 75)

	overlay_particle_type = /particles/mist/turf_mist/cold

	variations = 5

/datum/xgm_temperature_overlay/hot
	id = "hot"

	temperature_range = list(T0C + 100, T0C + 500)

	overlay_particle_type = /particles/turf_smoke/heatwave
	overlay_particle_flags = PARTICLE_DISPLACE_EFFECT

	variations = 5

/datum/xgm_temperature_overlay/hotter
	id = "hotter"

	temperature_range = list(T0C + 500, T0C + 1500)

	overlay_particle_type = /particles/turf_smoke/heatwave/hotter
	overlay_particle_flags = PARTICLE_DISPLACE_EFFECT

	variations = 3

/datum/xgm_temperature_overlay/hottest
	id = "hottest"

	temperature_range = list(T0C + 1500, INFINITY)

	overlay_particle_type = /particles/turf_smoke/heatwave/hottest
	overlay_particle_flags = PARTICLE_DISPLACE_EFFECT

	variations = 3
