/datum/validator/text
	/// max string length in unicode characters (length_char)
	/// message will be decoded for comparison so 
	/// encoded symbols like "&amp;" (&) calculated as one character
	VAR_PROTECTED/max_length

	VAR_PROTECTED/allow_newline = FALSE

/datum/validator/text/New(max_length, allow_newline)
	SHOULD_CALL_PARENT(TRUE)

	if(isnum(max_length))
		src.max_length = max_length

	if(!isnull(allow_newline))
		src.allow_newline = allow_newline

/datum/validator/text/validate(data)
	SHOULD_CALL_PARENT(TRUE)

	if(!istext(data) || !length(data))
		return FALSE

	// special characters should be encoded or stripped
	// check it just in case
	var/static/regex/not_allowed = regex(@@[<>"']@)
	if(findtext(data, not_allowed))
		return FALSE

	if(!allow_newline && findtext(data, "\n"))
		return FALSE

	if(isnum(max_length) && length_char(html_decode(data)) > max_length)
		return FALSE

	return TRUE

/datum/validator/text/message
	max_length = MAX_MESSAGE_LEN

/datum/validator/text/name
	max_length = MAX_NAME_LEN

/datum/validator/text/lname
	max_length = MAX_LNAME_LEN
