/**
 * Container for variables with validation scheme.
 * To safely parse and move vars in batch for and from external sources.
 */
/datum/validated_set
	/// assoc of "var" = /validator/
	VAR_PRIVATE/list/datum/validator/scheme

	/// assoc of "var" = value
	VAR_PRIVATE/list/values = list()

/datum/validated_set/New(list/set_scheme)
	scheme = set_scheme.Copy()

	for(var/variable_name in scheme)
		values[variable_name] = null

/datum/validated_set/Destroy()
	scheme = null
	values = null

	return ..()

/datum/validated_set/proc/set_value(name, value)
	var/datum/validator/validator = scheme[name]

	if(!istype(validator))
		stack_trace("Can't set '[name]' - not in the scheme.")
		return FALSE

	// technically, set("var", null) is not a failure and should return TRUE
	if(isnull(value))
		values[name] = null
		return TRUE

	if(validator.should_normalize)
		value = validator.normalize(value)

	if(!validator.validate(value))
		return FALSE

	return TRUE

/datum/validated_set/proc/set_raw_value(name, value)
	var/datum/validator/validator = scheme[name]

	if(!istype(validator))
		stack_trace("Can't set '[name]' - not in the scheme.")
		return FALSE

	values[name] = validator.should_normalize ? validator.normalize(value) : value

/datum/validated_set/proc/get_value(name)
	var/datum/validator/validator = scheme[name]

	if(!istype(validator))
		stack_trace("Can't get '[name]' - not in the scheme.")
		return null

	var/value = values[name]
	// if value is object (list, probably) - we need to verify it here (again)
	// as we can't guarantee that it has not changed in between set / get calls
	if(!validator.validate(value))
		return null

	return value

/datum/validated_set/proc/get_all_values()
	. = list()

	var/datum/validator/validator
	for(var/name in scheme)
		validator = scheme[name]
		.[name] = validator.validate(values[name]) ? values[name] : null
