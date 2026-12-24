/datum/unit_test/music_instruments_files_exist
	name = "MUSIC INSTRUMENTS: all instruments' files exist"

/datum/unit_test/music_instruments_files_exist/start_test()
	var/list/music_instruments_to_test = list(
		new /obj/item/device/guitar,
		new /obj/structure/device/piano,
		new /obj/structure/device/piano/royal,
		new /obj/item/device/synth(null, "Default"),
		new /obj/item/device/synth(null, "Cyber"),
		new /obj/item/device/synth(null, "Groove"),
		new /obj/item/device/synth(null, "Reverse"),
		new /obj/item/device/synth(null, "Robot"),
		new /obj/item/device/synth(null, "Space"),
		new /obj/item/device/violin,
	)

	for(var/atom/music_instrument in music_instruments_to_test)
		try
			check_instrument(music_instrument)
			qdel(music_instrument)
		catch (var/exception/e)
			fail("[e] on [e.file]:[e.line]")
			return FALSE

	pass("Music instruments have valid files.")
	return TRUE

/datum/unit_test/music_instruments_files_exist/proc/check_instrument(atom/music_instrument)
	var/obj/item/device/guitar/instrument = music_instrument
	var/datum/music_player/MP = instrument.MP
	if(!MP)
		throw EXCEPTION("[instrument.name] :: no music_player datum")

	if(!MP.sound_path)
		throw EXCEPTION("[instrument.name] :: no sound path")

	if(!MP.instrument_range || !MP.instrument_range.len)
		throw EXCEPTION("[instrument.name] :: invalid instrument range")

	var/min_note = 1
	var/max_note = 12
	for(var/octave_number in MP.instrument_range[1][2] to MP.instrument_range[2][2])
		if(octave_number == MP.instrument_range[1][2])
			min_note = MP.instrument_range[1][1]
		else
			min_note = 1
		if(octave_number == MP.instrument_range[2][2])
			max_note = MP.instrument_range[2][1]
		else
			max_note = 12

		for(var/note in min_note to max_note)
			var/note_name = "[global.octave[note]][octave_number]"
			if(!fexists("[MP.sound_path]/[note_name].ogg"))
				throw EXCEPTION("[instrument.name] :: no [note_name].ogg note file found")
