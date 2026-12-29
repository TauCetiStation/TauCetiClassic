/obj/machinery/computer/secure_data//TODO:SANITY
	name = "Security Records"
	cases = list("консоль досье СБ", "консоли досье СБ", "консоли досье СБ", "консоль досье СБ", "консолью досье СБ", "консоли досье СБ")
	gender = FEMALE
	desc = "Позволяет просматривать и редактировать досье службы безопасности на членов экипажа."
	icon_state = "security"
	light_color = "#a91515"
	req_one_access = list(access_security, access_forensics_lockers)
	circuit = /obj/item/weapon/circuitboard/secure_data
	allowed_checks = ALLOWED_CHECK_NONE
	var/obj/item/weapon/card/id/scan = null
	var/authenticated = null
	var/rank = null
	var/screen = null
	var/datum/data/record/active1 = null
	var/datum/data/record/active2 = null
	var/a_id = null
	var/temp = null
	var/can_change_id = 0
	var/list/Perp
	var/tempname = null
	//Sorting Variables
	var/sortBy = "name"
	var/order = 1 // -1 = Descending - 1 = Ascending
	var/static/icon/mugshot = icon('icons/obj/mugshot.dmi', "background") //records photo background
	var/next_print = 0
	var/docname

/obj/machinery/computer/secure_data/attackby(obj/item/O, user)
	if(istype(O, /obj/item/weapon/card/id) && !scan)
		usr.drop_from_inventory(O, src)
		O.loc = src
		scan = O
		to_chat(user, "Вы вставляете карту «[scan.get_id_label_ru()]».")
	else
		..()

//Someone needs to break down the dat += into chunks instead of long ass lines.
/obj/machinery/computer/secure_data/ui_interact(mob/user)
	if (!SSmapping.has_level(z))
		to_chat(user, "<span class='warning'><b>Невозможно установить соединение.</b></span> Вы слишком далеко от станции!")
		return
	var/dat
	if (temp)
		dat = "<TT>[temp]</TT><BR><BR><A href='byond://?src=\ref[src];choice=Clear Screen'>Очистить экран</A>"
	else
		dat = "ID-карта: <A href='byond://?src=\ref[src];choice=Confirm Identity'>[scan ? "[scan.get_id_label_ru()]" : "----------"]</A><HR>"
		if (authenticated)
			switch(screen)
				if(1.0)
					dat += {"
						<p style='text-align:center;'>"}
					dat += "<A href='byond://?src=\ref[src];choice=Search Records'>Поиск по записям</A><BR>"
					dat += "<A href='byond://?src=\ref[src];choice=New Record (General)'>Создать запись</A><BR>"
					dat += {"
						</p>
						<table style="text-align:center;" cellspacing="0" width="100%">
						<tr>
						<th>Записи:</th>
						</tr>
						</table>
						<table style="text-align:center;" border="1" cellspacing="0" width="100%">
						<tr>
						<th><A href='byond://?src=\ref[src];choice=Sorting;sort=name'>Имя</A></th>
						<th><A href='byond://?src=\ref[src];choice=Sorting;sort=id'>ID</A></th>
						<th><A href='byond://?src=\ref[src];choice=Sorting;sort=rank'>Должность</A></th>
						<th><A href='byond://?src=\ref[src];choice=Sorting;sort=fingerprint'>Отпечатки</A></th>
						<th>Уголовный статус</th>
						</tr>"}
					if(!isnull(data_core.general))
						for(var/datum/data/record/R in sortRecord(data_core.general, sortBy, order))
							var/crimstat = ""
							for(var/datum/data/record/E in data_core.security)
								if ((E.fields["name"] == R.fields["name"] && E.fields["id"] == R.fields["id"]))
									crimstat = E.fields["criminal"]
							var/background
							switch(crimstat)
								if("*Arrest*")
									background = "'bgbad'"
								if("Incarcerated")
									background = "'bgorange'"
								if("Paroled")
									background = "'bgorange'"
								if("Released")
									background = "'bgblue'"
								if("None")
									background = "'bggood'"
								if("")
									background = "''"
									crimstat = "Нет досье"
							dat += "<tr class=[background]><td><A href='byond://?src=\ref[src];choice=Browse Record;d_rec=\ref[R]'>[R.fields["name"]]</a></td>"
							dat += "<td>[R.fields["id"]]</td>"
							dat += "<td>[job_title_ru(R.fields["rank"])]</td>"
							dat += "<td>[record_text_ru(R.fields["fingerprint"])]</td>"
							dat += "<td>[criminal_status_ru(crimstat)]</td></tr>"
						dat += "</table><hr width='75%' />"
					dat += "<A href='byond://?src=\ref[src];choice=Record Maintenance'>Управление записями</A><br><br>"
					dat += "<A href='byond://?src=\ref[src];choice=Log Out'>Выйти</A>"
				if(2.0)
					dat += "<B>Управление записями</B><HR>"
					dat += "<BR><A href='byond://?src=\ref[src];choice=Delete All Records'>Удалить все записи</A><BR><BR><A href='byond://?src=\ref[src];choice=Return'>Назад</A>"
				if(3.0)
					dat += "<CENTER><B>Досье СБ</B></CENTER><BR>"
					if ((istype(active1, /datum/data/record) && data_core.general.Find(active1)))
						if(istype(active1.fields["photo_f"], /icon))
							var/icon/front = active1.fields["photo_f"]
							front.Blend(mugshot,ICON_UNDERLAY,1,1)
							user << browse_rsc(front, "front.png")
						if(istype(active1.fields["photo_s"], /icon))
							var/icon/side = active1.fields["photo_s"]
							side.Blend(mugshot,ICON_UNDERLAY,1,1)
							user << browse_rsc(side, "side.png")
						dat += "<style>img.nearest { -ms-interpolation-mode:nearest-neighbor }</style><table><tr><td>	\
							Имя: <A href='byond://?src=\ref[src];choice=Edit Field;field=name'>[active1.fields["name"]]</A><BR> \
							ID: [active1.fields["id"]]<BR>\n	\
							Пол: <A href='byond://?src=\ref[src];choice=Edit Field;field=sex'>[record_status_ru(active1.fields["sex"])]</A><BR>\n	\
							Возраст: <A href='byond://?src=\ref[src];choice=Edit Field;field=age'>[record_text_ru(active1.fields["age"])]</A><BR>\n	\
							Родная система: [record_text_ru(active1.fields["home_system"])]<BR>\n	\
							Гражданство: [record_text_ru(active1.fields["citizenship"])]<BR>\n	\
							Фракция: [record_text_ru(active1.fields["faction"])]<BR>\n	\
							Религия: [record_text_ru(active1.fields["religion"])]<BR>\n	\
							Должность: <A href='byond://?src=\ref[src];choice=Edit Field;field=rank'>[job_title_ru(active1.fields["rank"])]</A><BR>\n	\
							Хеш отпечатка: <A href='byond://?src=\ref[src];choice=Edit Field;field=fingerprint'>[record_text_ru(active1.fields["fingerprint"])]</A><BR>\n	\
							Номер счёта для страховки: [record_text_ru(active1.fields["insurance_account_number"])]<BR>\n \
							Страховка: [record_text_ru(insurance_label_ru(active1.fields["insurance_type"]))]<BR>\n \
							Физическое состояние: [record_status_ru(active1.fields["p_stat"])]<BR>\n	\
							Психическое состояние: [record_status_ru(active1.fields["m_stat"])]<BR></td>	\
							<td align = center valign = top>Фото:<br><img src=front.png height=80 width=80 border=4 class=nearest>	\
							<img src=side.png height=80 width=80 border=4 class=nearest><BR>\n	\
							Загрузить новое фото: <A href='byond://?src=\ref[src];choice=Edit Field;field=photo_f'>анфас</A> <A href='byond://?src=\ref[src];choice=Edit Field;field=photo_s'>в профиль</A></td></tr></table>"
					else
						dat += "<B>Общая запись не найдена.</B><BR>"
					if ((istype(active2, /datum/data/record) && data_core.security.Find(active2)))
						dat += text(
							"<BR>\n<CENTER><B>Сведения СБ</B></CENTER><BR>\nУголовный статус: <A href='byond://?src=\ref[src];choice=Edit Field;field=criminal'>[]</A><BR>\n<BR>\nМелкие правонарушения: <A href='byond://?src=\ref[src];choice=Edit Field;field=mi_crim'>[]</A><BR>\nПодробности: <A href='byond://?src=\ref[src];choice=Edit Field;field=mi_crim_d'>[]</A><BR>\n<BR>\nТяжкие преступления: <A href='byond://?src=\ref[src];choice=Edit Field;field=ma_crim'>[]</A><BR>\nПодробности: <A href='byond://?src=\ref[src];choice=Edit Field;field=ma_crim_d'>[]</A><BR>\n<BR>\nВажные примечания:<BR>\n\t<A href='byond://?src=\ref[src];choice=Edit Field;field=notes'>[]</A><BR>\n<BR>\n<CENTER><B>Журнал и комментарии</B></CENTER><HR>",
							criminal_status_ru(active2.fields["criminal"]),
							record_text_ru(active2.fields["mi_crim"]),
							record_text_ru(active2.fields["mi_crim_d"]),
							record_text_ru(active2.fields["ma_crim"]),
							record_text_ru(active2.fields["ma_crim_d"]),
							record_text_ru(decode(active2.fields["notes"]))
						)
						var/counter = 1
						while(active2.fields["com_[counter]"])
							dat += "[active2.fields["com_[counter]"]]<BR><A href='byond://?src=\ref[src];choice=Delete Entry;del_c=[counter]'>Удалить комментарий</A><HR>"
							counter++
						dat += "<A href='byond://?src=\ref[src];choice=Add Entry'>Добавить комментарий</A><BR>"
						dat += "<A href='byond://?src=\ref[src];choice=Delete Record (Security)'>Удалить только досье СБ</A><BR>"
					else
						dat += "<B>Досье СБ не найдено.</B><BR>"
						dat += "<A href='byond://?src=\ref[src];choice=New Record (Security)'>Создать досье СБ</A><BR><BR>"
					dat += "\n<A href='byond://?src=\ref[src];choice=Delete Record (ALL)'>Удалить все записи о сотруднике</A><BR>\n<A href='byond://?src=\ref[src];choice=Print Record'>Распечатать запись</A><BR>\n<A href='byond://?src=\ref[src];choice=Print Photos'>Распечатать фотографии</A><BR>\n<A href='byond://?src=\ref[src];choice=Return'>Назад</A><BR>"
				if(4.0)
					if(!Perp.len)
						dat += "По запросу «[tempname]» ничего не найдено.<br><br><A href='byond://?src=\ref[src];choice=Return'>Назад</A>"
					else
						dat += {"
							<table style="text-align:center;" cellspacing="0" width="100%">
							<tr>					"}
						dat += "<th>Результаты поиска по запросу «[tempname]»</th>"
						dat += {"
							</tr>
							</table>
							<table style="text-align:center;" border="1" cellspacing="0" width="100%">
							<tr>
							<th>Имя</th>
							<th>ID</th>
							<th>Должность</th>
							<th>Отпечатки</th>
							<th>Уголовный статус</th>
							</tr>					"}
						for(var/i=1, i<=Perp.len, i += 2)
							var/crimstat = ""
							var/datum/data/record/R = Perp[i]
							if(istype(Perp[i+1],/datum/data/record))
								var/datum/data/record/E = Perp[i+1]
								crimstat = E.fields["criminal"]
							var/background
							switch(crimstat)
								if("*Arrest*")
									background = "'background-color:#DC143C;'"
								if("Incarcerated")
									background = "'background-color:#CD853F;'"
								if("Paroled")
									background = "'background-color:#CD853F;'"
								if("Released")
									background = "'background-color:#3BB9FF;'"
								if("None")
									background = "'background-color:#00FF7F;'"
								if("")
									background = "'background-color:#FFFFFF;'"
									crimstat = "Нет досье"
							dat += "<tr style=[background]><td><A href='byond://?src=\ref[src];choice=Browse Record;d_rec=\ref[R]'>[R.fields["name"]]</a></td>"
							dat += "<td>[R.fields["id"]]</td>"
							dat += "<td>[job_title_ru(R.fields["rank"])]</td>"
							dat += "<td>[record_text_ru(R.fields["fingerprint"])]</td>"
							dat += "<td>[criminal_status_ru(crimstat)]</td></tr>"
						dat += "</table><hr width='75%' />"
						dat += "<br><A href='byond://?src=\ref[src];choice=Return'>К списку записей</a>"
		else
			dat += "<A href='byond://?src=\ref[src];choice=Log In'>Войти</A>"

	var/datum/browser/popup = new(user, "secure_rec", "Досье СБ", 780, 500)
	popup.set_content("<TT>[dat]</TT>")
	popup.open()

/*Revised /N
I can't be bothered to look more of the actual code outside of switch but that probably needs revising too.
What a mess.*/
/obj/machinery/computer/secure_data/Topic(href, href_list)
	. = ..()
	if(!.)
		return

	if(!data_core.general.Find(active1))
		active1 = null
	if(!data_core.security.Find(active2))
		active2 = null

	switch(href_list["choice"])
// SORTING!
		if("Sorting")
			// Reverse the order if clicked twice
			if(sortBy == href_list["sort"])
				if(order == 1)
					order = -1
				else
					order = 1
			else
			// New sorting order!
				sortBy = href_list["sort"]
				order = initial(order)
//BASIC FUNCTIONS
		if("Clear Screen")
			temp = null

		if ("Return")
			screen = 1
			active1 = null
			active2 = null

		if("Confirm Identity")
			if(scan)
				if(ishuman(usr) && !usr.get_active_hand())
					usr.put_in_hands(scan)
				else
					scan.loc = get_turf(src)
				scan = null
				//Log Out
				authenticated = null
				screen = null
				active1 = null
				active2 = null
			else
				var/obj/item/I = usr.get_active_hand()
				if (istype(I, /obj/item/weapon/card/id))
					usr.drop_from_inventory(I, src)
					scan = I
					if(ishuman(usr))
						var/mob/living/carbon/human/H = usr
						H.sec_hud_set_ID()

		if("Log Out")
			authenticated = null
			screen = null
			active1 = null
			active2 = null

		if("Log In")
			if(isAI(usr))
				src.active1 = null
				src.active2 = null
				src.authenticated = usr.name
				src.rank = "AI"
				src.screen = 1
			else if(isrobot(usr))
				src.active1 = null
				src.active2 = null
				src.authenticated = usr.name
				var/mob/living/silicon/robot/R = usr
				src.rank = "[R.modtype] [R.braintype]"
				src.screen = 1
			else if (isobserver(usr))
				src.active1 = null
				src.active2 = null
				src.authenticated = "Centcomm Agent"
				src.rank = "Overseer"
				src.screen = 1
			else if (istype(scan, /obj/item/weapon/card/id))
				active1 = null
				active2 = null
				if(check_access(scan))
					authenticated = scan.registered_name
					rank = scan.assignment
					screen = 1
//RECORD FUNCTIONS
		if("Search Records")
			var/t1 = sanitize(input("Введите часть имени, ID, хеш отпечатка или должность на русском или английском языке. Не более пяти слов.", "Досье СБ", null, null) as text)
			if(!t1 || is_not_allowed(usr))
				return
			Perp = list()
			t1 = lowertext(t1)
			var/list/components = splittext(t1, " ")
			if(components.len > 5)
				return //Lets not let them search too greedily.
			for(var/datum/data/record/R in data_core.general)
				var/job_title = R.fields["rank"]
				var/temptext = lowertext("[R.fields["name"]] [R.fields["id"]] [R.fields["fingerprint"]] [job_title] [job_title_ru(job_title)]")
				for(var/i = 1, i<=components.len, i++)
					if(findtext(temptext,components[i]))
						var/list/prelist[2]
						prelist[1] = R
						Perp += prelist
						break
			for(var/i = 1, i<=Perp.len, i+=2)
				for(var/datum/data/record/E in data_core.security)
					var/datum/data/record/R = Perp[i]
					if ((E.fields["name"] == R.fields["name"] && E.fields["id"] == R.fields["id"]))
						Perp[i+1] = E
			tempname = t1
			screen = 4

		if("Record Maintenance")
			screen = 2
			active1 = null
			active2 = null

		if("Browse Record")
			var/datum/data/record/R = locate(href_list["d_rec"])
			var/S = locate(href_list["d_rec"])
			if(!data_core.general.Find(R))
				temp = "Запись не найдена."
			else
				for(var/datum/data/record/E in data_core.security)
					if ((E.fields["name"] == R.fields["name"] && E.fields["id"] == R.fields["id"]))
						S = E
				active1 = R
				active2 = S
				screen = 3
//PRINTING
		if("Print Record")
			if(next_print > world.time)
				return
			var/datum/data/record/record1 = null
			var/datum/data/record/record2 = null
			if (istype(active1, /datum/data/record) && data_core.general.Find(active1))
				record1 = active1
			if (istype(active2, /datum/data/record) && data_core.security.Find(active2))
				record2 = active2
			var/info = "<CENTER><B>Досье СБ</B></CENTER><BR>"
			if (record1)
				info += text(
					"Имя: [] ID: []<BR>\nПол: []<BR>\nВозраст: []<BR>\nХеш отпечатка: []<BR>\nФизическое состояние: []<BR>\nПсихическое состояние: []<BR>",
					record1.fields["name"],
					record1.fields["id"],
					record_status_ru(record1.fields["sex"]),
					record_text_ru(record1.fields["age"]),
					record_text_ru(record1.fields["fingerprint"]),
					record_status_ru(record1.fields["p_stat"]),
					record_status_ru(record1.fields["m_stat"])
				)
				docname = "Досье СБ ([record1.fields["name"]])"
			else
				info += "<B>Общая запись не найдена.</B><BR>"
				docname = "Досье СБ"
			if (record2)
				info += text(
					"<BR>\n<CENTER><B>Сведения СБ</B></CENTER><BR>\nУголовный статус: []<BR>\n<BR>\nМелкие правонарушения: []<BR>\nПодробности: []<BR>\n<BR>\nТяжкие преступления: []<BR>\nПодробности: []<BR>\n<BR>\nВажные примечания:<BR>\n\t[]<BR>\n<BR>\n<CENTER><B>Журнал и комментарии</B></CENTER><BR>",
					criminal_status_ru(record2.fields["criminal"]),
					record_text_ru(record2.fields["mi_crim"]),
					record_text_ru(record2.fields["mi_crim_d"]),
					record_text_ru(record2.fields["ma_crim"]),
					record_text_ru(record2.fields["ma_crim_d"]),
					record_text_ru(decode(record2.fields["notes"]))
				)
				var/counter = 1
				while(record2.fields["com_[counter]"])
					info += "[record2.fields["com_[counter]"]]<BR>"
					counter++
			else
				info += "<B>Досье СБ не найдено.</B><BR>"
			info += "</TT>"
			print_document(info, docname)
			next_print = world.time + 50
			updateUsrDialog()
		if("Print Photos")
			if(next_print > world.time)
				return
			if (istype(active1, /datum/data/record) && data_core.general.Find(active1))
				var/datum/data/record/photo = active1
				photo.fields["image"] = photo.fields["photo_f"]
				docname = "Фото из досье СБ"
				photo.fields["author"] = usr
				photo.fields["icon"] = icon('icons/obj/mugshot.dmi',"photo")
				photo.fields["small_icon"] = icon('icons/obj/mugshot.dmi',"small_photo")
				if(istype(active1.fields["photo_f"], /icon))
					print_photo(photo, docname)
				if(istype(active1.fields["photo_s"], /icon))
					photo.fields["image"] = active1.fields["photo_s"]
					print_photo(photo, docname)
				next_print = world.time + 50

//RECORD DELETE
		if("Delete All Records")
			temp = ""
			temp += "Удалить все досье службы безопасности?<br>"
			temp += "<a href='byond://?src=\ref[src];choice=Purge All Records'>Да</a><br>"
			temp += "<a href='byond://?src=\ref[src];choice=Clear Screen'>Нет</a>"

		if("Purge All Records")
			for(var/datum/data/record/R in data_core.security)
				qdel(R)
			temp = "Все досье СБ удалены."

		if("Add Entry")
			if(!istype(active2, /datum/data/record))
				return
			var/a2 = active2
			var/t1 = sanitize(input("Введите комментарий.", "Досье СБ", null, null)  as message)
			if ((!( t1 ) || !( authenticated ) || usr.incapacitated() || (!Adjacent(usr) && !issilicon(usr) && !isobserver(usr)) || active2 != a2))
				return FALSE
			if(scan)
				add_record(scan, active2, t1)
			else
				add_record(usr, active2, t1)

		if("Delete Record (ALL)")
			if(active1)
				temp = "<h5>Удалить общую запись, медицинскую карту и досье СБ этого сотрудника?</h5>"
				temp += "<a href='byond://?src=\ref[src];choice=Delete Record (ALL) Execute'>Да</a><br>"
				temp += "<a href='byond://?src=\ref[src];choice=Clear Screen'>Нет</a>"

		if("Delete Record (Security)")
			if(active2)
				temp = "<h5>Удалить только досье СБ этого сотрудника?</h5>"
				temp += "<a href='byond://?src=\ref[src];choice=Delete Record (Security) Execute'>Да</a><br>"
				temp += "<a href='byond://?src=\ref[src];choice=Clear Screen'>Нет</a>"

		if("Delete Entry")
			if ((istype(active2, /datum/data/record) && active2.fields["com_[href_list["del_c"]]"]))
				active2.fields["com_[href_list["del_c"]]"] = "<B>Удалено</B>"
//RECORD CREATE
		if("New Record (Security)")
			if ((istype(active1, /datum/data/record) && !( istype(active2, /datum/data/record) )))
				active2 = CreateSecurityRecord(active1.fields["name"], active1.fields["id"])
				screen = 3

		if("New Record (General)")
			active1 = CreateGeneralRecord() // todo: datacore.manifest_inject or scaner (Identity Analyser)
			active2 = null

//FIELD FUNCTIONS
		if("Edit Field")
			if(is_not_allowed(usr))
				return
			var/a1 = active1
			var/a2 = active2
			switch(href_list["field"])
				if("name")
					if(istype(active1, /datum/data/record))
						var/t1 = sanitize(input("Введите имя.", "Досье СБ", input_default(active1.fields["name"]), null)  as text)
						if(!t1 || active1 != a1)
							return FALSE
						active1.fields["name"] = t1
				if("fingerprint")
					if(istype(active1, /datum/data/record))
						var/t1 = sanitize(input("Введите хеш отпечатка пальца.", "Досье СБ", input_default(active1.fields["fingerprint"]), null)  as text)
						if(!t1 || active1 != a1 || t1 == active1.fields["fingerprint"])
							return FALSE

						active1.fields["fingerprint"] = t1
						active1.fields["insurance_account_number"] = 0
						active1.fields["insurance_type"] = INSURANCE_NONE

				if("sex")
					if(istype(active1, /datum/data/record))
						if(active1.fields["sex"] == "Male")
							active1.fields["sex"] = "Female"
						else
							active1.fields["sex"] = "Male"
				if("age")
					if(istype(active1, /datum/data/record))
						var/t1 = input("Введите возраст.", "Досье СБ", active1.fields["age"], null)  as num
						if(!t1 || active1 != a1)
							return FALSE
						active1.fields["age"] = t1
				if("mi_crim")
					if(istype(active2, /datum/data/record))
						var/t1 = sanitize(input("Перечислите мелкие правонарушения.", "Досье СБ", input_default(active2.fields["mi_crim"]), null)  as text)
						if (!t1 || active2 != a2)
							return FALSE
						active2.fields["mi_crim"] = t1
				if("mi_crim_d")
					if(istype(active2, /datum/data/record))
						var/t1 = sanitize(input("Опишите мелкие правонарушения.", "Досье СБ", input_default(active2.fields["mi_crim_d"]), null)  as message)
						if (!t1 || active2 != a2)
							return FALSE
						active2.fields["mi_crim_d"] = t1
				if("ma_crim")
					if(istype(active2, /datum/data/record))
						var/t1 = sanitize(input("Перечислите тяжкие преступления.", "Досье СБ", input_default(active2.fields["ma_crim"]), null)  as text)
						if (!t1 || active2 != a2)
							return FALSE
						active2.fields["ma_crim"] = t1
				if("ma_crim_d")
					if (istype(active2, /datum/data/record))
						var/t1 = sanitize(input("Опишите тяжкие преступления.", "Досье СБ", input_default(active2.fields["ma_crim_d"]), null)  as message)
						if(!t1 || active2 != a2)
							return FALSE
						active2.fields["ma_crim_d"] = t1
				if("notes")
					if(istype(active2, /datum/data/record))
						var/t1 = sanitize(input("Введите примечания.", "Досье СБ", input_default(active2.fields["notes"]), null)  as message)
						if (!t1 || active2 != a2)
							return FALSE
						active2.fields["notes"] = t1
				if("criminal")
					if(istype(active2, /datum/data/record))
						if(scan)
							change_criminal_status(usr, scan, null, active2, TRUE, src)
						else
							change_criminal_status(usr, usr, null, active2, TRUE, src)
				if("rank")
					var/list/L = list( "Head of Personnel", "Captain", "AI" )
					//This was so silly before the change. Now it actually works without beating your head against the keyboard. /N
					if((istype(active1, /datum/data/record) && L.Find(rank)))
						temp = "<h5>Должность:</h5>"
						temp += "<ul>"
						for(var/rank in SSjob.GetHumanJobs())
							temp += "<li><a href='byond://?src=\ref[src];choice=Change Rank;rank=[rank]'>[job_title_ru(rank)]</a></li>"
						temp += "</ul>"
					else
						tgui_alert(usr, "Ваша должность не позволяет менять это поле.")
				if("species")
					if (istype(active1, /datum/data/record))
						var/t1 = sanitize(input("Укажите вид.", "Общие записи", input_default(active1.fields["species"]), null) as message)
						if(!t1 || is_not_allowed(usr) || (active1 != a1))
							return FALSE
						active1.fields["species"] = t1
				if("photo_f")
					if(istype(active1, /datum/data/record))
						if(active1 != a1)
							return FALSE
						var/icon/photo = get_photo(usr)
						if(!photo)
							return FALSE
						qdel(active1.fields["photo_f"])
						active1.fields["photo_f"] = photo
				if("photo_s")
					if(istype(active1, /datum/data/record))
						if(active1 != a1)
							return FALSE
						var/icon/photo = get_photo(usr)
						if(!photo)
							return FALSE
						qdel(active1.fields["photo_s"])
						active1.fields["photo_s"] = photo
//TEMPORARY MENU FUNCTIONS
		else//To properly clear as per clear screen.
			temp=null
			switch(href_list["choice"])
				if ("Change Rank")
					if (active1)
						active1.fields["rank"] = href_list["rank"]
						if(href_list["rank"] in SSjob.GetHumanJobs())
							active1.fields["real_rank"] = href_list["real_rank"]

				if ("Delete Record (Security) Execute")
					if (active2)
						qdel(active2)

				if ("Delete Record (ALL) Execute")
					if (active1)
						for(var/datum/data/record/R in data_core.medical)
							if ((R.fields["name"] == active1.fields["name"] || R.fields["id"] == active1.fields["id"]))
								qdel(R)
						qdel(active1)
					if (active2)
						qdel(active2)
				else
					temp = "Эта функция временно недоступна."

	updateUsrDialog()

/obj/machinery/computer/secure_data/proc/is_not_allowed(mob/user)
	return !src.authenticated || user.incapacitated()|| (!Adjacent(usr) && !issilicon(usr) && !isobserver(usr))

/obj/machinery/computer/secure_data/proc/get_photo(mob/user)
	var/icon/I = null
	var/obj/item/weapon/photo/P = null
	if(issilicon(user))
		var/mob/living/silicon/S = user
		if(!S.aiCamera)
			return null
		var/datum/picture/selection = S.aiCamera.selectpicture()
		if(selection)
			P = new()
			P.construct(selection)
			I = P.img
			qdel(P)
	else if(istype(user.get_active_hand(), /obj/item/weapon/photo))
		P = user.get_active_hand()
		I = P.img
		user.drop_from_inventory(P)
		qdel(P)
	return I

/obj/machinery/computer/secure_data/emp_act(severity)
	if(stat & (BROKEN|NOPOWER))
		..(severity)
		return

	for(var/datum/data/record/R in data_core.security)
		if(prob(10/severity))
			switch(rand(1,6))
				if(1)
					R.fields["name"] = "[pick(pick(first_names_male), pick(first_names_female))] [pick(last_names)]"
				if(2)
					R.fields["sex"]	= pick("Male", "Female")
				if(3)
					R.fields["age"] = rand(5, 85)
				if(4)
					R.fields["criminal"] = pick("None", "*Arrest*", "Incarcerated", "Paroled", "Released")
				if(5)
					R.fields["p_stat"] = pick("*SSD*", "Active", "Physically Unfit", "Disabled")
				if(6)
					R.fields["m_stat"] = pick("*Insane*", "*Unstable*", "*Watch*", "Stable")
			continue

		else if(prob(1))
			qdel(R)
			continue

	..(severity)

/obj/machinery/computer/secure_data/detective_computer
	icon = 'icons/obj/computer.dmi'
	icon_state = "messyfiles"
