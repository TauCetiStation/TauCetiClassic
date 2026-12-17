#define CONTINUITY_CACHE_PATH(key) "[PERSISTENT_CACHE_FOLDER]/continuity/[sanitize_filename(key)].json"

/**
 * Subsystem for transferring object (atoms, datums) progression between rounds.
 * Continuity object should have [/datum/proc/continuity_save], [/datum/proc/continuity_load] and [/datum/proc/continuity_scheme] redefined.
 *
 * Be aware that data transfer is not guaranteed and data may be lost because of premature object destruction,
 * map changes, technical server restarts, version bumps, etc. You better to use mysql for any important data.
 */
SUBSYSTEM_DEF(continuity)
	name = "Continuity"
	init_order = SS_INIT_DEFAULT
	flags = SS_NO_FIRE

	/// objects we will try to save / load, and their continuity keys and fields
	var/list/continuity_sources = list()

	var/saved = 0
	var/saved_errors = 0
	var/loaded = 0
	var/loaded_errors = 0

/datum/controller/subsystem/continuity/stat_entry(msg)
	..("Sources:[length(continuity_sources)] | Saved:[saved] ([saved_errors] errors) | Loaded:[loaded] ([loaded_errors] errors)")

/**
 * Registers object (atom, datum) within the subsystem as a continuity source.
 *
 * Arguments:
 * * source - datum to register as a continuity source.
 * * key - Cache key. Ideally should be unique, but it's not forced, last one wins.
 * * version - Cache version number. Defaults to 1. Increment this to invalidate old cache data.
 * * handle_load - If TRUE, we will attempt to load cached data right away. Set to FALSE if you want to control it on the object side.
 */
/datum/controller/subsystem/continuity/proc/register(datum/source, key, version = 1, handle_load = TRUE, map_specific = FALSE)
	if(!source || !length(key) || !version)
		stack_trace("Can't register continuity object, invalid arguments.")
		return

	// "vvv" is version separator we need to keep within filename after ckey()
	var/key_path = "[key]vvv[version]"
	if(map_specific)
		if(isatom(source))
			var/atom/A = source
			key_path = "[A.x]_[A.y]_[A.z]_[key_path]"

		key_path = "[SSmapping.config.map_name]_[key_path]"

	continuity_sources[source] = key_path

	if(handle_load)
		if(!isatom(source) || astype(source, /atom).initialized)
			load(source)
		else
			RegisterSignal(source, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE, PROC_REF(load))

	RegisterSignal(source, COMSIG_PARENT_QDELETING, PROC_REF(on_destroy))

/**
 * Unregisters object (atom, datum) from the subsystem. This does not deletes existing cache file.
 */
/datum/controller/subsystem/continuity/proc/unregister(datum/source)
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	UnregisterSignal(source, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE)
	continuity_sources -= source

/datum/controller/subsystem/continuity/proc/is_registred(datum/source)
	return continuity_sources[source] ? TRUE : FALSE

/**
 * Signal handler for source destroy. Deletes the cache file associated with the source and unregisters it.
 */
/datum/controller/subsystem/continuity/proc/on_destroy(datum/source)
	SIGNAL_HANDLER

	var/key = continuity_sources[source]
	if(fexists(CONTINUITY_CACHE_PATH(key)))
		fdel(CONTINUITY_CACHE_PATH(key))

	unregister(source)

/**
 * Loads cached data for the continuity source if cache exists.
 * Subsystem handles loading at [proc/register()].
 *
 * To control loading manually you should pass corresponding arg to [proc/register()].
 */
/datum/controller/subsystem/continuity/proc/load(datum/source)
	SIGNAL_HANDLER

	if(!continuity_sources[source])
		stack_trace("Attempted to load [source] ([source.type]) but it's not registered as continuity source!")
		return

	UnregisterSignal(source, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE)

	var/key = continuity_sources[source]

	if(!fexists(CONTINUITY_CACHE_PATH(key)))
		return

	var/datum/validated_set/payload

	try
		payload = source.continuity_scheme()
		// todo: cache file is kept in case of round crash
		// can cause some inconsistency as most cache updated at the end of the round, but destroy and save() can be called during round
		var/list/data_list = json_decode(file2text(CONTINUITY_CACHE_PATH(key)))
		for(var/variable_name in data_list)
			payload.set_raw_value(variable_name, data_list[variable_name])
		source.continuity_load(payload)
		loaded++
	catch(var/exception/e)
		stack_trace("Can't load [source] ([source.type]) from the continuity cache ([CONTINUITY_CACHE_PATH(key)]): [e]")
		loaded_errors++

	qdel(payload)


/**
 * Saves continuity source data to the cache, and unregisters source from the subsystem.
 * Subsystem handles saving for all registered sources at the end of the round.
 * You can call it manually for preliminary data save, for example, if you want to persist data of the atom before it destroyed.
 */
/datum/controller/subsystem/continuity/proc/save(datum/source)
	if(!continuity_sources[source])
		stack_trace("Attempted to save [source] ([source.type]) but it's not registered as continuity source!")
		return

	var/key = continuity_sources[source]
	var/datum/validated_set/payload

	try
		payload = source.continuity_save(source.continuity_scheme())
		fdel(CONTINUITY_CACHE_PATH(key))
		text2file(json_encode(payload.get_all_values()), CONTINUITY_CACHE_PATH(key))
		saved++
	catch(var/exception/e)
		stack_trace("Can't save [source] ([source.type]) to the the continuity cache ([CONTINUITY_CACHE_PATH(key)]): [e]")
		saved_errors++

	qdel(payload)
	unregister(source)

/datum/controller/subsystem/continuity/proc/save_all()
	for(var/datum/source as anything in continuity_sources.Copy())
		save(source)

#undef CONTINUITY_CACHE_PATH
