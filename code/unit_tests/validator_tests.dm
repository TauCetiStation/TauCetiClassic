/datum/unit_test/validator
	name = "VALIDATOR DATUM"

	var/failed = ""

/datum/unit_test/validator/start_test()

	process_tests()

	if(failed)
		fail(failed)
	else
		pass("All validation tests returned expected results.")

	return TRUE

// no need to test the parent datum, by default it's always TRUE
/datum/unit_test/validator/proc/process_tests()
	return

/datum/unit_test/validator/proc/validator_test(datum/validator/validator, list/good_data = list(), list/bad_data = list())
	for(var/data in good_data)
		if(!validator.validate(data))
			failed += "\n[validator.type]: expected VALID for [json_encode(data)], got INVALID."

	for(var/data in bad_data)
		if(validator.validate(data))
			failed += "\n[validator.type]: expected INVALID for [json_encode(data)], got VALID."

	qdel(validator)

/datum/unit_test/validator/num
	name = parent_type::name + ": NUMBERS"

/datum/unit_test/validator/num/process_tests()
	// no bounds: integers, floats, extremes, infinities, NaN
	validator_test(
		validator = new /datum/validator/num,
		good_data = list(
			1, 2, 3, 0, -1, -2, -3,
			INFINITY, -INFINITY,
			0.0, -0.0, 1.5, -1.5, 0.1, -0.1,
			1e308, -1e308, 1e-308
		),
		bad_data = list("test", "0", "123", null),
	)

	// min = -1000, max = 1000
	validator_test(
		validator = new /datum/validator/num(min = -1000, max = 1000),
		good_data = list(1, 2, 3, 0, -1, -2, -3, 1000, -1000),
		bad_data = list(1001, -1001, INFINITY, -INFINITY),
	)

	// min only
	validator_test(
		validator = new /datum/validator/num(min = 10),
		good_data = list(10, 11, 1000, INFINITY),
		bad_data = list(9, 0, -1, -INFINITY, null),
	)

	// max only
	validator_test(
		validator = new /datum/validator/num(max = 10),
		good_data = list(10, 9, 0, -1000, -INFINITY),
		bad_data = list(11, 1000, INFINITY, null),
	)

	// min = max: only that exact value passes
	validator_test(
		validator = new /datum/validator/num(min = 5, max = 5),
		good_data = list(5, 5.0),
		bad_data = list(4, 6, 4.999, 5.001, INFINITY, -INFINITY),
	)

	// zero as a bound (distinct from null)
	validator_test(
		validator = new /datum/validator/num(min = 0, max = 0),
		good_data = list(0, 0.0),
		bad_data = list(1, -1, 0.001, -0.001),
	)

	// negative bounds
	validator_test(
		validator = new /datum/validator/num(min = -100, max = -1),
		good_data = list(-100, -50, -1),
		bad_data = list(0, 1, -101, -0.5, null),
	)

/datum/unit_test/validator/text
	name = parent_type::name + ": TEXT"

/datum/unit_test/validator/text/process_tests()
	// default: no max_length (null), no newlines
	validator_test(
		validator = new /datum/validator/text,
		good_data = list("hello", "world", "a", "Hello, World!", "123", repeat_string_times("a", 10000)),
		bad_data = list(1, null, list(), new /datum(), "", "<script>", "a\"b", "a'b", "a<b", "a>b", "a\nb"),
	)

	// newline allowed
	validator_test(
		validator = new /datum/validator/text(allow_newline = TRUE),
		good_data = list("a\nb"),
		bad_data = list("<script>", "", 1, null),
	)

	// max_length = 3: boundary
	validator_test(
		validator = new /datum/validator/text(max_length = 3),
		good_data = list("a", "ab", "abc"),
		bad_data = list("abcd", "abcde", ""),
	)

	// max_length = 0: only empty strings pass length check,
	// but empty strings are rejected earlier by !length(data),
	// so nothing passes
	validator_test(
		validator = new /datum/validator/text(max_length = 0),
		good_data = list(),
		bad_data = list("", "a", "abcdef"),
	)

	// html_decode: "&amp;" decodes to "&" (1 char), so length_char uses decoded length
	validator_test(
		validator = new /datum/validator/text(max_length = 1),
		good_data = list("&amp;"),          // decoded to "&", length 1
		bad_data = list("&amp;&amp;"),      // decoded to "&&", length 2
	)

/datum/unit_test/validator/one_of
	name = parent_type::name + ": ONE_OF"

/datum/unit_test/validator/one_of/process_tests()
	validator_test(
		validator = new /datum/validator/one_of(list("red", "blue", "green")),
		good_data = list("red", "blue", "green"),
		bad_data = list("yellow", "", null, 1, list(), new /datum()),
	)

	validator_test(
		validator = new /datum/validator/one_of(list(1, 2, 3)),
		good_data = list(1, 2, 3),
		bad_data = list(0, 4, "1", null),
	)

	// empty allowed_values: nothing passes
	validator_test(
		validator = new /datum/validator/one_of(list()),
		good_data = list(),
		bad_data = list("red", null, 1),
	)

	// null allowed_values: degenerate, "in" on null returns FALSE
	validator_test(
		validator = new /datum/validator/one_of(null),
		good_data = list(),
		bad_data = list("red", null, 1),
	)

	validator_test(
		validator = new /datum/validator/one_of/gender,
		good_data = list(MALE, FEMALE, NEUTER, PLURAL),
		bad_data = list("unknown", "other", 0, 1, null, list()),
	)

/datum/unit_test/validator/array
	name = parent_type::name + ": ARRAY"

/datum/unit_test/validator/array/process_tests()
/datum/unit_test/validator/array
	name = parent_type::name + ": ARRAY"

/datum/unit_test/validator/array/process_tests()
	// key_validator = text, no element_validator:
	// element_validator = null means values must be null, 
	// so non-assoc lists or assoc list with null values both will be valid
	validator_test(
		validator = new /datum/validator/array(key_validator = new /datum/validator/text),
		good_data = list(
			list(),                              // empty
			list("a", "b", "c"),                 // non-assoc: keys = elements, values = null
			list("a" = null, "b" = null),        // assoc with null values, valid for strict_not_associative = FALSE
		),
		bad_data = list(
			null,
			"not a list",
			1,
			list(1, 2, 3),                       // numeric keys fail text key_validator
			list("a" = 1),                       // value is not null
			list("a" = 0),                       // value is not null
			list("a" = "b"),                     // value is not null
		),
	)

	// assoc list: string -> number
	validator_test(
		validator = new /datum/validator/array(
			key_validator = new /datum/validator/text,
			element_validator = new /datum/validator/num,
		),
		good_data = list(
			list("a" = 1, "b" = 2),
			list("x" = 0),
		),
		bad_data = list(
			list("a" = "not a number"),          // value fails num
			list("a" = 1, "" = 2),               // empty key fails text
			list(1, 2, 3),                       // non-assoc: keys = elements (1,2,3) fail text
			null,
			"not a list",
		),
	)

	// max_length = 2
	validator_test(
		validator = new /datum/validator/array(
			key_validator = new /datum/validator/text,
			element_validator = new /datum/validator/num,
			max_length = 2,
		),
		good_data = list(
			list("a" = 1),
			list("a" = 1, "b" = 2),
		),
		bad_data = list(
			list("a" = 1, "b" = 2, "c" = 3),
		),
	)

	// strict_not_associative = TRUE: rejects assoc lists
	validator_test(
		validator = new /datum/validator/array(
			key_validator = new /datum/validator/text,
			strict_not_associative = TRUE,
		),
		good_data = list(
			list("a", "b"),                      // non-assoc
		),
		bad_data = list(
			list("a" = "b"),                     // assoc
			list("a" = null),                    // assoc with null value — still assoc
		),
	)


/datum/unit_test/validator/typepath
	name = parent_type::name + ": TYPEPATH"

/datum/unit_test/validator/typepath/process_tests()
	// no restrictions: any path
	validator_test(
		validator = new /datum/validator/typepath,
		good_data = list(/obj, /obj/item, /datum, /mob),
		bad_data = list("obj", "obj/item", null, 1, list(), "/obj"),
	)

	// subtypeof = /obj
	validator_test(
		validator = new /datum/validator/typepath(subtypeof = /obj),
		good_data = list(/obj, /obj/item),
		bad_data = list(/datum, /mob, "/obj", null),
	)

	// whitelist = list(/obj/item)
	validator_test(
		validator = new /datum/validator/typepath(whitelist = list(/obj/item)),
		good_data = list(/obj/item),
		bad_data = list(/obj, /obj/item/stack, null),
	)

	// blacklist = list(/obj/item)
	validator_test(
		validator = new /datum/validator/typepath(blacklist = list(/obj/item)),
		good_data = list(/obj, /obj/item/stack),
		bad_data = list(/obj/item, null),
	)

	// subtypeof + whitelist: both must pass
	validator_test(
		validator = new /datum/validator/typepath(
			subtypeof = /obj,
			whitelist = list(/obj/item),
		),
		good_data = list(/obj/item),
		bad_data = list(/obj, /obj/item/stack, /datum),
	)

	// normalize tests: "/obj" -> /obj
	var/datum/validator/typepath/normalizer = new

	// input -> expected
	var/list/normalize_cases = list(
		"/obj" = /obj,
		/obj/item = /obj/item,
		"not a path" = null,
	)
	for(var/input,expected in normalize_cases)
		var/normalized = normalizer.normalize(input)
		if(normalized != expected)
			failed += "[normalizer.type]: normalize([json_encode(input)]) returned [json_encode(normalized)], expected [json_encode(expected)]."

	qdel(normalizer)

/datum/unit_test/validator/canvas_grid
	name = parent_type::name + ": CANVAS_GRID"

/datum/unit_test/validator/canvas_grid/process_tests()
	var/datum/validator/canvas_grid/validator = new
	if(!length(validator.valid_canvas_sizes))
		qdel(validator)
		failed += "[validator.type]: no /obj/item/canvas types found, cannot test."
		return

	// pick a valid size from the list
	var/valid_size = validator.valid_canvas_sizes[1]
	qdel(validator)

	var/list/split = splittext(valid_size, "x")
	var/width = text2num(split[1])
	var/height = text2num(split[2])

	// build a valid grid
	var/list/valid_grid = list()
	for(var/x in 1 to width)
		var/list/column = list()
		for(var/y in 1 to height)
			column += "#ffffff"
		valid_grid += list(column)

	// wrong size: one extra column
	var/list/invalid_size_grid = list()
	for(var/x in 1 to width + 1)
		var/list/column = list()
		for(var/y in 1 to height)
			column += "#ffffff"
		invalid_size_grid += list(column)

	// bad HEX
	var/list/invalid_hex_grid = list()
	for(var/x in 1 to width)
		var/list/column = list()
		for(var/y in 1 to height)
			column += "not a color"
		invalid_hex_grid += list(column)

	// ragged: first column shorter
	var/list/ragged_grid = list()
	for(var/x in 1 to width)
		var/list/column = list()
		for(var/y in 1 to height)
			column += "#ffffff"
		if(x == 1)
			column.Cut(1, 2)
		ragged_grid += list(column)

	// unexpected associative row
	var/list/associative_grid = list()
	for(var/x in 1 to width)
		var/list/column = list()
		for(var/y in 1 to height)
			column["#ffffff"] = "payload"
		associative_grid += list(column)

	// unexpected associative cell
	var/list/associative_grid2 = list()
	for(var/x in 1 to width)
		var/list/column = list()
		for(var/y in 1 to height)
			column += "#ffffff"
		associative_grid2[column] = "payload"

	validator_test(
		validator = new /datum/validator/canvas_grid,
		good_data = list(valid_grid),
		bad_data = list(
			null,
			"not a grid",
			list(),
			invalid_size_grid,
			invalid_hex_grid,
			ragged_grid,
			associative_grid,
			associative_grid2,
			list("#ffffff"),  // not a list of lists
		),
	)
