// Various tools and handheld engineering devices.

/datum/export/toolbox
	cost = 2
	unit_name = "ящик с инструментами"
	export_types = list(/obj/item/weapon/storage/toolbox)

// mechanical toolbox:	22cr
// emergency toolbox:	17-20cr
// electrical toolbox:	36cr
// robust: priceless

// Basic tools
/datum/export/screwdriver
	cost = 1
	unit_name = "отвёртка"
	export_types = list(/obj/item/weapon/screwdriver)
	include_subtypes = FALSE

/datum/export/wrench
	cost = 1
	unit_name = "гаечный ключ"
	export_types = list(/obj/item/weapon/wrench)

/datum/export/crowbar
	cost = 1
	unit_name = "лом"
	export_types = list(/obj/item/weapon/crowbar)

/datum/export/wirecutters
	cost = 1
	unit_name = "кусачки"
	export_types = list(/obj/item/weapon/wirecutters)


// Welding tools
/datum/export/weldingtool
	cost = 2
	unit_name = "сварочный аппарат"
	export_types = list(/obj/item/weapon/weldingtool)
	include_subtypes = FALSE

/datum/export/weldingtool/industrial
	cost = 4
	unit_name = "промышленный сварочный аппарат"
	export_types = list(/obj/item/weapon/weldingtool/largetank, /obj/item/weapon/weldingtool/hugetank)


// Fire extinguishers
/datum/export/extinguisher
	cost = 2
	unit_name = "огнетушитель"
	export_types = list(/obj/item/weapon/reagent_containers/spray/extinguisher)
	include_subtypes = FALSE

/datum/export/extinguisher/mini
	cost = 1
	unit_name = "карманный огнетушитель"
	export_types = list(/obj/item/weapon/reagent_containers/spray/extinguisher/mini)


// Flashlights
/datum/export/flashlight
	cost = 1
	unit_name = "фонарик"
	export_types = list(/obj/item/device/flashlight)
	include_subtypes = FALSE

/datum/export/flashlight/flare
	cost = 1
	unit_name = "сигнальный огонь"
	export_types = list(/obj/item/device/flashlight/flare)

/datum/export/flashlight/seclite
	cost = 2
	unit_name = "фонарь СБ"
	export_types = list(/obj/item/device/flashlight/seclite)

// Analyzers and Scanners
/datum/export/analyzer
	cost = 1
	unit_name = "анализатор"
	export_types = list(/obj/item/device/analyzer)

/datum/export/analyzer/t_scanner
	cost = 2
	unit_name = "Т-лучевой сканер"
	export_types = list(/obj/item/device/t_scanner)


/datum/export/radio
	cost = 1
	unit_name = "рация"
	export_types = list(/obj/item/device/radio)

/datum/export/detective_scanner
	cost = 25
	unit_name = "сканер криминалиста"
	export_types = list(/obj/item/device/radio)

// High-tech tools.
/datum/export/rcd
	cost = 20
	unit_name = "устройство быстрого строительства"
	export_types = list(/obj/item/weapon/rcd)

/datum/export/rcd_ammo
	cost = 3
	unit_name = "картридж сжатой материи"
	export_types = list(/obj/item/weapon/rcd_ammo)

// Kitchen utensils

/datum/export/knife
	cost = 4
	unit_name = "кухонный нож"
	export_types = list(/obj/item/weapon/kitchenknife)

// mining

/datum/export/mining_charge
	cost = 50
	unit_name = "шахтёрский заряд"
	export_types = list(/obj/item/weapon/mining_charge)

/datum/export/jackhammer
	cost = 120
	unit_name = "звуковой отбойный молоток"
	export_types = list(/obj/item/weapon/pickaxe/drill/jackhammer)

/datum/export/improved_deep_scanner
	cost = 100
	unit_name = "улучшенный глубинный сканер"
	export_types = list(/obj/item/weapon/mining_scanner/improved)


// misc

/datum/export/cryobag
	cost = 150
	unit_name = "стазисный мешок"
	export_types = list(/obj/item/bodybag/cryobag)

/datum/export/monkey_cube
	cost = 50
	unit_name = "кубик с обезьяной"
	export_types = list(/obj/item/weapon/storage/box/monkeycubes)
