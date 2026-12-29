/datum/holiday/friday_thirteenth
	name = "Friday the 13th"

/datum/holiday/friday_thirteenth/shouldCelebrate(dd, mm, yyyy, ddd)
	if(dd == 13 && ddd == FRIDAY)
		return TRUE
	return FALSE

/datum/holiday/friday_thirteenth/getStationPrefix()
	return pick("Mike","Friday","Evil","Myers","Murder","Deathly","Stabby")


/datum/holiday/maslenitsa
	name = MASLENITSA

/datum/holiday/maslenitsa/greet()
	return "С масленицей! Вкусно покушайте блинчиков!"

/datum/holiday/maslenitsa/getStationPrefix()
	return pick("Solar","Yellow","Blinny", "Pancakey")

/datum/holiday/maslenitsa/shouldCelebrate(dd, mm, yyyy, ddd)
	if(!begin_month)
		/// Held variable to better calculate when certain holidays may fall on, like easter.
		var/current_year = text2num(time2text(world.timeofday, "YYYY"))
		var/list/easterResults = EasterDate(current_year)

		var/list/StartDay = add_days_to_date(list("year" = current_year, "month" = easterResults["month"], "day" = easterResults["day"]), -56)
		var/list/EndDay = add_days_to_date(list("year" = current_year, "month" = StartDay["month"], "day" = StartDay["day"]), 7)

		begin_day = StartDay["day"]
		begin_month = StartDay["month"]

		end_day = EndDay["day"]
		end_month = EndDay["month"]

	return ..()

/datum/holiday/maslenitsa/celebrate()
	. = ..()
	global.maintenance_loot += list(
		list(
			/obj/item/clothing/head/jesterhat = 5,
		) = maint_holiday_weight,
	)


/datum/holiday/easter
	name = EASTER

/datum/holiday/easter/greet()
	return "Greetings! Have a Happy Easter and keep an eye out for Easter Bunnies!"

/datum/holiday/easter/getStationPrefix()
	return pick("Fluffy","Bunny","Easter","Egg")

/datum/holiday/easter/shouldCelebrate(dd, mm, yyyy, ddd)
	if(!begin_month)
		/// Held variable to better calculate when certain holidays may fall on, like easter.
		var/current_year = text2num(time2text(world.timeofday, "YYYY"))
		var/list/easterResults = EasterDate(current_year)

		begin_day = easterResults["day"]
		begin_month = easterResults["month"]

		var/list/StartDay = add_days_to_date(list("year" = current_year, "month" = begin_month, "day" = begin_day), -1)
		var/list/EndDay = add_days_to_date(list("year" = current_year, "month" = begin_month, "day" = begin_day), 1)

		begin_day = StartDay["day"]
		begin_month = StartDay["month"]

		end_day = EndDay["day"]
		end_month = EndDay["month"]

	return ..()

/datum/holiday/easter/celebrate()
	. = ..()
	global.maintenance_loot += list(
		list(
			/obj/random/foods/boiledegg = 15,
		) = maint_holiday_weight,
	)


//Y, eg: 2017, 2018, 2019, in num form (not string)
//etc. Between 1583 and 4099
//Adapted from a free algorithm written in BASIC (https://www.assa.org.au/edm#Computer)
/proc/EasterDate(y)
	var/FirstDig, Remain19, temp //Intermediate Results
	var/tA, tB, tC, tD, tE //Table A-E results
	var/d, m //Day and Month returned

	FirstDig = round((y / 100))
	Remain19 = y % 19

	temp = (round((FirstDig - 15) / 2)) + 202 - 11 * Remain19

	switch(FirstDig)
		if(21,24,25,27,28,29,30,31,32,34,35,38)
			temp -= 1
		if(33,36,37,39,40)
			temp -= 2
	temp %= 30

	tA = temp + 21
	if(temp == 29)
		tA -= 1
	if(temp == 28 && (Remain19 > 10))
		tA -= 1
	tB = (tA - 19) % 7

	tC = (40 - FirstDig) % 4
	if(tC == 3)
		tC += 1
	if(tC > 1)
		tC += 1
	temp = y % 100
	tD = (temp + round((temp / 4))) % 7

	tE = ((20 - tB - tC - tD) % 7) + 1
	d = tA + tE
	if(d > 31)
		d -= 31
		m = 4
	else
		m = 3
	return list("day" = d, "month" = m)

/datum/holiday/chinese_new_year
	name = CHINESE_NEW_YEAR

/datum/holiday/chinese_new_year/greet()
	return "Счастливого лунного нового года [get_zodiac_animal(text2num(time2text(world.timeofday, "YYYY")))]! Пусть новый год принесёт вам счастье, радость и процветание!"

/datum/holiday/chinese_new_year/getStationPrefix()
	return pick("Red","Chinese","Lunar")

/datum/holiday/chinese_new_year/shouldCelebrate(dd, mm, yyyy, ddd)
	if(!begin_month)
		/// Held variable to better calculate when certain holidays may fall on, like easter.
		var/current_year = text2num(time2text(world.timeofday, "YYYY"))
		var/list/LunarResults = Lunar_Year_Date(current_year)

		begin_day = LunarResults["day"]
		begin_month = LunarResults["month"]

		var/list/EndDay = add_days_to_date(list("year" = current_year, "month" = begin_month, "day" = begin_day), 15)

		end_day = EndDay["day"]
		end_month = EndDay["month"]

	return ..()

#define NM_EPOCH    4976400.0
#define SYNODIC     29.530588861
#define BEIJING     180000

/proc/ly_newmoon(k)
	return NM_EPOCH + k * SYNODIC * 864000

/proc/Lunar_Year_Date(year)
	var/days = -11
	for(var/y = 2000, y < year, y++)
		days += (y % 4 == 0 && (y % 100 != 0 || y % 400 == 0) ? 366 : 365)

	var/sol_day = FLOOR((days * 864000 + BEIJING) / 864000, 1)

	var/k = FLOOR((days * 864000 - NM_EPOCH) / (SYNODIC * 864000), 1)
	while(FLOOR((ly_newmoon(k) + BEIJING) / 864000, 1) > sol_day)
		k--

	var/cny_ds = ly_newmoon(k + 2) + BEIJING
	return list("day" = text2num(time2text(cny_ds, "DD")), "month" = text2num(time2text(cny_ds, "MM")))

#undef NM_EPOCH
#undef SYNODIC
#undef BEIJING

/proc/get_zodiac_animal(y)
	var/animals = list("Крысы", "Быка", "Тигра", "Кролика", "Дракона", "Змеи", "Лошади", "Козы", "Обезьяны", "Петуха", "Собаки", "Свиньи")
	var/elements = list(list("Деревянного", "Деревянной"), list("Огненного", "Огненной"), list("Земляного", "Земляной"), list("Металлического", "Металлической"), list("Водяного", "Водяной"))

	var/animal_index = (y % 12) - 3
	if(animal_index < 1)
		animal_index = 12 + animal_index
	var/element_index = FLOOR((y % 10) / 2, 1) - 1
	if(element_index < 1)
		element_index = 5 + element_index

	var/list/element = elements[element_index]

	switch(animal_index)
		if(1, 6, 7, 8, 9, 11, 12)
			return "[element[2]] [animals[animal_index]]"
		else
			return "[element[1]] [animals[animal_index]]"

/datum/holiday/chinese_new_year/celebrate()
	. = ..()
	global.maintenance_loot += list(
		list(
			/obj/random/foods/fortunecookie = 15,
		) = maint_holiday_weight,
	)
