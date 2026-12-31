// The communications computer
/obj/machinery/computer/communications
	name = "Communications Console"
	cases = list("консоль коммуникаций", "консоли коммуникаций", "консоли коммуникаций", "консоль коммуникаций", "консолью коммуникаций", "консоли коммуникаций")
	gender = FEMALE
	desc = "Позволяет связываться с Центкомом, делать оповещения, менять код тревоги и вызывать эвакуационный шаттл."
	icon_state = "comm"
	light_color = "#0099ff"
	req_access = list(access_heads)
	circuit = /obj/item/weapon/circuitboard/communications
	allowed_checks = ALLOWED_CHECK_NONE
	var/prints_intercept = 1
	var/authenticated = 0
	var/list/messagetitle = list()
	var/list/messagetext = list()
	var/currmsg = 0
	var/aicurrmsg = 0
	var/state = STATE_DEFAULT
	var/aistate = STATE_DEFAULT
	var/message_cooldown = 0
	var/centcomm_message_cooldown = 0
	var/tmp_alertlevel = 0
	var/last_seclevel_change = 0 // prevents announcement sounds spam
	var/last_announcement = 0    // ^ ^ ^
	var/const/STATE_DEFAULT = 1
	var/const/STATE_CALLSHUTTLE = 2
	var/const/STATE_CANCELSHUTTLE = 3
	var/const/STATE_MESSAGELIST = 4
	var/const/STATE_VIEWMESSAGE = 5
	var/const/STATE_DELMESSAGE = 6
	var/const/STATE_STATUSDISPLAY = 7
	var/const/STATE_ALERT_LEVEL = 8
	var/const/STATE_CONFIRM_LEVEL = 9
	var/const/STATE_CREWTRANSFER = 10

	var/status_display_freq = "1435"
	var/stat_msg1
	var/stat_msg2

	var/datum/announcement/station/command/announcement = new

	required_skills = list(/datum/skill/command = SKILL_LEVEL_PRO)

/obj/machinery/computer/communications/atom_init()
	. = ..()
	communications_list += src

/obj/machinery/computer/communications/Destroy()
	communications_list -= src

	for(var/obj/machinery/computer/communications/commconsole in communications_list)
		if(istype(commconsole.loc, /turf))
			return ..()

	for(var/obj/item/weapon/circuitboard/communications/commboard in circuitboard_communications_list)
		if(istype(commboard.loc,/turf) || istype(commboard.loc,/obj/item/weapon/storage))
			return ..()

	for(var/mob/living/silicon/ai/shuttlecaller as anything in ai_list)
		if(shuttlecaller.stat == CONSCIOUS && shuttlecaller.client && istype(shuttlecaller.loc,/turf))
			return ..()

	if(sent_strike_team)
		return ..()

	SSshuttle.incall(2)
	log_game("All the AIs, comm consoles and boards are destroyed. Shuttle called.")
	message_admins("Все ИИ, консоли коммуникаций и их платы уничтожены. Вызван эвакуационный шаттл.")
	SSshuttle.announce_emer_called.play()

	return ..()

/obj/machinery/computer/communications/attackby(obj/item/W, mob/user, params)
	. = ..()
	try_log_in(W, user)

/obj/machinery/computer/communications/proc/try_log_in(obj/item/A, mob/user)
	var/obj/item/weapon/card/id/I
	if(A)
		if(!istype(A, /obj/item/weapon/card/id))
			return FALSE
		I = A
	else
		I = user.get_active_hand()
		if(istype(I, /obj/item/device/pda))
			var/obj/item/device/pda/pda = I
			I = pda.id
		if(!istype(I))
			return FALSE
	if(check_access(I))
		authenticated = 1
	if((access_captain in I.access) || (access_hop in I.access) || (access_hos in I.access))
		authenticated = 2
	return TRUE

/obj/machinery/computer/communications/Topic(href, href_list)
	. = ..()
	if(!.)
		return

	if (!is_station_level(z))
		to_chat(usr, "<span class='warning'><b>Невозможно установить соединение</b>:</span> Вы слишком далеко от станции!")
		return FALSE
	if(!href_list["operation"])
		return FALSE

	var/obj/item/weapon/circuitboard/communications/CM = circuit
	switch(href_list["operation"])
		// main interface
		if("main")
			src.state = STATE_DEFAULT
		if("login")
			var/mob/M = usr
			if(isobserver(M))
				authenticated = 2
			else
				if(!try_log_in(null, M))
					if(iscarbon(M))
						var/mob/living/carbon/C = M
						try_log_in(C.get_slot_ref(SLOT_WEAR_ID), C)
			updateUsrDialog()
			return
		if("logout")
			authenticated = 0

		if("swipeidseclevel")
			var/mob/M = usr
			var/obj/item/weapon/card/id/I = M.get_active_hand()
			if(last_seclevel_change > world.time)
				to_chat(usr, "<span class='warning'>На консоли загорелся красный индикатор. Код тревоги можно менять раз в минуту.</span>")
				return
			else
				last_seclevel_change = world.time + 1 MINUTE
			if (istype(I, /obj/item/device/pda))
				var/obj/item/device/pda/pda = I
				I = pda.id
			if (I && istype(I))
				if(access_heads in I.access) //Let heads change the alert level.
					var/old_level = security_level
					if(!tmp_alertlevel) tmp_alertlevel = SEC_LEVEL_GREEN
					if(tmp_alertlevel < SEC_LEVEL_GREEN) tmp_alertlevel = SEC_LEVEL_GREEN
					if(tmp_alertlevel > SEC_LEVEL_BLUE) tmp_alertlevel = SEC_LEVEL_BLUE //Cannot engage delta with this
					set_security_level(tmp_alertlevel)
					if(security_level != old_level)
						//Only notify the admins if an actual change happened
						log_game("[key_name(usr)] has changed the security level to [code_name_eng[security_level]].")
						message_admins("[key_name_admin(usr)] меняет код тревоги на [code_name_ru[security_level]]. [ADMIN_JMP(usr)]")
						switch(security_level)
							if(SEC_LEVEL_GREEN)
								feedback_inc("alert_comms_green",1)
							if(SEC_LEVEL_BLUE)
								feedback_inc("alert_comms_blue",1)
					tmp_alertlevel = 0
				else
					to_chat(usr, "У вас недостаточно прав для выполнения этой операции!")
					tmp_alertlevel = 0
				state = STATE_DEFAULT
			else
				to_chat(usr, "Проведите своей ID-картой.")

		if("announce")
			if(src.authenticated == 2)
				if(last_announcement > world.time)
					to_chat(usr, "<span class='warning'>На консоли мигает красный индикатор. Оповещения можно делать раз в минуту.</span>")
					return
				else
					last_announcement = world.time + 1 MINUTE
				var/input = sanitize(input(usr, "Введите текст оповещения для всей станции.", "Приоритетное оповещение") as null|message, extra = FALSE)
				if(!input || !(usr in view(1,src)))
					return
				announcement.play(input) //This should really tell who is, IE HoP, CE, HoS, RD, Captain
				log_say("[key_name(usr)] has made a captain announcement: [input]")
				message_admins("[key_name_admin(usr)] передаёт оповещение от имени капитана. [ADMIN_JMP(usr)]")

		if("callshuttle")
			src.state = STATE_DEFAULT
			if(src.authenticated)
				src.state = STATE_CALLSHUTTLE
		if("callshuttle2")
			if(src.authenticated)
				call_shuttle_proc(usr)
				if(SSshuttle.online)
					post_status("shuttle")
			src.state = STATE_DEFAULT
		if("cancelshuttle")
			src.state = STATE_DEFAULT
			if(src.authenticated)
				src.state = STATE_CANCELSHUTTLE
		if("cancelshuttle2")
			if(src.authenticated)
				cancel_call_proc(usr)
			src.state = STATE_DEFAULT
		if("messagelist")
			src.currmsg = 0
			src.state = STATE_MESSAGELIST
		if("viewmessage")
			src.state = STATE_VIEWMESSAGE
			if (!src.currmsg)
				if(href_list["message-num"])
					src.currmsg = text2num(href_list["message-num"])
				else
					src.state = STATE_MESSAGELIST
		if("delmessage")
			src.state = (src.currmsg) ? STATE_DELMESSAGE : STATE_MESSAGELIST
		if("delmessage2")
			if(src.authenticated)
				if(src.currmsg)
					var/title = src.messagetitle[src.currmsg]
					var/text  = src.messagetext[src.currmsg]
					messagetitle.Remove(title)
					messagetext.Remove(text)
					if(src.currmsg == src.aicurrmsg)
						src.aicurrmsg = 0
					src.currmsg = 0
				src.state = STATE_MESSAGELIST
			else
				src.state = STATE_VIEWMESSAGE
		if("status")
			src.state = STATE_STATUSDISPLAY

		// Status display stuff
		if("setstat")
			switch(href_list["statdisp"])
				if("message")
					post_status("message", stat_msg1, stat_msg2)
				if("alert")
					post_status("alert", href_list["alert"])
				if("default")
					post_status("default")
				else
					post_status(href_list["statdisp"])

		if("setmsg1")
			stat_msg1 = sanitize(input("Строка 1", "Введите текст оповещения", stat_msg1) as text|null, MAX_LNAME_LEN)
			updateDialog()
		if("setmsg2")
			stat_msg2 = sanitize(input("Строка 2", "Введите текст оповещения", stat_msg2) as text|null, MAX_LNAME_LEN)
			updateDialog()

		// OMG CENTCOMM LETTERHEAD
		if("MessageCentcomm")
			if(src.authenticated==2)
				if(CM.cooldown)
					to_chat(usr, "<span class='warning'>Идёт калибровка систем связи. Пожалуйста, подождите.</span>")
					return
				var/input = sanitize(input(usr, "Передайте оповещение Центкому через квантовую связь. Этот процесс является крайне затратным, потому злоупотребление им приведёт к вашему... увольнению. Передача сообщения не гарантирует ответ. Повторная отправка доступна с задержкой. Укажите все подробности сразу.", "Чтобы отменить, отправьте пустое сообщение.", ""))
				if(!input || !(usr in view(1,src)))
					return
				Centcomm_announce(input, usr)
				to_chat(usr, "<span class='notice'>Сообщение отправлено.</span>")
				log_say("[key_name(usr)] has made an IA Centcomm announcement: [input]")
				CM.cooldown = 55


		// OMG SYNDICATE ...LETTERHEAD
		if("MessageSyndicate")
			if((src.authenticated==2) && (src.emagged))
				if(CM.cooldown)
					to_chat(usr, "<span class='warning'>Обработка информации. Ожидайте.</span>")
					return
				var/input = sanitize(input(usr, "Передайте оповещение \[НЕИЗВЕСТНЫМ\] через систему квантовой связи. Эта передача является крайне затратной, потому злоупотребление ею приведёт к... расторжению контракта. Передача сообщения не гарантирует ответ. Повторная отправка доступна с задержкой. Укажите все подробности сразу.", "Чтобы отменить, отправьте пустое сообщение.", ""))
				if(!input || !(usr in view(1,src)))
					return
				Syndicate_announce(input, usr)
				to_chat(usr, "<span class='notice'>Сообщение отправлено!</span>")
				log_say("[key_name(usr)] has made a Syndicate announcement: [input]")
				CM.cooldown = 55 //about one minute

		if("RestoreBackup")
			to_chat(usr, "Резервные данные маршрутизации восстановлены!")
			src.emagged = 0
			updateDialog()



		// AI interface
		if("ai-main")
			src.aicurrmsg = 0
			src.aistate = STATE_DEFAULT
		if("ai-callshuttle")
			src.aistate = STATE_CALLSHUTTLE
		if("ai-callshuttle2")
			call_shuttle_proc(usr)
			src.aistate = STATE_DEFAULT
		if("ai-messagelist")
			src.aicurrmsg = 0
			src.aistate = STATE_MESSAGELIST
		if("ai-viewmessage")
			src.aistate = STATE_VIEWMESSAGE
			if (!src.aicurrmsg)
				if(href_list["message-num"])
					src.aicurrmsg = text2num(href_list["message-num"])
				else
					src.aistate = STATE_MESSAGELIST
		if("ai-delmessage")
			src.aistate = (src.aicurrmsg) ? STATE_DELMESSAGE : STATE_MESSAGELIST
		if("ai-delmessage2")
			if(src.aicurrmsg)
				var/title = src.messagetitle[src.aicurrmsg]
				var/text  = src.messagetext[src.aicurrmsg]
				messagetitle.Remove(title)
				messagetext.Remove(text)
				if(src.currmsg == src.aicurrmsg)
					src.currmsg = 0
				src.aicurrmsg = 0
			src.aistate = STATE_MESSAGELIST
		if("ai-status")
			src.aistate = STATE_STATUSDISPLAY

		if("securitylevel")
			src.tmp_alertlevel = text2num( href_list["newalertlevel"] )
			if(!tmp_alertlevel) tmp_alertlevel = 0
			state = STATE_CONFIRM_LEVEL

		if("changeseclevel")
			state = STATE_ALERT_LEVEL
	updateUsrDialog()

/obj/machinery/computer/communications/emag_act(mob/user)
	if(emagged)
		return FALSE
	src.emagged = 1
	to_chat(user, "Вы шифруете схемы маршрутизации связи!")
	return TRUE

/obj/machinery/computer/communications/ui_interact(mob/user)
	if (!SSmapping.has_level(z))
		to_chat(user, "<span class='warning'><b>Невозможно установить соединение</b>:</span> Вы слишком далеко от станции!")
		return

	var/dat = ""
	if (SSshuttle.online && SSshuttle.location == 0)
		dat += "<B>Эвакуационный шаттл</B>\n<BR>\nДо прибытия шаттла — [shuttleeta2text()]<BR>"

	if (issilicon(user))
		var/dat2 = interact_ai(user) // give the AI a different interact proc to limit its access
		if(dat2)
			dat += dat2
			var/datum/browser/popup = new(user, "communications", C_CASE(src, NOMINATIVE_CASE), 400, 500)
			popup.set_content(dat)
			popup.open()
		return

	switch(src.state)
		if(STATE_DEFAULT)
			if (src.authenticated)
				dat += "<BR><A href='byond://?src=\ref[src];operation=logout'>Выйти из системы</A>"
				if (src.authenticated==2)
					dat += "<BR><A href='byond://?src=\ref[src];operation=announce'>Сделать оповещение</A>"
					if(src.emagged == 0)
						dat += "<BR><A href='byond://?src=\ref[src];operation=MessageCentcomm'>Отправить экстренное сообщение Центкому</A>"
					else
						dat += "<BR><A href='byond://?src=\ref[src];operation=MessageSyndicate'>Отправить экстренное сообщение \[НЕИЗВЕСТНО\]</A>"
						dat += "<BR><A href='byond://?src=\ref[src];operation=RestoreBackup'>Восстановить резервные данные маршрутизации</A>"

				dat += "<BR><A href='byond://?src=\ref[src];operation=changeseclevel'>Сменить код тревоги</A>"
				if(SSshuttle.location==0)
					if (SSshuttle.online)
						dat += "<BR><A href='byond://?src=\ref[src];operation=cancelshuttle'>Отменить вызов шаттла</A>"
					else
						dat += "<BR><A href='byond://?src=\ref[src];operation=callshuttle'>Вызвать эвакуационный шаттл</A>"

				dat += "<BR><A href='byond://?src=\ref[src];operation=status'>Настроить дисплеи</A>"
			else
				dat += "<BR><A href='byond://?src=\ref[src];operation=login'>Авторизоваться</A>"
			dat += "<BR><A href='byond://?src=\ref[src];operation=messagelist'>Список сообщений</A>"
		if(STATE_CALLSHUTTLE)
			dat += "Вы уверены, что хотите вызвать шаттл? <A href='byond://?src=\ref[src];operation=callshuttle2'>ДА</A> | <A href='byond://?src=\ref[src];operation=main'>НЕТ</A>"
		if(STATE_CANCELSHUTTLE)
			dat += "Вы уверены, что хотите отозвать шаттл? <A href='byond://?src=\ref[src];operation=cancelshuttle2'>ДА</A> | <A href='byond://?src=\ref[src];operation=main'>НЕТ</A>"
		if(STATE_MESSAGELIST)
			dat += "Сообщения:"
			for(var/i = 1; i<=src.messagetitle.len; i++)
				dat += "<BR><A href='byond://?src=\ref[src];operation=viewmessage;message-num=[i]'>[src.messagetitle[i]]</A>"
		if(STATE_VIEWMESSAGE)
			if (src.currmsg)
				dat += "<B>[src.messagetitle[src.currmsg]]</B><BR><BR>[src.messagetext[src.currmsg]]"
				if (src.authenticated)
					dat += "<BR><BR><A href='byond://?src=\ref[src];operation=delmessage'>Удалить сообщение</A>"
			else
				src.state = STATE_MESSAGELIST
				attack_hand(user)
				return
		if(STATE_DELMESSAGE)
			if (src.currmsg)
				dat += "Вы уверены, что хотите удалить это сообщение? <A href='byond://?src=\ref[src];operation=delmessage2'>ДА</A> | <A href='byond://?src=\ref[src];operation=viewmessage'>НЕТ</A>"
			else
				src.state = STATE_MESSAGELIST
				attack_hand(user)
				return
		if(STATE_STATUSDISPLAY)
			dat += "Настройка дисплеев<BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=blank'>Очистить</A><BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=default'>По умолчанию</A><BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=shuttle'>Таймер шаттла</A><BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=message'>Сообщение</A>"
			dat += "<ul><li> Строка 1: <A href='byond://?src=\ref[src];operation=setmsg1'>[ stat_msg1 ? stat_msg1 : "(пусто)"]</A>"
			dat += "<li> Строка 2: <A href='byond://?src=\ref[src];operation=setmsg2'>[ stat_msg2 ? stat_msg2 : "(пусто)"]</A></ul><br>"
			dat += " Тревога: <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=redalert'>Красный код тревоги</A> |"
			dat += " <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=lockdown'>Изоляция</A> |"
			dat += " <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=biohazard'>Биологическая опасность</A><BR><HR>"
		if(STATE_ALERT_LEVEL)
			dat += "Текущий код тревоги: [code_name_ru[security_level]]<BR>"
			if(security_level == SEC_LEVEL_DELTA)
				dat += "<font color='red'><b>Активирован механизм самоуничтожения. Деактивируйте механизм для снижения кода или эвакуируйтесь.</b></font>"
			else
				dat += "<A href='byond://?src=\ref[src];operation=securitylevel;newalertlevel=[SEC_LEVEL_BLUE]'>Синий</A><BR>"
				dat += "<A href='byond://?src=\ref[src];operation=securitylevel;newalertlevel=[SEC_LEVEL_GREEN]'>Зелёный</A>"
		if(STATE_CONFIRM_LEVEL)
			dat += "Текущий код тревоги: [code_name_ru[security_level]]<BR>"
			dat += "Сменить код тревоги на [code_name_ru[tmp_alertlevel]]?<BR>"
			dat += "<A href='byond://?src=\ref[src];operation=swipeidseclevel'>Подтвердить ID-картой</A><BR>"

	dat += "<BR>[(src.state != STATE_DEFAULT) ? "<A href='byond://?src=\ref[src];operation=main'>Главное меню</A> | " : ""]"

	var/datum/browser/popup = new(user, "communications", C_CASE(src, NOMINATIVE_CASE), 400, 500)
	popup.set_content(dat)
	popup.open()


/obj/machinery/computer/communications/proc/interact_ai(mob/living/silicon/ai/user)
	var/dat = ""
	switch(src.aistate)
		if(STATE_DEFAULT)
			if(SSshuttle.location==0 && !SSshuttle.online)
				dat += "<BR><A href='byond://?src=\ref[src];operation=ai-callshuttle'>Вызвать эвакуационный шаттл</A>"
			dat += "<BR><A href='byond://?src=\ref[src];operation=ai-messagelist'>Список сообщений</A>"
			dat += "<BR><A href='byond://?src=\ref[src];operation=ai-status'>Настроить дисплеи</A>"
		if(STATE_CALLSHUTTLE)
			dat += "Вы уверены, что хотите вызвать эвакуационный шаттл? <A href='byond://?src=\ref[src];operation=ai-callshuttle2'>ДА</A> | <A href='byond://?src=\ref[src];operation=ai-main'>НЕТ</A>"
		if(STATE_MESSAGELIST)
			dat += "Сообщения:"
			for(var/i = 1; i<=src.messagetitle.len; i++)
				dat += "<BR><A href='byond://?src=\ref[src];operation=ai-viewmessage;message-num=[i]'>[src.messagetitle[i]]</A>"
		if(STATE_VIEWMESSAGE)
			if (src.aicurrmsg)
				dat += "<B>[src.messagetitle[src.aicurrmsg]]</B><BR><BR>[src.messagetext[src.aicurrmsg]]"
				dat += "<BR><BR><A href='byond://?src=\ref[src];operation=ai-delmessage'>Удалить сообщение</A>"
			else
				src.aistate = STATE_MESSAGELIST
				attack_hand(user)
				return null
		if(STATE_DELMESSAGE)
			if(src.aicurrmsg)
				dat += "Вы уверены, что хотите удалить это сообщение? <A href='byond://?src=\ref[src];operation=ai-delmessage2'>ДА</A> | <A href='byond://?src=\ref[src];operation=ai-viewmessage'>НЕТ</A>"
			else
				src.aistate = STATE_MESSAGELIST
				attack_hand(user)
				return

		if(STATE_STATUSDISPLAY)
			dat += "Настройка дисплеев<BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=blank'>Очистить</A><BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=default'>По умолчанию</A><BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=shuttle'>Таймер шаттла</A><BR>"
			dat += "<A href='byond://?src=\ref[src];operation=setstat;statdisp=message'>Сообщение</A>"
			dat += "<ul><li> Строка 1: <A href='byond://?src=\ref[src];operation=setmsg1'>[ stat_msg1 ? stat_msg1 : "(пусто)"]</A>"
			dat += "<li> Строка 2: <A href='byond://?src=\ref[src];operation=setmsg2'>[ stat_msg2 ? stat_msg2 : "(пусто)"]</A></ul><br>"
			dat += "Тревога: <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=default'>Стандартный режим</A> |"
			dat += " <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=redalert'>Красный код тревоги</A> |"
			dat += " <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=lockdown'>Изоляция</A> |"
			dat += " <A href='byond://?src=\ref[src];operation=setstat;statdisp=alert;alert=biohazard'>Биологическая опасность</A><BR><HR>"


	dat += "<BR>[(src.aistate != STATE_DEFAULT) ? "<A href='byond://?src=\ref[src];operation=ai-main'>Главное меню</A> | " : ""]"
	return dat

/proc/call_shuttle_proc(mob/user)
	if ((!( SSticker ) || SSshuttle.location))
		return

	if(sent_strike_team == 1)
		to_chat(user, "Центком отказал в запросе шаттла на станцию. Все контракты расторгнуты.")
		return

	if(world.time < 6000) // Ten minute grace period to let the game get going without lolmetagaming. -- TLE
		var/time_to_stay = round((6000-world.time)/600)
		to_chat(user, "Шаттл на дозаправке. Повторите вызов через [time_to_stay] [PLUR_MINUTES_IN(time_to_stay)].")
		return

	if(SSshuttle.direction == -1)
		to_chat(user, "Эвакуационный шаттл возвращается к отделению Центкома, вызов невозможен.")
		return

	if(SSshuttle.online)
		to_chat(user, "Эвакуационный шаттл уже вызван.")
		return

	SSshuttle.incall()
	log_game("[key_name(user)] has called the shuttle.")
	message_admins("[key_name_admin(user)] вызывает шаттл. [ADMIN_JMP(user)]")
	SSshuttle.announce_emer_called.play()

	make_maint_all_access(FALSE)

	return

/proc/init_shift_change(mob/user, force = 0)
	if((!( SSticker ) || SSshuttle.location))
		return

	if(SSshuttle.direction == -1)
		to_chat(user, "Шаттл возвращается к Центкому, вызов невозможен.")
		return

	if(SSshuttle.online)
		to_chat(user, "Шаттл уже вызван.")
		return

	// if force is 0, some things may stop the shuttle call
	if(!force)
		if(SSshuttle.deny_shuttle)
			to_chat(user, "Центком не имеет доступного шаттла в этом секторе, пожалуйста, подождите.")
			return

		if(sent_strike_team == 1)
			to_chat(user, "Центком отказал в запросе шаттла на станцию. Все контракты расторгнуты.")
			return


		if(world.time < 54000) // 30 minute grace period to let the game get going
			var/time_to_stay = round((54000-world.time)/600)
			to_chat(user, "Шаттл на дозаправке. Повторите вызов через [time_to_stay] [PLUR_MINUTES_IN(time_to_stay)].")//may need to change "/600"
			return

	SSshuttle.shuttlealert(1)
	SSshuttle.incall()
	log_game("[key_name(user)] has called the shuttle.")
	message_admins("[key_name_admin(user)] вызывает шаттл. [ADMIN_JMP(user)]")
	SSshuttle.announce_crew_called.play()

	return

/proc/cancel_call_proc(mob/user)
	if ((!( SSticker ) || SSshuttle.location || SSshuttle.direction == 0))
		to_chat(user, "Консоль не отвечает.")
		return

	if (SSshuttle.alert == 1)
		to_chat(user, "Шаттл для смены экипажа отозвать нельзя.")
		return

	if(SSshuttle.timeleft() < 300)
		to_chat(user, "Шаттл близко. Отменять запрос уже поздно.")
		return

	if(SSshuttle.direction != -1 && SSshuttle.online) //check that shuttle isn't already heading to centcomm
		SSshuttle.recall()
		log_game("[key_name(user)] has recalled the shuttle.")
		message_admins("[key_name_admin(user)] отзывает шаттл. [ADMIN_JMP(user)]")

		if(timer_maint_revoke_id)
			deltimer(timer_maint_revoke_id)
			timer_maint_revoke_id = 0
		timer_maint_revoke_id = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(revoke_maint_all_access), FALSE), 600, TIMER_UNIQUE|TIMER_STOPPABLE) // Want to give them time to get out of maintenance.

		return 1
	return

/obj/machinery/computer/communications/proc/post_status(command, data1, data2)

	var/datum/radio_frequency/frequency = radio_controller.return_frequency(1435)

	if(!frequency) return

	var/datum/signal/status_signal = new
	status_signal.source = src
	status_signal.transmission_method = 1
	status_signal.data["command"] = command

	switch(command)
		if("message")
			status_signal.data["msg1"] = data1
			status_signal.data["msg2"] = data2
			log_admin("STATUS: [src.fingerprintslast] set status screen message with [src]: [data1] [data2]")
			//message_admins("STATUS: [user] set status screen with [PDA]. Message: [data1] [data2]")
		if("alert")
			status_signal.data["picture_state"] = data1

	frequency.post_signal(src, status_signal)


/obj/machinery/computer/communications/evac
	name = "Shuttle communications console"
	cases = list("консоль связи эвакуационного шаттла", "консоли связи эвакуационного шаттла", "консоли связи эвакуационного шаттла", "консоль связи эвакуационного шаттла", "консолью связи эвакуационного шаттла", "консоли связи эвакуационного шаттла")
	desc = "С этой консоли можно передавать оповещения и управлять дисплеями станции."
	icon_state = "erokez"
	state_broken_preset = "erokezb"
	state_nopower_preset = "erokez0"
