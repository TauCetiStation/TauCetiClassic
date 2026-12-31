/obj/machinery/computer/atmos_alert
	name = "Atmospheric Alert Computer"
	cases = list("консоль атмосферных тревог", "консоли атмосферных тревог", "консоли атмосферных тревог", "консоль атмосферных тревог", "консолью атмосферных тревог", "консоли атмосферных тревог")
	gender = FEMALE
	desc = "Показывает тревоги и предупреждения с датчиков атмосферы станции."
	circuit = /obj/item/weapon/circuitboard/atmos_alert
	icon_state = "atmos"
	light_color = "#e6ffff"
	var/list/priority_alarms = list()
	var/list/minor_alarms = list()
	var/receive_frequency = 1437

/obj/machinery/computer/atmos_alert/atom_init()
	. = ..()
	set_frequency(receive_frequency)

/obj/machinery/computer/atmos_alert/receive_signal(datum/signal/signal)
	if(!signal || signal.encryption) return

	var/zone = signal.data["zone"]
	var/severity = signal.data["alert"]

	if(!zone || !severity) return

	minor_alarms -= zone
	priority_alarms -= zone
	if(severity=="severe")
		priority_alarms += zone
	else if (severity=="minor")
		minor_alarms += zone
	update_icon()
	return


/obj/machinery/computer/atmos_alert/set_frequency(new_frequency)
	radio_controller.remove_object(src, receive_frequency)
	receive_frequency = new_frequency
	radio_connection = radio_controller.add_object(src, receive_frequency, RADIO_ATMOSIA)

/obj/machinery/computer/atmos_alert/ui_interact(mob/user)
	var/dat = return_text()

	var/datum/browser/popup = new(user, "computer", C_CASE(src, NOMINATIVE_CASE))
	popup.set_content(dat)
	popup.open()

/obj/machinery/computer/atmos_alert/process()
	if(..())
		updateDialog()

/obj/machinery/computer/atmos_alert/update_icon()
	if(stat & NOPOWER)
		icon_state = "atmos0"
	else if(stat & BROKEN)
		icon_state = "atmosb"
	else if(priority_alarms.len)
		icon_state = "atmos_alert_2"
	else if(minor_alarms.len)
		icon_state = "atmos_alert_1"
	else
		icon_state = "atmos_alert_0"
	update_emissive()


/obj/machinery/computer/atmos_alert/proc/return_text()
	var/priority_text
	var/minor_text

	if(priority_alarms.len)
		for(var/zone in priority_alarms)
			var/area/A = get_area_by_name(zone)
			priority_text += "<span class='red'><B>[A ? C_CASE(A, NOMINATIVE_CASE) : zone]</B></span>  <A href='byond://?src=\ref[src];priority_clear=[ckey(zone)]'>Сбросить</A><BR>"
	else
		priority_text = "Срочных тревог нет.<BR>"

	if(minor_alarms.len)
		for(var/zone in minor_alarms)
			var/area/A = get_area_by_name(zone)
			minor_text += "<B>[A ? C_CASE(A, NOMINATIVE_CASE) : zone]</B>  <A href='byond://?src=\ref[src];minor_clear=[ckey(zone)]'>Сбросить</A><BR>"
	else
		minor_text = "Предупреждений нет.<BR>"

	var/output = {"<B>[C_CASE(src, NOMINATIVE_CASE)]</B><HR>
<B>Срочные тревоги</B><BR>
[priority_text]
<BR>
<HR>
<B>Предупреждения</B><BR>
[minor_text]
<BR>"}

	return output


/obj/machinery/computer/atmos_alert/Topic(href, href_list)
	. = ..()
	if(!.)
		return

	if(href_list["priority_clear"])
		var/removing_zone = href_list["priority_clear"]
		for(var/zone in priority_alarms)
			if(ckey(zone) == removing_zone)
				priority_alarms -= zone

	if(href_list["minor_clear"])
		var/removing_zone = href_list["minor_clear"]
		for(var/zone in minor_alarms)
			if(ckey(zone) == removing_zone)
				minor_alarms -= zone

	update_icon()
