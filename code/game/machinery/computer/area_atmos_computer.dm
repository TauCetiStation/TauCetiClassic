/obj/machinery/computer/area_atmos
	name = "Area Air Control"
	cases = list("консоль управления воздухоочистителями", "консоли управления воздухоочистителями", "консоли управления воздухоочистителями", "консоль управления воздухоочистителями", "консолью управления воздухоочистителями", "консоли управления воздухоочистителями")
	gender = FEMALE
	desc = "Управляет стационарными воздухоочистителями в зоне действия консоли."
	icon_state = "area_atmos"
	state_broken_preset = "atmosb"
	state_nopower_preset = "atmos0"
	light_color = "#e6ffff"
	circuit = /obj/item/weapon/circuitboard/area_atmos

	var/list/connectedscrubbers = new()
	var/status = ""

	var/range = 25

	//Simple variable to prevent me from doing attack_hand in both this and the child computer
	var/zone = "Радиус беспроводной связи — 25 м."

/obj/machinery/computer/area_atmos/atom_init()
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/area_atmos/atom_init_late()
	scanscrubbers()

/obj/machinery/computer/area_atmos/ui_interact(mob/user)
	var/area_atmos_css = {"
	<style>
	a.green:link{
		color:#00CC00;
		}
	a.green:visited{
		color:#00CC00;
		}
	a.green:hover{
		color:#00CC00;
		}
	a.green:active{
		color:#00CC00;
		}
	a.red:link{
		color:#FF0000;
		}
	a.red:visited{
		color:#FF0000;
		}
	a.red:hover{
		color:#FF0000;
		}
	a.red:active{
		color:#FF0000;
		}
	</style>"}
	var/dat = {"
			<center><h1></h1></center>
			<font color="red">[status]</font><br>
			<a href="byond://?src=\ref[src];scan=1">Найти устройства</a>
			<table border="1" width="90%">"}
	for(var/obj/machinery/portable_atmospherics/powered/scrubber/huge/scrubber in connectedscrubbers)
		dat += {"
				<tr>
					<td>[scrubber.name == "Huge Air Scrubber (ID [scrubber.id])" ? "Промышленный воздухоочиститель (ID [scrubber.id])" : scrubber.name]</td>
					<td width="200"><a class="green" href="byond://?src=\ref[src];scrub=\ref[scrubber];toggle=1">Включить</a> <a class="red" href="byond://?src=\ref[src];scrub=\ref[scrubber];toggle=0">Выключить</a></td>
				</tr>"}

	dat += {"
			</table><br>
			<i>[zone]</i>
			"}

	var/datum/browser/popup = new(user, "miningshuttle", C_CASE(src, NOMINATIVE_CASE), ntheme = CSS_THEME_LIGHT)
	popup.add_head_content(area_atmos_css)
	popup.set_content(dat)
	popup.open()

	status = ""

/obj/machinery/computer/area_atmos/Topic(href, href_list)
	. = ..()
	if(!.)
		return

	if(href_list["scan"])
		scanscrubbers()
	else if(href_list["toggle"])
		var/obj/machinery/portable_atmospherics/powered/scrubber/huge/scrubber = locate(href_list["scrub"])

		if(!validscrubber(scrubber))
			spawn(20)
				status = "Воздухоочиститель не ответил вовремя."
				connectedscrubbers -= scrubber
				updateUsrDialog()
			return

		scrubber.on = text2num(href_list["toggle"])
		scrubber.update_icon()

	updateUsrDialog()

/obj/machinery/computer/area_atmos/proc/validscrubber(obj/machinery/portable_atmospherics/powered/scrubber/huge/scrubber)
	if(!isobj(scrubber) || get_dist(scrubber.loc, src.loc) > src.range || scrubber.loc.z != src.loc.z)
		return 0

	return 1

/obj/machinery/computer/area_atmos/proc/scanscrubbers()
	connectedscrubbers = new()

	var/found = 0
	for(var/obj/machinery/portable_atmospherics/powered/scrubber/huge/scrubber in range(range, src.loc))
		if(istype(scrubber))
			found = 1
			connectedscrubbers += scrubber

	if(!found)
		status = "Воздухоочистители не найдены."

	updateUsrDialog()


/obj/machinery/computer/area_atmos/area
	zone = "Проводная сеть охватывает только это помещение."

/obj/machinery/computer/area_atmos/area/validscrubber(obj/machinery/portable_atmospherics/powered/scrubber/huge/scrubber)
	if(!isobj(scrubber))
		return FALSE

	var/area/A_src = get_area(src)
	var/area/A_scrub = get_area(scrubber)
	if(!A_src || !A_scrub)
		return FALSE

	if(A_src != A_scrub)
		return FALSE

	return TRUE

/obj/machinery/computer/area_atmos/area/scanscrubbers()
	connectedscrubbers = new()

	var/area/A = get_area(src)
	if(!A)
		return

	for(var/obj/machinery/portable_atmospherics/powered/scrubber/huge/scrubber in scrubber_huge_list)
		var/area/A2 = get_area(scrubber)
		if(A2 && A2 == A)
			connectedscrubbers += scrubber

	if(!length(connectedscrubbers))
		status = "Воздухоочистители не найдены."

	updateUsrDialog()
