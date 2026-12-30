#define CARDPAY_IDLEMODE "Mode_Idle"
#define CARDPAY_PAYMODE "Mode_Pay"
#define CARDPAY_REFUNDMODE "Mode_Refund"
#define CARDPAY_ACCOUNTMODE "Mode_Account"
#define CARDPAY_ENTERPINMODE "Mode_EnterPin"

/obj/item/device/cardpay
	name = "Card pay device"
	cases = list("платёжный терминал", "платёжного терминала", "платёжному терминалу", "платёжный терминал", "платёжным терминалом", "платёжном терминале")
	gender = MALE
	desc = "Совершайте покупки простым движением карты."
	icon = 'icons/obj/device.dmi'
	icon_state = "card-pay-idle"

	slot_flags = SLOT_FLAGS_BELT
	m_amt = 7000
	g_amt = 2000

	layer = DEFAULT_MACHINERY_LAYER //Хотим чтобы предметы на столе были всегда выше терминала.

	var/linked_account = 0
	var/pay_amount = 0
	var/display_numbers = 0
	var/ram_account = 0
	var/reset = FALSE
	var/noResetChange = FALSE

	var/image/holoprice

	var/mode = CARDPAY_ACCOUNTMODE
	var/prevmode = CARDPAY_IDLEMODE

	var/basic_icon_state = "card-pay"

/obj/item/device/cardpay/atom_init(mapload)
	. = ..()
	AddComponent(/datum/component/wrench_to_table, null, CALLBACK(src, PROC_REF(on_unwrenched)))

	holoprice = image('icons/effects/32x32.dmi', "blank")
	holoprice.layer = INDICATOR_LAYER

	holoprice.maptext_y = 5
	holoprice.maptext_width = 40
	holoprice.maptext_x = -4

	add_overlay(holoprice)

/obj/item/device/cardpay/proc/on_unwrenched()
	SStgui.close_uis(src)
	reset_anything()

/obj/item/device/cardpay/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/weapon/card/id))
		visible_message("<span class='info'>[usr] прикладывает карту к терминалу.</span>")
		user.SetNextMove(CLICK_CD_INTERACT)
		var/obj/item/weapon/card/id/Card = I
		switch(mode)
			if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
				display_numbers = Card.associated_account_number
				pay_with_account()
			if(CARDPAY_ACCOUNTMODE)
				display_numbers = Card.associated_account_number
				set_account()

	else if(istype(I, /obj/item/device/pda) && I.GetID())
		visible_message("<span class='info'>[usr] прикладывает КПК к терминалу.</span>")
		user.SetNextMove(CLICK_CD_INTERACT)
		var/obj/item/weapon/card/id/Card = I.GetID()
		switch(mode)
			if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
				display_numbers = Card.associated_account_number
				pay_with_account()
			if(CARDPAY_ACCOUNTMODE)
				display_numbers = Card.associated_account_number
				set_account()

	else if(istype(I, /obj/item/weapon/ewallet))
		visible_message("<span class='info'>[usr] прикладывает чип к терминалу.</span>")
		user.SetNextMove(CLICK_CD_INTERACT)
		var/obj/item/weapon/ewallet/Wallet = I
		switch(mode)
			if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
				display_numbers = Wallet.account_number
				pay_with_account()
			if(CARDPAY_ACCOUNTMODE)
				display_numbers = Wallet.account_number
				set_account()
	else
		return ..()

/obj/item/device/cardpay/attack_self(mob/living/user)
	. = ..()

	set_dir(turn(dir,-90))

/obj/item/device/cardpay/attack_hand(mob/user)
	. = ..()
	if(!isturf(loc))
		return

	tgui_interact(user)

/obj/item/device/cardpay/examine(mob/user)
	. = ..()
	if(linked_account)
		var/datum/money_account/Acc = get_account(linked_account)
		if(Acc)
			to_chat(user, "Принадлежит [Acc.owner_name] ([Acc.account_number])")

/obj/item/device/cardpay/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CardPay", C_CASE(src, NOMINATIVE_CASE))
		ui.open()

/obj/item/device/cardpay/tgui_data(mob/user)
	var/list/data = list()
	data["numbers"] = display_numbers
	data["reset_numbers"] = reset
	data["noReset"] = noResetChange
	data["mode"] = mode
	return data

/obj/item/device/cardpay/tgui_act(action, params)
	. = ..()
	if(.)
		return

	switch(action)
		if("pressnumber")
			var/num = params["number"]
			if(isnum(num))
				press_number(num)
				playsound(src, 'sound/items/buttonclick.ogg', VOL_EFFECTS_MASTER)
				return TRUE

		if("clearnumbers")
			clear_numbers()
			playsound(src, 'sound/items/buttonclick.ogg', VOL_EFFECTS_MASTER)
			return TRUE

		if("approveprice")
			approve()
			return TRUE

		if("togglereset")
			if(noResetChange)
				return
			reset = !reset
			if(reset)
				to_chat(usr, "<span class='notice'>Включён режим оплаты.</span>")
			else
				to_chat(usr, "<span class='notice'>Включён режим пожертвований.</span>")
			playsound(src, 'sound/items/buttonswitch.ogg', VOL_EFFECTS_MASTER)
			return TRUE

		if("toggleenteraccount")
			enter_account()
			return TRUE

/obj/item/device/cardpay/proc/press_number(num)
	num = clamp(num, 0, 9)
	display_numbers *= 10
	display_numbers += num

	switch(mode)
		if(CARDPAY_IDLEMODE)
			if(display_numbers > 999)
				display_numbers %= 1000

		if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
			if(display_numbers > 999999)
				display_numbers %= 1000000

		if(CARDPAY_ACCOUNTMODE)
			if(display_numbers > 999999)
				display_numbers %= 1000000

		if(CARDPAY_ENTERPINMODE)
			if(display_numbers > 99999)
				display_numbers %= 100000

/obj/item/device/cardpay/proc/clear_numbers()
	switch(mode)
		if(CARDPAY_IDLEMODE)
			EMPTY_BLOCK_GUARD
		if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
			if(!display_numbers)
				pay_amount = 0
				update_holoprice(clear = TRUE)
				changemode(CARDPAY_IDLEMODE)
				visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Отмена транзакции.</span>")
				playsound(src, 'sound/machines/quite_beep.ogg', VOL_EFFECTS_MASTER)
				flick("[basic_icon_state]-error", src)

		if(CARDPAY_ACCOUNTMODE)
			if(!display_numbers)
				changemode(CARDPAY_IDLEMODE)
				visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Отмена ввода счёта.</span>")
				playsound(src, 'sound/machines/quite_beep.ogg', VOL_EFFECTS_MASTER)
				flick("[basic_icon_state]-error", src)

		if(CARDPAY_ENTERPINMODE)
			if(!display_numbers)
				update_holoprice(clear = TRUE)
				changemode(CARDPAY_IDLEMODE)
				visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Отмена ввода ПИН-кода.</span>")
				playsound(src, 'sound/machines/quite_beep.ogg', VOL_EFFECTS_MASTER)
				flick("[basic_icon_state]-error", src)

	display_numbers = 0

/obj/item/device/cardpay/proc/approve()
	switch(mode)
		if(CARDPAY_IDLEMODE)
			if(!display_numbers)
				return
			if(!linked_account)
				visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Нет подключённого счёта.</span>")
				flick("[basic_icon_state]-error", src)
				return
			var/datum/money_account/Acc = get_account(linked_account)
			if(!Acc || Acc.suspended)
				visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Подключённый счёт заблокирован.</span>")
				flick("[basic_icon_state]-error", src)
				return
			pay_amount = display_numbers
			update_holoprice(clear = FALSE)
			changemode(CARDPAY_PAYMODE)

		if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
			if(!display_numbers)
				return
			pay_with_account()

		if(CARDPAY_ACCOUNTMODE)
			if(!display_numbers)
				return
			set_account()

		if(CARDPAY_ENTERPINMODE)
			if(!display_numbers)
				return
			switch(prevmode)
				if(CARDPAY_PAYMODE)
					var/datum/money_account/Acc = get_account(ram_account)
					if(!Acc || Acc.suspended)
						visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Счёта не существует.</span>")
						flick("[basic_icon_state]-error", src)
						return
					Acc = attempt_account_access(ram_account, display_numbers, 2)
					if(!Acc)
						visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Невозможно оплатить с этого счёта.</span>")
						flick("[basic_icon_state]-error", src)
						return
					make_transaction(Acc, pay_amount)

				if(CARDPAY_ACCOUNTMODE)
					var/datum/money_account/Acc = get_account(linked_account)
					if(!Acc || Acc.suspended)
						visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Счёта не существует.</span>")
						flick("[basic_icon_state]-error", src)
						linked_account = 0
						reset_anything()
						return
					if(Acc.remote_access_pin == display_numbers)
						linked_account = 0
						changemode(CARDPAY_ACCOUNTMODE)
					else
						visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Неверный ПИН-код.</span>")
						flick("[basic_icon_state]-error", src)

				else
					reset_anything()
					return

/obj/item/device/cardpay/proc/set_account()
	var/datum/money_account/Acc = get_account(display_numbers)
	if(!Acc || Acc.suspended)
		visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Счёта не существует.</span>")
		flick("[basic_icon_state]-error", src)
		return
	linked_account = display_numbers
	visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='notice'>Счёт подключён.</span>")
	flick("[basic_icon_state]-complete", src)
	playsound(src, 'sound/machines/chime.ogg', VOL_EFFECTS_MASTER)
	changemode(CARDPAY_IDLEMODE)

/obj/item/device/cardpay/proc/pay_with_account()
	var/datum/money_account/Acc = get_account(display_numbers)
	if(!Acc || Acc.suspended)
		visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Счёт заблокирован.</span>")
		flick("[basic_icon_state]-error", src)
		return

	switch(mode)
		if(CARDPAY_PAYMODE)
			if(usr.mind.get_key_memory(MEM_ACCOUNT_PIN) == Acc.remote_access_pin || Acc.security_level == 0)
				make_transaction(Acc, pay_amount)
				return
			else
				ram_account = display_numbers
				changemode(CARDPAY_ENTERPINMODE)
		if(CARDPAY_REFUNDMODE)
			make_refund(Acc, pay_amount)

/obj/item/device/cardpay/proc/enter_account()
	switch(mode)
		if(CARDPAY_IDLEMODE)
			changemode(CARDPAY_ACCOUNTMODE)
			if(!linked_account)
				return
			var/datum/money_account/Acc = get_account(linked_account)
			if(!Acc || Acc.suspended)
				visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Подключённого счёта не существует. Введите новый счёт.</span>")
				linked_account = 0
				return
			if(Acc.security_level > 0)
				if(usr.mind.get_key_memory(MEM_ACCOUNT_PIN) == Acc.remote_access_pin || Acc.security_level == 0)
					linked_account = 0
					return
				changemode(CARDPAY_ENTERPINMODE)
		if(CARDPAY_PAYMODE, CARDPAY_REFUNDMODE)
			return
		if(CARDPAY_ACCOUNTMODE)
			changemode(CARDPAY_IDLEMODE)
		if(CARDPAY_ENTERPINMODE)
			return

	playsound(src, 'sound/items/buttonswitch.ogg', VOL_EFFECTS_MASTER)

/obj/item/device/cardpay/proc/changemode(newmode)
	prevmode = mode
	mode = newmode
	display_numbers = 0

	switch(newmode)
		if(CARDPAY_IDLEMODE)
			icon_state = "[basic_icon_state]-idle"
		if(CARDPAY_ENTERPINMODE)
			icon_state = "[basic_icon_state]-processing"

/obj/item/device/cardpay/proc/reset_anything()
	mode = CARDPAY_IDLEMODE
	prevmode = CARDPAY_IDLEMODE
	if(!noResetChange)
		reset = FALSE
	display_numbers = 0
	pay_amount = 0
	update_holoprice(clear = TRUE)

/obj/item/device/cardpay/proc/make_transaction(datum/money_account/Acc, amount)
	if(amount > Acc.money)
		visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Недостаточно средств!</span>")
		flick("[basic_icon_state]-error", src)
		return

	icon_state = "[basic_icon_state]-idle"
	visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='notice'>Оплата прошла успешно.</span>")
	flick("[basic_icon_state]-complete", src)
	playsound(src, 'sound/machines/quite_beep.ogg', VOL_EFFECTS_MASTER)

	var/datum/money_account/D = get_account(linked_account)
	charge_to_account(Acc.account_number, "Терминал оплаты [D.owner_name] ([D.account_number])", "Оплата", C_CASE(src, NOMINATIVE_CASE), -amount)
	charge_to_account(linked_account, "Терминал оплаты [D.owner_name] ([D.account_number])", "Прибыль", C_CASE(src, NOMINATIVE_CASE), amount)

	if(reset)
		pay_amount = 0
		update_holoprice(clear = TRUE)
		changemode(CARDPAY_IDLEMODE)
	else
		changemode(CARDPAY_PAYMODE)

/obj/item/device/cardpay/proc/make_refund(datum/money_account/Acc, amount)
	var/datum/money_account/D = get_account(linked_account)
	if(amount > D.money)
		visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Недостаточно средств!</span>")
		flick("[basic_icon_state]-error", src)
		return

	icon_state = "[basic_icon_state]-idle"
	visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='notice'>Возврат средств прошёл успешно.</span>")
	flick("[basic_icon_state]-complete", src)
	playsound(src, 'sound/machines/quite_beep.ogg', VOL_EFFECTS_MASTER)

	charge_to_account(Acc.account_number, "Терминал оплаты [D.owner_name] ([D.account_number])", "Возврат", C_CASE(src, NOMINATIVE_CASE), amount)
	charge_to_account(linked_account, "Терминал оплаты [D.owner_name] ([D.account_number])", "Возврат", C_CASE(src, NOMINATIVE_CASE), -amount)

	if(reset)
		pay_amount = 0
		update_holoprice(clear = TRUE)
		changemode(CARDPAY_IDLEMODE)
	else
		changemode(CARDPAY_REFUNDMODE)

/obj/item/device/cardpay/proc/update_holoprice(clear)
	cut_overlay(holoprice)
	if(clear)
		holoprice.maptext = ""
		holoprice.icon = 'icons/effects/32x32.dmi'
		holoprice.icon_state = "blank"
	else
		holoprice.maptext = {"<div style="font-size:9pt;color:#22DD22;font:'Small Fonts';text-align:center;-dm-text-outline: 1px black;" valign="top">[pay_amount]$</div>"}
		holoprice.icon = 'icons/obj/device.dmi'
		holoprice.icon_state = "holo_overlay_[length(num2text(pay_amount))]"
	add_overlay(holoprice)





/obj/item/device/cardpay/casino
	name = "caps dealer"
	catalog_name = "Терминал обмена фишек"
	cases = list("обменник фишек", "обменника фишек", "обменнику фишек", "обменник фишек", "обменником фишек", "обменнике фишек")
	desc = "Обменивает кредиты на фишки казино и обратно."

	icon = 'icons/obj/casino.dmi'
	icon_state = "caps_dealer-idle"

	density = TRUE

	basic_icon_state = "caps_dealer"

	w_class = SIZE_LARGE

	reset = TRUE
	noResetChange = TRUE

/obj/item/device/cardpay/casino/atom_init(mapload)
	. = ..()

	holoprice.pixel_x = 9
	holoprice.pixel_y = 5

/obj/item/device/cardpay/casino/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/toy/caps))
		var/datum/money_account/D = get_account(linked_account)
		if(!D)
			return

		var/obj/item/toy/caps/Caps = I
		var/toReturn = min(D.money, Caps.capsAmount)

		pay_amount = toReturn
		update_holoprice(clear = FALSE)
		changemode(CARDPAY_REFUNDMODE)

		if(Caps.capsAmount == toReturn)
			qdel(Caps)
		else
			Caps.capsAmount -= toReturn
	else
		return ..()

/obj/item/device/cardpay/casino/make_transaction(datum/money_account/Acc, amount)
	if(amount > Acc.money)
		visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='warning'>Недостаточно средств!</span>")
		flick("[basic_icon_state]-error", src)
		return

	icon_state = "[basic_icon_state]-idle"
	visible_message("[bicon(src)] [C_CASE(src, NOMINATIVE_CASE)] <span class='notice'>Оплата прошла успешно.</span>")
	flick("[basic_icon_state]-complete", src)
	playsound(src, 'sound/machines/quite_beep.ogg', VOL_EFFECTS_MASTER)

	var/datum/money_account/D = get_account(linked_account)
	charge_to_account(Acc.account_number, "Обменник фишек [D.owner_name] ([D.account_number])", "Оплата", C_CASE(src, NOMINATIVE_CASE), -amount)
	charge_to_account(linked_account, "Обменник фишек [D.owner_name] ([D.account_number])", "Прибыль", C_CASE(src, NOMINATIVE_CASE), amount)

	new /obj/item/toy/caps(get_turf(src), amount)

	pay_amount = 0
	update_holoprice(clear = TRUE)
	changemode(CARDPAY_IDLEMODE)

#undef CARDPAY_IDLEMODE
#undef CARDPAY_PAYMODE
#undef CARDPAY_REFUNDMODE
#undef CARDPAY_ACCOUNTMODE
#undef CARDPAY_ENTERPINMODE
