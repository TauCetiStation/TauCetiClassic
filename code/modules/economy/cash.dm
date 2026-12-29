/obj/item/weapon/spacecash
	name = "0 credit chip"
	cases = list("кредитный чип на 0 кредитов", "кредитного чипа на 0 кредитов", "кредитному чипу на 0 кредитов", "кредитный чип на 0 кредитов", "кредитным чипом на 0 кредитов", "кредитном чипе на 0 кредитов")
	desc = "Номинал — 0 кредитов."
	gender = MALE
	icon = 'icons/obj/economy.dmi'
	icon_state = "spacecash"
	opacity = 0
	density = FALSE
	anchored = FALSE
	force = 1.0
	throwforce = 1.0
	throw_speed = 1
	throw_range = 2
	w_class = SIZE_TINY
	var/access = list()
	access = access_crate_cash
	var/worth = 0
	var/is_burning = FALSE
	var/can_burn = TRUE
	var/burning_timer

/obj/item/weapon/spacecash/atom_init()
	. = ..()
	price = worth

/obj/item/weapon/spacecash/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/weapon/lighter))
		var/obj/item/weapon/lighter/P = I
		if(P.lit && can_burn && !is_burning)
			is_burning = TRUE
			var/span = worth >= 50 ? "warning" : "notice"
			user.visible_message("<span class='[span]'>[user] подносит зажигалку к [CASE(src, DATIVE_CASE)]. Похоже, сейчас чип загорится.</span>", \
								"<span class='notice'>Вы подносите зажигалку к [CASE(src, DATIVE_CASE)]. Чип медленно загорается.</span>")
			START_PROCESSING(SSobj, src)
			burning_timer = QDEL_IN(src, 10 SECONDS)
			var/image/fire = image(icon, icon_state = "on_fire_cash")
			add_overlay(fire)
			return
	return ..()

/obj/item/weapon/spacecash/get_current_temperature()
	if(is_burning)
		return 1000
	return ..()

/obj/item/weapon/spacecash/process()
	var/turf/location = get_turf(src)
	if(location)
		location.hotspot_expose(700, 5, src)

/obj/item/weapon/spacecash/extinguish()
	cut_overlays()
	is_burning = FALSE
	STOP_PROCESSING(SSobj, src)
	deltimer(burning_timer)
	burning_timer = null

/obj/item/weapon/spacecash/Destroy()
	if(is_burning)
		new /obj/effect/decal/cleanable/ash(get_turf(src))
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/weapon/spacecash/try_wrap_up(wrap_type, wrap_icon_state = "deliveryenvelope")
	. = ..()

/obj/item/weapon/spacecash/c1
	name = "1 credit chip"
	cases = list("кредитный чип на 1 кредит", "кредитного чипа на 1 кредит", "кредитному чипу на 1 кредит", "кредитный чип на 1 кредит", "кредитным чипом на 1 кредит", "кредитном чипе на 1 кредит")
	icon_state = "spacecash"
	desc = "Номинал — 1 кредит."
	worth = 1

/obj/item/weapon/spacecash/c10
	name = "10 credit chip"
	cases = list("кредитный чип на 10 кредитов", "кредитного чипа на 10 кредитов", "кредитному чипу на 10 кредитов", "кредитный чип на 10 кредитов", "кредитным чипом на 10 кредитов", "кредитном чипе на 10 кредитов")
	icon_state = "spacecash10"
	desc = "Номинал — 10 кредитов."
	worth = 10

/obj/item/weapon/spacecash/c20
	name = "20 credit chip"
	cases = list("кредитный чип на 20 кредитов", "кредитного чипа на 20 кредитов", "кредитному чипу на 20 кредитов", "кредитный чип на 20 кредитов", "кредитным чипом на 20 кредитов", "кредитном чипе на 20 кредитов")
	icon_state = "spacecash20"
	desc = "Номинал — 20 кредитов."
	worth = 20

/obj/item/weapon/spacecash/c50
	name = "50 credit chip"
	cases = list("кредитный чип на 50 кредитов", "кредитного чипа на 50 кредитов", "кредитному чипу на 50 кредитов", "кредитный чип на 50 кредитов", "кредитным чипом на 50 кредитов", "кредитном чипе на 50 кредитов")
	icon_state = "spacecash50"
	desc = "Номинал — 50 кредитов."
	worth = 50

/obj/item/weapon/spacecash/c100
	name = "100 credit chip"
	cases = list("кредитный чип на 100 кредитов", "кредитного чипа на 100 кредитов", "кредитному чипу на 100 кредитов", "кредитный чип на 100 кредитов", "кредитным чипом на 100 кредитов", "кредитном чипе на 100 кредитов")
	icon_state = "spacecash100"
	desc = "Номинал — 100 кредитов."
	worth = 100

/obj/item/weapon/spacecash/c200
	name = "200 credit chip"
	cases = list("кредитный чип на 200 кредитов", "кредитного чипа на 200 кредитов", "кредитному чипу на 200 кредитов", "кредитный чип на 200 кредитов", "кредитным чипом на 200 кредитов", "кредитном чипе на 200 кредитов")
	icon_state = "spacecash200"
	desc = "Номинал — 200 кредитов."
	worth = 200

/obj/item/weapon/spacecash/c500
	name = "500 credit chip"
	cases = list("кредитный чип на 500 кредитов", "кредитного чипа на 500 кредитов", "кредитному чипу на 500 кредитов", "кредитный чип на 500 кредитов", "кредитным чипом на 500 кредитов", "кредитном чипе на 500 кредитов")
	icon_state = "spacecash500"
	desc = "Номинал — 500 кредитов."
	worth = 500

/obj/item/weapon/spacecash/c1000
	name = "1000 credit chip"
	cases = list("кредитный чип на 1000 кредитов", "кредитного чипа на 1000 кредитов", "кредитному чипу на 1000 кредитов", "кредитный чип на 1000 кредитов", "кредитным чипом на 1000 кредитов", "кредитном чипе на 1000 кредитов")
	icon_state = "spacecash1000"
	desc = "Номинал — 1000 кредитов."
	worth = 1000

/proc/spawn_money(sum, spawnloc)
	var/cash_type
	for(var/i in list(1000,500,200,100,50,20,10,1))
		cash_type = text2path("/obj/item/weapon/spacecash/c[i]")
		while(sum >= i)
			sum -= i
			new cash_type(spawnloc)
	return

/obj/item/weapon/ewallet
	name = "charge card"
	cases = list("платёжная карта", "платёжной карты", "платёжной карте", "платёжную карту", "платёжной картой", "платёжной карте")
	gender = FEMALE
	icon_state = "efundcard"
	desc = "Карта для хранения кредитов и акций на отдельном счёте."

	icon = 'icons/obj/economy.dmi'
	icon_state = "efundcard"
	opacity = 0
	density = FALSE
	anchored = FALSE
	force = 1.0
	throwforce = 1.0
	throw_speed = 1
	throw_range = 2
	w_class = SIZE_TINY

	//So the ATM can set it so the EFTPOS can put a valid name on transactions.
	var/issuer_name = ""
	var/issuer_account_number

	var/account_number

/obj/item/weapon/ewallet/atom_init()
	. = ..()
	var/card_number = rand(0, 999)
	name = "charge card ([card_number])"
	cases = cases.Copy()
	for(var/i in 1 to length(cases))
		cases[i] += " ([card_number])"
	var/datum/money_account/M = create_account(name, 0, null, 0)
	account_number = M.account_number

/obj/item/weapon/ewallet/Destroy()
	qdel(get_account(account_number))
	return ..()

/obj/item/weapon/ewallet/examine(mob/user)
	..()
	if(!(src in view(1, user)))
		return

	var/datum/money_account/MA = get_account(account_number)
	to_chat(user, "<span class='notice'>Счёт карты — [account_number]. ПИН-код — [MA.remote_access_pin].</span>")
	to_chat(user, "<span class='notice'>Карту выдал [issuer_name] (счёт №[issuer_account_number]).</span>")

	if(MA.money > 0.0)
		to_chat(user, "<span class='notice'>Остаток на карте — [MA.money] [pluralize_russian(MA.money, "кредит", "кредита", "кредитов")].</span>")
	if(MA.stocks)
		to_chat(user, "<span class='notice'>Акции на карте: [get_stocks_string(MA.stocks)].</span>")

	to_chat(user, "<span class='notice'>Чтобы перевести все средства и акции на свой счёт, вставьте карту в банкомат.</span>")

/obj/item/weapon/ewallet/proc/get_money()
	var/datum/money_account/MA = get_account(account_number)
	return MA.money

/obj/item/weapon/ewallet/proc/get_stocks()
	var/datum/money_account/MA = get_account(account_number)
	return MA.stocks

/obj/item/weapon/ewallet/proc/remove_money(amount, source_name, purpose)
	charge_to_account(account_number, source_name, purpose, "E-Transaction", -amount)

/obj/item/weapon/ewallet/try_wrap_up(wrap_type, wrap_icon_state = "deliveryenvelope")
	. = ..()

/// The stock transfer form still expects the exact department code.
/proc/stock_label_ru(department)
	switch(department)
		if("Cargo")
			return "Снабжение (Cargo)"
		if("Medical")
			return "Медицина (Medical)"
	return department

/proc/get_stocks_string(list/stocks)
	. = ""
	var/first = TRUE
	for(var/department in stocks)
		if(first)
			first = FALSE
		else
			. += ", "
		. += "[stock_label_ru(department)]: [stocks[department]]/[SSeconomy.total_department_stocks[department]]"
