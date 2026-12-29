/datum/validator/num
	VAR_PROTECTED/min
	VAR_PROTECTED/max

/datum/validator/num/New(min, max)
	if(!isnull(min))
		src.min = min

	if(!isnull(max))
		src.max = max

/datum/validator/num/validate(my_num)
	if(!isnum(my_num))
		return FALSE

	if(isnum(max) && (my_num > max))
		return FALSE

	if(isnum(min) && (my_num < min))
		return FALSE

	return TRUE
