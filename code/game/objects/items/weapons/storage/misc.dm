
/obj/item/weapon/storage/pill_bottle/dice
	name = "pack of dice"
	catalog_name = "Набор игральных костей"
	desc = "It's a small container with dice inside."

/obj/item/weapon/storage/pill_bottle/dice/atom_init()
	. = ..()
	new /obj/item/weapon/dice(src)
	new /obj/item/weapon/dice/d20(src)
