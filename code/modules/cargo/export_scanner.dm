/obj/item/device/export_scanner
	name = "export scanner"
	catalog_name = "Экспортный сканер"
	cases = list("экспортный сканер", "экспортного сканера", "экспортному сканеру", "экспортный сканер", "экспортным сканером", "экспортном сканере")
	gender = MALE
	desc = "По базе данных NanoTrasen определяет, сколько можно выручить за предмет при экспорте."
	icon_state = "export_scanner"
	item_state = "radio"
	flags = NOBLUDGEON
	w_class = SIZE_TINY
	siemens_coefficient = 1
	var/obj/machinery/computer/cargo/cargo_console = null

/obj/item/device/export_scanner/examine(mob/user)
	..()
	if(!cargo_console)
		to_chat(user, "<span class='notice'>Сканер не подключён к консоли снабжения.</span>")

/obj/item/device/export_scanner/afterattack(atom/target, mob/user, proximity, params)
	if(!isobj(target))
		return
	var/obj/O = target
	if(!istype(O) || !proximity)
		return

	if(istype(O, /obj/machinery/computer/cargo))
		var/obj/machinery/computer/cargo/C = O
		if(!C.requestonly)
			cargo_console = C
			to_chat(user, "<span class='notice'>Сканер подключён к [CASE(C, DATIVE_CASE)].</span>")
	else if(!istype(cargo_console))
		to_chat(user, "<span class='warning'>Сначала подключите сканер к консоли снабжения!</span>")
	else
		// Before you fix it:
		// yes, checking manifests is a part of intended functionality.
		var/price = export_item_and_contents(O, cargo_console.contraband, cargo_console.emagged, dry_run=TRUE)

		if(price)
			to_chat(user, "<span class='notice'>Объект сканирования — [CASE(O, NOMINATIVE_CASE)]. При экспорте вы получите <b>[price]</b> \
				[pluralize_russian(price, "кредит", "кредита", "кредитов")][O.contents.len ? " с учётом содержимого" : ""].</span>")
		else
			to_chat(user, "<span class='warning'>Объект сканирования — [CASE(O, NOMINATIVE_CASE)]. Экспорт не принесёт дохода.</span>")
