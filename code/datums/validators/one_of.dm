/datum/validator/one_of
	VAR_PROTECTED/list/allowed_values

/datum/validator/one_of/New(list/allowed_values)
	if(islist(allowed_values))
		src.allowed_values = allowed_values.Copy()

/datum/validator/one_of/validate(my_value)
	if(my_value in allowed_values)
		return TRUE
	else
		return FALSE

/datum/validator/one_of/gender
	allowed_values = list(MALE, FEMALE, NEUTER, PLURAL)

/datum/validator/one_of/blood
	allowed_values = list(BLOOD_O_PLUS, BLOOD_O_MINUS, BLOOD_A_PLUS, BLOOD_A_MINUS, BLOOD_B_PLUS, BLOOD_B_MINUS, BLOOD_AB_PLUS, BLOOD_AB_MINUS)
