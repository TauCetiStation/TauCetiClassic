/obj/machinery/computer/shuttle
	name = "Shuttle"
	cases = list("консоль досрочного запуска шаттла", "консоли досрочного запуска шаттла", "консоли досрочного запуска шаттла", "консоль досрочного запуска шаттла", "консолью досрочного запуска шаттла", "консоли досрочного запуска шаттла")
	gender = FEMALE
	desc = "Позволяет главам отделов подтвердить досрочный запуск шаттла."
	icon_state = "erokEz"
	state_broken_preset = "erokEzb"
	state_nopower_preset = "erokEz0"
	var/auth_need = 3.0
	var/list/authorized = list()

	light_color = "#7bf9ff"


/obj/machinery/computer/shuttle/attackby(obj/item/weapon/card/W, mob/user)
	if(stat & (BROKEN|NOPOWER))	return
	if ((!( istype(W, /obj/item/weapon/card) ) || !( SSticker ) || SSshuttle.location != 1 || !( user )))	return
	if (istype(W, /obj/item/weapon/card/id)||istype(W, /obj/item/device/pda))
		if (istype(W, /obj/item/device/pda))
			var/obj/item/device/pda/pda = W
			W = pda.id
		if (!W:access) //no access
			to_chat(user, "У ID-карты «[W:registered_name]» недостаточно прав.")
			return

		var/list/cardaccess = W:access
		if(!istype(cardaccess, /list) || !cardaccess.len) //no access
			to_chat(user, "У ID-карты «[W:registered_name]» недостаточно прав.")
			return

		if(!(access_heads in W:access)) //doesn't have this access
			to_chat(user, "У ID-карты «[W:registered_name]» недостаточно прав.")
			return 0

		var/remaining = auth_need - authorized.len
		var/choice = tgui_alert(user, "Подтвердить досрочный запуск шаттла? Нужно ещё [remaining] [pluralize_russian(remaining, "подтверждение", "подтверждения", "подтверждений")].", "Управление шаттлом", list("Подтвердить", "Отозвать своё", "Сбросить все"))
		if(SSshuttle.location != 1 && user.get_active_hand() != W)
			return 0
		switch(choice)
			if("Подтвердить")
				src.authorized -= W:registered_name
				src.authorized += W:registered_name
				if (src.auth_need - src.authorized.len > 0)
					message_admins("[key_name_admin(user)] подтверждает досрочный запуск шаттла.")
					log_game("[user.ckey] has authorized early shuttle launch")
					visible_message("<span class='notice'><B>Досрочный запуск шаттла. Осталось собрать подтверждений: [auth_need - authorized.len].</B></span>")
				else
					message_admins("[key_name_admin(user)] запускает шаттл досрочно.")
					log_game("[user.ckey] has launched the shuttle early")
					visible_message("<span class='notice'><B>Внимание! Начата экстренная отстыковка шаттла. До вылета 10 секунд!</B></span>")
					SSshuttle.online = 1
					SSshuttle.settimeleft(10)
					authorized.Cut()

			if("Отозвать своё")
				src.authorized -= W:registered_name
				visible_message("<span class='notice'><B>Досрочный запуск шаттла. Осталось собрать подтверждений: [auth_need - authorized.len].</B></span>")

			if("Сбросить все")
				visible_message("<span class='notice'><B>Все подтверждения досрочного запуска шаттла отозваны.</B></span>")
				authorized.Cut()
	return

/obj/machinery/computer/shuttle/emag_act(mob/user)
	if(emagged)
		return FALSE
	var/choice = tgui_alert(user, "Вы хотите запустить шаттл?","Управление шаттлом", list("Запуск", "Отмена"))
	if(SSshuttle.location == 1)
		switch(choice)
			if("Запуск")
				to_chat(world, "<span class='notice'><B>Внимание! Начата экстренная отстыковка шаттла. До вылета 10 секунд!</B></span>")
				SSshuttle.settimeleft( 10 )
				emagged = 1
				return TRUE
			if("Отмена")
				return FALSE
