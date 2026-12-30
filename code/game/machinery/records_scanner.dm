//not a computer
/obj/machinery/scanner
	name = "Identity Analyser"
	var/outputdir = 0
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "scanner_idle"
	density = TRUE
	anchored = TRUE
	var/lastuser = null

/obj/machinery/scanner/atom_init()
	. = ..()
	if(!outputdir)
		switch(dir)
			if(1)
				outputdir = 2
			if(2)
				outputdir = 1
			if(4)
				outputdir = 8
			if(8)
				outputdir = 4
		if(!outputdir)
			outputdir = 8

/obj/machinery/scanner/process()
	if(stat & NOPOWER)
		return
	use_power(50)

/obj/machinery/scanner/power_change()
	if(!powered())
		spawn(rand(0, 15))
			icon_state = "scanner_off"
			stat |= NOPOWER
			update_power_use()
	else
		icon_state = "scanner_idle"
		stat &= ~NOPOWER
	update_power_use()

//todo: rewrite to datacore.manifest_inject ?
/obj/machinery/scanner/attack_hand(mob/living/carbon/human/user)
	. = ..()
	if(.)
		return
	if(!ishuman(user) || lastuser == user.real_name)
		return 1
	use_power(500)
	flick("scanner_on",src)
	lastuser = user.real_name
	var/mname = user.real_name
	var/dna = user.dna.unique_enzymes ? user.dna.unique_enzymes : "None"
	var/bloodtype = user.dna.b_type
	var/fingerprint = md5(user.dna.uni_identity)
	var/list/marks = list()
	var/age = user.age
	var/gender = user.gender
	/* no dbstuff yet
	var/DBQuery/cquery = dbcon.NewQuery("SELECT * from jobban WHERE ckey='[ckey(user.ckey)]'")
	if(!cquery.Execute()) return
	else
		while(cquery.NextRow())
			var/list/row = cquery.GetRowData()
			marks += row["rank"]
	*/
	var/text = {"
		<font size=4><center>Report</center></font><br>
		<b><u>Name</u></b>: [mname]
		<b><u>Age</u></b>: [age]
		<b><u>Sex</u></b>: [gender]
		<b><u>DNA</u></b>: [dna]
		<b><u>Blood Type</u></b>: [bloodtype]
		<b><u>Fingerprint</u></b>: [fingerprint]

		<b><u>Black Marks</u></b>:<br> "}
	for(var/A in marks)
		text += "<span class='warning'>[A]<br></span>"
	to_chat(user, "<span class='notice'>You feel a sting as the scanner extracts some of your blood.</span>")
	var/turf/T = get_step(src,outputdir)
	var/obj/item/weapon/paper/print = new(T)
	print.name = "[mname] Report"
	print.info = text
	print.update_icon()

	for(var/datum/data/record/test in data_core.general)
		if (test.fields["name"] == mname)
			return

	var/datum/data/record/G = new()
	var/datum/data/record/M = new()
	var/datum/data/record/S = new()
	var/datum/data/record/L = new()
	G.fields["rank"] = "Без должности"
	G.fields["real_rank"] = G.fields["rank"]
	G.fields["name"] = mname
	G.fields["id"] = text("[]", add_zero(num2hex(rand(1, 1.6777215E7)), 6))
	M.fields["name"] = G.fields["name"]
	M.fields["id"] = G.fields["id"]
	S.fields["name"] = G.fields["name"]
	S.fields["id"] = G.fields["id"]
	if(gender == FEMALE)
		G.fields["sex"] = "Female"
	else
		G.fields["sex"] = "Male"
	G.fields["age"] = text("[]", age)
	G.fields["fingerprint"] = text("[]", fingerprint)
	G.fields["p_stat"] = "Активен"
	G.fields["m_stat"] = "Стабилен"
	M.fields["b_type"] = text("[]", bloodtype)
	M.fields["b_dna"] = dna
	M.fields["mi_dis"] = "Нет"
	M.fields["mi_dis_d"] = "Лёгкие нарушения не заявлены."
	M.fields["ma_dis"] = "Нет"
	M.fields["ma_dis_d"] = "Тяжёлые нарушения не выявлены."
	M.fields["alg"] = "Нет"
	M.fields["alg_d"] = "Аллергии не выявлены."
	M.fields["cdi"] = "Нет"
	M.fields["cdi_d"] = "На данный момент заболеваний не выявлено."
	M.fields["notes"] = "Примечаний нет."
	S.fields["criminal"] = "Нет отметок"
	S.fields["mi_crim"] = "Нет"
	S.fields["mi_crim_d"] = "Нет судимостей за мелкие правонарушения."
	S.fields["ma_crim"] = "Нет"
	S.fields["ma_crim_d"] = "Нет судимостей за тяжкие преступления."
	S.fields["notes"] = "Примечаний нет."

	//Begin locked reporting
	L.fields["name"] = mname
	L.fields["sex"] = gender
	L.fields["age"] = age
	L.fields["id"] = md5("[mname][user.mind.assigned_role]")
	L.fields["rank"] = "Unknown"
	L.fields["real_rank"] = L.fields["rank"]
	L.fields["b_type"] = bloodtype
	L.fields["b_dna"] = dna
	L.fields["enzymes"] = user.dna.struc_enzymes
	L.fields["identity"] = user.dna.uni_identity
	L.fields["image"] = getFlatIcon(user,0)//What the person looks like. Naked, in this case.
	//End locked reporting

	data_core.general += G
	data_core.medical += M
	data_core.security += S
	data_core.locked += L


