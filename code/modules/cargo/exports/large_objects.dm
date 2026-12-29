// Large objects that don't fit in crates, but must be sellable anyway.

// Crates, boxes, lockers.
/datum/export/large/crate
	cost = CARGO_CRATE_COST
	unit_name = "ящик"
	export_types = list(/obj/structure/closet/crate)
	exclude_types = list(/obj/structure/closet/crate/large)

/datum/export/large/crate/total_printout() // That's why a goddamn metal crate costs that much.
	. = ..()
	if(.)
		. += " Спасибо за участие в программе НаноТрейзен по переработке ящиков."

/datum/export/large/crate/wooden
	cost = CARGO_CRATE_COST / 5
	unit_name = "деревянный ящик"
	export_types = list(/obj/structure/closet/crate/large)
	exclude_types = list()

/datum/export/large/crate/wooden/ore
	unit_name = "ящик для руды"
	export_types = list(/obj/structure/ore_box)


// Reagent dispensers.
/datum/export/large/reagent_dispenser
	cost = 10 // +0-400 depending on amount of reagents left
	var/contents_cost = 40

/datum/export/large/reagent_dispenser/get_cost(obj/O)
	var/obj/structure/reagent_dispensers/D = O
	var/ratio = D.reagents.total_volume / D.reagents.maximum_volume

	return ..() + round(contents_cost * ratio)

/datum/export/large/reagent_dispenser/get_type_cost(export_type, amount = 1, contr = 0, emag = 0)
	return amount * (cost + contents_cost)

/datum/export/large/reagent_dispenser/water
	unit_name = "бак с водой"
	export_types = list(/obj/structure/reagent_dispensers/watertank)
	contents_cost = 20

/datum/export/large/reagent_dispenser/aqueous_foam
	unit_name = "бак с пеной"
	export_types = list(/obj/structure/reagent_dispensers/aqueous_foam_tank)
	contents_cost = 40

/datum/export/large/reagent_dispenser/fuel
	unit_name = "бак с топливом"
	export_types = list(/obj/structure/reagent_dispensers/fueltank)
	contents_cost = 40

/datum/export/large/reagent_dispenser/beer
	unit_name = "пивная бочка"
	contents_cost = 80
	export_types = list(/obj/structure/reagent_dispensers/beerkeg)

/datum/export/large/reagent_dispenser/kvass
	unit_name = "бочка кваса"
	cost = 20
	contents_cost = 80
	export_types = list(/obj/structure/reagent_dispensers/kvasstank)

// Heavy engineering equipment. Singulo/Tesla parts mostly.
/datum/export/large/emitter
	cost = 200
	unit_name = "излучатель"
	export_types = list(/obj/machinery/power/emitter)

/datum/export/large/field_generator
	cost = 80
	unit_name = "генератор поля"
	export_types = list(/obj/machinery/field_generator)

/datum/export/large/collector
	cost = 150
	unit_name = "коллектор излучения"
	export_types = list(/obj/machinery/power/rad_collector)

/datum/export/large/collector/pa
	cost = 90
	unit_name = "деталь ускорителя частиц"
	export_types = list(/obj/structure/particle_accelerator)

/datum/export/large/collector/pa/controls
	cost = 100
	unit_name = "консоль управления ускорителем частиц"
	export_types = list(/obj/machinery/particle_accelerator/control_box)

/datum/export/large/pipedispenser
	cost = 500
	unit_name = "раздатчик труб"
	export_types = list(/obj/machinery/pipedispenser)

/datum/export/large/grounding_rod
	cost = 100
	unit_name = "заземляющий стержень"
	export_types = list(/obj/machinery/power/grounding_rod)

/datum/export/large/tesla_coil
	cost = 150
	unit_name = "катушка Теслы"
	export_types = list(/obj/machinery/power/tesla_coil)

/datum/export/large/particle_accelerator
	cost = 200
	unit_name = "ускоритель частиц"
	export_types = list(/obj/structure/particle_accelerator)

/datum/export/large/singularitygen
	cost = 1500 // If you have one left after engine setup, sell it.
	unit_name = "неиспользованный генератор сингулярности"
	export_types = list(/obj/machinery/the_singularitygen)
	include_subtypes = FALSE

/datum/export/large/singularitygen/tesla
	unit_name = "неиспользованный генератор энергетического шара"
	export_types = list(/obj/machinery/the_singularitygen/tesla)

/datum/export/large/supermatter
	unit_name = "ядро суперматерии"
	include_subtypes = TRUE
	cost = 2000
	export_types = list(/obj/machinery/power/supermatter)

/datum/export/large/riteg
	unit_name = "термоэлектрический генератор Mk I"
	cost = 2000
	export_types = list(/obj/machinery/power/generator)

// Misc
/datum/export/large/iv
	cost = 60
	unit_name = "капельница"
	export_types = list(/obj/machinery/iv_drip)

/datum/export/large/cardiopulmonary_bypass
	cost = 300
	unit_name = "аппарат искусственного кровообращения"
	export_types = list(/obj/machinery/life_assist/cardiopulmonary_bypass)

/datum/export/large/artificial_ventilation
	cost = 300
	unit_name = "аппарат искусственной вентиляции лёгких"
	export_types = list(/obj/machinery/life_assist/artificial_ventilation)

/datum/export/large/barrier
	cost = 65
	unit_name = "защитный барьер"
	export_types = list(/obj/machinery/deployable/barrier)

/datum/export/large/floodlight
	cost = 50
	unit_name = "прожектор"
	export_types = list(/obj/machinery/floodlight)

/datum/export/large/drill_brace
	cost = 150
	unit_name = "опора буровой установки"
	export_types = list(/obj/machinery/mining/brace)

/datum/export/large/drill_head
	cost = 300
	unit_name = "буровая головка"
	export_types = list(/obj/machinery/mining/drill)
