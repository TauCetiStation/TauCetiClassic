/**
 * Simple validator to see if value matches defined format.
 * Does not change value, and should not be used as replacement for user input sanitization.
 * Mostly for external integrations and data export/import like SScontinuity.
 */
/datum/validator
	var/should_normalize = FALSE

/datum/validator/proc/validate(my_value)
	SHOULD_BE_PURE(TRUE)

	return TRUE

// transform value to canonical form here, like "/type/" -> text2path() -> /type/
/datum/validator/proc/normalize(my_value)
	stack_trace("normalize() is not declared on [type].")
	return my_value
