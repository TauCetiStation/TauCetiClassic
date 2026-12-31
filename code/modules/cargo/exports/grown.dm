/datum/export/peashooter
	unit_name = "необычный плод"
	cost = 150
	export_types = list(/obj/item/weapon/reagent_containers/food/snacks/grown/peashooter)

/datum/export/peashooter/virus
	unit_name = "необычный плод"
	cost = 250
	export_types = list(/obj/item/weapon/reagent_containers/food/snacks/grown/peashooter)

/*
/export/grown subtype

decreasing cost from low grown potency
use it if low potency results garbage from harvested crop
*/

/datum/export/grown/get_cost(obj/O)
	var/obj/item/weapon/reagent_containers/food/snacks/grown/G = O
	var/ratio = G.potency / 100
	return ..() * ratio

/datum/export/grown/jupitercup
	unit_name = "необычный гриб"
	cost = 100
	export_types = list(/obj/item/weapon/reagent_containers/food/snacks/grown/mushroom/jupitercup)

/datum/export/grown/space_tobacco
	unit_name = "редкий табак"
	cost = 75
	export_types = list(/obj/item/weapon/reagent_containers/food/snacks/grown/tobacco_space)

/datum/export/grown/astra_tea
	unit_name = "редкий чай"
	cost = 75
	export_types = list(/obj/item/weapon/reagent_containers/food/snacks/grown/tea/astra)

/datum/export/grown/fraxinella
	unit_name = "редкий цветок"
	cost = 50
	export_types = list(/obj/item/weapon/reagent_containers/food/snacks/grown/fraxinella)

/datum/export/seed/get_cost(obj/O)
	var/obj/item/seeds/S = O
	var/ratio = S.potency / 100
	return ..() * ratio

/datum/export/seed/nettle
	unit_name = "семена крапивы"
	cost = 5
	export_types = list(/obj/item/seeds/nettleseed)

/datum/export/seed/plumpmycelium
	unit_name = "мицелий толстошлемника"
	cost = 10
	export_types = list(/obj/item/seeds/plumpmycelium)

/datum/export/seed/plumpmycelium
	unit_name = "мицелий мухомора"
	cost = 10
	export_types = list(/obj/item/seeds/amanitamycelium)

/datum/export/seed/libertymycelium
	unit_name = "мицелий грибов псилоцибе"
	cost = 10
	export_types = list(/obj/item/seeds/libertymycelium)

/datum/export/seed/reishimycelium
	unit_name = "мицелий рейши"
	cost = 10
	export_types = list(/obj/item/seeds/reishimycelium)

/datum/export/seed/banana
	unit_name = "семена банана"
	cost = 15
	export_types = list(/obj/item/seeds/bananaseed)

/datum/export/seed/cucumber
	unit_name = "семена огурца"
	cost = 15
	export_types = list(/obj/item/seeds/cucumberseed)

/datum/export/seed/rice
	unit_name = "семена риса"
	cost = 15
	export_types = list(/obj/item/seeds/riceseed)

/datum/export/seed/eggplant
	unit_name = "семена баклажана"
	cost = 15
	export_types = list(/obj/item/seeds/eggplantseed)

/datum/export/seed/lime
	unit_name = "семена лайма"
	cost = 15
	export_types = list(/obj/item/seeds/limeseed)

/datum/export/seed/grape
	unit_name = "семена винограда"
	cost = 15
	export_types = list(/obj/item/seeds/grapeseed)

/datum/export/seed/egg
	unit_name = "семена яичного растения"
	cost = 20
	export_types = list(/obj/item/seeds/eggyseed)

/datum/export/seed/replicapod
	unit_name = "семена дионеи-репликанта"
	cost = 50
	export_types = list(/obj/item/seeds/replicapod)
