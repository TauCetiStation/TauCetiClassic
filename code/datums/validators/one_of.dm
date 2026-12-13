/datum/validator/one_of
	VAR_PROTECTED/list/allowed_values

/datum/validator/one_of/New(list/allowed_values)
	SHOULD_CALL_PARENT(TRUE)

	if(islist(allowed_values))
		src.allowed_values = allowed_values.Copy()

/datum/validator/one_of/validate(my_value)
	SHOULD_CALL_PARENT(TRUE)

	if(my_value in allowed_values)
		return TRUE
	else
		return FALSE

/datum/validator/one_of/gender
	allowed_values = list(MALE, FEMALE, NEUTER, PLURAL)
