/obj/machinery/computer/card
	name = "Identification Computer"
	cases = list("консоль управления ID-картами", "консоли управления ID-картами", "консоли управления ID-картами", "консоль управления ID-картами", "консолью управления ID-картами", "консоли управления ID-картами")
	gender = FEMALE
	desc = "Позволяет менять должности и права доступа на ID-картах сотрудников NanoTrasen."
	icon_state = "id"
	light_color = "#0099ff"
	req_access = list(access_change_ids)
	circuit = /obj/item/weapon/circuitboard/card
	allowed_checks = ALLOWED_CHECK_NONE
	var/obj/item/weapon/card/id/scan = null		//card that gives access to this console
	var/obj/item/weapon/card/id/modify = null	//the card we will change
	var/mode = 0.0
	var/printing = null
	var/datum/money_account/datum_account = null	//if money account is tied to the card and the card is inserted into the console, the account is stored here
	required_skills = list(/datum/skill/command = SKILL_LEVEL_PRO)
	fumbling_time = SKILL_TASK_TOUGH

/obj/machinery/computer/card/proc/is_centcom()
	return istype(src, /obj/machinery/computer/card/centcom)

/obj/machinery/computer/card/proc/is_authenticated()
	return scan ? check_access(scan) : 0

/obj/machinery/computer/card/proc/get_target_rank()
	return modify && modify.assignment ? modify.assignment : "Без должности"

/obj/machinery/computer/card/proc/format_jobs(list/jobs)
	var/list/formatted = list()
	for(var/job in jobs)
		formatted.Add(list(list(
			"display_name" = SSjob.name_occupations[job]?.title_ru || job,
			"target_rank" = get_target_rank(),
				"job" = job)))

	return formatted

/obj/machinery/computer/card/AltClick(mob/user)
	if(!user.IsAdvancedToolUser())
		to_chat(user, "<span class='warning'>Вы не понимаете, как пользоваться консолью.</span>")
		return
	if(Adjacent(user))
		eject_id()

/obj/machinery/computer/card/verb/eject_id()
	set category = "Object"
	set name = "Извлечь ID-карту"
	set src in oview(1)

	if(!usr || usr.incapacitated() || issilicon(usr))	return

	if(modify)
		if(!do_skill_checks(usr))
			return
		to_chat(usr, "Вы извлекаете из консоли карту «[modify.name]».")
		modify.loc = get_turf(src)
		if(!usr.get_active_hand())
			usr.put_in_hands(modify)
		modify = null
		playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
	else if(scan)
		if(!do_skill_checks(usr))
			return
		to_chat(usr, "Вы извлекаете из консоли карту «[scan.name]».")
		scan.loc = get_turf(src)
		if(!usr.get_active_hand())
			usr.put_in_hands(scan)
		scan = null
		playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
	else
		to_chat(usr, "В консоли нет карт.")
	return

/obj/machinery/computer/card/attackby(obj/item/weapon/card/id/id_card, mob/user)
	if(!istype(id_card))
		return ..()

	if(!scan && (access_change_ids in id_card.access))
		user.drop_from_inventory(id_card, src)
		scan = id_card
	else if(!modify)
		user.drop_from_inventory(id_card, src)
		modify = id_card
		if(id_card.associated_account_number)
			datum_account = get_account(id_card.associated_account_number)
		else
			datum_account = null	//delete information if there is something in the variable

	playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
	nanomanager.update_uis(src)
	attack_hand(user)

/obj/machinery/computer/card/ui_interact(mob/user, ui_key="main", datum/nanoui/ui=null)
	var/data[0]
	data["src"] = "\ref[src]"
	data["station_name"] = station_name_ru()
	data["mode"] = mode
	data["printing"] = printing
	data["manifest"] = data_core ? data_core.html_manifest(monochrome=0) : null
	data["target_name"] = modify ? modify.name : "-----"
	data["target_owner"] = modify && modify.registered_name ? modify.registered_name : "-----"
	data["target_rank"] = get_target_rank()
	data["target_rank_label"] = SSjob.name_occupations[data["target_rank"]]?.title_ru || data["target_rank"]
	data["scan_name"] = scan ? scan.name : "-----"
	data["authenticated"] = is_authenticated()
	data["has_modify"] = !!modify
	data["account_number"] = modify ? modify.associated_account_number : null
	data["salary"] = datum_account ? datum_account.owner_salary : "not_found"
	data["centcom_access"] = is_centcom()
	data["all_centcom_access"] = null
	data["regions"] = null

	data["engineering_jobs"] = format_jobs(SSjob.departments_occupations[DEP_ENGINEERING])
	data["medical_jobs"] = format_jobs(SSjob.departments_occupations[DEP_MEDICAL])
	data["science_jobs"] = format_jobs(SSjob.departments_occupations[DEP_SCIENCE])
	data["security_jobs"] = format_jobs(SSjob.departments_occupations[DEP_SECURITY])
	data["civilian_jobs"] = format_jobs(SSjob.departments_occupations[DEP_CIVILIAN])
	data["representative_jobs"] = format_jobs(SSjob.departments_occupations[DEP_SPECIAL])

	data["fast_modify_region"] = is_skill_competent(user, list(/datum/skill/command = SKILL_LEVEL_PRO))
	data["fast_full_access"] = is_skill_competent(user, list(/datum/skill/command = SKILL_LEVEL_MASTER))

	if(mode == 2)
		var/list/jobsCategories = list(
			list(title = "Командование", jobs = SSjob.departments_occupations[DEP_COMMAND], color = "#aac1ee"),
			list(title = "Особый отдел", jobs = SSjob.departments_occupations[DEP_SPECIAL], color = "#6c7391"),
			list(title = "Инженерия", jobs = SSjob.departments_occupations[DEP_ENGINEERING], color = "#ffd699"),
			list(title = "Служба безопасности", jobs = SSjob.departments_occupations[DEP_SECURITY], color = "#ff9999"),
			list(title = "Синтетики", jobs = SSjob.departments_occupations[DEP_SILICON], color = "#ccffcc"),
			list(title = "Обслуживание", jobs = SSjob.departments_occupations[DEP_CIVILIAN], color = "#cccccc"),
			list(title = "Медицина", jobs = SSjob.departments_occupations[DEP_MEDICAL], color = "#99ffe6"),
			list(title = "Наука", jobs = SSjob.departments_occupations[DEP_SCIENCE], color = "#e6b3e6"),
		)

		for(var/jobCategory in jobsCategories)
			var/list/jobsList = jobCategory["jobs"]
			var/list/newJobsList = list()

			for(var/jobTitle in jobsList)
				var/datum/job/job = SSjob.name_occupations[jobTitle]
				if(!job)
					continue
				newJobsList += list(list("name" = jobTitle, "label" = job.title_ru || jobTitle, "quota" = job.quota))

			jobCategory["jobs"] = newJobsList

		data["all_jobs"] = jobsCategories

	if (modify && is_centcom())
		var/list/all_centcom_access = list()
		for(var/access in get_all_centcom_access())
			all_centcom_access.Add(list(list(
				"desc" = get_centcom_access_desc(access),
				"ref" = access,
				"allowed" = (access in modify.access) ? 1 : 0)))

		data["all_centcom_access"] = all_centcom_access
	else if (modify)
		var/list/regions = list()
		for(var/i = 1; i <= 7; i++)
			var/list/accesses = list()
			var/region_allowed = 0
			for(var/access in get_region_accesses(i))
				if (get_access_desc(access))
					region_allowed += (access in modify.access) ? 1 : 0
					accesses.Add(list(list(
						"desc" = get_access_desc(access),
						"ref" = access,
						"allowed" = (access in modify.access) ? 1 : 0)))

			regions.Add(list(list(
				"name" = get_region_accesses_name(i),
				"accesses" = accesses,
				"id" = i,
				"region_allowed" =  (region_allowed == length(get_region_accesses(i)) ? 1 : 0))))

		data["regions"] = regions

	ui = nanomanager.try_update_ui(user, src, ui_key, ui, data)
	if (!ui)
		ui = new(user, src, ui_key, "identification_computer.tmpl", C_CASE(src, NOMINATIVE_CASE), 780, 700)
		ui.set_initial_data(data)
		ui.open()

/obj/machinery/computer/card/Topic(href, href_list)
	. = ..()
	if(!.)
		return

	switch(href_list["choice"])
		if ("modify")
			if (modify)
				data_core.manifest_modify(modify.registered_name, modify.assignment, modify.custom_department)
				modify.assign(modify.registered_name || "Неизвестно")
				if(ishuman(usr))
					modify.loc = usr.loc
					playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
					if(!usr.get_active_hand())
						usr.put_in_hands(modify)
					modify = null
				else
					modify.loc = loc
					modify = null
			else
				var/obj/item/I = usr.get_active_hand()
				if (istype(I, /obj/item/weapon/card/id))
					usr.drop_from_inventory(I, src)
					modify = I
					var/obj/item/weapon/card/id/id_card = I
					if(id_card.associated_account_number)
						datum_account = get_account(id_card.associated_account_number)
					else
						datum_account = null	//delete information if there is something in the variable
					playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
			if(ishuman(usr))
				var/mob/living/carbon/human/H = usr
				H.sec_hud_set_ID()

		if ("scan")
			if (scan)
				if(ishuman(usr))
					scan.loc = usr.loc
					playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
					if(!usr.get_active_hand())
						usr.put_in_hands(scan)
					scan = null
				else
					scan.loc = src.loc
					scan = null
			else
				var/obj/item/I = usr.get_active_hand()
				if (istype(I, /obj/item/weapon/card/id))
					usr.drop_from_inventory(I, src)
					scan = I
					playsound(src, 'sound/machines/terminal_insert.ogg', VOL_EFFECTS_MASTER, null, FALSE)
			if(ishuman(usr))
				var/mob/living/carbon/human/H = usr
				H.sec_hud_set_ID()

		if("access")
			if(href_list["allowed"])
				if(is_authenticated())
					var/access_type = text2num(href_list["access_target"])
					var/access_allowed = text2num(href_list["allowed"])
					if(access_type in (is_centcom() ? get_all_centcom_access() : get_all_accesses()))
						modify.access -= access_type
						if(!access_allowed)
							modify.access += access_type
		if("access_region")
			if(is_authenticated())
				var/region_id = text2num(href_list["region_id"])
				var/region_accesses = get_region_accesses(region_id)
				var/region_allowed = text2num(href_list["region_allowed"])
				modify.access -= region_accesses
				if(!region_allowed)
					modify.access += region_accesses
		if("access_full")
			if(is_authenticated())
				modify.access += get_all_accesses()
		if ("assign")
			if (is_authenticated() && modify)
				var/t1 = sanitize(href_list["assign_target"] , 45)
				var/new_salary = 0
				var/datum/job/jobdatum
				if(t1 == "Custom")
					var/temp_t = sanitize(input("Введите название должности.","Своя должность"), 45)
					//let custom jobs function as an impromptu alt title, mainly for sechuds
					if(temp_t && modify)
						modify.assignment = temp_t
						var/list/dep_choices = list(
							"Командование" = DEP_COMMAND,
							"Особый отдел" = DEP_SPECIAL,
							"Служба безопасности" = DEP_SECURITY,
							"Инженерия" = DEP_ENGINEERING,
							"Медицина" = DEP_MEDICAL,
							"Наука" = DEP_SCIENCE,
							"Гражданский персонал" = DEP_CIVILIAN
						)
						var/chosen_dep = input("В каком отделе показать должность «[temp_t]» в списке экипажа?", "Отдел") as anything in dep_choices | null
						modify.custom_department = chosen_dep ? dep_choices[chosen_dep] : null
				else
					var/list/access = list()
					for(var/datum/job/J as anything in SSjob.active_occupations)
						if(ckey(J.title) == ckey(t1))
							jobdatum = J
							break
					if(!jobdatum)
						to_chat(usr, "<span class='warning'>Должность «[t1]» не найдена.</span>")
						return

					access = jobdatum.get_access()
					new_salary = jobdatum.salary

					modify.access = access
					modify.assignment = t1
					modify.rank = t1

					if(datum_account)
						datum_account.set_salary(new_salary, jobdatum.salary_ratio)	//set the new salary equal to job

		if ("reg")
			if (is_authenticated())
				if (Adjacent(usr) || issilicon(usr))
					var/temp_name = sanitize_name(href_list["reg"])
					if(temp_name)
						modify.registered_name = temp_name
					else
						visible_message("<span class='notice'>Консоль раздражённо гудит.</span>")
			nanomanager.update_uis(src)

		if ("account")
			if (is_authenticated())
				if (Adjacent(usr) || issilicon(usr))
					var/datum/money_account/account = get_account(text2num(href_list["account"]))
					if(account)
						modify.associated_account_number = account.account_number
					else
						to_chat(usr, "<span class='warning'>Счёта с таким номером нет!</span>")
			nanomanager.update_uis(src)

		if ("mode")
			mode = text2num(href_list["mode_target"])

		if ("print")
			if (!printing)
				printing = 1
				spawn(50)
					printing = null
					nanomanager.update_uis(src)

					var/obj/item/weapon/paper/P = new(loc)
					if (mode)
						P.name = text("список экипажа ([])", worldtime2text())
						P.info = {"<h4>Список экипажа</h4>
							<br>
							[data_core ? data_core.html_manifest(monochrome=0) : ""]
						"}
						P.update_icon()
					else if (modify)
						P.name = "отчёт о правах доступа"
						P.info = {"<h4>Отчёт о правах доступа</h4>
							<u>Составитель:</u> [scan?.registered_name ? scan.registered_name : "неизвестен"]<br>
							<u>Владелец карты:</u> [modify.registered_name ? modify.registered_name : "не зарегистрирован"]<br>
							<hr>
							<u>Должность:</u> [SSjob.name_occupations[get_target_rank()]?.title_ru || get_target_rank()]<br>
							<u>Номер счёта:</u> #[modify.associated_account_number]<br>
							<u>Группа крови:</u> [modify.blood_type]<br><br>
							<u>Права доступа:</u><br>
						"}
						P.update_icon()

						for(var/A in modify.access)
							P.info += "[is_centcom() ? (get_centcom_access_desc(A) || get_access_desc(A)) : get_access_desc(A)]<br>"

		if ("terminate")
			if (is_authenticated())
				modify.assignment = "Уволен"
				modify.access = list()
				if(datum_account)
					datum_account.set_salary(0)		//no salary

		if ("up_quota")
			var/job_name = sanitize(href_list["quotajob_name"], 50)
			var/datum/job/Job = SSjob.name_occupations[job_name]
			if(Job)
				if(Job.quota == QUOTA_WANTED)
					Job.quota = QUOTA_NEUTRAL
				else
					Job.quota = QUOTA_WANTED

		if ("down_quota")
			var/job_name = sanitize(href_list["quotajob_name"], 50)
			var/datum/job/Job = SSjob.name_occupations[job_name]
			if(Job)
				if(Job.quota == QUOTA_UNWANTED)
					Job.quota = QUOTA_NEUTRAL
				else
					Job.quota = QUOTA_UNWANTED

	if (modify)
		modify.assign(modify.registered_name || "Неизвестно")

	return 1

/obj/machinery/computer/card/centcom
	name = "CentCom Identification Computer"
	cases = list("консоль управления ID-картами Центкома", "консоли управления ID-картами Центкома", "консоли управления ID-картами Центкома", "консоль управления ID-картами Центкома", "консолью управления ID-картами Центкома", "консоли управления ID-картами Центкома")
	circuit = /obj/item/weapon/circuitboard/card/centcom
	req_access = list(access_cent_captain)
