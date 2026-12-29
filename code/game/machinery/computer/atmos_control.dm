/obj/item/weapon/circuitboard/atmoscontrol
	name = "Central Atmospherics Computer Circuitboard"
	cases = list("плата центральной консоли управления атмосферой", "платы центральной консоли управления атмосферой", "плате центральной консоли управления атмосферой", "плату центральной консоли управления атмосферой", "платой центральной консоли управления атмосферой", "плате центральной консоли управления атмосферой")
	gender = FEMALE
	build_path = /obj/machinery/computer/atmoscontrol

/obj/machinery/computer/atmoscontrol
	name = "Central Atmospherics Computer"
	cases = list("центральная консоль управления атмосферой", "центральной консоли управления атмосферой", "центральной консоли управления атмосферой", "центральную консоль управления атмосферой", "центральной консолью управления атмосферой", "центральной консоли управления атмосферой")
	gender = FEMALE
	icon = 'icons/obj/computer.dmi'
	icon_state = "computer_generic"
	light_color = "#00b000"
	circuit = /obj/item/weapon/circuitboard/atmoscontrol
	req_access = list(access_ce)
	allowed_checks = ALLOWED_CHECK_NONE

	var/obj/machinery/alarm/current
	var/overridden = FALSE //not set yet, can't think of a good way to do it
	required_skills = list(/datum/skill/atmospherics = SKILL_LEVEL_TRAINED)

/obj/machinery/computer/atmoscontrol/ui_interact(mob/user)
	if(allowed(user)) // this is very strange when you know, that this var will be set everytime someone opens with and without access and interfere with each other... but maybe i don't understand smth.
		overridden = TRUE
	else if(!emagged)
		overridden = FALSE

	var/dat = "<a href='byond://?src=\ref[src]&reset=1'>Главное меню</a><hr>"

	if(current)
		dat += specific()
	else
		for(var/obj/machinery/alarm/alarm in alarm_list)
			if(alarm.hidden_from_console)
				continue
			var/color
			switch(max(alarm.danger_level, alarm.alarm_area.atmosalm))
				if (1)
					color = "average"
				if (2)
					color = "bad"
			dat += "<a class='[color]' href='byond://?src=\ref[src]&alarm=\ref[alarm]'>[alarm.atmos_control_label()]</a><br/>"

	var/datum/browser/popup = new(user, "atmoscontrol", C_CASE(src, NOMINATIVE_CASE))
	popup.set_content(dat)
	popup.open()

/obj/machinery/computer/atmoscontrol/emag_act(mob/user)
	if(emagged)
		return FALSE
	user.visible_message("<span class='red'>[user] проводит подозрительной картой по считывателю консоли. Экран вспыхивает!</span>",
			             "<span class='red'>Вы проводите картой по считывателю консоли. Экран вспыхивает, и вы получаете полный доступ.</span>",
			             "Слышно, как по считывателю проводят картой. Раздаётся электронная трель.")

	emagged = TRUE
	overridden = TRUE
	return TRUE

/obj/machinery/alarm/proc/atmos_control_label()
	if(alarm_area && name == "[alarm_area.name] Air Alarm")
		return "[C_CASE(alarm_area, NOMINATIVE_CASE)] — датчик атмосферы"
	return name

// Match the default network names assigned in alarm.dm. Leave custom names alone.
/obj/machinery/alarm/proc/atmos_device_label(device_name, default_type, label)
	var/prefix = "[alarm_area.name] [default_type] #"
	if(findtextEx(device_name, prefix) == 1)
		var/device_number = copytext(device_name, length(prefix) + 1)
		if("[text2num(device_number)]" == device_number)
			return "[C_CASE(alarm_area, NOMINATIVE_CASE)] — [label] №[device_number]"
	return device_name

/obj/machinery/alarm/proc/return_status()
	var/turf/location = get_turf(src)
	var/datum/gas_mixture/environment = location.return_air()
	var/total = environment.gas["oxygen"] + environment.gas["carbon_dioxide"] + environment.gas["phoron"] + environment.gas["nitrogen"]
	var/output = "<b>Состояние воздуха</b><br>"

	if(total == 0)
		output += "<span class='red'><b>Не удалось взять пробу воздуха для анализа.</b></span>"
		return output

	output += {"
<style>
.dl0 { color: green; }
.dl1 { color: orange; }
.dl2 { color: red; font-weght: bold;}
</style>
"}

	var/partial_pressure = R_IDEAL_GAS_EQUATION * environment.temperature / environment.volume

	var/list/current_settings = TLV["pressure"]
	var/environment_pressure = environment.return_pressure()
	var/pressure_dangerlevel = get_danger_level(environment_pressure, current_settings)

	current_settings = TLV["oxygen"]
	var/oxygen_dangerlevel = get_danger_level(environment.gas["oxygen"] * partial_pressure, current_settings)
	var/oxygen_percent = environment.gas["oxygen"] ? round(environment.gas["oxygen"] / total * 100, 2) : 0

	current_settings = TLV["carbon dioxide"]
	var/co2_dangerlevel = get_danger_level(environment.gas["carbon_dioxide"] * partial_pressure, current_settings)
	var/co2_percent = environment.gas["carbon_dioxide"] ? round(environment.gas["carbon_dioxide"] / total * 100, 2) : 0

	current_settings = TLV["phoron"]
	var/phoron_dangerlevel = get_danger_level(environment.gas["phoron"] * partial_pressure, current_settings)
	var/phoron_percent = environment.gas["phoron"] ? round(environment.gas["phoron"] / total * 100, 2) : 0

	current_settings = TLV["other"]
	var/other_moles = 0
	for(var/g in trace_gas)
		other_moles += environment.gas[g] // this is only going to be used in a partial pressure calc, so we don't need to worry about group_multiplier here.
	var/other_dangerlevel = get_danger_level(other_moles * partial_pressure, current_settings)

	current_settings = TLV["temperature"]
	var/temperature_dangerlevel = get_danger_level(environment.temperature, current_settings)

	output += {"
Давление: <span class='dl[pressure_dangerlevel]'>[environment_pressure]</span> кПа<br>
Кислород: <span class='dl[oxygen_dangerlevel]'>[oxygen_percent]</span>%<br>
Углекислый газ: <span class='dl[co2_dangerlevel]'>[co2_percent]</span>%<br>
Токсины: <span class='dl[phoron_dangerlevel]'>[phoron_percent]</span>%<br>
"}

	if (other_dangerlevel == 2)
		output += "Внимание! <span class='dl2'>Высокая концентрация неизвестных частиц.</span><br>"
	else if (other_dangerlevel == 1)
		output += "Внимание! <span class='dl1'>Низкая концентрация неизвестных частиц.</span><br>"

	output += "Температура: <span class='dl[temperature_dangerlevel]'>[environment.temperature]</span> К ([round(environment.temperature - T0C, 0.1)] °C)<br>"

	//'Local Status' should report the LOCAL status, damnit.
	output += "Показания датчика: "
	switch(max(pressure_dangerlevel, oxygen_dangerlevel, co2_dangerlevel, phoron_dangerlevel, other_dangerlevel, temperature_dangerlevel))
		if(2)
			output += "<span class='dl2'>ОПАСНО! Включите подачу воздуха из баллона.</span><br>"
		if(1)
			output += "<span class='dl1'>Внимание</span><br>"
		if(0)
			output += "<span class='dl0'>В норме</span><br>"

	output += "Состояние помещения: "
	if(alarm_area.atmosalm)
		output += "<span class='dl1'>Атмосферная тревога</span>"
	else if (alarm_area.fire)
		output += "<span class='dl1'>Пожарная тревога</span>"
	else
		output += "Тревог нет"

	return output

/obj/machinery/computer/atmoscontrol/proc/specific()
	if(!current)
		return ""
	var/dat = "<h3>[current.atmos_control_label()]</h3><hr>"
	dat += current.return_status()
	if(current.remote_control || overridden)
		dat += "<hr>[return_controls()]"
	return dat

//a bunch of this is copied from atmos alarms
/obj/machinery/computer/atmoscontrol/Topic(href, href_list)
	. = ..()
	if(!.)
		return
	if(href_list["reset"])
		current = null
	if(href_list["alarm"])
		current = locate(href_list["alarm"])
		if(href_list["command"])
			var/device_id = href_list["id_tag"]
			switch(href_list["command"])
				if(
					"power",
					"adjust_external_pressure",
					"checks",
					"co2_scrub",
					"tox_scrub",
					"n2o_scrub",
					"panic_siphon",
					"scrubbing"
				)
					current.send_signal(device_id, list (href_list["command"] = text2num(href_list["val"])))
					updateUsrDialog()
				//if("adjust_threshold") //was a good idea but required very wide window
				if("set_threshold")
					var/env = href_list["env"]
					var/threshold = text2num(href_list["var"])
					var/list/selected = current.TLV[env]
					var/static/list/thresholds = list("нижний аварийный порог", "нижний порог предупреждения", "верхний порог предупреждения", "верхний аварийный порог")
					var/static/list/parameters = list("temperature" = "Температура", "pressure" = "Давление", "oxygen" = "Кислород", "carbon dioxide" = "Углекислый газ", "phoron" = "Форон", "other" = "Прочие газы")
					var/newval = input("[parameters[env] || env]. Укажите [thresholds[threshold]].", "Пороги срабатывания", selected[threshold]) as num|null

					if (isnull(newval) || !..() || (current.locked && issilicon(usr)))
						return FALSE

					if (newval < 0)
						selected[threshold] = -1.0
					else if (env=="temperature" && newval > 5000)
						selected[threshold] = 5000
					else if (env=="pressure" && newval>50*ONE_ATMOSPHERE)
						selected[threshold] = 50*ONE_ATMOSPHERE
					else if (env!="temperature" && env != "pressure" && newval > 200)
						selected[threshold] = 200
					else
						newval = round(newval, 0.01)
						selected[threshold] = newval

					if(threshold == 1)
						if(selected[1] > selected[2])
							selected[2] = selected[1]
						if(selected[1] > selected[3])
							selected[3] = selected[1]
						if(selected[1] > selected[4])
							selected[4] = selected[1]

					if(threshold == 2)
						if(selected[1] > selected[2])
							selected[1] = selected[2]
						if(selected[2] > selected[3])
							selected[3] = selected[2]
						if(selected[2] > selected[4])
							selected[4] = selected[2]

					if(threshold == 3)
						if(selected[1] > selected[3])
							selected[1] = selected[3]
						if(selected[2] > selected[3])
							selected[2] = selected[3]
						if(selected[3] > selected[4])
							selected[4] = selected[3]

					if(threshold == 4)
						if(selected[1] > selected[4])
							selected[1] = selected[4]
						if(selected[2] > selected[4])
							selected[2] = selected[4]
						if(selected[3] > selected[4])
							selected[3] = selected[4]

					//Sets the temperature the built-in heater/cooler tries to maintain.
					if(env == "temperature")
						if(current.target_temperature < selected[2])
							current.target_temperature = selected[2]
						if(current.target_temperature > selected[3])
							current.target_temperature = selected[3]

					updateUsrDialog()
			return

		if(href_list["screen"])
			current.screen = text2num(href_list["screen"])
			updateUsrDialog()
			return

		//commenting this out because it causes compile errors
		//I tried fixing it but wasn't sucessful.
		//if(href_list["atmos_unlock"])
		//	switch(href_list["atmos_unlock"])
		//		if("0")
		//			current.alarm_area.air_doors_close()
		//		if("1")
		//			current.alarm_area.air_doors_open()

		if(href_list["atmos_alarm"])
			if (current.alarm_area.atmosalert(2))
				current.apply_danger_level(2)

			updateUsrDialog()
			current.update_icon()
			return

		if(href_list["atmos_reset"])
			if (current.alarm_area.atmosalert(0))
				current.apply_danger_level(0)

			updateUsrDialog()
			current.update_icon()
			return

		if(href_list["mode"])
			current.mode = text2num(href_list["mode"])
			current.apply_mode()
			updateUsrDialog()
			return

	updateUsrDialog()

//copypasta from alarm code, changed to work with this without derping hard
//---START COPYPASTA----

/obj/machinery/computer/atmoscontrol/proc/return_controls()
	var/output = ""//"<B>[alarm_zone] Air [name]</B><HR>"

	switch(current.screen)
		if (AALARM_SCREEN_MAIN)
			if(current.alarm_area.atmosalm)
				output += {"<a href='byond://?src=\ref[src];alarm=\ref[current];atmos_reset=1'>Сбросить атмосферную тревогу</a><hr>"}
			else
				output += {"<a href='byond://?src=\ref[src];alarm=\ref[current];atmos_alarm=1'>Объявить атмосферную тревогу</a><hr>"}

			output += {"
<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_SCRUB]'>Управление воздухоочистителями</a><br>
<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_VENT]'>Управление вентиляцией</a><br>
<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_MODE]'>Выбрать режим работы</a><br>
<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_SENSORS]'>Настроить датчики</a><br>
<HR>
"}
			if (current.mode == AALARM_MODE_PANIC)
				output += "<span class='red'><B>ИДЁТ АВАРИЙНАЯ ОТКАЧКА ВОЗДУХА</B></span><br><A href='byond://?src=\ref[src];alarm=\ref[current];mode=[AALARM_MODE_SCRUBBING]'>Остановить откачку</A>"
			else
				output += "<A class='red' href='byond://?src=\ref[src];alarm=\ref[current];mode=[AALARM_MODE_PANIC]'><B>НАЧАТЬ АВАРИЙНУЮ ОТКАЧКУ ВОЗДУХА</B></A>"

			output += "<br><br>Герметизация помещения: <a href='byond://?src=\ref[src];alarm=\ref[current];atmos_unlock=[current.alarm_area.air_doors_activated]'>[current.alarm_area.air_doors_activated ? "<b>ВКЛЮЧЕНА</b>" : "Выключена"]</a>"
		if (AALARM_SCREEN_VENT)
			var/sensor_data = ""
			if(current.alarm_area.air_vent_names.len)
				for(var/id_tag in current.alarm_area.air_vent_names)
					var/long_name = current.atmos_device_label(current.alarm_area.air_vent_names[id_tag], "Vent Pump", "вентиляционный насос")
					var/list/data = current.alarm_area.air_vent_info[id_tag]
					var/state = ""
					if(!data)
						state = "<span class='red'> — устройство не найдено!</span>"
						data = list("external" = 0) //for "0" instead of empty string
					else if (data["timestamp"] + AALARM_REPORT_TIMEOUT < world.time)
						state = "<span class='red'> — нет ответа!</span>"
					sensor_data += {"
<B>[long_name]</B>[state]<BR>
<B>Питание:</B>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=power;val=[!data["power"]]'>[data["power"]?"вкл.":"выкл."]</A>
<BR>
<B>Контроль давления:</B>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=checks;val=[data["checks"]^1]' [(data["checks"]&1)?"style='font-weight:bold;'":""]>внешнего</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=checks;val=[data["checks"]^2]' [(data["checks"]&2)?"style='font-weight:bold;'":""]>внутреннего</A>
<BR>
<B>Предел внешнего давления:</B>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=-1000'>-</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=-100'>-</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=-10'>-</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=-1'>-</A>
[data["external"]]
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=+1'>+</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=+10'>+</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=+100'>+</A>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=adjust_external_pressure;val=+1000'>+</A>
<BR>
"}
					if (data["direction"] == "siphon")
						sensor_data += {"
<B>Направление:</B>
откачка
<BR>
"}
					sensor_data += {"<HR>"}
			else
				sensor_data = "Нет подключённых вентиляционных насосов.<BR>"
			output = {"<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_MAIN]'>Главное меню</a><br>[sensor_data]"}
		if (AALARM_SCREEN_SCRUB)
			var/sensor_data = ""
			if(current.alarm_area.air_scrub_names.len)
				for(var/id_tag in current.alarm_area.air_scrub_names)
					var/long_name = current.atmos_device_label(current.alarm_area.air_scrub_names[id_tag], "Air Scrubber", "воздухоочиститель")
					var/list/data = current.alarm_area.air_scrub_info[id_tag]
					var/state = ""
					if(!data)
						state = "<span class='red'> — устройство не найдено!</span>"
						data = list("external" = 0) //for "0" instead of empty string
					else if (data["timestamp"]+AALARM_REPORT_TIMEOUT < world.time)
						state = "<span class='red'> — нет ответа!</span>"

					sensor_data += {"
<B>[long_name]</B>[state]<BR>
<B>Питание:</B>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=power;val=[!data["power"]]'>[data["power"]?"вкл.":"выкл."]</A><BR>
<B>Режим:</B>
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=scrubbing;val=[!data["scrubbing"]]'>[data["scrubbing"]?"очистка":"откачка"]</A><BR>
"}

					if(data["scrubbing"])
						sensor_data += {"
<B>Фильтрация:</B>
Углекислый газ
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=co2_scrub;val=[!data["filter_co2"]]'>[data["filter_co2"]?"вкл.":"выкл."]</A>;
Токсины
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=tox_scrub;val=[!data["filter_phoron"]]'>[data["filter_phoron"]?"вкл.":"выкл."]</A>;
Закись азота
<A href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=n2o_scrub;val=[!data["filter_n2o"]]'>[data["filter_n2o"]?"вкл.":"выкл."]</A>
<BR>
"}
					sensor_data += {"
<B>Аварийная откачка:</B> [data["panic"]?"<span class='red'><B>ВКЛЮЧЕНА</B></span>":""]
<A [data["panic"]? null :" class='red'" ] href='byond://?src=\ref[src];alarm=\ref[current];id_tag=[id_tag];command=panic_siphon;val=[!data["panic"]]'>[data["panic"] ? "Выключить" : "Включить"]</A><BR>
<HR>
"}
			else
				sensor_data = "Нет подключённых воздухоочистителей.<BR>"
			output = {"<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_MAIN]'>Главное меню</a><br>[sensor_data]"}

		if (AALARM_SCREEN_MODE)
			output += {"
<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_MAIN]'>Главное меню</a><br>
<b>Режим вентиляции в помещении</b><ul>"}
			// Order is important.
			// AALARM_MODE_SCRUBBING, AALARM_MODE_REPLACEMENT, AALARM_MODE_PANIC, AALARM_MODE_CYCLE, AALARM_MODE_FILL, AALARM_MODE_OFF
			var/list/modes = list("Очистка — удаление примесей",\
					"<span class='blue'>Замена — одновременная откачка и подача воздуха</span>",\
					"<span class='red'>Аварийная откачка — удаление всего воздуха из помещения</span>",\
					"<span class='red'>Цикл — полная откачка воздуха перед подачей свежего</span>",\
					"<span class='green'>Заполнение — отключение очистителей и подача воздуха</span>",\
					"<span class='blue'>Отключение вентиляции и очистителей</span>")
			for(var/m in 1 to modes.len)
				if (current.mode==m)
					output += {"<li><A href='byond://?src=\ref[src];alarm=\ref[current];mode=[m]'><b>[modes[m]]</b></A> (выбрано)</li>"}
				else
					output += {"<li><A href='byond://?src=\ref[src];alarm=\ref[current];mode=[m]'>[modes[m]]</A></li>"}
			output += "</ul>"

		if (AALARM_SCREEN_SENSORS)
			output += {"
<a href='byond://?src=\ref[src];alarm=\ref[current];screen=[AALARM_SCREEN_MAIN]'>Главное меню</a><br>
<b>Пороги срабатывания датчиков</b><br>
Для газов указано парциальное давление.
<style>/* some CSS woodoo here. Does not work perfect in ie6 but who cares? */
table td { border-left: 1px solid black; border-top: 1px solid black;}
table tr:first-child th { border-left: 1px solid black;}
table th:first-child { border-top: 1px solid black; font-weight: normal;}
table tr:first-child th:first-child { border: none;}
.dl0 { color: green; }
.dl1 { color: orange; }
.dl2 { color: red; font-weght: bold;}
</style>
<table cellspacing=0>
<TR><th></th><th class=dl2>мин. 2</th><th class=dl1>мин. 1</th><th class=dl1>макс. 1</th><th class=dl2>макс. 2</th></TR>
"}
			var/list/gases = list(
				"oxygen"         = "O<sub>2</sub>",
				"carbon dioxide" = "CO<sub>2</sub>",
				"phoron"         = "Форон",
				"other"          = "Прочие",
			)
			var/list/tlv
			for (var/g in gases)
				output += "<TR><th>[gases[g]]</th>"
				tlv = current.TLV[g]
				for(var/i in 1 to 4)
					output += "<td><A href='byond://?src=\ref[src];alarm=\ref[current];command=set_threshold;env=[g];var=[i]'>[tlv[i] >= 0?tlv[i]:"выкл."]</A></td>"
				output += "</TR>"

			tlv = current.TLV["pressure"]
			output += "<TR><th>Давление</th>"
			for(var/i in 1 to 4)
				output += "<td><A href='byond://?src=\ref[src];alarm=\ref[current];command=set_threshold;env=pressure;var=[i]'>[tlv[i]>= 0?tlv[i]:"выкл."]</A></td>"
			output += "</TR>"

			tlv = current.TLV["temperature"]
			output += "<TR><th>Температура</th>"
			for(var/i in 1 to 4)
				output += "<td><A href='byond://?src=\ref[src];alarm=\ref[current];command=set_threshold;env=temperature;var=[i]'>[tlv[i]>= 0?tlv[i]:"выкл."]</A></td>"
			output += "</TR>"
			output += "</table>"

	return output
//---END COPYPASTA----
