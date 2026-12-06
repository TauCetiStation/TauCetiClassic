SUBSYSTEM_DEF(demo)
	name = "Demo"
	flags = SS_TICKER | SS_SHOW_IN_MC_TAB
	wait = SS_WAIT_DEMO
	priority = SS_PRIORITY_DEMO
	init_order = SS_INIT_DEMO

	var/demo_file
	var/list/pre_init_lines = list() // stuff like chat before the init
	var/list/icon_cache = list()
	var/list/icon_state_caches = list()
	var/list/name_cache = list()

	var/list/marked_dirty = list()
	var/list/marked_new = list()
	var/list/marked_turfs = list()
	var/list/del_list = list()

	var/last_written_time = null
	var/last_chat_message = null

	// stats stuff
	var/last_queued = 0
	var/last_completed = 0

/datum/controller/subsystem/demo/proc/write_time()
	if(!can_fire)
		return
	var/new_time = world.time
	if(last_written_time != new_time)
		if(initialized)
			WRITE_FILE(demo_file, "time [new_time]")
		else
			pre_init_lines += "time [new_time]"
	last_written_time = new_time

/datum/controller/subsystem/demo/proc/write_event_line(line)
	if(!can_fire)
		return
	write_time()
	if(initialized)
		WRITE_FILE(demo_file, line)
	else
		pre_init_lines += line

/datum/controller/subsystem/demo/proc/write_chat(target, text)
	if(!can_fire)
		return
	var/target_text = ""
	if(target == clients)
		target_text = "world"
	else if(islist(target))
		var/list/target_keys = list()
		for(var/T in target)
			var/client/C = CLIENT_FROM_VAR(T)
			if(C)
				target_keys += C.ckey
		if(!target_keys.len)
			return
		target_text = jointext(target_keys, ",")
	else
		var/client/C = CLIENT_FROM_VAR(target)
		if(C)
			target_text = C.ckey
		else
			return
	write_event_line("chat [target_text] [last_chat_message == text ? "=" : json_encode(text)]")
	last_chat_message = text

/datum/controller/subsystem/demo/Initialize()
	if(!config.record_replays)
		stop_demo() // todo: lagswith should have higher priority to be able to stop demo initialization
		return ..()
	demo_file = file("[global.log_directory]/demo.txt")
	WRITE_FILE(demo_file, "demo version 1") // increment this if you change the format
	WRITE_FILE(demo_file, "commit [GetGitMasterCommit()]")

	// write a "snapshot" of the world at this point.
	// start with turfs
	info("\[demo\] Writing turfs...")
	WRITE_FILE(demo_file, "init [world.maxx] [world.maxy] [world.maxz]")
	marked_turfs.len = 0
	for(var/z in 1 to world.maxz)
		var/row_list = list()
		var/last_appearance
		var/rle_count = 1
		for(var/y in 1 to world.maxy)
			for(var/x in 1 to world.maxx)
				var/turf/T = locate(x,y,z)
				T.demo_last_appearance = T.appearance
				var/this_appearance
				// environment turfs are difficult to RLE otherwise, because they all
				// have different appearances despite being the same thing.
				if(isenvironmentturf(T))
					this_appearance = "s" // save the bytes
				else
					this_appearance = T.appearance
				if(this_appearance == last_appearance)
					rle_count++
				else
					if(rle_count > 1)
						row_list += rle_count
					rle_count = 1
					if(istext(this_appearance))
						row_list += this_appearance
					else
						// do a diff with the previous turf to save those bytes
						row_list += encode_appearance(this_appearance, istext(last_appearance) ? null : last_appearance, encoded_type = T.type, remove_overlays = T.flags_2 & PROHIBIT_OVERLAYS_FOR_DEMO_2)
				last_appearance = this_appearance
		if(rle_count > 1)
			row_list += rle_count
		WRITE_FILE(demo_file, jointext(row_list, ","))
	CHECK_TICK
	// then do objects
	info("\[demo\] Writing objects")
	marked_new.len = 0
	marked_dirty.len = 0
	for(var/z in 1 to world.maxz)
		var/spacing = 0
		var/row_list = list()
		for(var/y in 1 to world.maxy)
			for(var/x in 1 to world.maxx)
				var/turf/T = locate(x,y,z)
				var/list/turf_list = list()
				for(var/C in T.contents)
					var/atom/movable/as_movable = C
					if(as_movable.loc != T)
						continue
					if((isobj(C) || ismob(C)) && !(as_movable.flags_2 & PROHIBIT_FOR_DEMO_2))
						turf_list += encode_init_obj(C)
				if(turf_list.len)
					if(spacing)
						row_list += spacing
						spacing = 0
					row_list += turf_list
				spacing++
			CHECK_TICK // This is a bit risky because something might change but meh, its not a big deal.
		WRITE_FILE(demo_file, jointext(row_list, ","))

	// track objects that exist in nullspace
	var/nullspace_list = list()
	for(var/atom/movable/M in world)
		if(M.loc != null)
			continue
		if((!isobj(M) && !ismob(M)) || !(M.flags_2 & PROHIBIT_FOR_DEMO_2))
			continue
		nullspace_list += encode_init_obj(M)
		CHECK_TICK
	WRITE_FILE(demo_file, jointext(nullspace_list, ","))

	for(var/line in pre_init_lines)
		WRITE_FILE(demo_file, line)

	initialized = TRUE

	return ..()

/datum/controller/subsystem/demo/fire()
	if(!src.marked_new.len && !src.marked_dirty.len && !src.marked_turfs.len && !src.del_list.len)
		return // nothing to do

	last_queued = src.marked_new.len + src.marked_dirty.len + src.marked_turfs.len
	last_completed = 0

	write_time()
	if(src.del_list.len)
		var/s = "del [jointext(src.del_list, ",")]" // if I don't do it like this I get "incorrect number of macro arguments" because byond is stupid and sucks
		WRITE_FILE(demo_file, s)
	src.del_list.len = 0

	var/canceled = FALSE

	var/list/marked_dirty = src.marked_dirty
	var/list/dirty_updates = list()
	while(marked_dirty.len)
		last_completed++
		var/atom/movable/M = marked_dirty[marked_dirty.len]
		marked_dirty.len--
		if(QDELETED(M))
			continue
		if(M.loc == M.demo_last_loc && M.appearance == M.demo_last_appearance)
			continue
		var/loc_string = "="
		if(M.loc != M.demo_last_loc)
			loc_string = "null"
			if(isturf(M.loc))
				loc_string = "[M.x],[M.y],[M.z]"
			else if(ismovable(M.loc))
				loc_string = "\ref[M.loc]"
			M.demo_last_loc = M.loc
		var/appearance_string = "="
		if(M.appearance != M.demo_last_appearance)
			appearance_string = encode_appearance(M.appearance, M.demo_last_appearance, encoded_type = M.type, remove_overlays = M.flags_2 & PROHIBIT_OVERLAYS_FOR_DEMO_2)
			M.demo_last_appearance = M.appearance
		dirty_updates += "\ref[M] [loc_string] [appearance_string]"
		if(MC_TICK_CHECK)
			canceled = TRUE
			break
	if(dirty_updates.len)
		var/s = "update [jointext(dirty_updates, ",")]"
		WRITE_FILE(demo_file, s)
	if(canceled)
		return;


	var/list/marked_new = src.marked_new
	var/list/new_updates = list()
	while(marked_new.len)
		last_completed++
		var/atom/movable/M = marked_new[marked_new.len]
		marked_new.len--
		if(QDELETED(M))
			continue
		var/loc_string = "null"
		if(isturf(M.loc))
			loc_string = "[M.x],[M.y],[M.z]"
		else if(ismovable(M.loc))
			loc_string = "\ref[M.loc]"
		M.demo_last_appearance = M.appearance
		new_updates += "\ref[M] [loc_string] [encode_appearance(M.appearance, encoded_type = M.type, remove_overlays = M.flags_2 & PROHIBIT_OVERLAYS_FOR_DEMO_2)]"
		if(MC_TICK_CHECK)
			canceled = TRUE
			break
	if(new_updates.len)
		var/s = "new [jointext(new_updates, ",")]"
		WRITE_FILE(demo_file, s)
	if(canceled)
		return;


	var/list/marked_turfs = src.marked_turfs
	var/list/turf_updates = list()
	while(marked_turfs.len)
		last_completed++
		var/turf/T = marked_turfs[marked_turfs.len]
		marked_turfs.len--
		if(T && T.appearance != T.demo_last_appearance)
			turf_updates += "([T.x],[T.y],[T.z])=[encode_appearance(T.appearance, T.demo_last_appearance, encoded_type = T.type, remove_overlays = T.flags_2 & PROHIBIT_OVERLAYS_FOR_DEMO_2)]"
			T.demo_last_appearance = T.appearance
			if(MC_TICK_CHECK)
				canceled = TRUE
				break
	if(turf_updates.len)
		var/s = "turf [jointext(turf_updates, ",")]"
		WRITE_FILE(demo_file, s)
	if(canceled)
		return;

/datum/controller/subsystem/demo/proc/encode_init_obj(atom/movable/M)
	M.demo_last_loc = M.loc
	M.demo_last_appearance = M.appearance
	var/encoded_appearance = encode_appearance(M.appearance, encoded_type = M.type, remove_overlays = M.flags_2 & PROHIBIT_OVERLAYS_FOR_DEMO_2)
	var/list/encoded_contents = list()
	for(var/C in M.contents)
		var/atom/A = C
		if((isobj(A) || ismob(A)) && !(A.flags_2 & PROHIBIT_FOR_DEMO_2))
			encoded_contents += encode_init_obj(A)
	return "\ref[M]=[encoded_appearance][(encoded_contents.len ? "([jointext(encoded_contents, ",")])" : "")]"

// please make sure the order you call this function in is the same as the order you write
/datum/controller/subsystem/demo/proc/encode_appearance(image/appearance, image/diff_appearance, diff_remove_overlays = FALSE, atom/encoded_type = null, remove_overlays = FALSE)
	if(appearance == null)
		return "n"
	if(appearance == diff_appearance)
		return "="

	var/appearance_icon = appearance.icon
	var/appearance_icon_state = appearance.icon_state
	// some dirty hacks for smooth objects/turfs
	if(encoded_type && initial(encoded_type.smooth) != SMOOTH_FALSE)
		appearance_icon = initial(encoded_type.smooth_icon_initial)
		if(!appearance_icon)
			appearance_icon = initial(encoded_type.icon)
		appearance_icon_state = initial(encoded_type.icon_state)

	var/icon_txt = "[appearance_icon]"
	var/cached_icon = icon_cache[icon_txt] || icon_txt
	var/list/icon_state_cache
	if(!isnum(cached_icon))
		icon_cache[icon_txt] = icon_cache.len + 1
		icon_state_cache = (icon_state_caches[++icon_state_caches.len] = list())
	else
		icon_state_cache = icon_state_caches[cached_icon]

	var/list/cached_icon_state = icon_state_cache[appearance_icon_state] || appearance_icon_state
	if(!isnum(cached_icon_state))
		icon_state_cache[appearance_icon_state] = icon_state_cache.len + 1

	var/cached_name = name_cache[appearance.name] || appearance.name
	if(!isnum(cached_name))
		name_cache[appearance.name] = name_cache.len + 1

	var/color_string = appearance.color || "w"
	if(islist(color_string))
		var/list/old_list = appearance.color
		var/list/inted = list()
		inted.len = old_list.len
		for(var/i in 1 to old_list.len)
			inted[i] += round(old_list[i] * 255)
		color_string = jointext(inted, ",")
	var/list/overlays_list = appearance.overlays.len && !remove_overlays ? encode_render_list(appearance.overlays, appearance) : null
	var/overlays_string = length(overlays_list) ? "\[[jointext(overlays_list, ",")]]" : "\[]"

	var/list/underlays_list = appearance.underlays.len ? encode_render_list(appearance.underlays, appearance) : null
	var/underlays_string = length(underlays_list) ? "\[[jointext(underlays_list, ",")]]" : "\[]"

	var/appearance_transform_string = "i"
	if(appearance.transform)
		var/matrix/M = appearance.transform
		appearance_transform_string = "[M.a],[M.b],[M.c],[M.d],[M.e],[M.f]"
		if(appearance_transform_string == "1,0,0,0,1,0")
			appearance_transform_string = "i"
	var/list/appearance_list = list(
		json_encode(cached_icon),
		json_encode(cached_icon_state),
		json_encode(cached_name),
		appearance.appearance_flags,
		appearance.layer,
		appearance.plane == -32767 ? "" : appearance.plane,
		appearance.dir == 2 ? "" : appearance.dir,
		appearance.color ? color_string : "",
		appearance.alpha == 255 ? "" : appearance.alpha,
		appearance.pixel_x == 0 ? "" : appearance.pixel_x,
		appearance.pixel_y == 0 ? "" : appearance.pixel_y,
		appearance.blend_mode <= 1 ? "" : appearance.blend_mode,
		appearance_transform_string != "i" ? appearance_transform_string : "",
		appearance:invisibility == INVISIBILITY_NONE ? "" : appearance:invisibility, // colon because dreamchecker is dumb
		appearance.pixel_w == 0 ? "" : appearance.pixel_w,
		appearance.pixel_z == 0 ? "" : appearance.pixel_z,
		length(overlays_list) ? overlays_string : "",
		length(underlays_list) ? underlays_string : ""
		)
	while(appearance_list[appearance_list.len] == "" && appearance_list.len > 0)
		appearance_list.len--

	var/undiffed_string = "{[jointext(appearance_list, ";")]}"

	if(diff_appearance)
		var/overlays_identical = TRUE
		if(diff_remove_overlays)
			overlays_identical = (appearance.overlays.len == 0)
		else if(appearance.overlays.len != diff_appearance.overlays.len)
			overlays_identical = FALSE
		else
			for(var/i in 1 to appearance.overlays.len)
				if(appearance.overlays[i] != diff_appearance.overlays[i])
					overlays_identical = FALSE
					break

		var/underlays_identical = TRUE
		if(diff_remove_overlays)
			underlays_identical = (appearance.underlays.len == 0)
		else if(appearance.underlays.len != diff_appearance.underlays.len)
			underlays_identical = FALSE
		else
			for(var/i in 1 to appearance.underlays.len)
				if(appearance.underlays[i] != diff_appearance.underlays[i])
					underlays_identical = FALSE
					break

		var/diff_transform_string = "i"
		if(diff_appearance.transform)
			var/matrix/M = diff_appearance.transform
			diff_transform_string = "[M.a],[M.b],[M.c],[M.d],[M.e],[M.f]"
			if(diff_transform_string == "1,0,0,0,1,0")
				diff_transform_string = "i"

		var/list/diffed_appearance_list = list(
			json_encode(cached_icon),
			json_encode(cached_icon_state),
			json_encode(cached_name),
			appearance.appearance_flags == diff_appearance.appearance_flags ? "" : appearance.appearance_flags,
			appearance.layer == diff_appearance.layer ? "" : appearance.layer,
			appearance.plane == diff_appearance.plane ? "" : appearance.plane,
			appearance.dir == diff_appearance.dir ? "" : appearance.dir,
			appearance.color == diff_appearance.color ? "" : color_string,
			appearance.alpha == diff_appearance.alpha ? "" : appearance.alpha,
			appearance.pixel_x == diff_appearance.pixel_x ? "" : appearance.pixel_x,
			appearance.pixel_y == diff_appearance.pixel_y ? "" : appearance.pixel_y,
			appearance.blend_mode == diff_appearance.blend_mode ? "" : appearance.blend_mode,
			appearance_transform_string == diff_transform_string ? "" : appearance_transform_string,
			appearance:invisibility == diff_appearance:invisibility ? "" : appearance:invisibility, // colon because dreamchecker is too dumb
			appearance.pixel_w == diff_appearance.pixel_w ? "" : appearance.pixel_w,
			appearance.pixel_z == diff_appearance.pixel_z ? "" : appearance.pixel_z,
			overlays_identical ? "" : overlays_string,
			underlays_identical ? "" :underlays_string
			)
		while(diffed_appearance_list[diffed_appearance_list.len] == "" && diffed_appearance_list.len > 0)
			diffed_appearance_list.len--

		var/diffed_string = "~{[jointext(diffed_appearance_list, ";")]}"
		if(length(diffed_string) < length(undiffed_string))
			return diffed_string
	return undiffed_string

// emissive masks only feed plane master filters, the viewer would draw them as plain sprites
/datum/controller/subsystem/demo/proc/encode_render_list(list/images, image/parent)
	. = list()
	for(var/image/child as anything in images)
		if(!child || !IS_EMISSIVE_RENDER_PLANE(child.plane))
			. += encode_appearance(child, parent, TRUE)

/datum/controller/subsystem/demo/stat_entry(msg)
	msg += "Remaining: {"
	msg += "Trf:[marked_turfs.len]|"
	msg += "New:[marked_new.len]|"
	msg += "Upd:[marked_dirty.len]|"
	msg += "Del:[del_list.len]"
	msg += "}"
	..(msg)

/datum/controller/subsystem/demo/proc/mark_turf(turf/T)
	if(!can_fire)
		return
	if(!isturf(T) || T.flags_2 & PROHIBIT_FOR_DEMO_2)
		return
	marked_turfs[T] = TRUE

/datum/controller/subsystem/demo/proc/mark_new(atom/movable/M)
	if(!can_fire)
		return
	if((!isobj(M) && !ismob(M)) || M.flags_2 & PROHIBIT_FOR_DEMO_2)
		return
	if(QDELETED(M))
		return
	marked_new[M] = TRUE
	if(marked_dirty[M])
		marked_dirty -= M

// I can't wait for when TG ports this and they make this a #define macro.
/datum/controller/subsystem/demo/proc/mark_dirty(atom/movable/M)
	if(!can_fire)
		return
	if((!isobj(M) && !ismob(M)) || M.flags_2 & PROHIBIT_FOR_DEMO_2)
		return
	if(QDELETED(M))
		return
	if(!marked_new[M])
		marked_dirty[M] = TRUE

/datum/controller/subsystem/demo/proc/mark_destroyed(atom/movable/M)
	if(!can_fire)
		return
	if(!isobj(M) && !ismob(M))
		return
	if(marked_new[M])
		marked_new -= M
	if(marked_dirty[M])
		marked_dirty -= M
	if(initialized)
		del_list["\ref[M]"] = 1

/datum/controller/subsystem/demo/proc/stop_demo(source)
	if(source)
		var/blame_note = "<span class='warning big'>!!Demo recording interrupted by [source]!!</span>"
		write_event_line("chat world [json_encode(blame_note)]")
	flags |= SS_NO_FIRE
	can_fire = FALSE
	marked_dirty.Cut()
	marked_new.Cut()
	marked_turfs.Cut()
	del_list.Cut()
