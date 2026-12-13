/datum/validator/typepath
	should_normalize = TRUE
	VAR_PRIVATE/subtypeof
	// todo: typecache?
	VAR_PRIVATE/list/whitelist
	VAR_PRIVATE/list/blacklist

/datum/validator/typepath/New(subtypeof, list/whitelist, list/blacklist)
	SHOULD_CALL_PARENT(TRUE)

	if(ispath(subtypeof))
		src.subtypeof = subtypeof

	if(ispath(whitelist))
		src.whitelist = list(whitelist)
	else if(islist(whitelist))
		src.whitelist = whitelist.Copy()

	if(ispath(blacklist))
		src.blacklist = list(blacklist)
	else if(islist(blacklist))
		src.blacklist = blacklist.Copy()

/datum/validator/typepath/normalize(my_type)
	// in case if we converting back from the json
	if(istext(my_type))
		my_type = text2path(my_type)

	return my_type

/datum/validator/typepath/validate(my_type)
	SHOULD_CALL_PARENT(TRUE)

	if(!ispath(my_type))
		return FALSE

	if(subtypeof && !ispath(my_type, subtypeof))
		return FALSE

	if(blacklist && (my_type in blacklist))
		return FALSE

	if(whitelist && !(my_type in whitelist))
		return FALSE

	return TRUE
