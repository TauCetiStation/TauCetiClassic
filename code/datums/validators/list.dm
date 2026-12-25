/**
 * General list validator, uses additional validators to check keys and, if associative list, elements.
 *
 * You should avoid complicated nested list structures, consider adding your own type validator if needed.
 */
/datum/validator/array
	/// Byond doesn't differentiate between associative and non-associative lists, and so
	/// for internal purposes we too. But you probably want this check enabled if you want to
	/// export it as json somewhere else and can't be sure about list structure.
	/// This check can be heavy!
	VAR_PROTECTED/strict_not_associative = FALSE

	/// required, validator for list keys
	VAR_PROTECTED/datum/validator/key_validator

	/// optional, element validator for associative lists
	/// if not set - we assume list should be non-associative, or all elements should be null
	VAR_PROTECTED/datum/validator/element_validator

	VAR_PROTECTED/max_length

/datum/validator/array/New(datum/validator/key_validator, datum/validator/element_validator, max_length, strict_not_associative)
	if(istype(key_validator))
		src.key_validator = key_validator
		if(key_validator.should_normalize)
			should_normalize = TRUE

	if(istype(element_validator))
		src.element_validator = element_validator
		if(key_validator.should_normalize)
			should_normalize = TRUE

	if(isnum(max_length))
		src.max_length = max_length

	if(strict_not_associative)
		src.strict_not_associative = strict_not_associative

	if(src.strict_not_associative && src.element_validator)
		stack_trace("Misconfigured [type]: can't validate element for non-associative lists!")
		src.element_validator = null

/datum/validator/array/normalize(list/my_list)
	var/list/new_my_list = list()
	for(var/key, element in my_list)
		var/new_key = null
		var/new_element = null
		if(key_validator && key_validator.should_normalize)
			new_key = key_validator.normalize(key)
		if(element_validator && element_validator.should_normalize)
			new_element = element_validator.normalize(element)

		if(isnull(new_element))
			new_my_list += new_key
		else
			new_my_list[new_key] = new_element

	return new_my_list

/datum/validator/array/validate(list/my_list)
	if(!istype(src.key_validator))
		stack_trace("[type] needs key validator configured!")
		return FALSE

	if(!istype(my_list))
		return FALSE

	if(isnum(max_length) && length(my_list) > max_length)
		return FALSE

	if(strict_not_associative && IS_STRICTLY_ASSOCIATIVE_LIST(my_list))
		return FALSE

	for(var/key, element in my_list)
		if(!key_validator.validate(key))
			return FALSE
		if(element_validator)
			if(!element_validator.validate(element))
				return FALSE
		// no element validator - assume non-associative list
		// element should be null
		// it's not strict check, as list("a" = null) is valid here too
		else if(!isnull(element))
			return FALSE

	return TRUE

// todo:
// /datum/validator/reagents
// can't decide how it should check volume, probably just save it in proportions?
// like ("water" = 40%, "reagent_id" = 15%) -> 55% from total volume anywhere it used

/**
 * For [/obj/item/canvas], validates grid sizes and checks if it filled with HEX-colors
 */
/datum/validator/canvas_grid
	var/static/list/valid_canvas_sizes

/datum/validator/canvas_grid/New()
	if(!valid_canvas_sizes)
		valid_canvas_sizes = list()
		for(var/obj/item/canvas/canvas_type as anything in typesof(/obj/item/canvas))
			valid_canvas_sizes.Add("[canvas_type::width]x[canvas_type::height]")

/datum/validator/canvas_grid/validate(list/my_grid)
	if(!islist(my_grid) || !length(my_grid))
		return FALSE

	var/width = length(my_grid)

	if(!islist(my_grid[1]) || !length(my_grid[1]))
		return FALSE

	var/height = length(my_grid[1])

	if(!("[width]x[height]" in valid_canvas_sizes))
		return FALSE

	// update if you need short form
	var/static/regex/rgb_hex = regex(@"^#[0-9a-fA-F]{6}$")

	for(var/column, null_assoc in my_grid)
		if(!islist(column) || length(column) != height || !isnull(null_assoc))
			return FALSE
		for(var/cell, null_assoc2 in column)
			if(!istext(cell) || !rgb_hex.Find(cell) || !isnull(null_assoc2))
				return FALSE

	return TRUE
