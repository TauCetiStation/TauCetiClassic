// Weapon exports. Stun batons, disablers, etc.

/datum/export/weapon
	include_subtypes = FALSE

/datum/export/weapon/baton
	cost = 50
	unit_name = "электрошоковая дубинка"
	export_types = list(/obj/item/weapon/melee/baton)

/datum/export/weapon/taser
	cost = 50
	unit_name = "тазер"
	export_types = list(/obj/item/weapon/gun/energy/taser)

//--------------------------------------------
//----------------energy weapons--------------
//--------------------------------------------

/datum/export/weapon/laser
	cost = 200
	unit_name = "лазерное ружьё"
	export_types = list(/obj/item/weapon/gun/energy/laser)

/datum/export/weapon/laser_big
	cost = 300
	unit_name = "лазерное ружьё"
	export_types = list(/obj/item/weapon/gun/energy/laser/big)

/datum/export/weapon/energy_gun
	cost = 250
	unit_name = "энергетическое ружьё"
	export_types = list(/obj/item/weapon/gun/energy/gun,
										/obj/item/weapon/gun/energy)

/datum/export/weapon/sniper_rifle
	cost = 300
	unit_name = "снайперская винтовка"
	export_types = list(/obj/item/weapon/gun/energy/sniperrifle)

/datum/export/weapon/ion_rifle
	cost = 300
	unit_name = "ионная винтовка"
	export_types = list(/obj/item/weapon/gun/energy/ionrifle)

/datum/export/weapon/pyrometer
	cost = 25
	unit_name = "пирометр"
	include_subtypes = TRUE
	export_types = list(/obj/item/weapon/gun/energy/pyrometer)

//--------------------------------------------
//----------------ballistic weapons-----------
//--------------------------------------------

/datum/export/weapon/combat_shotgun
	cost = 200
	unit_name = "боевой дробовик"
	export_types = list(/obj/item/weapon/gun/projectile/shotgun/combat)

/datum/export/weapon/shotgun
	cost = 150
	unit_name = "дробовик"
	export_types = list(/obj/item/weapon/gun/projectile/shotgun)

/datum/export/weapon/glock
	cost = 100
	unit_name = "пистолет Glock 17"
	export_types = list(/obj/item/weapon/gun/projectile/automatic/pistol/glock)

/datum/export/weapon/m79
	cost = 150
	unit_name = "гранатомёт M79"
	export_types = list(/obj/item/weapon/gun/projectile/grenade_launcher/m79)

/datum/export/weapon/automatic_l13
	cost = 300
	unit_name = "пистолет-пулемёт СБ"
	export_types = list(/obj/item/weapon/gun/projectile/automatic/l13)

//--------------------------------------------
//----------------MISC------------------------
//--------------------------------------------

/datum/export/weapon/flashbang
	cost = 15
	unit_name = "светошумовая граната"
	export_types = list(/obj/item/weapon/grenade/flashbang)

/datum/export/weapon/teargas
	cost = 15
	unit_name = "граната со слезоточивым газом"
	export_types = list(/obj/item/weapon/grenade/chem_grenade/teargas)

/datum/export/weapon/flash
	cost = 5
	unit_name = "флешер"
	export_types = list(/obj/item/device/flash)
	include_subtypes = TRUE

/datum/export/weapon/handcuffs
	cost = 1
	unit_name = "наручники"
	export_types = list(/obj/item/weapon/handcuffs)

/datum/export/weapon/flamethrower
	cost = 50
	unit_name = "огнемёт"
	export_types = list(/obj/item/weapon/flamethrower)

/datum/export/weapon/shock_mine
	cost = 50
	unit_name = "электрошоковая мина"
	export_types = list(/obj/item/mine/shock)
