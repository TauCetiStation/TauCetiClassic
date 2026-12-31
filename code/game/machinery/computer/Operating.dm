/obj/machinery/computer/operating
	name = "Operating Computer"
	cases = list("монитор операционного стола", "монитора операционного стола", "монитору операционного стола", "монитор операционного стола", "монитором операционного стола", "мониторе операционного стола")
	gender = MALE
	density = TRUE
	anchored = TRUE
	icon_state = "operating"
	state_broken_preset = "crewb"
	state_nopower_preset = "crew0"
	light_color = "#315ab4"
	circuit = /obj/item/weapon/circuitboard/operating
	var/mob/living/carbon/human/victim = null
	var/obj/machinery/optable/table = null

/obj/machinery/computer/operating/atom_init()
	. = ..()
	for(var/newdir in cardinal)
		table = locate(/obj/machinery/optable, get_step(src, newdir))
		if(table)
			table.computer = src
			break

/obj/machinery/computer/operating/ui_interact(mob/user)
	if ( (get_dist(src, user) > 1 ) || (stat & (BROKEN|NOPOWER)) )
		if (!issilicon(user) && !isobserver(user))
			user.unset_machine()
			user << browse(null, "window=op")
			return

	var/dat = ""
	if(src.table && (table.check_victim()))
		src.victim = src.table.victim
		dat += {"
			<B>Сведения о пациенте:</B><BR>
			<BR>
			<B>Имя:</B> [src.victim.real_name]<BR>
			<B>Возраст:</B> [src.victim.age]<BR>
			<B>Группа крови:</B> [src.victim.dna.b_type]<BR>
			<BR>
			<B>Здоровье:</B> [src.victim.health]<BR>
			<B>Механические повреждения:</B> [ceil(victim.getBruteLoss())]<BR>
			<B>Отравление:</B> [ceil(victim.getToxLoss())]<BR>
			<B>Ожоги:</B> [ceil(victim.getFireLoss())]<BR>
			<B>Кислородное голодание:</B> [ceil(victim.getOxyLoss())]<BR>
			<B>Состояние пациента:</B> [src.victim.stat ? "Нет реакции" : "Стабильное"]<BR>
			<B>Пульс:</B> [victim.get_pulse_number(GETPULSE_TOOL)]<BR>
			"}
	else
		src.victim = null
		dat += {"
			<B>Сведения о пациенте:</B><BR>
			<BR>
			<B>На столе нет пациента</B>
			"}

	var/datum/browser/popup = new(user, "window=op", C_CASE(src, NOMINATIVE_CASE))
	popup.set_content(dat)
	popup.open()

/obj/machinery/computer/operating/process()
	if(..())
		updateDialog()
