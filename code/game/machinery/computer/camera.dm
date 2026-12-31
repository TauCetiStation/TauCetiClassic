/proc/invalidateCameraCache()
	for(var/obj/machinery/computer/security/s in computer_list)
		s.camera_cache = null
	for(var/datum/alarm/A in datum_alarm_list)
		A.cameras = list()

#define DEFAULT_MAP_SIZE 15

/obj/machinery/computer/security
	name = "security camera monitor"
	cases = list("монитор камер видеонаблюдения", "монитора камер видеонаблюдения", "монитору камер видеонаблюдения", "монитор камер видеонаблюдения", "монитором камер видеонаблюдения", "мониторе камер видеонаблюдения")
	gender = MALE
	desc = "Показывает изображение с камер наблюдения на станции."
	icon_state = "cameras"
	state_broken_preset = "securityb"
	state_nopower_preset = "security0"
	circuit = /obj/item/weapon/circuitboard/security
	light_color = "#a91515"
	var/obj/machinery/camera/active_camera = null
	var/last_pic = 1.0
	var/list/network = list("SS13")

	/// The turf where the camera was last updated.
	var/turf/last_camera_turf
	var/list/concurrent_users = list()

	// Stuff needed to render the map
	var/map_name
	var/atom/movable/screen/map_view/cam_screen

	var/camera_cache = null

/obj/machinery/computer/security/atom_init(mapload, obj/item/weapon/circuitboard/C)
	. = ..()
	// Map name has to start and end with an A-Z character,
	// and definitely NOT with a square bracket or even a number.
	// I wasted 6 hours on this. :agony:
	map_name = "camera_console_\ref[src]_map"

	cam_screen = new(null, map_name, "clear", global.default_plane_masters.Copy())

	var/obj/item/weapon/circuitboard/security/board = circuit
	if(istype(C))
		var/list/circuitboard_network = board.network
		if(circuitboard_network.len > 0)
			network = circuitboard_network
	else
		board.network = network

/obj/machinery/computer/security/Destroy()
	qdel(cam_screen)
	return ..()

/obj/machinery/computer/security/ui_interact(mob/user)
	tgui_interact(user)

/obj/machinery/computer/security/proc/close_other_camera_uis(mob/user, datum/tgui/current_ui)
	for(var/datum/tgui/ui in user.tgui_open_uis)
		if((isnull(current_ui) || current_ui != ui) && ui.interface == "CameraConsole")
			ui.close()

/obj/machinery/computer/security/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	update_active_camera_screen()

	close_other_camera_uis(user, ui)

	if(!ui)
		var/user_ref = "\ref[user]"
		var/is_living = isliving(user)
		// Ghosts shouldn't count towards concurrent users, which produces
		// an audible terminal_on click.
		if(is_living)
			concurrent_users += user_ref
		// Turn on the console
		if(length(concurrent_users) == 1 && is_living)
			playsound(src, 'sound/machines/terminal_on.ogg', VOL_EFFECTS_MASTER, 25, FALSE)
			use_power(active_power_usage)

		ui = new(user, src, "CameraConsole", C_CASE(src, NOMINATIVE_CASE))
		ui.open()
		cam_screen.show_to(user.client)

/obj/machinery/computer/security/tgui_state(mob/user)
	return global.machinery_state

/obj/machinery/computer/security/tgui_act(action, params)
	. = ..()
	if(.)
		return

	if(action == "switch_camera")
		var/c_tag = params["name"]
		var/list/cameras = get_cached_cameras()
		var/obj/machinery/camera/selected_camera = cameras[c_tag]

		switch_to_camera(selected_camera)

		return TRUE

/obj/machinery/computer/security/proc/switch_to_camera(obj/machinery/camera/camera_to_switch)
	if(active_camera)
		active_camera.client_computers -= src
		active_camera.update_icon()
	active_camera = camera_to_switch
	active_camera.client_computers += src
	playsound(src, 'sound/machines/terminal_prompt_confirm.ogg', VOL_EFFECTS_MASTER, 25, FALSE)

	update_active_camera_screen()
	active_camera.set_active()

//Camera control: moving.
/obj/machinery/computer/security/proc/jump_on_click(mob/user,A)
	if(user.machine != src)
		return
	var/obj/machinery/camera/jump_to
	if(istype(A,/obj/machinery/camera))
		jump_to = A
	else if(ismob(A))
		if(ishuman(A))
			jump_to = locate() in A:head
		else if(isrobot(A))
			jump_to = A:camera
	else if(isobj(A))
		jump_to = locate() in A
	else if(isturf(A))
		var/best_dist = INFINITY
		for(var/obj/machinery/camera/camera in get_area(A))
			if(!camera.can_use())
				continue
			if(!can_access_camera(camera))
				continue
			var/dist = get_dist(camera,A)
			if(dist < best_dist)
				best_dist = dist
				jump_to = camera
	if(isnull(jump_to))
		return
	if(can_access_camera(jump_to))
		switch_to_camera(jump_to)

/obj/machinery/computer/security/proc/update_active_camera_screen()
	// Show static if can't use the camera
	if(QDELETED(active_camera) || (istype(active_camera) && !active_camera.can_use()))
		show_camera_static()
		return

	var/list/visible_turfs = list()

	// If we're not forcing an update for some reason and the cameras are in the same location,
	// we don't need to update anything.
	// Most security cameras will end here as they're not moving.
	var/camera_turf = get_turf(active_camera)
	if(last_camera_turf == camera_turf)
		return

	// Cameras that get here are moving, and are likely attached to some moving atom such as cyborgs.
	last_camera_turf = camera_turf
	//hear() bypasses luminosity checks
	var/list/visible_things = active_camera.isXRay() ? range(active_camera.view_range, camera_turf) : hear(active_camera.view_range, camera_turf)

	for(var/turf/visible_turf in visible_things)
		visible_turfs += visible_turf

	var/list/bbox = get_bbox_of_atoms(visible_turfs)
	var/size_x = bbox[3] - bbox[1] + 1
	var/size_y = bbox[4] - bbox[2] + 1

	cam_screen.vis_contents = visible_turfs
	cam_screen.set_background("clear")
	cam_screen.update_size(size_x, size_y)

/obj/machinery/computer/security/tgui_close(mob/user)
	. = ..()
	var/user_ref = "\ref[user]"
	var/is_living = isliving(user)
	// Living creature or not, we remove you anyway.
	concurrent_users -= user_ref

	// clean map objects from user
	if(user.client)
		cam_screen.hide_from(user.client)

	// Turn off the console
	if(length(concurrent_users) == 0 && is_living)
		if(active_camera)
			active_camera.client_computers -= src
			active_camera.update_icon()
		active_camera = null
		last_camera_turf = null
		playsound(src, 'sound/machines/terminal_off.ogg', VOL_EFFECTS_MASTER, 25, FALSE)
		use_power(0)

/obj/machinery/computer/security/proc/show_camera_static()
	cam_screen.vis_contents.Cut()
	cam_screen.set_background("scanline2")
	cam_screen.update_size(DEFAULT_MAP_SIZE, DEFAULT_MAP_SIZE)

/obj/machinery/computer/security/proc/can_access_camera(obj/machinery/camera/C)
	var/list/shared_networks = src.network & C.network
	if(shared_networks.len)
		return TRUE
	return FALSE

// Returns the list of cameras accessible from this computer
/obj/machinery/computer/security/proc/get_available_cameras()
	cameranet.process_sort()
	var/list/L = list()
	for (var/obj/machinery/camera/C in cameranet.cameras)
		if(!can_access_camera(C))
			continue
		L.Add(C)
	var/list/D = list()
	for(var/obj/machinery/camera/C in L)
		D["[C.c_tag]"] = C
	return D

/obj/machinery/computer/security/proc/get_cached_cameras()
	if (isnull(camera_cache))
		camera_cache = get_available_cameras()

	return camera_cache

/obj/machinery/computer/security/tgui_data(mob/user)
	var/list/data = list()
	data["activeCamera"] = null
	if(!QDELETED(active_camera))
		data["activeCamera"] = serialize_camera(active_camera)
	return data

/obj/machinery/computer/security/proc/serialize_camera(obj/machinery/camera/camera)
	return list(
		name = camera.c_tag,
		label = camera.c_tag_ru || camera.c_tag,
		x = camera.x,
		y = camera.y,
		z = camera.z,
		status = camera.status
	)

/obj/machinery/computer/security/tgui_static_data(mob/user)
	var/list/data = list()
	data["nanomapPayload"] = SSmapping.tgui_nanomap_payload()
	data["mapRef"] = map_name
	// Cameras
	var/list/cameras = get_cached_cameras()
	data["cameras"] = list()
	for(var/i in cameras)
		var/obj/machinery/camera/C = cameras[i]
		if(!QDELETED(C))
			data["cameras"] += list(serialize_camera(C))

	return data

/obj/machinery/computer/security/attack_ghost(mob/user) // this should not ever be opened to ghots, there is simply no point (even for admin) and also this thing eats up ALOT of resources.
	return

/obj/machinery/computer/security/attack_hand(mob/user)
	if (!network)
		world.log << "A computer lacks a network at [COORD(src)]."
		return
	if (!istype(network, /list))
		world.log << "The computer at [COORD(src)] has a network that is not a list!"
		return

	..()

//Camera control: mouse.
/atom/DblClick()
	..()
	if(istype(usr.machine,/obj/machinery/computer/security))
		var/obj/machinery/computer/security/console = usr.machine
		console.jump_on_click(usr,src)

/obj/machinery/computer/security/telescreen
	name = "Telescreen"
	cases = list("телеэкран", "телеэкрана", "телеэкрану", "телеэкран", "телеэкраном", "телеэкране")
	desc = "Показывает пустую арену."
	icon = 'icons/obj/objects.dmi'
	icon_state = "telescreen"
	state_broken_preset = null
	state_nopower_preset = null
	light_color = "#ffffbb"
	network = list("thunder")
	density = FALSE
	circuit = /obj/item/weapon/circuitboard/security/telescreen

/obj/machinery/computer/security/telescreen/update_icon()
	icon_state = initial(icon_state)
	if(stat & BROKEN)
		icon_state += "b"
		playsound(src, 'sound/effects/Glassbr3.ogg', VOL_EFFECTS_MASTER)
	return

/obj/machinery/computer/security/telescreen/entertainment
	name = "entertainment monitor"
	cases = list("монитор развлекательного канала", "монитора развлекательного канала", "монитору развлекательного канала", "монитор развлекательного канала", "монитором развлекательного канала", "мониторе развлекательного канала")
	desc = "Да почему здесь вечно нечего смотреть?"
	icon = 'icons/obj/status_display.dmi'
	icon_state = "entertainment"
	state_broken_preset = null
	state_nopower_preset = null
	light_color = "#ea4444"
	circuit = /obj/item/weapon/circuitboard/security/entertainment

/obj/machinery/computer/security/telescreen/entertainment/update_icon()
	. = ..()
	update_emissive()

/obj/machinery/computer/security/telescreen/entertainment/update_emissive()
	var/mask = get_emissive_overlay('icons/obj/monitors_emissive.dmi', "entertainment", mask_only = TRUE)
	cut_overlay(mask)
	if(!(stat & (NOPOWER|BROKEN)) && icon == 'icons/obj/status_display.dmi')
		add_overlay(mask)

/obj/machinery/computer/security/wooden_tv
	name = "security camera monitor"
	desc = "Старый телевизор, подключённый к сети камер станции."
	icon_state = "security_det"
	state_broken_preset = null
	state_nopower_preset = null
	light_color = "#3550b6"
	circuit = /obj/item/weapon/circuitboard/security/wooden_tv

/obj/machinery/computer/security/wooden_tv/miami
	name = "security camera monitor"
	desc = "Старый телевизор, подключённый к сети камер станции."
	icon_state = "security_det_miami"
	state_broken_preset = null
	state_nopower_preset = null
	light_color = "#f535aa"
	circuit = /obj/item/weapon/circuitboard/security/wooden_tv/miami

/obj/machinery/computer/security/mining
	name = "outpost camera monitor"
	cases = list("монитор камер шахтёрской станции", "монитора камер шахтёрской станции", "монитору камер шахтёрской станции", "монитор камер шахтёрской станции", "монитором камер шахтёрской станции", "мониторе камер шахтёрской станции")
	desc = "Показывает изображение с камер на шахтёрской станции."
	icon_state = "miningcameras"
	network = list("MINE")
	circuit = /obj/item/weapon/circuitboard/security/mining

/obj/machinery/computer/security/engineering
	name = "alarms monitoring cameras"
	cases = list("монитор аварийных камер", "монитора аварийных камер", "монитору аварийных камер", "монитор аварийных камер", "монитором аварийных камер", "мониторе аварийных камер")
	desc = "Помогает обнаруживать пожары и пробоины в корпусе."
	icon_state = "engineeringcameras"
	state_broken_preset = "powerb"
	state_nopower_preset = "power0"
	network = list("Power Alarms","Atmosphere Alarms","Fire Alarms")
	light_color = "#b88b2e"
	circuit = /obj/item/weapon/circuitboard/security/engineering

/obj/machinery/computer/security/engineering/drone
	name = "drone monitoring cameras"
	cases = list("монитор камер дронов", "монитора камер дронов", "монитору камер дронов", "монитор камер дронов", "монитором камер дронов", "мониторе камер дронов")
	desc = "Показывает изображение с камер дронов и инженерных киборгов."
	network = list("Engineering Robots")
	circuit = /obj/item/weapon/circuitboard/security/engineering/drone

/obj/machinery/computer/security/nuclear
	name = "head mounted camera monitor"
	cases = list("монитор нашлемных камер", "монитора нашлемных камер", "монитору нашлемных камер", "монитор нашлемных камер", "монитором нашлемных камер", "мониторе нашлемных камер")
	desc = "Показывает изображение с камер, встроенных в шлемы."
	icon_state = "syndicam"
	state_broken_preset = "tcbossb"
	state_nopower_preset = "tcboss0"
	network = list("NUKE")
	light_color = "#a91515"
	circuit = /obj/item/weapon/circuitboard/security/nuclear

/obj/machinery/computer/security/nuclear/shiv
	name = "pilot camera monitor"
	cases = list("монитор пилота", "монитора пилота", "монитору пилота", "монитор пилота", "монитором пилота", "мониторе пилота")
	desc = "Позволяет пилоту истребителя наблюдать за полем боя."
	network = list("shiv")
	circuit = /obj/item/weapon/circuitboard/security/nuclear/shiv

/obj/machinery/computer/security/abductor_ag
	name = "agent observation monitor"
	cases = list("монитор наблюдения за агентом", "монитора наблюдения за агентом", "монитору наблюдения за агентом", "монитор наблюдения за агентом", "монитором наблюдения за агентом", "мониторе наблюдения за агентом")
	desc = "Показывает изображение с камеры в шлеме агента."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "camera"
	state_broken_preset = null
	state_nopower_preset = null
	light_color = "#642850"
	network = list()
	circuit = /obj/item/weapon/circuitboard/security/abductor_ag
	var/team

/obj/machinery/computer/security/abductor_ag/attack_hand(mob/user)
	if(network.len < 1)
		to_chat(user, "<span class='notice'>Нет связи с камерой. Сначала активируйте шлем.</span>")
		return
	else
		..()

/obj/machinery/computer/security/abductor_hu
	name = "human observation monitor"
	cases = list("монитор наблюдения за людьми", "монитора наблюдения за людьми", "монитору наблюдения за людьми", "монитор наблюдения за людьми", "монитором наблюдения за людьми", "мониторе наблюдения за людьми")
	desc = "Показывает, как живут подопытные."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "camera_alt"
	state_broken_preset = null
	state_nopower_preset = null
	network = list("SS13", "SECURITY UNIT")
	light_color = "#642850"
	circuit = /obj/item/weapon/circuitboard/security/abductor_hu

/obj/machinery/computer/security/bodycam
	name = "bodycam monitoring computer"
	cases = list("компьютер просмотра нагрудных камер", "компьютера просмотра нагрудных камер", "компьютеру просмотра нагрудных камер", "компьютер просмотра нагрудных камер", "компьютером просмотра нагрудных камер", "компьютере просмотра нагрудных камер")
	desc = "Показывает изображение с нагрудных камер сотрудников службы безопасности."
	icon_state = "laptop_security"
	state_broken_preset = "laptopb"
	state_nopower_preset = "laptop0"
	network = list("SECURITY UNIT")
	req_one_access = list(access_hos)
	circuit = /obj/item/weapon/circuitboard/security/bodycam

#undef DEFAULT_MAP_SIZE
