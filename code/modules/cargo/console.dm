var/global/list/cargo_consoles = list()

ADD_TO_GLOBAL_LIST(/obj/machinery/computer/cargo, cargo_consoles)
/obj/machinery/computer/cargo
	name = "Supply console"
	cases = list("консоль шаттла снабжения", "консоли шаттла снабжения", "консоли шаттла снабжения", "консоль шаттла снабжения", "консолью шаттла снабжения", "консоли шаттла снабжения")
	gender = FEMALE
	desc = "Позволяет заказывать грузы, одобрять заявки и управлять грузовым шаттлом."
	icon = 'icons/obj/computer.dmi'
	icon_state = "supply"
	state_broken_preset = "techb"
	state_nopower_preset = "tech0"
	light_color = "#b88b2e"
	req_access = list(access_cargoshop)
	circuit = /obj/item/weapon/circuitboard/computer/cargo
	var/requestonly = FALSE
	var/contraband = FALSE
	var/hacked = FALSE
	var/temp = ""
	var/last_viewed_group = "categories"
	var/reqtime = 0 //Cooldown for requisitions - Quarxink
	var/safety_warning = "В целях безопасности грузовому шаттлу запрещено перевозить живые организмы, ядерное оружие, диски ядерной аутентификации и радиомаяки."

/obj/machinery/computer/cargo/qm
	name = "QM Supply console"
	cases = list("консоль снабжения завхоза", "консоли снабжения завхоза", "консоли снабжения завхоза", "консоль снабжения завхоза", "консолью снабжения завхоза", "консоли снабжения завхоза")
	desc = "Позволяет заказывать грузы, одобрять заявки и управлять грузовым шаттлом. Доступ открыт для всех."
	req_access = list()
	circuit = /obj/item/weapon/circuitboard/computer/cargo/qm

/obj/machinery/computer/cargo/request
	name = "Supply request console"
	cases = list("консоль заявок на снабжение", "консоли заявок на снабжение", "консоли заявок на снабжение", "консоль заявок на снабжение", "консолью заявок на снабжение", "консоли заявок на снабжение")
	desc = "Здесь можно подать заявку в отдел снабжения."
	icon = 'icons/obj/computer.dmi'
	icon_state = "request"
	light_color = "#b88b2e"
	req_access = list()
	circuit = /obj/item/weapon/circuitboard/computer/cargo/request
	requestonly = TRUE

/obj/machinery/computer/cargo/atom_init()
	. = ..()
	var/obj/item/weapon/circuitboard/computer/cargo/board = circuit
	contraband = board.contraband_enabled
	hacked = board.hacked

/obj/machinery/computer/cargo/ui_interact(mob/user)
	var/dat
	if(!requestonly)
		post_signal("supply")
	if(temp)
		dat = temp
	else
		dat += "<HR><B>Грузовой шаттл:</B> [SSshuttle.moving ? "летит к станции ([SSshuttle.eta] мин.)" : SSshuttle.at_station ? "на станции" : "в доке снабжения"]<BR>"
		if(!requestonly)
			if(SSshuttle.mail_orders.len)
				dat += "В доке снабжения есть новая почта для экипажа!<BR>"
			dat += "<HR>Баланс отдела снабжения: [global.cargo_account.money]$<BR>"
			dat += "Номер счёта: [global.cargo_account.account_number]<BR>\n<BR>"
			dat += "Налог на экспорт: [SSeconomy.tax_cargo_export]%<BR>"
			dat += "<HR><b>[CARGOSHOPNAME]</b><BR>"
			dat += "Стоимость доставки: <A href='byond://?src=\ref[src];online_shop_delivery_cost=1'>[global.online_shop_delivery_cost*100]</A>%<BR>"
			dat += "Скидка: <A href='byond://?src=\ref[src];online_shop_discount=1'>[global.online_shop_discount * 100]</A>%<BR>"
			dat += "Реклама: <A href='byond://?src=\ref[src];online_shop_ads=1'>[global.online_shop_ads ? "Да" : "Нет"]</A><BR>"
			dat += "Выплата за рекомендацию: <A href='byond://?src=\ref[src];online_shop_referrer=1'>[global.online_shop_referrer_revenue * 100]</A>% от стоимости доставки<BR>\n<BR>"
			dat += "Прибыль магазина: [global.online_shop_profits]$<BR>\n<BR>"
		else
			dat += "<HR>Доставка из магазина «[CARGOSHOPNAME]»: [global.online_shop_delivery_cost*100]%<BR>\n<BR>"
		if(requestonly)
			dat += "\n<A href='byond://?src=\ref[src];order=categories'>Подать заявку</A><BR><BR>"
		else
			if(SSshuttle.moving || SSshuttle.at_station)
				dat += "Заказать груз можно, когда шаттл в доке снабжения.<BR><BR>"
			else
				dat += "<A href='byond://?src=\ref[src];order=categories'>Заказать груз</A><BR><BR>"
			if(SSshuttle.moving)
				dat += "Шаттл уже вызван.<BR><BR>"
			else
				dat += "<A href='byond://?src=\ref[src];send=1'>[SSshuttle.at_station ? "Отправить шаттл в док" : "Вызвать шаттл на станцию"]</A><BR><BR>"
		dat += {"<A href='byond://?src=\ref[src];viewrequests=1'>Список заявок</A><BR><BR>
		<A href='byond://?src=\ref[src];vieworders=1'>Одобренные заказы</A><BR><BR>"}
		if(!requestonly)
			dat += "<A href='byond://?src=\ref[src];viewcentcom=1'>Сообщение Центкома</A><BR><BR>"

	var/datum/browser/popup = new(user, "computer", C_CASE(src, NOMINATIVE_CASE), 500, 600)
	popup.add_stylesheet(get_asset_datum(/datum/asset/spritesheet/cargo))
	popup.set_content(dat)
	popup.open()

/obj/machinery/computer/cargo/Topic(href, href_list)
	. = ..()
	if(!.)
		return

	if(href_list["send"])
		if(!SSshuttle.can_move())
			temp = "[safety_warning]<BR><BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
			playsound(src, 'sound/machines/cargo_shuttle_error.ogg', VOL_EFFECTS_MASTER, vary = FALSE)
		else if(SSshuttle.at_station)
			SSshuttle.moving = -1
			SSshuttle.sell()
			SSshuttle.send()
			temp = "Грузовой шаттл отправлен в док.<BR><BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
			playsound(src, 'sound/machines/cargo_shuttle_send.ogg', VOL_EFFECTS_MASTER, vary = FALSE)
		else
			SSshuttle.moving = 1
			SSshuttle.buy()
			SSshuttle.set_eta_timeofday()
			var/minutes = round(SSshuttle.movetime / 600, 1)
			temp = "Грузовой шаттл вызван и прибудет через [minutes] [PLUR_MINUTES_IN(minutes)].<BR><BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
			playsound(src, 'sound/machines/cargo_shuttle_call.ogg', VOL_EFFECTS_MASTER, vary = FALSE)
			post_signal("supply")

	if(href_list["order"])
		if(!requestonly && SSshuttle.moving)
			return
		if(href_list["order"] == "categories")
			last_viewed_group = "categories"
			temp = "<b>Баланс отдела снабжения: [global.cargo_account.money]$</b><BR>"
			temp += "<A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A><HR><BR><BR>"
			temp += "<b>Выберите категорию</b><BR><BR>"
			for(var/supply_group_name in all_supply_groups)
				temp += "<A href='byond://?src=\ref[src];order=[url_encode(supply_group_name)]'>[supply_group_name]</A><BR>"
		else
			if(!(href_list["order"] in all_supply_groups))
				return
			last_viewed_group = href_list["order"]
			temp = "<b>Баланс отдела снабжения: [global.cargo_account.money]$</b><BR>"
			temp += "<b>Категория: [last_viewed_group]</b><BR>"
			temp += "<A href='byond://?src=\ref[src];order=categories'>Все категории</A><HR>"
			temp += "<div class='blockCargo'>"
			for(var/supply_name in SSshuttle.supply_packs)
				var/datum/supply_pack/N = SSshuttle.supply_packs[supply_name]
				if(requestonly)
					if(N.hidden || N.contraband || N.group != last_viewed_group)
						continue	//Have to send the type instead of a reference to
				else if((N.hidden && !hacked) || (N.contraband && !contraband) || N.group != last_viewed_group)
					continue
				temp += {"<div class="spoiler"><input type="checkbox" id='[supply_name]'>"}
				temp += {"<table><tr><td><span class="cargo32x32 [replace_characters("[N.crate_type]",  list("[/obj]/" = "", "/" = "-"))]"></span></td>"}
				temp += {"<td><label for='[supply_name]'><b>[N.name_ru]</b></label></td><td><A href='byond://?src=\ref[src];doorder=[supply_name]'>Цена: [N.cost]$</A></td></tr></table>"}		//the obj because it would get caught by the garbage
				temp += "<div><table>"
				if(ispath(N.crate_type, /obj/structure/closet/critter))
					var/obj/structure/closet/critter/C = N.crate_type
					var/mob/animal = initial(C.content_mob)
					temp += {"<tr><td><span class="cargo32x32 [replace_characters("[animal]", list("[/mob]/" = "", "/" = "-"))]"></span></td><td>[initial(animal.catalog_name) || initial(animal.name)]</td></tr>"}
				else
					var/list/check_content = list()
					for(var/atom/movable/element as anything in N.contains) //let's show what's in the conteiner
						if(element in check_content)
							continue
					//=========count the repetitions=======
						check_content += element
						var/amount = 0
						for(var/check in N.contains)
							if(element == check)
								amount += 1
						var/final_name = initial(element.catalog_name) || initial(element.name)
						if(amount > 1)
							final_name += " × [amount]"
					//======================================
						var/size = "32x32"
						var/list/sprite_32x48 = list(/obj/machinery/mining/brace, /obj/machinery/mining/drill)
						if(element in sprite_32x48)
							size = "32x48"
						temp += {"<tr><td><span class="cargo[size] [replace_characters("[element]", list("[/obj]/" = "", "/" = "-"))]"></span></td><td>[final_name]</td></tr>"}
				temp += "</table></div></div>"
			temp += "</div>"

	if(href_list["doorder"])
		if(world.time < reqtime)
			var/seconds = CEIL((reqtime - world.time) / 10)
			visible_message("На экране [CASE(src, GENITIVE_CASE)] мигает надпись: «Следующий бланк можно распечатать через [seconds] [PLUR_SECONDS_IN(seconds)]».")
			return FALSE
		//Find the correct supply_pack datum
		var/datum/supply_pack/P = SSshuttle.supply_packs[href_list["doorder"]]
		if(!istype(P))
			return FALSE
		var/timeout = world.time + 600
		var/reason = sanitize(input(usr, "Для чего вам нужен этот груз?", "Обоснование заявки", "") as null|text)
		if(world.time > timeout)
			return FALSE
		if(!reason)
			return FALSE
		var/idname = "Не указано"
		var/idrank = "Не указана"
		if(ishuman(usr))
			var/mob/living/carbon/human/H = usr
			idname = H.get_authentification_name()
			idrank = H.get_assignment()
		else if(issilicon(usr))
			idname = usr.real_name
			idrank = "Синтетик"

		reqtime = (world.time + 5) % 1e5

		//make our supply_order datum
		var/datum/supply_order/O = new /datum/supply_order(P, idname, idrank, usr.ckey, reason)
		SSshuttle.requestlist += O
		O.generateRequisition(loc) //print supply request

		if(requestonly)
			temp = "Заявка принята. Отдел снабжения рассмотрит её при первой возможности.<BR>"
			temp += "<BR><A href='byond://?src=\ref[src];order=[url_encode(last_viewed_group)]'>Назад</A> <A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
		else
			temp = "Заявка оформлена.<BR>"
			temp += "<BR><A href='byond://?src=\ref[src];order=[url_encode(last_viewed_group)]'>Назад</A> | <A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A> | <A href='byond://?src=\ref[src];confirmorder=[O.id]'>Одобрить заказ</A>"

	if(href_list["confirmorder"])
		//Find the correct supply_order datum
		var/ordernum = text2num(href_list["confirmorder"])
		var/datum/supply_order/O
		var/datum/supply_pack/P
		temp = "Заявка не найдена.<BR><BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
		for(var/i = 1 to SSshuttle.requestlist.len)
			var/datum/supply_order/SO = SSshuttle.requestlist[i]
			if(SO.id == ordernum)
				O = SO
				P = O.object
				if(global.cargo_account.money >= P.cost)
					SSshuttle.requestlist.Cut(i,i+1)
					global.cargo_account.money -= P.cost
					SSshuttle.shoppinglist += O
					temp = "Заказ одобрен.<BR>"
					temp += "<BR><A href='byond://?src=\ref[src];viewrequests=1'>Назад</A> <A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
				else
					temp = "На счёте недостаточно средств.<BR>"
					temp += "<BR><A href='byond://?src=\ref[src];viewrequests=1'>Назад</A> <A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"
					playsound(src, 'sound/machines/roboboop.ogg', VOL_EFFECTS_MASTER, vary = FALSE)
				break

	if(href_list["online_shop_delivery_cost"])
		var/cost = input("Стоимость доставки (от 0 до 100 %)", "[global.online_shop_delivery_cost * 100]") as num
		cost = round(clamp(cost, 0, 100))

		global.online_shop_delivery_cost = cost / 100

	if(href_list["online_shop_discount"])
		var/discount = input("Скидка (от 0 до 100 %)", "[global.online_shop_discount * 100]") as num
		discount = round(clamp(discount, 0, 100))

		global.online_shop_discount = discount / 100

	if(href_list["online_shop_ads"])
		global.online_shop_ads = !global.online_shop_ads

	if(href_list["online_shop_referrer"])
		var/referrer_revenue = input("Выплата за рекомендацию (от 0 до 100 % стоимости доставки)", "[global.online_shop_referrer_revenue * 100]") as num
		referrer_revenue = round(clamp(referrer_revenue, 0, 100))

		global.online_shop_referrer_revenue = referrer_revenue / 100

	if(href_list["vieworders"])
		temp = "Одобренные заказы<BR><BR>"
		for(var/S in SSshuttle.shoppinglist)
			var/datum/supply_order/SO = S
			if(requestonly)
				temp += "[SO.object.name_ru], заказчик: [SO.orderer][SO.reason ? " ([SO.reason])":""]<BR>"
			else
				temp += "№[SO.id] — [SO.object.name_ru], заказчик: [SO.orderer][SO.reason ? " ([SO.reason])":""]<BR>"
		temp += "<BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"

	if(href_list["viewrequests"])
		temp = "Заявки на рассмотрении<BR><BR>"
		for(var/S in SSshuttle.requestlist)
			var/datum/supply_order/SO = S
			if(requestonly)
				temp += "№[SO.id] — [SO.object.name_ru], заявитель: [SO.orderer]<BR>"
			else
				temp += "№[SO.id] — [SO.object.name_ru], заявитель: [SO.orderer]  [SSshuttle.moving ? "":SSshuttle.at_station ? "":"<A href='byond://?src=\ref[src];confirmorder=[SO.id]'>Одобрить</A> <A href='byond://?src=\ref[src];rreq=[SO.id]'>Удалить</A>"]<BR>"
		if(!requestonly)
			temp += "<BR><A href='byond://?src=\ref[src];clearreq=1'>Очистить список</A>"
		temp += "<BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"

	else if (href_list["rreq"])
		var/ordernum = text2num(href_list["rreq"])
		temp = "Заявка не найдена.<BR>"
		for(var/i = 1 to SSshuttle.requestlist.len)
			var/datum/supply_order/SO = SSshuttle.requestlist[i]
			if(SO.id == ordernum)
				SSshuttle.requestlist.Cut(i,i+1)
				temp = "Заявка удалена.<BR>"
				break
		temp += "<BR><A href='byond://?src=\ref[src];viewrequests=1'>Назад</A> <A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"

	else if (href_list["clearreq"])
		SSshuttle.requestlist.Cut()
		temp = "Список заявок очищен.<BR>"
		temp += "<BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"

	if(href_list["viewcentcom"])
		if(SSshuttle && SSshuttle.centcom_message)
			temp = "Последнее сообщение Центкома<BR><BR>"
			temp += replacetext(SSshuttle.centcom_message, "\n", "<BR>")
			temp += "<BR><BR>"
		else
			temp = "Сообщений от Центкома нет.<BR><BR>"
		temp += "<BR><A href='byond://?src=\ref[src];mainmenu=1'>Главное меню</A>"

	if(href_list["mainmenu"])
		temp = null

	updateUsrDialog()

/obj/machinery/computer/cargo/emag_act(mob/user)
	if(hacked)
		return FALSE
	to_chat(user, "<span class='notice'>Открыт доступ к особым поставкам.</span>")
	hacked = TRUE
	contraband = TRUE
	user.visible_message("<span class='warning'>[user] проводит подозрительной картой по считывателю [CASE(src, GENITIVE_CASE)]!</span>",
	"<span class='notice'>Вы меняете маршрутизацию и диапазон частот приёмника [CASE(src, GENITIVE_CASE)]. Теперь можно заказать особые грузы и контрабанду.</span>")

	// This also permamently sets this on the circuit board
	var/obj/item/weapon/circuitboard/computer/cargo/board = circuit
	board.contraband_enabled = TRUE
	board.hacked = TRUE
	return TRUE

/obj/machinery/computer/cargo/proc/post_signal(command)
	var/datum/radio_frequency/frequency = radio_controller.return_frequency(1435)

	if(!frequency)
		return

	var/datum/signal/status_signal = new
	status_signal.source = src
	status_signal.transmission_method = 1
	status_signal.data["command"] = command

	frequency.post_signal(src, status_signal)
