SUBSYSTEM_DEF(sun)
	name = "Sun"

	init_order = SS_INIT_SUN
	wait       = SS_WAIT_SUN

	flags = SS_POST_FIRE_TIMING

	var/angle
	var/dx
	var/dy
	var/rate
	var/list/solars	= list()
	var/nexttime = 3600		// Replacement for var/counter to force the sun to move every X IC minutes
	var/lastAngleUpdate

	var/list/solar_areas = list()
	var/list/panels_hp
	var/list/panels_dust

/datum/controller/subsystem/sun/PreInit()
	angle = rand (0,360)			// the station position to the sun is randomised at round start
	rate = rand(500,2000)/1000			// 50% - 200% of standard rotation
	if(prob(50))					// same chance to rotate clockwise than counter-clockwise
		rate = -rate

/datum/controller/subsystem/sun/Initialize()
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(setup_solar_panels))

	SScontinuity.register(src, key = "solar_panels", version = 1, map_specific = TRUE)

	..()

/datum/controller/subsystem/sun/continuity_scheme()
	return new /datum/validated_set(list(
			"solar_panels_hp" = new /datum/validator/array(
				key_validator = new /datum/validator/text,
				element_validator = new /datum/validator/num(
					min = 0,
					max = 150
				)
			),
			"solar_panels_dust" = new /datum/validator/array(
				key_validator = new /datum/validator/text,
				element_validator = new /datum/validator/num(
					min = 0,
					max = 100
				)
			)
	))

/datum/controller/subsystem/sun/continuity_save(datum/validated_set/data)
	var/list/saved_panels_hp = list()
	var/list/saved_panels_dust = list()

	for(var/obj/machinery/power/solar/solar_panel in solars)
		var/turf/T = get_turf(solar_panel)
		var/area/A = T.loc
		if(!(A.name in solar_areas))
			continue

		saved_panels_hp["[T.x]_[T.y]_[T.z]"] = clamp(solar_panel.get_integrity(), 0, solar_panel.max_integrity)
		saved_panels_dust["[T.x]_[T.y]_[T.z]"] = clamp(solar_panel.dust_percent, 0, 100)


	data.set_raw_value("solar_panels_hp", saved_panels_hp)
	data.set_raw_value("solar_panels_dust", saved_panels_dust)
	return data

/datum/controller/subsystem/sun/continuity_load(datum/validated_set/data)
	panels_hp = data.get_value("solar_panels_hp") || null
	panels_dust = data.get_value("solar_panels_dust") || null

/datum/controller/subsystem/sun/proc/setup_solar_panels()
	for(var/obj/machinery/power/solar/solar_panel in solars)
		var/turf/T = get_turf(solar_panel)
		if(!is_station_level(T.z) && !is_mining_level(T.z))
			continue

		var/area/A = T.loc
		if(!(A.name in solar_areas))
			solar_areas += A.name

		if(!panels_hp || !panels_dust)
			continue

		if(isnull(panels_hp["[T.x]_[T.y]_[T.z]"]) || isnull(panels_dust["[T.x]_[T.y]_[T.z]"]))
			qdel(solar_panel)
			continue

		solar_panel.update_integrity(panels_hp["[T.x]_[T.y]_[T.z]"])
		solar_panel.dust_percent = panels_dust["[T.x]_[T.y]_[T.z]"]
		solar_panel.update_icon()

/datum/controller/subsystem/sun/stat_entry(msg)
	..("P:[solars.len]")

/datum/controller/subsystem/sun/fire()
	angle = ((rate*world.time/100)%360 + 360)%360

	/*
		Yields a 45 - 75 IC minute rotational period
		Rotation rate can vary from 4.8 deg/min to 8 deg/min (288 to 480 deg/hr)
	*/
	if(lastAngleUpdate != angle)
		for(var/obj/machinery/power/tracker/T in solars)
			if(!T.powernet)
				solars -= T
				continue
			T.set_angle(angle)
	lastAngleUpdate=angle

	nexttime = nexttime + 600	// 600 world.time ticks = 1 minute

	// now calculate and cache the (dx,dy) increments for line drawing
	var/s = sin(angle)
	var/c = cos(angle)

	if(c == 0)
		dx = 0
		dy = s

	else if( abs(s) < abs(c))
		dx = s / abs(c)
		dy = c / abs(c)
	else
		dx = s/abs(s)
		dy = c / abs(s)

	for(var/obj/machinery/power/solar/S in solars)
		if(!S.powernet)
			solars -= S
			continue
		if(S.control)
			occlusion(S)

// for a solar panel, trace towards sun to see if we're in shadow
/datum/controller/subsystem/sun/proc/occlusion(obj/machinery/power/solar/S)
	var/ax = S.x		// start at the solar panel
	var/ay = S.y

	for(var/i = 1 to 20)		// 20 steps is enough
		ax += dx	// do step
		ay += dy

		var/turf/T = locate( round(ax,0.5),round(ay,0.5),S.z)
		if(T.x == 1 || T.x==world.maxx || T.y==1 || T.y==world.maxy)		// not obscured if we reach the edge
			break

		if(T.density)			// if we hit a solid turf, panel is obscured
			S.obscured = 1
			return

	S.obscured = 0		// if hit the edge or stepped 20 times, not obscured
	S.update_solar_exposure()
