// Circuit boards, spare parts, etc.

/datum/export/solar/assembly
	cost = 50
	unit_name = "каркас солнечной панели"
	export_types = list(/obj/item/solar_assembly)

/datum/export/solar/tracker_board
	cost = 20
	unit_name = "плата солнечного трекера"
	export_types = list(/obj/item/weapon/tracker_electronics)

/datum/export/solar/control_board
	cost = 30
	unit_name = "плата управления солнечными панелями"
	export_types = list(/obj/item/weapon/circuitboard/solar_control)
