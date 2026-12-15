/turf/simulated/var/zone/zone
/turf/simulated/var/open_directions

/turf/var/needs_air_update = FALSE
/turf/var/datum/gas_mixture/air

/turf/var/air_unsim_multiplier = 0
/turf/environment/snow/air_unsim_multiplier = 45 // speeds up zone air equalization process with snow turfs
#ifdef ZASDBG
/turf/var/verbose = FALSE
#endif

/turf/simulated/proc/update_graphic(list/graphic_add = null, list/graphic_remove = null)
	if(graphic_add && graphic_add.len)
		for(var/graphic_id in graphic_add)
			if(!global.tile_overlays_cache[graphic_id])
				continue

			vis_contents += pick(global.tile_overlays_cache[graphic_id])

	if(graphic_remove && graphic_remove.len)
		for(var/graphic_id in graphic_remove)
			if(!global.tile_overlays_cache[graphic_id])
				continue

			for(var/graphic_variation in global.tile_overlays_cache[graphic_id])
				if(!(graphic_variation in vis_contents))
					continue

				vis_contents -= graphic_variation
				break

/turf/proc/update_air_properties()
	var/block = FAST_C_AIRBLOCK(src, src)
	if(block & AIR_BLOCKED)
		//dbg(blocked)
		return TRUE

	#ifdef MULTIZAS
	for(var/d = 1, d < 64, d *= 2)
	#else
	for(var/d = 1, d < 16, d *= 2)
	#endif

		var/turf/unsim = get_step(src, d)

		if(!unsim)
			continue

		block = FAST_C_AIRBLOCK(unsim, src)

		if(block & AIR_BLOCKED)
			//unsim.dbg(air_blocked, turn(180,d))
			continue

		var/r_block = FAST_C_AIRBLOCK(src, unsim)

		if(r_block & AIR_BLOCKED)
			continue

		if(istype(unsim, /turf/simulated))

			var/turf/simulated/sim = unsim
			if(SSair.has_valid_zone(sim))

				SSair.connect(sim, src)

/*
	Simple heuristic for determining if removing the turf from it's zone will not partition the zone (A very bad thing).
	Instead of analyzing the entire zone, we only check the nearest 3x3 turfs surrounding the src turf.
	This implementation may produce false negatives but it (hopefully) will not produce any false postiives.
*/

/turf/simulated/proc/can_safely_remove_from_zone()
	if(!zone)
		return TRUE

	var/check_dirs = get_zone_neighbours(src)
	var/allow_error = FALSE

	switch(check_dirs)
		if(NORTH, SOUTH, WEST, EAST) //cardinal dir -> doesn't connect the zone
			return TRUE
		if(0, NORTH_SOUTH, EAST_WEST) // 0 (it's faster to rebuild) or tunnel
			return FALSE
		if(NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST) // we have 1 corner to check
			return check_zone_neighbours_corner(get_step(src, check_dirs), reverse_dir[check_dirs])
		if(NORTHWEST | SOUTHEAST)
			allow_error = TRUE // allow 1 of 4 corners without zone connection

	#ifdef MULTIZAS
	var/to_check = cornerdirsz
	#else
	var/to_check = cornerdirs
	#endif

	for(var/dir in to_check)

		//for each pair of "adjacent" cardinals (e.g. NORTH and WEST, but not NORTH and SOUTH)
		if((dir & check_dirs) == dir)
			//check that they are connected by the corner turf
			if(!check_zone_neighbours_corner(get_step(src, dir), reverse_dir[dir]))
				if(allow_error)
					allow_error = FALSE
				else
					return FALSE

	return TRUE

//helper for can_safely_remove_from_zone()
/proc/get_zone_neighbours(turf/simulated/T)
	. = 0
	if(istype(T) && T.zone)
		#ifdef MULTIZAS
		var/to_check = cardinalz
		#else
		var/to_check = cardinal
		#endif
		for(var/dir in to_check)
			var/turf/simulated/other = get_step(T, dir)
			if(istype(other) && other.zone == T.zone && !(FAST_C_AIRBLOCK(other, T) & AIR_BLOCKED))
				. |= dir

/proc/check_zone_neighbours_corner(turf/simulated/T, dir)
	if(istype(T) && T.zone)
		var/v = dir & NORTH_SOUTH
		var/h = dir & EAST_WEST
		var/turf/simulated/other = get_step(T, v)
		if(istype(other) && other.zone == T.zone && !(FAST_C_AIRBLOCK(other, T) & AIR_BLOCKED))
			other = get_step(T, h)
			if(istype(other) && other.zone == T.zone && !(FAST_C_AIRBLOCK(other, T) & AIR_BLOCKED))
				return TRUE
	return FALSE

/turf/simulated/update_air_properties()
	if(zone && zone.invalid) //this turf's zone is in the process of being rebuilt
		c_copy_air() //not very efficient :(
		zone = null //Easier than iterating through the list at the zone.

	var/s_block = FAST_C_AIRBLOCK(src, src)
	if(s_block & AIR_BLOCKED)
		#ifdef ZASDBG
		if(verbose)
			log_debug("Self-blocked.")
		//dbg(blocked)
		#endif
		if(zone)
			var/zone/z = zone

			if(can_safely_remove_from_zone()) //Helps normal airlocks avoid rebuilding zones all the time
				c_copy_air() //we aren't rebuilding, but hold onto the old air so it can be readded
				z.remove(src)
			else
				z.rebuild()

		return TRUE

	var/previously_open = open_directions
	open_directions = 0

	var/list/postponed
	#ifdef MULTIZAS
	for(var/d = 1, d < 64, d *= 2)
	#else
	for(var/d = 1, d < 16, d *= 2)
	#endif

		var/turf/unsim = get_step(src, d)

		if(!unsim) //edge of map
			continue

		var/block = FAST_C_AIRBLOCK(unsim, src)
		if(block & AIR_BLOCKED)

			#ifdef ZASDBG
			if(verbose)
				log_debug("[d] is blocked.")
			//unsim.dbg(air_blocked, turn(180,d))
			#endif

			continue

		var/r_block = FAST_C_AIRBLOCK(src, unsim)
		if(r_block & AIR_BLOCKED)

			#ifdef ZASDBG
			if(verbose)
				log_debug("[d] is blocked.")
			//dbg(air_blocked, d)
			#endif

			//Check that our zone hasn't been cut off recently.
			//This happens when windows move or are constructed. We need to rebuild.
			if((previously_open & d) && istype(unsim, /turf/simulated))
				var/turf/simulated/sim = unsim
				if(zone && sim.zone == zone)
					zone.rebuild()
					return

			continue

		open_directions |= d

		if(istype(unsim, /turf/simulated))

			var/turf/simulated/sim = unsim
			sim.open_directions |= reverse_dir[d]

			if(SSair.has_valid_zone(sim))

				//Might have assigned a zone, since this happens for each direction.
				if(!zone)

					//We do not merge if
					//    they are blocking us and we are not blocking them, or if
					//    we are blocking them and not blocking ourselves - this prevents tiny zones from forming on doorways.
					if(((block & ZONE_BLOCKED) && !(r_block & ZONE_BLOCKED)) || ((r_block & ZONE_BLOCKED) && !(s_block & ZONE_BLOCKED)))
						#ifdef ZASDBG
						if(verbose)
							log_debug("[d] is zone blocked.")

						//dbg(zone_blocked, d)
						#endif

						//Postpone this tile rather than exit, since a connection can still be made.
						if(!postponed)
							postponed = list()
						postponed.Add(sim)

					else

						sim.zone.add(src)

						#ifdef ZASDBG
						dbg(assigned)
						if(verbose)
							log_debug("Added to [zone]")
						#endif

				else if(sim.zone != zone)

					#ifdef ZASDBG
					if(verbose)
						log_debug("Connecting to [sim.zone]")
					#endif

					SSair.connect(src, sim)


			#ifdef ZASDBG
				else if(verbose)
					log_debug("[d] has same zone.")

			else if(verbose)
				log_debug("[d] has invalid zone.")
			#endif

		else

			//Postponing connections to tiles until a zone is assured.
			if(!postponed)
				postponed = list()
			postponed.Add(unsim)

	if(!SSair.has_valid_zone(src)) //Still no zone, make a new one.
		var/zone/newzone = new/zone()
		newzone.add(src)

	#ifdef ZASDBG
		dbg(created)

	ASSERT(zone)
	#endif

	//At this point, a zone should have happened. If it hasn't, don't add more checks, fix the bug.

	for(var/turf/T in postponed)
		SSair.connect(src, T)

/turf/proc/post_update_air_properties()
	if(connections)
		connections.update_all()

/turf/assume_air(datum/gas_mixture/giver) //use this for machines to adjust air
	return FALSE

/turf/proc/assume_gas(gasid, moles, temp = 0)
	return FALSE

/turf/return_air()
	//Create gas mixture to hold data for passing
	var/datum/gas_mixture/GM = new

	GM.adjust_multi("oxygen", oxygen, "carbon_dioxide", carbon_dioxide, "nitrogen", nitrogen, "phoron", phoron)
	GM.temperature = temperature

	return GM

/turf/remove_air(amount as num)
	var/datum/gas_mixture/GM = new

	var/sum = oxygen + carbon_dioxide + nitrogen + phoron
	if(sum > 0)
		GM.gas["oxygen"] = (oxygen / sum) * amount
		GM.gas["carbon_dioxide"] = (carbon_dioxide / sum) * amount
		GM.gas["nitrogen"] = (nitrogen / sum) * amount
		GM.gas["phoron"] = (phoron / sum) * amount

	GM.temperature = temperature
	GM.update_values()

	return GM

/turf/simulated/assume_air(datum/gas_mixture/giver)
	var/datum/gas_mixture/my_air = return_air()
	my_air.merge(giver)

/turf/simulated/assume_gas(gasid, moles, temp = null)
	var/datum/gas_mixture/my_air = return_air()

	if(isnull(temp))
		my_air.adjust_gas(gasid, moles)
	else
		my_air.adjust_gas_temp(gasid, moles, temp)

	return TRUE

/turf/simulated/remove_air(amount as num)
	var/datum/gas_mixture/my_air = return_air()
	return my_air.remove(amount)

/turf/simulated/return_air()
	if(zone)
		if(!zone.invalid)
			SSair.mark_zone_update(zone)
			return zone.air
		else
			if(!air)
				make_air()
			c_copy_air()
			return air
	else
		if(!air)
			make_air()
		return air

/turf/proc/make_air()
	air = new
	if(airless)
		air.copy_from(SSenvironment.air[z])
	else
		air.temperature = temperature
		air.adjust_multi("oxygen", oxygen, "carbon_dioxide", carbon_dioxide, "nitrogen", nitrogen, "phoron", phoron)

/turf/simulated/proc/c_copy_air()
	if(!air)
		air = new/datum/gas_mixture
	air.copy_from(zone.air)
	air.group_multiplier = 1
