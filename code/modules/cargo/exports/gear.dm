// Armor, gloves, space suits - it all goes here

/datum/export/gear

// Security gear
/datum/export/gear/sec_helmet
	cost = 25
	include_subtypes = FALSE
	unit_name = "шлем"
	export_types = list(/obj/item/clothing/head/helmet)

/datum/export/gear/sec_armor
	cost = 50
	include_subtypes = FALSE
	unit_name = "бронежилет"
	export_types = list(/obj/item/clothing/suit/armor/vest,
									/obj/item/clothing/suit/storage/flak)

/datum/export/gear/riot_helmet
	cost = 50
	unit_name = "противоударный шлем"
	export_types = list(/obj/item/clothing/head/helmet/riot)

/datum/export/gear/riot_armor
	cost = 100
	unit_name = "противоударная броня"
	export_types = list(/obj/item/clothing/suit/armor/riot)

/datum/export/gear/bulletproof_helmet
	cost = 50
	unit_name = "пуленепробиваемый шлем"
	export_types = list(/obj/item/clothing/head/helmet/bulletproof)

/datum/export/gear/bulletproof_armor
	cost = 100
	unit_name = "пуленепробиваемая броня"
	export_types = list(/obj/item/clothing/suit/storage/flak/bulletproof)

/datum/export/gear/reflector_helmet
	cost = 150
	unit_name = "абляционный шлем"
	export_types = list(/obj/item/clothing/head/helmet/laserproof)

/datum/export/gear/reflector_armor
	cost = 300
	unit_name = "абляционная броня"
	export_types = list(/obj/item/clothing/suit/armor/laserproof)

/datum/export/gear/riot_shield
	cost = 80
	unit_name = "противоударный щит"
	export_types = list(/obj/item/weapon/shield/riot)

/datum/export/gear/webbing_vest
	cost = 40
	unit_name = "разгрузка"
	export_types = list(/obj/item/clothing/accessory/storage/brown_vest,
	/obj/item/clothing/accessory/storage/black_vest,
	/obj/item/clothing/accessory/storage/webbing)


// Masks
/datum/export/gear/mask/breath
	cost = 1
	unit_name = "дыхательная маска"
	export_types = list(/obj/item/clothing/mask/breath)

/datum/export/gear/mask/gas
	cost = 2
	unit_name = "противогаз"
	export_types = list(/obj/item/clothing/mask/breath/gas/coloured)
	include_subtypes = FALSE



// EVA gear
/datum/export/gear/space
	include_subtypes = TRUE

/datum/export/gear/space/helmet
	cost = 150
	unit_name = "шлем скафандра"
	export_types = list(/obj/item/clothing/head/helmet/space/globose)

/datum/export/gear/space/suit
	cost = 200
	unit_name = "скафандр"
	export_types = list(/obj/item/clothing/suit/space/globose)


/datum/export/gear/space/voidhelmet
	cost = 150
	unit_name = "шлем вакуумного скафандра"
	export_types = list(/obj/item/clothing/head/helmet/space/nasavoid)

/datum/export/gear/space/voidsuit
	cost = 200
	unit_name = "вакуумный скафандр"
	export_types = list(/obj/item/clothing/suit/space/nasavoid)


/datum/export/gear/space/syndiehelmet
	cost = 300
	unit_name = "шлем скафандра Синдиката"
	export_types = list(/obj/item/clothing/head/helmet/space/syndicate)
	include_subtypes = TRUE

/datum/export/gear/space/syndiesuit
	cost = 500
	unit_name = "скафандр Синдиката"
	export_types = list(/obj/item/clothing/suit/space/syndicate)
	include_subtypes = TRUE


// Radsuits
/datum/export/gear/radhelmet
	cost = 10
	unit_name = "капюшон радиационной защиты"
	export_types = list(/obj/item/clothing/head/radiation)

/datum/export/gear/radsuit
	cost = 50
	unit_name = "противорадиационный костюм"
	export_types = list(/obj/item/clothing/suit/radiation)

// Biosuits
/datum/export/gear/biohood
	cost = 10
	unit_name = "капюшон биозащиты"
	export_types = list(/obj/item/clothing/head/bio_hood)

/datum/export/gear/biosuit
	cost = 50
	unit_name = "костюм биозащиты"
	export_types = list(/obj/item/clothing/suit/bio_suit)

// Bombsuits
/datum/export/gear/bombhelmet
	cost = 20
	unit_name = "шлем сапёра"
	export_types = list(/obj/item/clothing/head/bomb_hood)

/datum/export/gear/bombsuit
	cost = 100
	unit_name = "костюм сапёра"
	export_types = list(/obj/item/clothing/suit/bomb_suit)

//--------------------------------------------
//---------------GLASSES----------------------
//--------------------------------------------

/datum/export/gear/glasses
	cost = 1
	include_subtypes = FALSE
	unit_name = "очки"
	export_types = list(/obj/item/clothing/glasses)

/datum/export/gear/glasses/hud
	cost = 5
	include_subtypes = TRUE
	unit_name = "очки с HUD"
	export_types = list(/obj/item/clothing/glasses/hud)

/datum/export/gear/glasses/meson
	cost = 10
	unit_name = "мезонные очки"
	export_types = list(/obj/item/clothing/glasses/meson)

/datum/export/gear/glasses/night
	cost = 40
	unit_name = "очки ночного видения"
	export_types = list(/obj/item/clothing/glasses/night)

/datum/export/gear/glasses/thermal
	cost = 80
	include_subtypes = TRUE
	unit_name = "тепловизионные очки"
	export_types = list(/obj/item/clothing/glasses/thermal)

/datum/export/gear/glasses/welding
	cost = 10
	include_subtypes = TRUE
	unit_name = "сварочные очки"
	export_types = list(/obj/item/clothing/glasses/welding)


//--------------------------------------------
//----------------SHOES-----------------------
//--------------------------------------------

/datum/export/gear/shoes/combat
	cost = 40
	unit_name = "боевые ботинки"
	export_types = list(/obj/item/clothing/shoes/boots/combat,
									/obj/item/clothing/shoes/boots/swat)

/datum/export/gear/shoes/jackboots
	cost = 2
	unit_name = "сапоги"
	export_types = list(/obj/item/clothing/shoes/boots)

/datum/export/gear/shoes/magboots
	cost = 50
	unit_name = "магнитные ботинки"
	export_types = list(/obj/item/clothing/shoes/magboots)

/datum/export/gear/shoes/rainbow
	cost = 5
	unit_name = "радужные туфли"
	export_types = list(/obj/item/clothing/shoes/rainbow)

//--------------------------------------------
//----------------GLOVES----------------------
//--------------------------------------------

/datum/export/gear/gloves/insulated
	cost = 20
	unit_name = "диэлектрические перчатки"
	export_types = list(/obj/item/clothing/gloves/insulated)

//--------------------------------------------
//----------------IMPLANTS--------------------
//--------------------------------------------

/datum/export/gear/mindshield_implant
	cost = 200
	unit_name = "имплант защиты разума"
	include_subtypes = FALSE
	export_types = list(/obj/item/weapon/implantcase/mindshield)

/datum/export/gear/loyalty_implant
	cost = 400
	unit_name = "имплант лояльности"
	include_subtypes = FALSE
	export_types = list(/obj/item/weapon/implantcase/loyalty)
