//SUPPLY PACKS
//NOTE: only secure crate types use the access var (and are lockable)
//NOTE: hidden packs only show up when the computer has been hacked.
//ANOTER NOTE: Contraband is obtainable through modified supplycomp circuitboards.
//BIG NOTE: Don't add living things to crates, that's bad, it will break the shuttle.
//NEW NOTE: Do NOT set the price of any crates below 7 points. Doing so allows infinite points.

var/global/list/all_supply_groups = list(
	"Обеспечение станции",
	"Безопасность",
	"Обслуживание",
	"Инженерия",
	"Медицина и наука",
	"Гидропоника",
	"Горное дело",
	"Снабжение",
	"Разное",
)

/datum/supply_pack
	var/name = "Crate"
	/// Display text only. The shuttle indexes orders by ckey(name).
	var/name_ru
	var/group = "Обеспечение станции"
	var/true_manifest = ""
	var/hidden = FALSE
	var/contraband = FALSE
	var/access = FALSE
	var/list/contains = null
	var/crate_name = "crate"
	var/crate_type = /obj/structure/closet/crate
	var/dangerous = FALSE // Should we message admins?
	var/special = FALSE //Event/Station Goals/Admin enabled packs
	var/special_enabled = FALSE
	var/sheet_amount = 0

	// Is calculated dynamically based on: crate type, manifest's possible returns, contents, overprice and additional_costs.
	var/cost = 0

	// Multiplier to calculated cost. Represents how much worse we want cargo to feel when importing packs compared to when exporting them.
	var/overprice = CARGO_DEFAULT_OVERPRICE
	// Additional costs to make the market imbalanced and create interesting choices for the Cargonians. "Represents" the "cost" of transporting/packaging/bundling items in the pack for those more lore-minded.
	var/additional_costs = 0.0

/datum/supply_pack/New()
	all_supply_pack += src
	if(!name_ru)
		name_ru = name == "Crate" ? "Ящик" : name
	true_manifest += "<ul>"
	for(var/atom/movable/path as anything in contains)
		if(!path)
			continue
		true_manifest += "<li>[initial(path.catalog_name) || initial(path.name)]</li>"
	true_manifest += "</ul>"

	calculate_cost()

/datum/supply_pack/proc/calculate_cost()
	var/static/list/crate_type2cost = list(
		/obj/structure/closet/crate = CARGO_CRATE_COST,
		/obj/structure/closet/crate/large = CARGO_CRATE_COST / 5,
	)

	var/crate_cost = CARGO_CRATE_COST
	if(crate_type2cost[crate_type])
		crate_cost = crate_type2cost[crate_type]

	var/contents_cost = 0.0
	for(var/item_type in contains)
		for(var/datum/export/E in global.exports_list)
			if(E.applies_to_type(item_type))
				var/amount = 1
				if(sheet_amount > 0 && (ispath(item_type, /obj/item/stack/sheet) || ispath(item_type, /obj/item/stack/tile)))
					amount = sheet_amount
				contents_cost += E.get_type_cost(item_type, amount)

	cost = max(CARGO_MIN_PACK_PRICE, round(crate_cost + CARGO_MANIFEST_COST + contents_cost * overprice + additional_costs))

/datum/supply_pack/proc/generate(turf/T)
	var/obj/structure/closet/crate/C = new crate_type(T)
	C.name = crate_name
	if(access)
		C.req_access = list(access)

	fill(C)

	if(ispath(crate_type, /obj/structure/closet))
		C.spawn_filling = TRUE

	return C

/datum/supply_pack/proc/fill(obj/structure/closet/crate/C)
	for(var/item in contains)
		var/n_item = new item(C)
		if(sheet_amount > 0 && (istype(n_item, /obj/item/stack/sheet) || istype(n_item, /obj/item/stack/tile)))
			var/obj/item/stack/sheet/n_sheet = n_item
			n_sheet.set_amount(sheet_amount)

//----------------------------------------------
//-----------------OPERATIONS-------------------
//----------------------------------------------

/datum/supply_pack/mule
	name = "MULEbot Crate"
	name_ru = "Грузовой робот MULE"
	contains = list(/obj/machinery/bot/mulebot)
	additional_costs = 500
	crate_type = /obj/structure/largecrate/mule
	crate_name = "MULEbot Crate"
	group = "Обеспечение станции"

/datum/supply_pack/artscrafts
	name = "Arts and Crafts supplies"
	name_ru = "Набор для творчества"
	contains = list(/obj/item/weapon/storage/fancy/crayons,
					/obj/item/device/camera,
					/obj/item/device/camera_film,
					/obj/item/device/camera_film,
					/obj/item/weapon/storage/box/box_lenses,
					/obj/item/weapon/storage/photo_album,
					/obj/item/weapon/packageWrap,
					/obj/item/weapon/reagent_containers/glass/paint/red,
					/obj/item/weapon/reagent_containers/glass/paint/green,
					/obj/item/weapon/reagent_containers/glass/paint/blue,
					/obj/item/weapon/reagent_containers/glass/paint/yellow,
					/obj/item/weapon/reagent_containers/glass/paint/violet,
					/obj/item/weapon/reagent_containers/glass/paint/black,
					/obj/item/weapon/reagent_containers/glass/paint/white,
					/obj/item/weapon/reagent_containers/glass/paint/remover,
					/obj/item/toy/crayon/spraycan,
					/obj/item/toy/crayon/spraycan,
					/obj/item/toy/crayon/spraycan,
					/obj/item/weapon/packageWrap/present,
					/obj/item/weapon/packageWrap/present,
					/obj/item/weapon/packageWrap/present,
					/obj/item/weapon/paper_refill)
	crate_name = "Arts and Crafts crate"
	group = "Обеспечение станции"

/datum/supply_pack/price_scanner
	name = "Export scanners"
	name_ru = "Экспортные сканеры"
	contains = list(/obj/item/device/export_scanner,
					/obj/item/device/export_scanner)
	crate_name = "Export scanners crate"
	group = "Обеспечение станции"

/datum/supply_pack/bureaucracy
	name = "Bureaucracy Crate"
	name_ru = "Канцелярские принадлежности"
	contains = list(/obj/item/weapon/stamp/denied,
					/obj/item/weapon/stamp/approve,
					/obj/item/weapon/clipboard,
					/obj/item/weapon/paper_bin,
					/obj/item/weapon/paper_refill,
					/obj/item/weapon/paper_refill,
					/obj/item/weapon/pen/red,
					/obj/item/weapon/pen/blue,
					/obj/item/weapon/pen,
					/obj/item/device/tagger,
					/obj/item/weapon/folder,
					/obj/item/weapon/folder/blue,
					/obj/item/weapon/folder/red)
	group = "Обеспечение станции"
//----------------------------------------------
//-----------------SECURITY---------------------
//----------------------------------------------

/datum/supply_pack/specialops
	name = "Special Ops supplies"
	name_ru = "Снаряжение спецназа"
	contains = list(/obj/item/weapon/storage/box/emps,
					/obj/item/weapon/grenade/smokebomb,
					/obj/item/weapon/grenade/smokebomb,
					/obj/item/weapon/grenade/smokebomb,
					/obj/item/weapon/storage/box/syndie_kit/chameleon,
					/obj/item/weapon/storage/toolbox/syndicate,
					/obj/item/weapon/storage/box/syndie_kit/posters)
	additional_costs = 760
	crate_name = "Special Ops crate"
	group = "Безопасность"
	hidden = TRUE

/datum/supply_pack/energy
	name = "Weapons crate"
	name_ru = "Оружие"
	contains = list(/obj/item/weapon/melee/baton,
					/obj/item/weapon/melee/baton,
					/obj/item/weapon/gun/energy/laser/big,
					/obj/item/weapon/gun/energy/laser/big,
					/obj/item/weapon/storage/box/flashbangs,
					/obj/item/weapon/storage/box/flashbangs)
	additional_costs = 350
	crate_type = /obj/structure/closet/crate/secure/weapon
	crate_name = "Weapons crate"
	access = access_brig
	group = "Безопасность"

/datum/supply_pack/ballistic/smg
	name = ".38 SMG crate"
	name_ru = "Пистолеты-пулемёты калибра .38"
	contains = list(/obj/item/weapon/gun/projectile/automatic/l13,
					/obj/item/weapon/gun/projectile/automatic/l13,
					/obj/item/weapon/gun/projectile/automatic/l13)
	additional_costs = 1400
	crate_type = /obj/structure/closet/crate/secure/weapon
	crate_name = ".38 SMG crate"
	access = access_brig
	group = "Безопасность"

/datum/supply_pack/ballistic/smg_magazine
	name = ".38 magazine"
	name_ru = "Магазины калибра .38"
	contains = list(/obj/item/ammo_box/magazine/l13/lethal,
					/obj/item/ammo_box/magazine/l13/lethal,
					/obj/item/ammo_box/magazine/l13/lethal,
					/obj/item/ammo_box/magazine/l13/lethal,
					/obj/item/ammo_box/magazine/l13/lethal,
					/obj/item/ammo_box/magazine/l13/lethal)
	additional_costs = 500
	crate_type = /obj/structure/closet/crate/secure
	crate_name = ".38 magazine"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/ballistic/smg_magazine_rubber
	name = ".38 magazine (rubber)"
	name_ru = "Магазины калибра .38 с резиновыми пулями"
	contains = list(/obj/item/ammo_box/magazine/l13,
					/obj/item/ammo_box/magazine/l13,
					/obj/item/ammo_box/magazine/l13,
					/obj/item/ammo_box/magazine/l13,
					/obj/item/ammo_box/magazine/l13,
					/obj/item/ammo_box/magazine/l13)
	additional_costs = 400
	crate_type = /obj/structure/closet/crate/secure
	crate_name = ".38 magazine (rubber)"
	access = access_brig
	group = "Безопасность"


/datum/supply_pack/ballistic/pistol
	name = "9mm pistol crate"
	name_ru = "Пистолеты калибра 9 мм"
	contains = list(/obj/item/weapon/gun/projectile/automatic/pistol/glock,
					/obj/item/weapon/gun/projectile/automatic/pistol/glock,
					/obj/item/weapon/gun/projectile/automatic/pistol/glock)
	additional_costs = 460
	crate_type = /obj/structure/closet/crate/secure/weapon
	crate_name = "9mm pistol crate"
	access = access_brig
	group = "Безопасность"

/datum/supply_pack/ballistic/pistol_magazine
	name = "9mm magazine"
	name_ru = "Магазины калибра 9 мм"
	contains = list(/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock)
	additional_costs = 260
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "9mm magazine"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/ballistic/pistol_magazine_rubber
	name = "9mm magazine (rubber)"
	name_ru = "Магазины калибра 9 мм с резиновыми пулями"
	contains = list(/obj/item/ammo_box/magazine/glock/rubber,
					/obj/item/ammo_box/magazine/glock/rubber,
					/obj/item/ammo_box/magazine/glock/rubber,
					/obj/item/ammo_box/magazine/glock/rubber,
					/obj/item/ammo_box/magazine/glock/rubber,
					/obj/item/ammo_box/magazine/glock/rubber)
	additional_costs = 60
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "9mm magazine (rubber)"
	access = access_brig
	group = "Безопасность"

/datum/supply_pack/eweapons
	name = "Experimental weapons crate"
	name_ru = "Экспериментальное оружие"
	contains = list(/obj/item/weapon/flamethrower/full,
					/obj/item/weapon/tank/phoron,
					/obj/item/weapon/tank/phoron,
					/obj/item/weapon/tank/phoron)
	additional_costs = 160
	crate_type = /obj/structure/closet/crate/secure/weapon
	crate_name = "Experimental weapons crate"
	access = access_heads
	group = "Безопасность"

/datum/supply_pack/armor
	name = "Armor crate"
	name_ru = "Бронежилеты и шлемы"
	contains = list(/obj/item/clothing/head/helmet,
					/obj/item/clothing/head/helmet,
					/obj/item/clothing/suit/storage/flak,
					/obj/item/clothing/suit/storage/flak)
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Armor crate"
	access = access_brig
	group = "Безопасность"

/datum/supply_pack/riot
	name = "Riot gear crate"
	name_ru = "Снаряжение для подавления беспорядков"
	contains = list(/obj/item/weapon/melee/baton,
					/obj/item/weapon/melee/baton,
					/obj/item/weapon/melee/baton,
					/obj/item/weapon/shield/riot,
					/obj/item/weapon/shield/riot,
					/obj/item/weapon/shield/riot,
					/obj/item/weapon/storage/box/flashbangs,
					/obj/item/weapon/storage/box/flashbangs,
					/obj/item/weapon/storage/box/flashbangs,
					/obj/item/weapon/handcuffs,
					/obj/item/weapon/handcuffs,
					/obj/item/weapon/handcuffs,
					/obj/item/clothing/head/helmet/riot,
					/obj/item/clothing/suit/armor/riot,
					/obj/item/clothing/head/helmet/riot,
					/obj/item/clothing/suit/armor/riot,
					/obj/item/clothing/head/helmet/riot,
					/obj/item/clothing/suit/armor/riot)
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Riot gear crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/mind_shields
	name = "Mind shields implant crate"
	name_ru = "Импланты защиты разума"
	contains = list (/obj/item/weapon/storage/lockbox/mind_shields)
	additional_costs = 200
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Mind shields implant crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/loyalty
	name = "Loyalty implant crate"
	name_ru = "Импланты лояльности"
	contains = list (/obj/item/weapon/storage/lockbox/loyalty)
	additional_costs = 200
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Loyalty implant crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/ballistic
	name = "Ballistic gear crate"
	name_ru = "Дробовики и пуленепробиваемая броня"
	contains = list(/obj/item/clothing/suit/storage/flak/bulletproof,
					/obj/item/clothing/suit/storage/flak/bulletproof,
					/obj/item/clothing/head/helmet/bulletproof,
					/obj/item/clothing/head/helmet/bulletproof,
					/obj/item/weapon/gun/projectile/shotgun,
					/obj/item/weapon/gun/projectile/shotgun)
	additional_costs = 460
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Ballistic gear crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/energy/erifle
	name = "Energy marksman crate"
	name_ru = "Снаряжение снайпера с энергетической винтовкой"
	contains = list(/obj/item/clothing/suit/armor/laserproof,
					/obj/item/clothing/suit/armor/laserproof,
					/obj/item/clothing/head/helmet/laserproof,
					/obj/item/clothing/head/helmet/laserproof,
					/obj/item/weapon/gun/energy/sniperrifle,
					/obj/item/weapon/gun/energy/sniperrifle)
	additional_costs = 700
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Energy marksman crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/ballistic/shotgunammo_nonlethal
	name = "Shotgun shells (non-lethal)"
	name_ru = "Нелетальные патроны для дробовика"
	contains = list(/obj/item/ammo_box/eight_shells/beanbag,
					/obj/item/ammo_box/eight_shells/beanbag,
					/obj/item/ammo_box/eight_shells/beanbag,
					/obj/item/ammo_box/eight_shells/beanbag,
					/obj/item/ammo_box/eight_shells/beanbag,
					/obj/item/ammo_box/eight_shells/stunshot,
					/obj/item/ammo_box/eight_shells/stunshot,
					/obj/item/ammo_box/eight_shells/stunshot,
					/obj/item/ammo_box/eight_shells/stunshot,
					/obj/item/ammo_box/eight_shells/stunshot)
	additional_costs = 260
	crate_name = "Shotgun shells (non-lethal) crate"
	group = "Безопасность"

/datum/supply_pack/ballistic/shotgunammo_slug
	name = "Shotgun shells (slug)"
	name_ru = "Пулевые патроны для дробовика"
	contains = list(/obj/item/ammo_box/eight_shells,
					/obj/item/ammo_box/eight_shells,
					/obj/item/ammo_box/eight_shells,
					/obj/item/ammo_box/eight_shells,
					/obj/item/ammo_box/eight_shells,
					/obj/item/ammo_box/eight_shells)
	additional_costs = 260
	crate_type = /obj/structure/closet/crate/secure
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/ballistic/shotgunammo_buckshot
	name = "Shotgun shells (buckshot)"
	name_ru = "Патроны с картечью для дробовика"
	contains = list(/obj/item/ammo_box/eight_shells/buckshot,
					/obj/item/ammo_box/eight_shells/buckshot,
					/obj/item/ammo_box/eight_shells/buckshot,
					/obj/item/ammo_box/eight_shells/buckshot,
					/obj/item/ammo_box/eight_shells/buckshot,
					/obj/item/ammo_box/eight_shells/buckshot)
	additional_costs = 260
	crate_type = /obj/structure/closet/crate/secure
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/shotgunammo_incendiary
	name = "Shotgun shells (incendiary)"
	name_ru = "Зажигательные патроны для дробовика"
	contains = list(/obj/item/ammo_box/eight_shells/incendiary,
					/obj/item/ammo_box/eight_shells/incendiary,
					/obj/item/ammo_box/eight_shells/incendiary,
					/obj/item/ammo_box/eight_shells/incendiary,
					/obj/item/ammo_box/eight_shells/incendiary,)
	additional_costs = 260
	hidden = TRUE
	group = "Безопасность"

/datum/supply_pack/ballistic/r4046
	name = "40x46mm rubber grenades"
	name_ru = "Травматические гранаты 40×46 мм"
	contains = list(/obj/item/weapon/storage/box/r4046/rubber,
					/obj/item/weapon/storage/box/r4046/rubber)
	additional_costs = 260
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "40x46mm rubber grenades"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/ballistic/exp4046
	name = "40x46mm explosive grenades"
	name_ru = "Разрывные гранаты 40×46 мм"
	contains = list(/obj/item/weapon/storage/box/r4046/explosion,
					/obj/item/weapon/storage/box/r4046/explosion)
	additional_costs = 520
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "40x46mm explosive grenades"
	access = access_armory
	hidden = TRUE
	group = "Безопасность"

/datum/supply_pack/ballistic/m79
	name = "m79 grenade launcher"
	name_ru = "Гранатомёт M79"
	contains = list(/obj/item/weapon/gun/projectile/grenade_launcher/m79,
					/obj/item/weapon/storage/box/r4046/rubber)
	additional_costs = 110
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "m79 grenade launcher"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/energy/ion_rifle
	name = "ion rifles"
	name_ru = "Ионные винтовки"
	contains = list(/obj/item/weapon/gun/energy/ionrifle,
					/obj/item/weapon/gun/energy/ionrifle)
	additional_costs = 1900
	crate_type = /obj/structure/closet/crate/secure/weapon
	crate_name = "ion rifles crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/energy/expenergy
	name = "Experimental energy gear crate"
	name_ru = "Экспериментальное энергетическое снаряжение"
	contains = list(/obj/item/clothing/suit/armor/laserproof,
					/obj/item/clothing/suit/armor/laserproof,
					/obj/item/clothing/head/helmet/laserproof,
					/obj/item/clothing/head/helmet/laserproof,
					/obj/item/weapon/gun/energy/gun,
					/obj/item/weapon/gun/energy/gun)
	additional_costs = 270
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Experimental energy gear crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/exparmor
	name = "Experimental armor crate"
	name_ru = "Экспериментальная броня"
	contains = list(/obj/item/clothing/suit/armor/laserproof,
					/obj/item/clothing/head/helmet/laserproof,
					/obj/item/clothing/suit/storage/flak/bulletproof,
					/obj/item/clothing/head/helmet/bulletproof,
					/obj/item/clothing/head/helmet/riot,
					/obj/item/clothing/suit/armor/riot)
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Experimental armor crate"
	access = access_armory
	group = "Безопасность"

/datum/supply_pack/securitybarriers
	name = "Security barrier crate"
	name_ru = "Защитные барьеры"
	contains = list(/obj/machinery/deployable/barrier,
					/obj/machinery/deployable/barrier,
					/obj/machinery/deployable/barrier,
					/obj/machinery/deployable/barrier)
	additional_costs = 260
	crate_type = /obj/structure/closet/crate/secure/gear
	crate_name = "Security barrier crate"
	group = "Безопасность"

/datum/supply_pack/securitywallshield
	name = "Wall shield Generators"
	name_ru = "Генераторы силовых стен"
	contains = list(/obj/machinery/power/shieldwallgen,
					/obj/machinery/power/shieldwallgen,
					/obj/machinery/power/shieldwallgen,
					/obj/machinery/power/shieldwallgen)
	additional_costs = 260
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "wall shield generators crate"
	access = access_teleporter
	group = "Безопасность"

/datum/supply_pack/investigation
	name = "Investigation Crate"
	name_ru = "Набор криминалиста"
	contains = list(/obj/item/weapon/autopsy_scanner,
					/obj/item/weapon/scalpel,
					/obj/item/device/taperecorder,
					/obj/item/clothing/gloves/latex,
					/obj/item/clothing/suit/storage/labcoat,
					/obj/item/clothing/mask/surgical,
					/obj/item/weapon/storage/box/evidence,
					/obj/item/weapon/storage/box/swabs,
					/obj/item/weapon/forensic_sample_kit,
					/obj/item/weapon/forensic_sample_kit/powder
					 )
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Investigation Crate"
	group = "Безопасность"

/datum/supply_pack/shockmines
	name = "Shock Mines"
	name_ru = "Электрошоковые мины"
	contains = list(/obj/item/weapon/storage/box/mines/shock)
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Shock Mines Crate"
	group = "Безопасность"

//----------------------------------------------
//-----------------HOSPITALITY------------------
//----------------------------------------------

/datum/supply_pack/vending_bar
	name = "Bartending supply crate"
	name_ru = "Пополнение автомата с алкоголем"
	contains = list(/obj/item/weapon/vending_refill/boozeomat,
					/obj/item/weapon/vending_refill/boozeomat,
					/obj/item/weapon/vending_refill/boozeomat)
	additional_costs = 5800
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "bartending supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_coffee
	name = "Hotdrinks supply crate"
	name_ru = "Пополнение автомата горячих напитков"
	contains = list(/obj/item/weapon/vending_refill/coffee,
					/obj/item/weapon/vending_refill/coffee,
					/obj/item/weapon/vending_refill/coffee)
	additional_costs = 1630
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "hotdrinks supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_snack
	name = "Snack supply crate"
	name_ru = "Пополнение автомата с закусками"
	contains = list(/obj/item/weapon/vending_refill/snack,
					/obj/item/weapon/vending_refill/snack,
					/obj/item/weapon/vending_refill/snack)
	additional_costs = 1690
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "snack supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_cola
	name = "Softdrinks supply crate"
	name_ru = "Пополнение автомата с газировкой"
	contains = list(/obj/item/weapon/vending_refill/cola,
					/obj/item/weapon/vending_refill/cola,
					/obj/item/weapon/vending_refill/cola)
	additional_costs = 730
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "softdrinks supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_cigarette
	name = "Cigarette supply crate"
	name_ru = "Пополнение сигаретного автомата"
	contains = list(/obj/item/weapon/vending_refill/cigarette,
					/obj/item/weapon/vending_refill/cigarette,
					/obj/item/weapon/vending_refill/cigarette)
	additional_costs = 1170
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "cigarette supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_barber
	name = "Barbershop supply crate"
	name_ru = "Пополнение автомата парикмахерской"
	contains = list(/obj/item/weapon/vending_refill/barbervend,
					/obj/item/weapon/vending_refill/barbervend,
					/obj/item/weapon/vending_refill/barbervend)
	additional_costs = 4500
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "barbershop supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_clothing
	name = "ClothesMate supply crate"
	name_ru = "Пополнение автомата ClothesMate"
	contains = list(/obj/item/weapon/vending_refill/clothing,
					/obj/item/weapon/vending_refill/clothing,
					/obj/item/weapon/vending_refill/clothing)
	additional_costs = 8900
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "ClothesMate supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_hydroseeds
	name = "MegaSeed supply crate"
	name_ru = "Пополнение автомата MegaSeed"
	contains = list(/obj/item/weapon/vending_refill/hydroseeds,
					/obj/item/weapon/vending_refill/hydroseeds,
					/obj/item/weapon/vending_refill/hydroseeds)
	additional_costs = 4200
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "MegaSeed supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_hydronutrients
	name = "NutriMax supply crate"
	name_ru = "Пополнение автомата NutriMax"
	contains = list(/obj/item/weapon/vending_refill/hydronutrients,
					/obj/item/weapon/vending_refill/hydronutrients,
					/obj/item/weapon/vending_refill/hydronutrients)
	additional_costs = 5700
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "NutriMax supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_medical
	name = "NanoMed Plus supply crate"
	name_ru = "Пополнение автомата NanoMed Plus"
	contains = list(/obj/item/weapon/vending_refill/medical,
					/obj/item/weapon/vending_refill/medical,
					/obj/item/weapon/vending_refill/medical)
	additional_costs = 3100
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "NanoMed Plus supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_chinese
	name = "Mr. Chang supply crate"
	name_ru = "Пополнение автомата Mr. Chang"
	contains = list(/obj/item/weapon/vending_refill/chinese,
					/obj/item/weapon/vending_refill/chinese,
					/obj/item/weapon/vending_refill/chinese)
	additional_costs = 1270
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Mr. Chang supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_tool
	name = "YouTool supply crate"
	name_ru = "Пополнение автомата YouTool"
	contains = list(/obj/item/weapon/vending_refill/tool,
					/obj/item/weapon/vending_refill/tool,
					/obj/item/weapon/vending_refill/tool)
	additional_costs = 2100
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "YouTool supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_engivend
	name = "Engi-Vend supply crate"
	name_ru = "Пополнение автомата Engi-Vend"
	contains = list(/obj/item/weapon/vending_refill/engivend,
					/obj/item/weapon/vending_refill/engivend,
					/obj/item/weapon/vending_refill/engivend)
	additional_costs = 2500
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Engi-Vend supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_blood
	name = "Blood'O'Matic supply crate"
	name_ru = "Пополнение автомата Blood'O'Matic"
	contains = list(/obj/item/weapon/vending_refill/blood,
					/obj/item/weapon/vending_refill/blood,
					/obj/item/weapon/vending_refill/blood)
	additional_costs = 6900
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Blood'O'Matic supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_junkfood
	name = "Fast Food supply crate"
	name_ru = "Пополнение автомата с фастфудом"
	contains = list(/obj/item/weapon/vending_refill/junkfood,
					/obj/item/weapon/vending_refill/junkfood,
					/obj/item/weapon/vending_refill/junkfood)
	additional_costs = 780
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Fast Food supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_donut
	name = "Monkin' Donuts supply crate"
	name_ru = "Пополнение автомата Monkin' Donuts"
	contains = list(/obj/item/weapon/vending_refill/donut,
					/obj/item/weapon/vending_refill/donut,
					/obj/item/weapon/vending_refill/donut)
	additional_costs = 590
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Monkin' Donuts supply crate"
	group = "Обслуживание"

/datum/supply_pack/vending_assist
	name = "Vendomat supply crate"
	name_ru = "Пополнение автомата Vendomat"
	contains = list(/obj/item/weapon/vending_refill/assist,
					/obj/item/weapon/vending_refill/assist,
					/obj/item/weapon/vending_refill/assist)
	additional_costs = 700
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Vendomat supply crate"
	group = "Обслуживание"

/datum/supply_pack/kvasstank
	name = "Kvass tank crate"
	name_ru = "Бочка кваса"
	contains = list(/obj/structure/reagent_dispensers/kvasstank)
	crate_type = /obj/structure/largecrate
	crate_name = "Kvass tank crate"
	group = "Обслуживание"

/datum/supply_pack/vending_dinnerware
	name = "Dinnerware supply crate"
	name_ru = "Пополнение автомата с посудой"
	contains = list(/obj/item/weapon/vending_refill/dinnerware,
					/obj/item/weapon/vending_refill/dinnerware,
					/obj/item/weapon/vending_refill/dinnerware)
	additional_costs = 3800
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Dinnerware supply crate"
	group = "Обслуживание"

/datum/supply_pack/party
	name = "Party equipment"
	name_ru = "Всё для вечеринки"
	contains = list(/obj/item/weapon/storage/box/drinkingglasses,
					/obj/item/weapon/reagent_containers/food/drinks/shaker,
					/obj/item/weapon/reagent_containers/food/drinks/flask/barflask,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/patron,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/goldschlager,
					/obj/item/weapon/storage/fancy/cigarettes/dromedaryco,
					/obj/item/weapon/lipstick/random,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/ale,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/ale,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer)
	additional_costs = 500
	crate_type = /obj/structure/closet/crate
	crate_name = "Party equipment"
	group = "Обслуживание"

/datum/supply_pack/shashlik
	name = "BBQ equipment"
	name_ru = "Набор для барбекю"
	contains = list(/obj/item/weapon/mangal_parts,
					/obj/item/weapon/storage/bag/plasticbag/coal,
					/obj/item/weapon/storage/bag/plasticbag/coal,
					/obj/item/clothing/suit/chef_classic,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/beer)
	additional_costs = 500
	crate_type = /obj/structure/closet/crate
	crate_name = "BBQ equipment"
	group = "Обслуживание"

/datum/supply_pack/ramens
	name = "Ramens supply crate"
	name_ru = "Лапша быстрого приготовления"
	contains = list(/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens,
					/obj/random/foods/ramens)
	additional_costs = 100
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Ramens supply crate"
	group = "Обслуживание"

/datum/supply_pack/drinks
	name = "Drinks supply crate"
	name_ru = "Напитки"
	contains = list(/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can,
					/obj/random/foods/drink_can)
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Drinks supply crate"
	group = "Обслуживание"

/datum/supply_pack/cigarettes
	name = "Cigarettes supply crate"
	name_ru = "Сигареты"
	contains = list(/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes,
					/obj/random/misc/cigarettes)
	additional_costs = 250
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Cigarettes supply crate"
	group = "Обслуживание"

//----------------------------------------------
//-----------------ENGINEERING------------------
//----------------------------------------------

/datum/supply_pack/internals
	name = "Internals crate"
	name_ru = "Дыхательное оборудование"
	contains = list(/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/weapon/tank/air,
					/obj/item/weapon/tank/air,
					/obj/item/weapon/tank/air)
	crate_type = /obj/structure/closet/crate/internals
	crate_name = "Internals crate"
	group = "Инженерия"

/datum/supply_pack/sleeping_agent
	name = "Canister: \[N2O\]"
	name_ru = "Канистра с закисью азота (N2O)"
	contains = list(/obj/machinery/portable_atmospherics/canister/sleeping_agent)
	additional_costs = 300
	crate_type = /obj/structure/largecrate
	crate_name = "N2O crate"
	group = "Инженерия"

/datum/supply_pack/oxygen
	name = "Canister: \[O2\]"
	name_ru = "Канистра с кислородом (O2)"
	contains = list(/obj/machinery/portable_atmospherics/canister/oxygen)
	additional_costs = 300
	crate_type = /obj/structure/largecrate
	crate_name = "O2 crate"
	group = "Инженерия"

/datum/supply_pack/nitrogen
	name = "Canister: \[N2\]"
	name_ru = "Канистра с азотом (N2)"
	contains = list(/obj/machinery/portable_atmospherics/canister/nitrogen)
	additional_costs = 300
	crate_type = /obj/structure/largecrate
	crate_name = "N2 crate"
	group = "Инженерия"

/datum/supply_pack/air
	name = "Canister \[Air\]"
	name_ru = "Канистра с воздухом"
	contains = list(/obj/machinery/portable_atmospherics/canister/air)
	additional_costs = 200
	crate_type = /obj/structure/largecrate
	crate_name = "Air crate"
	group = "Инженерия"

/datum/supply_pack/evacuation
	name = "Emergency equipment"
	name_ru = "Аварийное снаряжение"
	contains = list(/obj/item/weapon/storage/toolbox/emergency,
					/obj/item/weapon/storage/toolbox/emergency,
					/obj/item/clothing/suit/storage/hazardvest,
					/obj/item/clothing/suit/storage/hazardvest,
					/obj/item/weapon/tank/emergency_oxygen,
					/obj/item/weapon/tank/emergency_oxygen,
					/obj/item/weapon/tank/emergency_oxygen,
					/obj/item/weapon/tank/emergency_oxygen,
					/obj/item/weapon/tank/emergency_oxygen,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/clothing/mask/breath/gas/coloured)
	crate_type = /obj/structure/closet/crate/internals
	crate_name = "Emergency crate"
	group = "Инженерия"

/datum/supply_pack/inflatable
	name = "Inflatable barriers"
	name_ru = "Надувные барьеры"
	contains = list(/obj/item/weapon/storage/briefcase/inflatable,
					/obj/item/weapon/storage/briefcase/inflatable,
					/obj/item/weapon/storage/briefcase/inflatable)
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Inflatable Barrier Crate"
	group = "Инженерия"

/datum/supply_pack/lightbulbs
	name = "Replacement lights"
	name_ru = "Запасные лампы"
	contains = list(/obj/item/weapon/storage/box/lights/mixed,
					/obj/item/weapon/storage/box/lights/mixed,
					/obj/item/weapon/storage/box/lights/mixed)
	crate_type = /obj/structure/closet/crate
	crate_name = "Replacement lights"
	group = "Инженерия"

/datum/supply_pack/metal50
	name = "50 metal sheets"
	name_ru = "50 листов металла"
	contains = list(/obj/item/stack/sheet/metal)
	sheet_amount = 50
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Metal sheets crate"
	group = "Инженерия"

/datum/supply_pack/glass50
	name = "50 glass sheets"
	name_ru = "50 листов стекла"
	contains = list(/obj/item/stack/sheet/glass)
	sheet_amount = 50
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Glass sheets crate"
	group = "Инженерия"

/datum/supply_pack/wood50
	name = "50 wooden planks"
	name_ru = "50 досок"
	contains = list(/obj/item/stack/sheet/wood)
	sheet_amount = 50
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Wooden planks crate"
	group = "Инженерия"

/datum/supply_pack/carpets
	name = "Random carpets"
	name_ru = "Случайный набор ковровых покрытий"
	contains = list(/obj/item/stack/tile/carpet, /obj/item/stack/tile/carpet/black, /obj/item/stack/tile/carpet/purple, /obj/item/stack/tile/carpet/orange, /obj/item/stack/tile/carpet/green,
					/obj/item/stack/tile/carpet/blue, /obj/item/stack/tile/carpet/blue2, /obj/item/stack/tile/carpet/red, /obj/item/stack/tile/carpet/cyan
	)
	sheet_amount = 50
	crate_type = /obj/structure/closet/crate
	crate_name = "Carpet crate"
	group = "Инженерия"
	var/num_contained = 4 // 4 random carpets per crate

/datum/supply_pack/carpets/fill(obj/structure/closet/crate/C)
	var/list/L = contains.Copy()
	var/item
	if(num_contained <= L.len)
		for(var/i in 1 to num_contained)
			item = pick_n_take(L)
			var/n_item = new item(C)
			if(istype(n_item, /obj/item/stack/tile))
				var/obj/item/stack/sheet/n_sheet = n_item
				n_sheet.set_amount(sheet_amount)
	else
		for(var/i in 1 to num_contained)
			item = pick(L)
			var/n_item = new item(C)
			if(istype(n_item, /obj/item/stack/tile))
				var/obj/item/stack/sheet/n_sheet = n_item
				n_sheet.set_amount(sheet_amount)

/datum/supply_pack/electrical
	name = "Electrical maintenance crate"
	name_ru = "Набор электрика"
	contains = list(/obj/item/weapon/storage/toolbox/electrical,
					/obj/item/weapon/storage/toolbox/electrical,
					/obj/item/clothing/gloves/insulated,
					/obj/item/clothing/gloves/insulated,
					/obj/item/weapon/stock_parts/cell,
					/obj/item/weapon/stock_parts/cell,
					/obj/item/weapon/stock_parts/cell/high,
					/obj/item/weapon/stock_parts/cell/high,
					/obj/item/weapon/gun/energy/pyrometer/engineering,
					/obj/item/weapon/gun/energy/pyrometer/engineering)
	additional_costs = 300
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Electrical maintenance crate"
	group = "Инженерия"

/datum/supply_pack/mechanical
	name = "Mechanical maintenance crate"
	name_ru = "Набор механика"
	contains = list(/obj/item/weapon/storage/belt/utility/full,
					/obj/item/weapon/storage/belt/utility/full,
					/obj/item/weapon/storage/belt/utility/full,
					/obj/item/clothing/suit/storage/hazardvest,
					/obj/item/clothing/suit/storage/hazardvest,
					/obj/item/clothing/suit/storage/hazardvest,
					/obj/item/clothing/head/welding,
					/obj/item/clothing/head/welding,
					/obj/item/clothing/head/hardhat/yellow)
	additional_costs = 150
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Mechanical maintenance crate"
	group = "Инженерия"

/datum/supply_pack/fueltank
	name = "Fuel tank crate"
	name_ru = "Бак с топливом"
	contains = list(/obj/structure/reagent_dispensers/fueltank)
	crate_type = /obj/structure/largecrate
	crate_name = "fuel tank crate"
	group = "Инженерия"

/datum/supply_pack/aqueous_foam_tank
	name = "AFFF crate"
	name_ru = "Бак с противопожарной пеной AFFF"
	contains = list(/obj/structure/reagent_dispensers/aqueous_foam_tank)
	crate_type = /obj/structure/largecrate
	crate_name = "AFFF crate"
	group = "Инженерия"

/datum/supply_pack/solar
	name = "Solar Pack crate"
	name_ru = "Комплект солнечных панелей"
	contains  = list(/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly, // 21 Solar Assemblies. 1 Extra for the controller,
					/obj/item/weapon/circuitboard/solar_control,
					/obj/item/weapon/tracker_electronics,
					/obj/item/weapon/paper/solar)
	crate_type = /obj/structure/closet/crate/engi
	crate_name = "Solar pack crate"
	group = "Инженерия"

/datum/supply_pack/engine
	name = "Emitter crate"
	name_ru = "Излучатели"
	contains = list(/obj/machinery/power/emitter,
					/obj/machinery/power/emitter)
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Emitter crate"
	access = access_ce
	group = "Инженерия"

/datum/supply_pack/engine/field_gen
	name = "Field Generator crate"
	name_ru = "Генератор поля"
	contains = list(/obj/machinery/field_generator,
					/obj/machinery/field_generator)
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Field Generator crate"

/datum/supply_pack/engine/sing_gen
	name = "Singularity Generator crate"
	name_ru = "Генератор сингулярности"
	contains = list(/obj/machinery/the_singularitygen)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_engine
	crate_name = "Singularity Generator crate"

/datum/supply_pack/engine/tesla_gen
	name = "Energy Ball Generator crate"
	name_ru = "Генератор энергетического шара"
	contains = list(/obj/machinery/the_singularitygen/tesla)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_engine
	crate_name = "Energy Ball Generator crate"

/datum/supply_pack/engine/collector
	name = "Collector crate"
	name_ru = "Коллекторы излучения"
	contains = list(/obj/machinery/power/rad_collector,
					/obj/machinery/power/rad_collector,
					/obj/machinery/power/rad_collector)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_engine
	crate_name = "Collector crate"

/datum/supply_pack/engine/ground_rod
	name = "Grounding Rod crate"
	name_ru = "Заземляющий стержень"
	contains = list(/obj/machinery/power/grounding_rod,
					/obj/machinery/power/grounding_rod)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_engine
	crate_name = "Grounding Rod crate"

/datum/supply_pack/engine/tesla_coil
	name = "Tesla Coil crate"
	name_ru = "Катушка Теслы"
	contains = list(/obj/machinery/power/tesla_coil,
					/obj/machinery/power/tesla_coil,
					/obj/machinery/power/tesla_coil)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_engine
	crate_name = "Tesla Coil crate"

/datum/supply_pack/engine/PA
	name = "Particle Accelerator crate"
	name_ru = "Ускоритель частиц"
	contains = list(/obj/structure/particle_accelerator/fuel_chamber,
					/obj/machinery/particle_accelerator/control_box,
					/obj/structure/particle_accelerator/particle_emitter/center,
					/obj/structure/particle_accelerator/particle_emitter/left,
					/obj/structure/particle_accelerator/particle_emitter/right,
					/obj/structure/particle_accelerator/power_box,
					/obj/structure/particle_accelerator/end_cap)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_engine
	crate_name = "Particle Accelerator crate"

/datum/supply_pack/mecha_ripley
	name = "Circuit Crate (\"Ripley\" APLU)"
	name_ru = "Платы погрузчика «Рипли»"
	contains = list(/obj/item/weapon/book/manual/wiki/guide_to_exosuits,
					/obj/item/weapon/circuitboard/mecha/ripley/main, //TEMPORARY due to lack of circuitboard printer,
					/obj/item/weapon/circuitboard/mecha/ripley/peripherals) //TEMPORARY due to lack of circuitboard printer
	crate_type = /obj/structure/closet/crate/secure/scisecurecrate
	crate_name = "APLU \"Ripley\" Circuit Crate"
	additional_costs = 500
	access = access_robotics
	group = "Инженерия"

/datum/supply_pack/mecha_odysseus
	name = "Circuit Crate (\"Odysseus\")"
	name_ru = "Платы меха «Одиссей»"
	contains = list(/obj/item/weapon/circuitboard/mecha/odysseus/peripherals, //TEMPORARY due to lack of circuitboard printer,
					/obj/item/weapon/circuitboard/mecha/odysseus/main) //TEMPORARY due to lack of circuitboard printer
	crate_type = /obj/structure/closet/crate/secure/scisecurecrate
	crate_name = "\"Odysseus\" Circuit Crate"
	additional_costs = 500
	access = access_robotics
	group = "Инженерия"

/datum/supply_pack/robotics
	name = "Robotics assembly crate"
	name_ru = "Комплект для сборки роботов"
	contains = list(/obj/item/device/assembly/prox_sensor,
					/obj/item/device/assembly/prox_sensor,
					/obj/item/device/assembly/prox_sensor,
					/obj/item/weapon/storage/toolbox/electrical,
					/obj/item/device/flash,
					/obj/item/device/flash,
					/obj/item/device/flash,
					/obj/item/device/flash,
					/obj/item/weapon/stock_parts/cell/high,
					/obj/item/weapon/stock_parts/cell/high,
					/obj/item/weapon/gun/energy/pyrometer/engineering/robotics,)
	crate_type = /obj/structure/closet/crate/secure/scisecurecrate
	crate_name = "Robotics assembly"
	additional_costs = 300
	access = access_robotics
	group = "Инженерия"

/datum/supply_pack/shield_gen
	contains = list(/obj/item/weapon/circuitboard/shield_gen)
	name = "Bubble shield generator circuitry"
	name_ru = "Плата генератора купольного щита"
	crate_type = /obj/structure/closet/crate/secure/engisec
	crate_name = "bubble shield generator circuitry crate"
	group = "Инженерия"
	access = access_ce

/datum/supply_pack/shield_gen_ex
	contains = list(/obj/item/weapon/circuitboard/shield_gen_ex)
	name = "Hull shield generator circuitry"
	name_ru = "Плата генератора щита корпуса"
	crate_type = /obj/structure/closet/crate/secure/engisec
	crate_name = "hull shield generator circuitry crate"
	additional_costs = 250
	group = "Инженерия"
	access = access_ce

/datum/supply_pack/shield_cap
	contains = list(/obj/item/weapon/circuitboard/shield_cap)
	name = "Bubble shield capacitor circuitry"
	name_ru = "Плата конденсатора купольного щита"
	crate_type = /obj/structure/closet/crate/secure/engisec
	crate_name = "shield capacitor circuitry crate"
	additional_costs = 250
	group = "Инженерия"
	access = access_ce

/datum/supply_pack/smbig
	name = "Supermatter Core"
	name_ru = "Ядро суперматерии"
	contains = list(/obj/machinery/power/supermatter)
	crate_type = /obj/structure/closet/crate/secure/woodseccrate
	crate_name = "Supermatter crate (CAUTION)"
	group = "Инженерия"
	access = access_ce

/datum/supply_pack/teg
	contains = list(/obj/machinery/power/generator)
	name = "Mark I Thermoelectric Generator"
	name_ru = "Термоэлектрический генератор Mk I"
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Mk1 TEG crate"
	group = "Инженерия"
	access = access_engine

/datum/supply_pack/circulator
	contains = list(/obj/machinery/atmospherics/components/binary/circulator,
					/obj/machinery/atmospherics/components/binary/circulator)
	name = "Binary atmospheric circulator"
	name_ru = "Двухпортовый газовый циркулятор"
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Atmospheric circulator crate"
	group = "Инженерия"
	additional_costs = 300
	access = access_engine

/datum/supply_pack/air_dispenser
	contains = list(/obj/machinery/pipedispenser/orderable)
	name = "Pipe Dispenser"
	name_ru = "Раздатчик труб"
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Pipe Dispenser Crate"
	group = "Инженерия"
	access = access_atmospherics

/datum/supply_pack/disposals_dispenser
	contains = list(/obj/machinery/pipedispenser/disposal/orderable)
	name = "Disposals Pipe Dispenser"
	name_ru = "Раздатчик труб мусоропровода"
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Disposal Dispenser Crate"
	group = "Инженерия"
	access = access_engine

/datum/supply_pack/anti_singulo
	name = "Singularity Buster Rockets crate"
	name_ru = "Ракеты для уничтожения сингулярности"
	contains  = list(/obj/item/ammo_casing/caseless/rocket/anti_singulo,
					/obj/item/ammo_casing/caseless/rocket/anti_singulo,
					/obj/item/ammo_casing/caseless/rocket/anti_singulo,
					/obj/item/ammo_casing/caseless/rocket/anti_singulo)
	crate_type = /obj/structure/closet/crate/secure/engisec
	crate_name = "Singularity Buster Rockets Crate"
	additional_costs = 500
	group = "Инженерия"

//----------------------------------------------
//------------MEDICAL / SCIENCE-----------------
//----------------------------------------------

/datum/supply_pack/bonebreaker
	name = "BB EX-01 crate"
	name_ru = "Препарат BB EX-01"
	contains = list(/obj/item/weapon/reagent_containers/glass/bottle/bonebreaker)
	cost = 1000
	crate_name = "BB EX-01 crate"
	group = "Медицина и наука"
	hidden = TRUE

/datum/supply_pack/medical
	name = "Medical crate"
	name_ru = "Медицинские принадлежности"
	contains = list(/obj/item/weapon/storage/firstaid/regular,
					/obj/item/weapon/storage/firstaid/fire,
					/obj/item/weapon/storage/firstaid/toxin,
					/obj/item/weapon/storage/firstaid/o2,
					/obj/item/weapon/storage/firstaid/adv,
					/obj/item/weapon/reagent_containers/glass/bottle/antitoxin,
					/obj/item/weapon/reagent_containers/glass/bottle/inaprovaline,
					/obj/item/weapon/reagent_containers/glass/bottle/stoxin,
					/obj/item/weapon/storage/box/syringes,
					/obj/item/weapon/storage/box/autoinjectors,
					/obj/item/weapon/gun/energy/pyrometer/medical)
	additional_costs = 500
	crate_type = /obj/structure/closet/crate/medical
	crate_name = "Medical crate"
	group = "Медицина и наука"

/datum/supply_pack/med_injectors
	name = "Space First-Aid kits"
	name_ru = "Космические аптечки"
	contains = list(/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space)
	additional_costs = 1000
	crate_type = /obj/structure/closet/crate/medical
	crate_name = "Space First-Aid crate"
	group = "Медицина и наука"

/datum/supply_pack/civ_medkit
	name = "Civilian Medkits"
	name_ru = "Гражданские аптечки"
	contains = list(/obj/item/weapon/storage/firstaid/small_firstaid_kit/civilian,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/civilian,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/civilian,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/civilian)
	crate_type = /obj/structure/closet/crate/medical
	crate_name = "Civilian Medkits crate"
	group = "Медицина и наука"

/datum/supply_pack/adv_medkit
	name = "Advanced Medkits"
	name_ru = "Расширенные аптечки"
	contains = list(/obj/item/weapon/storage/firstaid/adv,
					/obj/item/weapon/storage/firstaid/adv,
					/obj/item/weapon/storage/firstaid/adv)
	crate_type = /obj/structure/closet/crate/medical
	crate_name = "Advanced Medkits crate"
	group = "Медицина и наука"

/datum/supply_pack/roller_beds
	name = "Roller beds crate"
	name_ru = "Медицинские каталки"
	contains = list(/obj/item/roller, /obj/item/roller,
					/obj/item/roller, /obj/item/roller)
	crate_type = /obj/structure/closet/crate
	crate_name = "Roller beds crate"
	group = "Медицина и наука"

/datum/supply_pack/virus
	name = "Virus sample crate"
	name_ru = "Образцы вирусов"
	contains = list(/obj/item/weapon/virusdish/random,
					/obj/item/weapon/virusdish/random,
					/obj/item/weapon/virusdish/random,
					/obj/item/weapon/virusdish/random)
	additional_costs = 300
	crate_type = /obj/structure/closet/crate/secure/medical
	crate_name = "Virus sample crate"
	access = access_virology
	group = "Медицина и наука"

/datum/supply_pack/coolanttank
	name = "Coolant tank crate"
	name_ru = "Бак с хладагентом"
	contains = list(/obj/structure/reagent_dispensers/coolanttank)
	additional_costs = 300
	crate_type = /obj/structure/largecrate
	crate_name = "Coolant tank crate"
	group = "Медицина и наука"

/datum/supply_pack/phoron
	name = "Phoron assembly crate"
	name_ru = "Комплект для работы с фороном"
	contains = list(/obj/item/weapon/tank/phoron,
					/obj/item/weapon/tank/phoron,
					/obj/item/weapon/tank/phoron,
					/obj/item/device/assembly/igniter,
					/obj/item/device/assembly/igniter,
					/obj/item/device/assembly/igniter,
					/obj/item/device/assembly/prox_sensor,
					/obj/item/device/assembly/prox_sensor,
					/obj/item/device/assembly/prox_sensor,
					/obj/item/device/assembly/timer,
					/obj/item/device/assembly/timer,
					/obj/item/device/assembly/timer)
	crate_type = /obj/structure/closet/crate/secure/scisecurecrate
	crate_name = "Phoron assembly crate"
	access = access_tox_storage
	additional_costs = 500
	group = "Медицина и наука"

/datum/supply_pack/surgery
	name = "Surgery crate"
	name_ru = "Хирургический набор"
	contains = list(/obj/item/clothing/mask/breath/medical,
					/obj/item/weapon/tank/anesthetic,
					/obj/item/weapon/storage/visuals/surgery/full)
	additional_costs = 300
	crate_type = /obj/structure/closet/crate/secure/medical
	crate_name = "Surgery crate"
	access = access_medical
	group = "Медицина и наука"

/datum/supply_pack/sterile
	name = "Sterile equipment crate"
	name_ru = "Стерильные принадлежности"
	contains = list(/obj/item/clothing/under/rank/medical/green,
					/obj/item/clothing/under/rank/medical/green,
					/obj/item/clothing/head/surgery/green,
					/obj/item/clothing/head/surgery/green,
					/obj/item/weapon/storage/box/masks,
					/obj/item/weapon/storage/box/gloves)
	crate_type = /obj/structure/closet/crate
	crate_name = "Sterile equipment crate"
	group = "Медицина и наука"

/datum/supply_pack/bloodpacks
	name = "Blood Pack Variety Crate"
	name_ru = "Пакеты крови разных групп"
	contains = list(/obj/item/weapon/reagent_containers/blood/empty,
					/obj/item/weapon/reagent_containers/blood/empty,
					/obj/item/weapon/reagent_containers/blood/APlus,
					/obj/item/weapon/reagent_containers/blood/AMinus,
					/obj/item/weapon/reagent_containers/blood/BPlus,
					/obj/item/weapon/reagent_containers/blood/BMinus,
					/obj/item/weapon/reagent_containers/blood/OPlus,
					/obj/item/weapon/reagent_containers/blood/OMinus)
	additional_costs = 1000
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "blood freezer"
	group = "Медицина и наука"

/datum/supply_pack/iv_drip
	name = "IV Drip Crate"
	name_ru = "Капельница"
	contains = list(/obj/machinery/iv_drip)
	crate_type = /obj/structure/closet/crate/medical
	crate_name = "iv drip crate"
	group = "Медицина и наука"

/datum/supply_pack/body_bags
	name = "Body Bags Crate"
	name_ru = "Мешки для тел"
	contains = list(/obj/item/weapon/storage/box/bodybags,
					/obj/item/weapon/storage/box/bodybags,
					/obj/item/weapon/storage/box/bodybags)
	crate_name = "body bags crate"
	group = "Медицина и наука"

/datum/supply_pack/body_bags
	name = "Stasis Bags Crate"
	name_ru = "Стазисные мешки"
	contains = list(/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag,
					/obj/item/bodybag/cryobag)
	crate_name = "stasis bags crate"
	group = "Медицина и наука"

/datum/supply_pack/suspension_gen
	name = "Suspension Field Generetor Crate"
	name_ru = "Генератор стазисного поля"
	contains = list(/obj/machinery/suspension_gen)
	crate_type = /obj/structure/closet/crate/secure/scisecurecrate
	crate_name = "Suspension Field Generetor Crate"
	access = access_research
	group = "Медицина и наука"

/datum/supply_pack/floodlight
	name = "Emergency Floodlight Crate"
	name_ru = "Аварийный прожектор"
	contains = list(/obj/machinery/floodlight,
					/obj/machinery/floodlight)
	crate_type = /obj/structure/closet/crate/scicrate
	crate_name = "Emergency Floodlight Crate"
	group = "Медицина и наука"

/datum/supply_pack/artifical_ventilation_machine
	name = "Artifical Ventilation Machine"
	name_ru = "Аппарат искусственной вентиляции лёгких"
	contains = list(/obj/machinery/life_assist/artificial_ventilation)
	crate_type = /obj/structure/largecrate
	crate_name = "AVM Crate"
	group = "Медицина и наука"

/datum/supply_pack/cardiopulmonary_bypass_machine
	name = "Cardiopulmonary Bypass Machine"
	name_ru = "Аппарат искусственного кровообращения"
	contains = list(/obj/machinery/life_assist/cardiopulmonary_bypass)
	crate_type = /obj/structure/largecrate
	crate_name = "CBM crate"
	group = "Медицина и наука"

//----------------------------------------------
//-----------------HYDROPONICS------------------
//----------------------------------------------

/datum/supply_pack/monkey
	name = "Monkey crate"
	name_ru = "Кубики с обезьянами"
	contains = list (/obj/item/weapon/storage/box/monkeycubes)
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Monkey crate"
	group = "Гидропоника"

/datum/supply_pack/farwa
	name = "Farwa crate"
	name_ru = "Кубики с фарвами"
	contains = list (/obj/item/weapon/storage/box/monkeycubes/farwacubes)
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Farwa crate"
	group = "Гидропоника"

/datum/supply_pack/skrell
	name = "Neaera crate"
	name_ru = "Кубики с ниайрами"
	contains = list (/obj/item/weapon/storage/box/monkeycubes/neaeracubes)
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Neaera crate"
	group = "Гидропоника"

/datum/supply_pack/stok
	name = "Stok crate"
	name_ru = "Кубики со стоками"
	contains = list (/obj/item/weapon/storage/box/monkeycubes/stokcubes)
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Stok crate"
	group = "Гидропоника"

/datum/supply_pack/hydroponics // -- Skie
	name = "Hydroponics Supply Crate"
	name_ru = "Принадлежности для гидропоники"
	contains = list(/obj/item/weapon/reagent_containers/spray/plantbgone,
					/obj/item/weapon/reagent_containers/spray/plantbgone,
					/obj/item/weapon/reagent_containers/glass/bottle/ammonia,
					/obj/item/weapon/reagent_containers/glass/bottle/ammonia,
					/obj/item/weapon/hatchet,
					/obj/item/weapon/minihoe,
					/obj/item/device/plant_analyzer,
					/obj/item/clothing/gloves/botanic_leather,
					/obj/item/clothing/suit/apron) // Updated with new things
	additional_costs = 300
	crate_type = /obj/structure/closet/crate/hydroponics
	crate_name = "Hydroponics crate"
	access = access_hydroponics
	group = "Гидропоника"

//farm animals - useless and annoying, but potentially a good source of food
/datum/supply_pack/cow
	name = "Cow crate"
	name_ru = "Корова"
	crate_type = /obj/structure/closet/critter/cow
	crate_name = "Cow crate"
	access = access_hydroponics
	group = "Гидропоника"

/datum/supply_pack/goat
	name = "Goat crate"
	name_ru = "Коза"
	crate_type = /obj/structure/closet/critter/goat
	crate_name = "Goat crate"
	access = access_hydroponics
	group = "Гидропоника"

/datum/supply_pack/chicken
	name = "Chicken crate"
	name_ru = "Цыплята"
	crate_type = /obj/structure/closet/critter/chick
	crate_name = "Chicken crate"
	access = access_hydroponics
	group = "Гидропоника"

/datum/supply_pack/corgi
	name = "Corgi crate"
	name_ru = "Корги"
	crate_type = /obj/structure/closet/critter/corgi
	crate_name = "Corgi crate"
	group = "Гидропоника"

/datum/supply_pack/shiba
	name = "Shiba crate"
	name_ru = "Сиба-ину"
	crate_type = /obj/structure/closet/critter/shiba
	crate_name = "Shiba crate"
	group = "Гидропоника"

/datum/supply_pack/cat
	name = "Cat crate"
	name_ru = "Кошка"
	crate_type = /obj/structure/closet/critter/cat
	crate_name = "Cat crate"
	group = "Гидропоника"

/datum/supply_pack/pug
	name = "Pug crate"
	name_ru = "Мопс"
	crate_type = /obj/structure/closet/critter/pug
	crate_name = "Pug crate"
	group = "Гидропоника"

/datum/supply_pack/pig
	name = "Pig crate"
	name_ru = "Свинья"
	crate_type = /obj/structure/closet/critter/pig
	crate_name = "Pig crate"
	group = "Гидропоника"

/datum/supply_pack/turkey
	name = "Turkey crate"
	name_ru = "Индейка"
	crate_type = /obj/structure/closet/critter/turkey
	crate_name = "Turkey crate"
	group = "Гидропоника"

/datum/supply_pack/goose
	name = "Goose crate"
	name_ru = "Гусь"
	crate_type = /obj/structure/closet/critter/goose
	crate_name = "Goose crate"
	group = "Гидропоника"

/datum/supply_pack/seal
	name = "Seal crate"
	name_ru = "Тюлень"
	crate_type = /obj/structure/closet/critter/seal
	crate_name = "Seal crate"
	group = "Гидропоника"

/datum/supply_pack/walrus
	name = "Walrus crate"
	name_ru = "Морж"
	crate_type = /obj/structure/closet/critter/walrus
	crate_name = "Walrus crate"
	group = "Гидропоника"

/datum/supply_pack/larva
	name = "Sugar larva crate"
	name_ru = "Сахарная личинка"
	crate_type = /obj/structure/closet/critter/larva
	crate_name = "Sugar larva crate"
	group = "Гидропоника"

/datum/supply_pack/seeds
	name = "Seeds crate"
	name_ru = "Семена"
	contains = list(/obj/item/seeds/chiliseed,
					/obj/item/seeds/berryseed,
					/obj/item/seeds/cornseed,
					/obj/item/seeds/eggplantseed,
					/obj/item/seeds/tomatoseed,
					/obj/item/seeds/appleseed,
					/obj/item/seeds/soyaseed,
					/obj/item/seeds/wheatseed,
					/obj/item/seeds/carrotseed,
					/obj/item/seeds/harebell,
					/obj/item/seeds/lemonseed,
					/obj/item/seeds/orangeseed,
					/obj/item/seeds/grassseed,
					/obj/item/seeds/sunflowerseed,
					/obj/item/seeds/chantermycelium,
					/obj/item/seeds/potatoseed,
					/obj/item/seeds/sugarcaneseed)
	crate_type = /obj/structure/closet/crate/hydroponics
	crate_name = "Seeds crate"
	access = access_hydroponics
	group = "Гидропоника"

/datum/supply_pack/weedcontrol
	name = "Weed control crate"
	name_ru = "Средства от сорняков"
	contains = list(/obj/item/weapon/scythe,
					/obj/item/clothing/mask/breath/gas/coloured,
					/obj/item/weapon/grenade/chem_grenade/antiweed,
					/obj/item/weapon/grenade/chem_grenade/antiweed)
	crate_type = /obj/structure/closet/crate/secure/hydrosec
	crate_name = "Weed control crate"
	access = access_hydroponics
	group = "Гидропоника"

/datum/supply_pack/exoticseeds
	name = "Exotic seeds crate"
	name_ru = "Экзотические семена"
	contains = list(/obj/item/seeds/nettleseed,
					/obj/item/seeds/replicapod,
					/obj/item/seeds/replicapod,
					/obj/item/seeds/replicapod,
					/obj/item/seeds/plumpmycelium,
					/obj/item/seeds/libertymycelium,
					/obj/item/seeds/amanitamycelium,
					/obj/item/seeds/reishimycelium,
					/obj/item/seeds/bananaseed,
					/obj/item/seeds/riceseed,
					/obj/item/seeds/eggplantseed,
					/obj/item/seeds/limeseed,
					/obj/item/seeds/grapeseed,
					/obj/item/seeds/eggyseed)
	crate_type = /obj/structure/closet/crate/hydroponics
	crate_name = "Exotic Seeds crate"
	access = access_hydroponics
	group = "Гидропоника"

/datum/supply_pack/watertank
	name = "Water tank crate"
	name_ru = "Бак с водой"
	contains = list(/obj/structure/reagent_dispensers/watertank)
	crate_type = /obj/structure/largecrate
	crate_name = "Water tank crate"
	group = "Гидропоника"

/datum/supply_pack/bee_keeper
	name = "Beekeeping crate"
	name_ru = "Набор пчеловода"
	contains = list(/obj/item/beezeez,
					/obj/item/weapon/bee_net,
					/obj/item/apiary,
					/obj/item/queen_bee)
	contraband = TRUE
	crate_type = /obj/structure/closet/crate/hydroponics
	crate_name = "Beekeeping crate"
	access = access_hydroponics
	group = "Гидропоника"

//----------------------------------------------
//--------------------MINING--------------------
//----------------------------------------------

/datum/supply_pack/mining
	name = "Mining Explosives Crate"
	name_ru = "Взрывчатка для горных работ"
	contains = list(/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,
					/obj/item/weapon/mining_charge,)
	crate_type = /obj/structure/closet/crate/secure/gear
	crate_name = "Mining Explosives Crate"
	access = access_mining
	group = "Горное дело"

/datum/supply_pack/mining_drill
	name = "Drill Crate"
	name_ru = "Буровая установка"
	contains = list(/obj/machinery/mining/drill)
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Drill Crate"
	access = access_mining
	group = "Горное дело"

/datum/supply_pack/mining_brace
	name = "Brace Crate"
	name_ru = "Опоры для буровой установки"
	contains = list(/obj/machinery/mining/brace)
	crate_type = /obj/structure/closet/crate/secure/large
	crate_name = "Brace Crate"
	access = access_mining
	group = "Горное дело"

/datum/supply_pack/mining_supply
	name = "Mining Supply Crate"
	name_ru = "Шахтёрские принадлежности"
	contains = list(/obj/item/weapon/mining_scanner/improved,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/reagent_containers/spray/cleaner,
					/obj/item/weapon/storage/box/autoinjector/stimpack,
					/obj/item/weapon/pickaxe/drill/jackhammer)
	additional_costs = 280
	crate_type = /obj/structure/closet/crate/secure/gear
	crate_name = "Mining Supply Crate"
	access = access_mining
	group = "Горное дело"

/datum/supply_pack/mining_starterkit
	name = "Shaft Miner Gear"
	name_ru = "Снаряжение шахтёра"
	contains = list(/obj/item/clothing/head/helmet/space/globose/mining,
					/obj/item/clothing/suit/space/globose/mining,
					/obj/item/device/radio/headset/headset_cargo,
					/obj/item/clothing/glasses/hud/mining,
					/obj/item/device/geoscanner,
					/obj/item/clothing/gloves/black,
					/obj/item/weapon/storage/bag/ore,
					/obj/item/device/flashlight/lantern,
					/obj/item/clothing/under/rank/miner)
	crate_type = /obj/structure/closet/crate/secure/gear
	crate_name = "Shaft Miner Gear Crate"
	access = access_mining
	group = "Горное дело"

//----------------------------------------------
//--------------------SUPPLY--------------------
//----------------------------------------------

/datum/supply_pack/food
	name = "Kitchen supply crate"
	name_ru = "Продукты для кухни"
	contains = list(/obj/item/weapon/reagent_containers/food/condiment/flour,
					/obj/item/weapon/reagent_containers/food/condiment/flour,
					/obj/item/weapon/reagent_containers/food/condiment/flour,
					/obj/item/weapon/reagent_containers/food/condiment/flour,
					/obj/item/weapon/reagent_containers/food/drinks/milk,
					/obj/item/weapon/reagent_containers/food/drinks/milk,
					/obj/item/weapon/storage/fancy/egg_box,
					/obj/item/weapon/reagent_containers/food/snacks/tofu,
					/obj/item/weapon/reagent_containers/food/snacks/tofu,
					/obj/item/weapon/reagent_containers/food/snacks/meat,
					/obj/item/weapon/reagent_containers/food/snacks/meat,
					/obj/item/weapon/reagent_containers/food/snacks/grown/banana,
					/obj/item/weapon/reagent_containers/food/snacks/grown/banana)
	additional_costs = 150
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Food crate"
	group = "Снабжение"

/datum/supply_pack/condiments
	name = "Condiment supply crate"
	name_ru = "Приправы"
	contains = list(/obj/item/weapon/reagent_containers/food/condiment/sugar,
					/obj/item/weapon/reagent_containers/food/condiment/rice,
					/obj/item/weapon/reagent_containers/food/condiment/soysauce,
					/obj/item/weapon/reagent_containers/food/condiment/hotsauce,
					/obj/item/weapon/reagent_containers/food/condiment/ketchup,
					/obj/item/weapon/reagent_containers/food/condiment/coldsauce,
					/obj/item/weapon/reagent_containers/food/condiment/cornoil,
					/obj/item/weapon/reagent_containers/food/condiment/enzyme,
					/obj/item/weapon/reagent_containers/food/condiment/saltshaker,
					/obj/item/weapon/reagent_containers/food/condiment/peppermill)
	crate_name = "Condiments crate"
	group = "Снабжение"

/datum/supply_pack/toner
	name = "Toner cartridges"
	name_ru = "Картриджи с тонером"
	contains = list(/obj/item/device/toner,
					/obj/item/device/toner,
					/obj/item/device/toner,
					/obj/item/device/toner,
					/obj/item/device/toner,
					/obj/item/device/toner)
	crate_name = "Toner cartridges"
	group = "Снабжение"

/datum/supply_pack/papers
	name = "Paper packs"
	name_ru = "Пачки бумаги"
	contains = list(/obj/item/weapon/paper_refill,
					/obj/item/weapon/paper_refill,
					/obj/item/weapon/paper_refill,
					/obj/item/weapon/paper_refill,
					/obj/item/weapon/paper_refill,
					/obj/item/weapon/paper_refill)
	crate_name = "Paper packs"
	group = "Снабжение"

/datum/supply_pack/vest
	name = "Vest Crate"
	name_ru = "Жилеты"
	contains = list(/obj/item/clothing/accessory/storage/brown_vest,
					/obj/item/clothing/accessory/storage/brown_vest,
					/obj/item/clothing/accessory/storage/black_vest)
	crate_name = "Vest Crate"
	group = "Снабжение"

/datum/supply_pack/misc/posters
	name = "Corporate Posters Crate"
	name_ru = "Корпоративные плакаты"
	contains = list(/obj/item/weapon/poster/legit,
					/obj/item/weapon/poster/legit,
					/obj/item/weapon/poster/legit,
					/obj/item/weapon/poster/legit,
					/obj/item/weapon/poster/legit)
	crate_name = "Corporate Posters Crate"
	group = "Снабжение"

/datum/supply_pack/janitor
	name = "Janitorial supplies"
	name_ru = "Инвентарь уборщика"
	contains = list(/obj/item/weapon/reagent_containers/glass/bucket,
					/obj/item/weapon/reagent_containers/glass/bucket,
					/obj/item/weapon/reagent_containers/glass/bucket,
					/obj/item/weapon/mop/advanced,
					/obj/item/weapon/holosign_creator,
					/obj/item/weapon/caution,
					/obj/item/weapon/caution,
					/obj/item/weapon/caution,
					/obj/item/weapon/reagent_containers/watertank_backpack/janitor,
					/obj/item/weapon/storage/bag/trash,
					/obj/item/weapon/reagent_containers/spray/cleaner,
					/obj/item/weapon/reagent_containers/glass/rag,
					/obj/item/weapon/grenade/chem_grenade/cleaner,
					/obj/item/weapon/grenade/chem_grenade/cleaner,
					/obj/item/weapon/grenade/chem_grenade/cleaner,
					/obj/structure/mopbucket)
	additional_costs = 100
	crate_name = "Janitorial supplies"
	group = "Снабжение"

/datum/supply_pack/boxes
	name = "Empty boxes"
	name_ru = "Пустые коробки"
	contains = list(/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box,
	/obj/item/weapon/storage/box)
	crate_name = "Empty box crate"
	group = "Снабжение"

/datum/supply_pack/barber
	name = "Barber supplies"
	name_ru = "Принадлежности парикмахера"
	contains = list(/obj/item/weapon/storage/box/hairdyes,
	/obj/item/weapon/reagent_containers/spray/hair_color_spray,
	/obj/item/weapon/reagent_containers/glass/bottle/hair_growth_accelerator,
	/obj/item/weapon/scissors,
	/obj/item/weapon/razor)
	crate_name = "Barber supplies"
	group = "Снабжение"

/datum/supply_pack/clown
	name = "Clown supply crate"
	name_ru = "Реквизит клоуна"
	contains = list(/obj/item/weapon/bikehorn,
					/obj/item/weapon/bikehorn,
					/obj/item/weapon/bikehorn,
					/obj/item/weapon/bikehorn,
					/obj/item/weapon/reagent_containers/food/snacks/pie,
					/obj/item/weapon/reagent_containers/food/snacks/pie,
					/obj/item/toy/crayon/rainbow)
	crate_name = "HONK supplies"
	group = "Снабжение"
//----------------------------------------------
//--------------MISCELLANEOUS-------------------
//----------------------------------------------

/datum/supply_pack/wizard
	name = "Wizard costume"
	name_ru = "Костюм волшебника"
	contains = list(/obj/item/weapon/staff,
					/obj/item/clothing/suit/wizrobe/fake,
					/obj/item/clothing/shoes/sandal,
					/obj/item/clothing/head/wizard/fake)
	crate_name = "Wizard costume crate"
	group = "Разное"

/datum/supply_pack/conveyor
	name = "Conveyor Assembly Crate"
	name_ru = "Комплект для сборки конвейера"
	contains = list(/obj/item/conveyor_construct,
					/obj/item/conveyor_construct,
					/obj/item/conveyor_construct,
					/obj/item/conveyor_construct,
					/obj/item/conveyor_construct,
					/obj/item/conveyor_construct,
					/obj/item/conveyor_switch_construct,
					/obj/item/weapon/paper/conveyor)
	crate_name = "conveyor assembly crate"
	group = "Разное"

/datum/supply_pack/formal_wear
	contains = list(/obj/item/clothing/head/bowler,
					/obj/item/clothing/head/that,
					/obj/item/clothing/suit/storage/lawyer/bluejacket,
					/obj/item/clothing/suit/storage/lawyer/purpjacket,
					/obj/item/clothing/under/suit_jacket,
					/obj/item/clothing/under/suit_jacket/female,
					/obj/item/clothing/under/suit_jacket/really_black,
					/obj/item/clothing/under/suit_jacket/red,
					/obj/item/clothing/under/lawyer/bluesuit,
					/obj/item/clothing/under/lawyer/purpsuit,
					/obj/item/clothing/shoes/black,
					/obj/item/clothing/shoes/black,
					/obj/item/clothing/shoes/leather,
					/obj/item/clothing/accessory/tie/waistcoat,
					/obj/item/clothing/under/suit_jacket/charcoal,
					/obj/item/clothing/under/suit_jacket/navy,
					/obj/item/clothing/under/suit_jacket/burgundy,
					/obj/item/clothing/under/suit_jacket/checkered,
					/obj/item/clothing/under/suit_jacket/tan)
	name = "Formalwear closet"
	name_ru = "Шкаф с парадной одеждой"
	crate_type = /obj/structure/closet
	crate_name = "Formalwear for the best occasions."
	group = "Разное"

/datum/supply_pack/laser_tag
	name = "Laser Tag Crate"
	name_ru = "Набор для лазертага"
	contains = list(/obj/item/weapon/gun/energy/laser/selfcharging/lasertag/redtag,
					/obj/item/weapon/gun/energy/laser/selfcharging/lasertag/redtag,
					/obj/item/weapon/gun/energy/laser/selfcharging/lasertag/redtag,
					/obj/item/clothing/suit/lasertag/redtag,
					/obj/item/clothing/suit/lasertag/redtag,
					/obj/item/clothing/suit/lasertag/redtag,
					/obj/item/weapon/gun/energy/laser/selfcharging/lasertag/bluetag,
					/obj/item/weapon/gun/energy/laser/selfcharging/lasertag/bluetag,
					/obj/item/weapon/gun/energy/laser/selfcharging/lasertag/bluetag,
					/obj/item/clothing/suit/lasertag/bluetag,
					/obj/item/clothing/suit/lasertag/bluetag,
					/obj/item/clothing/suit/lasertag/bluetag)
	group = "Разное"

/datum/supply_pack/casino
	name = "Casino Starter Pack"
	name_ru = "Набор для открытия казино"
	contains = list(/obj/item/device/cardpay/casino,
					/obj/item/toy/cards,
					/obj/item/toy/cards,
					/obj/item/weapon/storage/pill_bottle/dice,
					/obj/item/weapon/storage/pill_bottle/dice,
					/obj/item/weapon/cane)
	group = "Разное"

/datum/supply_pack/stallcart
	name = "Stall Cart"
	name_ru = "Магнитная тележка"
	contains = list(/obj/structure/table/reinforced/stall/movable)
	additional_costs = 350
	crate_type = /obj/structure/largecrate
	group = "Разное"

//----------------------------------------------
//-----------------RANDOMISED-------------------
//----------------------------------------------

/datum/supply_pack/randomised
	name = "Collectable Hats Crate!"
	name_ru = "Коллекционные головные уборы"
	var/num_contained = 4 //number of items picked to be contained in a randomised crate
	contains = list(/obj/item/clothing/head/collectable/chef,
					/obj/item/clothing/head/collectable/paper,
					/obj/item/clothing/head/collectable/tophat,
					/obj/item/clothing/head/collectable/captain,
					/obj/item/clothing/head/collectable/beret,
					/obj/item/clothing/head/collectable/welding,
					/obj/item/clothing/head/collectable/flatcap,
					/obj/item/clothing/head/collectable/pirate,
					/obj/item/clothing/head/collectable/kitty,
					/obj/item/clothing/head/collectable/rabbitears,
					/obj/item/clothing/head/collectable/wizard,
					/obj/item/clothing/head/collectable/hardhat,
					/obj/item/clothing/head/collectable/HoS,
					/obj/item/clothing/head/collectable/thunderdome,
					/obj/item/clothing/head/collectable/swat,
					/obj/item/clothing/head/collectable/slime,
					/obj/item/clothing/head/collectable/police,
					/obj/item/clothing/head/collectable/slime,
					/obj/item/clothing/head/collectable/xenom,
					/obj/item/clothing/head/collectable/petehat)
	additional_costs = 500
	crate_name = "Collectable hats crate! Brought to you by Bass.inc!"
	group = "Разное"

/datum/supply_pack/randomised/fill(obj/structure/closet/crate/C)
	var/list/L = contains.Copy()
	var/item
	if(num_contained <= L.len)
		for(var/i in 1 to num_contained)
			item = pick_n_take(L)
			new item(C)
	else
		for(var/i in 1 to num_contained)
			item = pick(L)
			new item(C)

/datum/supply_pack/randomised/contraband
	num_contained = 5
	contains = list(/obj/item/seeds/bloodtomatoseed,
					/obj/item/weapon/storage/pill_bottle/zoom,
					/obj/item/weapon/storage/pill_bottle/happy,
					/obj/item/weapon/poster/contraband,
					/obj/item/weapon/reagent_containers/food/drinks/bottle/pwine)
	name = "Contraband crate"
	name_ru = "Контрабанда"
	// Selling back contraband is quite hard. An illiquid asset.
	overprice = 1.5
	additional_costs = 500
	crate_type = /obj/structure/closet/crate
	crate_name = "Unlabeled crate"
	contraband = TRUE
	group = "Обеспечение станции"

/datum/supply_pack/randomised/toys
	num_contained = 5
	contains = list(/obj/item/toy/spinningtoy,
	                /obj/item/toy/sword,
					/obj/item/toy/dualsword,
	                /obj/item/toy/owl,
	                /obj/item/toy/griffin,
	                /obj/item/toy/nuke,
	                /obj/item/toy/minimeteor,
	                /obj/item/toy/carpplushie,
	                /obj/item/toy/crossbow,
	                /obj/item/toy/katana)
	name = "Toy Crate"
	name_ru = "Игрушки"
	additional_costs = 200
	crate_name ="Toy crate"
	group = "Разное"

/datum/supply_pack/randomised/pizza
	num_contained = 5
	contains = list(/obj/item/pizzabox/margherita,
					/obj/item/pizzabox/mushroom,
					/obj/item/pizzabox/meat,
					/obj/item/pizzabox/vegetable)
	additional_costs = 250
	name = "Surprise pack of five pizzas"
	name_ru = "Пять случайных пицц"
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Pizza crate"
	group = "Обслуживание"

/datum/supply_pack/randomised/costume
	num_contained = 2
	contains = list(/obj/item/clothing/suit/pirate,
					/obj/item/clothing/suit/judgerobe,
					/obj/item/clothing/accessory/tie/waistcoat,
					/obj/item/clothing/suit/hastur,
					/obj/item/clothing/suit/holidaypriest,
					/obj/item/clothing/suit/hooded/skhima,
					/obj/item/clothing/suit/hooded/nun,
					/obj/item/clothing/suit/imperium_monk,
					/obj/item/clothing/suit/ianshirt,
					/obj/item/clothing/under/gimmick/rank/captain/suit,
					/obj/item/clothing/under/gimmick/rank/head_of_personnel/suit,
					/obj/item/clothing/under/lawyer/purpsuit,
					/obj/item/clothing/under/rank/mailman,
					/obj/item/clothing/under/dress/dress_saloon,
					/obj/item/clothing/suit/suspenders,
					/obj/item/clothing/suit/storage/labcoat/mad,
					/obj/item/clothing/suit/bio_suit/plaguedoctorsuit,
					/obj/item/clothing/under/schoolgirl,
					/obj/item/clothing/under/owl,
					/obj/item/clothing/under/waiter,
					/obj/item/clothing/under/gladiator,
					/obj/item/clothing/under/soviet,
					/obj/item/clothing/under/scratch,
					/obj/item/clothing/under/wedding/bride_white,
					/obj/item/clothing/suit/chef,
					/obj/item/clothing/suit/apron/overalls,
					/obj/item/clothing/under/redcoat,
					/obj/item/clothing/under/kilt)
	name = "Costumes crate"
	name_ru = "Маскарадные костюмы"
	crate_type = /obj/structure/closet/crate/secure
	crate_name = "Actor Costumes"
	access = access_theatre
	group = "Разное"


/datum/supply_pack/willpower
	name = "Volitional Neuroinhibitor Implanter"
	name_ru = "Имплантер с волевым нейроингибитором"
	contains = list(/obj/item/weapon/implanter/willpower)
	additional_costs = 10000
	group = "Разное"
	crate_type = /obj/structure/closet/crate/freezer
	crate_name = "Volitional Neuroinhibitor Implanter"

//----------------------------------------------
//-----------------XENO THREAT-------------------
//----------------------------------------------
/datum/supply_pack/xeno_laser
	name = "Xeno liquidator"
	name_ru = "Комплект «Ликвидатор ксеноморфов»"
	contains = list(/obj/item/clothing/suit/space/globose/recycler,
					/obj/item/clothing/head/helmet/space/globose/recycler,
					/obj/item/weapon/gun/energy/laser/big,
					/obj/item/weapon/shield/buckler,
					/obj/item/clothing/mask/breath,
					/obj/item/weapon/tank/oxygen,
					/obj/item/weapon/grenade/chem_grenade/antiweed,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space)
	additional_costs = 1800
	crate_name = "Xeno liquidator crate"
	group = "xeno"	//there is no such category, so these crates will not be visible in the console
	hidden = TRUE

/datum/supply_pack/xeno_incendiary
	name = "Xeno arsonist"
	name_ru = "Комплект «Поджигатель ксеноморфов»"
	contains = list(/obj/item/clothing/head/helmet/space/rig/security,
					/obj/item/clothing/suit/space/rig/security,
					/obj/item/weapon/gun/projectile/shotgun/combat,
					/obj/item/ammo_box/eight_shells/incendiary,
					/obj/item/weapon/shield/riot,
					/obj/item/clothing/ears/earmuffs,
					/obj/item/clothing/mask/breath,
					/obj/item/weapon/tank/oxygen,
					/obj/item/weapon/grenade/chem_grenade/antiweed,
					/obj/item/weapon/grenade/chem_grenade/antiweed,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/combat)
	additional_costs = 1800
	crate_name = "Xeno arsonist crate"
	group = "xeno"
	hidden = TRUE

//----------------------------------------------
//-----------------BLOB THREAT-------------------
//----------------------------------------------
/datum/supply_pack/blob_equipment
	name = "Anti-blob equipment: Personal set"
	name_ru = "Личный набор для борьбы с блобом"
	contains = list(/obj/item/clothing/suit/space/rig/atmos,
					/obj/item/clothing/head/helmet/space/rig/atmos,
					/obj/item/clothing/shoes/magboots,
					/obj/item/clothing/mask/breath,
					/obj/item/weapon/tank/oxygen,
					/obj/item/weapon/gun/energy/laser/big,
					/obj/item/weapon/gun/projectile/automatic/pistol/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/weapon/gun/energy/gun/nuclear,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space)
	additional_costs = 9300
	crate_name = "Anti-blob equipment: Personal set"
	group = "blob"	//there is no such category, so these crates will not be visible in the console
	hidden = TRUE

/datum/supply_pack/blob_equipment/group
	name = "Anti-blob equipment: Group supply"
	name_ru = "Групповой набор для борьбы с блобом"
	contains = list(/obj/item/weapon/gun/energy/laser/big,
					/obj/item/weapon/gun/energy/laser/big,
					/obj/item/weapon/gun/energy/laser/big,
					/obj/machinery/recharger,
					/obj/machinery/recharger,
					/obj/machinery/recharger,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/storage/firstaid/small_firstaid_kit/space,
					/obj/item/weapon/gun/projectile/automatic/pistol/glock,
					/obj/item/weapon/gun/projectile/automatic/pistol/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/ammo_box/magazine/glock,
					/obj/item/weapon/storage/box/flashbangs,
					/obj/item/weapon/gun/energy/laser/cutter,
					/obj/machinery/power/emitter,
					/obj/machinery/power/emitter)
	crate_type = /obj/structure/closet/crate/secure/large
	access = access_mint
	additional_costs = 9300
	crate_name = "Anti-blob equipment: Group supply"

//----------------------------------------------
//-------------SMARTLIGHT PROGRAMMS-------------
//----------------------------------------------

/datum/supply_pack/smartlight_standart
	name = "Smartlight programms set: Standart"
	name_ru = "Программы освещения «Стандарт»"
	contains = list(
		/obj/item/weapon/disk/smartlight_programm/soft,
		/obj/item/weapon/disk/smartlight_programm/hard,
		/obj/item/weapon/disk/smartlight_programm/k4000,
		/obj/item/weapon/disk/smartlight_programm/k4500,
		/obj/item/weapon/disk/smartlight_programm/k5000,
		/obj/item/weapon/disk/smartlight_programm/k5500,
	)
	additional_costs = 1000
	group = "Обеспечение станции"

/datum/supply_pack/smartlight_neon
	name = "Smartlight programms set: Neon"
	name_ru = "Программы освещения «Неон»"
	contains = list(
		/obj/item/weapon/disk/smartlight_programm/neon,
		/obj/item/weapon/disk/smartlight_programm/neon_dark,
	)
	additional_costs = 2000
	group = "Обеспечение станции"

/datum/supply_pack/smartlight_blue
	name = "Smartlight programms set: Blue"
	name_ru = "Программы освещения «Синий»"
	contains = list(
		/obj/item/weapon/disk/smartlight_programm/blue_night,
		/obj/item/weapon/disk/smartlight_programm/soft_blue,
	)
	additional_costs = 2000
	group = "Обеспечение станции"

/datum/supply_pack/smartlight_shadows
	name = "Smartlight programms set: Shadows"
	name_ru = "Программы освещения «Тени»"
	contains = list(
		/obj/item/weapon/disk/smartlight_programm/shadows_soft,
		/obj/item/weapon/disk/smartlight_programm/shadows_hard,
	)
	additional_costs = 2000
	group = "Обеспечение станции"
