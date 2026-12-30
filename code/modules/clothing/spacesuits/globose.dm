/***********-White-***********/
/obj/item/clothing/suit/space/globose
	icon_state = "glob_white"

/obj/item/clothing/head/helmet/space/globose
	icon_state = "glob_white"

/***********-Science-***********/
/obj/item/clothing/suit/space/globose/science
	name = "science space suit"
	desc = "A pressure resistant space suit partially capable of insulating against exotic alien energies."
	icon_state = "glob_science"
	armor = list(melee = 0, bullet = 0, laser = 0,energy = 0, bomb = 0, bio = 100, rad = 100)
	allowed = list(/obj/item/device/flashlight,/obj/item/weapon/tank,/obj/item/device/suit_cooling_unit)
	unacidable = TRUE

/obj/item/clothing/head/helmet/space/globose/science
	name = "science space helmet"
	desc = "A pressure resistant  space helmet partially capable of insulating against exotic alien energies."
	icon_state = "glob_science"
	armor = list(melee = 0, bullet = 0, laser = 0,energy = 0, bomb = 0, bio = 100, rad = 100)
	unacidable = TRUE

/***********-Black-***********/
/obj/item/clothing/suit/space/globose/black
	name = "black space suit"
	desc = "Has a tag: Totally not property of an enemy corporation, honest."
	icon_state = "glob_black"
	breach_threshold = 22
	slowdown = 0.5
	armor = list(melee = 60, bullet = 35, laser = 30,energy = 15, bomb = 30, bio = 30, rad = 30)
	allowed = list(/obj/item/weapon/gun,/obj/item/ammo_box/magazine,/obj/item/ammo_casing,/obj/item/weapon/melee/baton,/obj/item/weapon/melee/energy/sword,/obj/item/weapon/handcuffs,/obj/item/weapon/tank)

/obj/item/clothing/suit/space/globose/black/pirate
	name = "pirate space suit"
	breach_threshold = 25
	armor = list(melee = 60, bullet = 35, laser = 60,energy = 60, bomb = 30, bio = 30, rad = 30)

/obj/item/clothing/head/helmet/space/globose/black
	name = "black space helmet"
	desc = "Has a tag: Totally not property of an enemy corporation, honest."
	icon_state = "glob_black"
	armor = list(melee = 60, bullet = 35, laser = 30,energy = 15, bomb = 30, bio = 30, rad = 30)

/obj/item/clothing/head/helmet/space/globose/black/pirate
	name = "black pirate space helmet"
	desc = "Pirate helmet, which brings horror into people hearts."
	icon_state = "glob_pirate"
	armor = list(melee = 60, bullet = 35, laser = 60,energy = 60, bomb = 30, bio = 30, rad = 30)

/obj/item/clothing/head/helmet/space/globose/black/pirate/leader
	name = "pirate captain space helmet"
	desc = "Space helmet, which belongs to infamous pirate Redskull!"
	icon_state = "glob_pirate_leader"

/***********-Mining-***********/
/obj/item/clothing/suit/space/globose/mining
	name = "mining space suit"
	catalog_name = "Скафандр шахтёра"
	desc = "Mining space suit that protects against low pressure environments. Has reinforced plating."
	icon_state = "glob_mining"
	breach_threshold = 18
	slowdown = 1
	armor = list(melee = 50, bullet = 5, laser = 10,energy = 5, bomb = 55, bio = 100, rad = 20)
	allowed = list(/obj/item/device/flashlight,/obj/item/weapon/tank,/obj/item/device/suit_cooling_unit,/obj/item/weapon/storage/bag/ore,/obj/item/weapon/storage/bag/holding)

/obj/item/clothing/head/helmet/space/globose/mining
	name = "mining space helmet"
	catalog_name = "Шлем скафандра шахтёра"
	desc = "Mining space helmet that protects against low pressure environments. Has reinforced plating."
	icon_state = "glob_mining"
	armor = list(melee = 50, bullet = 5, laser = 10,energy = 5, bomb = 55, bio = 100, rad = 20)

/obj/item/clothing/suit/space/globose/recycler
	name = "recycler space suit"
	catalog_name = "Скафандр переработчика"
	desc = "Recycler space suit that protects against low pressure environments."
	icon_state = "recycler_space"
	armor = list(melee = 40, bullet = 5, laser = 10,energy = 5, bomb = 55, bio = 100, rad = 40)
	allowed = list(/obj/item/device/flashlight,/obj/item/weapon/tank,/obj/item/device/suit_cooling_unit,/obj/item/weapon/storage/bag/trash/miners,/obj/item/weapon/shovel)

/obj/item/clothing/head/helmet/space/globose/recycler
	name = "recycler space helmet"
	catalog_name = "Шлем скафандра переработчика"
	desc = "Recycler space helmet that protects against low pressure environments. Has reinforced plating."
	icon_state = "glob_recycler"
	armor = list(melee = 40, bullet = 5, laser = 10,energy = 5, bomb = 55, bio = 100, rad = 20)
