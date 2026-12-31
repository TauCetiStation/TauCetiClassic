/obj/item/weapon/vending_refill
	name = "Resupply canister"
	var/machine_name = "Generic"

	icon = 'icons/obj/vending.dmi'
	icon_state = "refill_unk"
	item_state = "restock_unit"
	flags = CONDUCT
	force = 7.0
	throwforce = 15.0
	throw_speed = 1
	throw_range = 7
	w_class = SIZE_NORMAL

	var/charges = 0		//how many restocking "charges" the refill has

/obj/item/weapon/vending_refill/atom_init()
	. = ..()
	name = "[machine_name] restocking unit"

/obj/item/weapon/vending_refill/examine(mob/user)
	..()
	if(src in view(1, user))
		if(charges)
			to_chat(user, "It can restock [charges] item\s.")
		else
			to_chat(user, "It's empty!")

//NOTE I decided to go for about 1/3 of a machine's capacity

/obj/item/weapon/vending_refill/boozeomat
	catalog_name = "Картридж автомата с алкоголем"
	machine_name = "Booze-O-Mat"
	icon_state = "refill_booze"
	charges = 138//of 138

/obj/item/weapon/vending_refill/coffee
	catalog_name = "Картридж автомата горячих напитков"
	machine_name = "hot drinks"
	icon_state = "refill_joe"
	charges = 85//of 85

/obj/item/weapon/vending_refill/snack
	catalog_name = "Картридж автомата с закусками"
	machine_name = "Getmore Chocolate Corp"
	icon_state = "refill_snack"
	charges = 48//of 48

/obj/item/weapon/vending_refill/cola
	catalog_name = "Картридж автомата с газировкой"
	machine_name = "Robust Softdrinks"
	icon_state = "refill_cola"
	charges = 65//of 65

/obj/item/weapon/vending_refill/cigarette
	catalog_name = "Картридж сигаретного автомата"
	machine_name = "cigarette"
	icon_state = "refill_smoke"
	charges = 30// of 30
/*
/obj/item/weapon/vending_refill/autodrobe
	machine_name = "AutoDrobe"
	icon_state = "refill_costume"
	charges = 28// of 58
*/

/obj/item/weapon/vending_refill/clothing
	catalog_name = "Картридж ClothesMate"
	machine_name = "ClothesMate"
	icon_state = "refill_clothes"
	charges = 48// of 48

/obj/item/weapon/vending_refill/barbervend
	catalog_name = "Картридж парикмахерского автомата"
	machine_name = "BarberVend"
	charges =  73// of 73

/obj/item/weapon/vending_refill/hydroseeds
	catalog_name = "Картридж MegaSeed"
	machine_name = "MegaSeed Servitor"
	charges =  90// of 90

/obj/item/weapon/vending_refill/hydronutrients
	catalog_name = "Картридж NutriMax"
	machine_name = "NutriMax"
	charges =  115// of 115

/obj/item/weapon/vending_refill/medical
	catalog_name = "Картридж NanoMed Plus"
	machine_name = "NanoMed Plus"
	charges =  51// of 51

/obj/item/weapon/vending_refill/chinese
	catalog_name = "Картридж Mr. Chang"
	machine_name = "Mr. Chang"
	icon_state = "refill_snack"
	charges =  48// of 48

/obj/item/weapon/vending_refill/tool
	catalog_name = "Картридж YouTool"
	machine_name = "YouTool"
	charges =  43// of 43

/obj/item/weapon/vending_refill/engivend
	catalog_name = "Картридж Engi-Vend"
	machine_name = "Engi-Vend"
	charges =  46// of 46

/obj/item/weapon/vending_refill/blood
	catalog_name = "Картридж Blood'O'Matic"
	machine_name = "Blood'O'Matic"
	charges =  28// of 28

/obj/item/weapon/vending_refill/junkfood
	catalog_name = "Картридж автомата с фастфудом"
	machine_name = "McNuffin's Fast Food"
	icon_state = "refill_snack"
	charges =  40// of 40

/obj/item/weapon/vending_refill/donut
	catalog_name = "Картридж Monkin' Donuts"
	machine_name = "Monkin' Donuts"
	icon_state = "refill_donut"
	charges =  30// of 30

/obj/item/weapon/vending_refill/assist
	catalog_name = "Картридж Vendomat"
	machine_name = "Vendomat"
	charges =  17// of 17

/obj/item/weapon/vending_refill/dinnerware
	catalog_name = "Картридж автомата с посудой"
	machine_name = "Dinnerware"
	charges =  35// of 35
