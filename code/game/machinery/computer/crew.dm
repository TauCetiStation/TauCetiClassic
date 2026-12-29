/obj/machinery/computer/crew
	name = "crew monitoring computer"
	cases = list("монитор экипажа", "монитора экипажа", "монитору экипажа", "монитор экипажа", "монитором экипажа", "мониторе экипажа")
	gender = MALE
	desc = "Показывает данные включённых датчиков, встроенных в униформу членов экипажа."
	icon_state = "crew"
	light_color = "#315ab4"
	use_power = IDLE_POWER_USE
	idle_power_usage = 250
	active_power_usage = 500
	circuit = /obj/item/weapon/circuitboard/crew
	var/obj/crew_monitor_module/crew_monitor

/obj/machinery/computer/crew/atom_init()
	crew_monitor = new(src)
	. = ..()


/obj/machinery/computer/crew/ui_interact(mob/user)
	tgui_interact(user)

/obj/machinery/computer/crew/tgui_interact(mob/user, datum/tgui/ui)
	crew_monitor.tgui_interact(user, ui)
