// Blood level defines
#define NO_BLOOD_STEP        0
#define HANDS_BLOOD_STEP     1
#define FULLBBODY_BLOOD_STEP 2
/* SURGERY STEPS */
/datum/surgery_step
	var/name = "surgery step"
	var/priority = 0	//steps with higher priority would be attempted first

	//type path referencing tools that can be used for this step, and how well are they suited for it
	var/list/allowed_tools = null
	var/list/organic_allowed_qualities = null
	var/list/synth_allowed_qualities   = null
	// type paths referencing mutantraces that this step applies to.
	var/list/allowed_species = list("exclude", IPC)

	//duration of the step
	var/min_duration = 0
	var/max_duration = 0

	//How much blood this step can get on surgeon. 1 - hands, 2 - full body.
	var/blood_level = HANDS_BLOOD_STEP

	//Cloth check
	var/clothless = 1
	var/required_skills = list(/datum/skill/surgery = SKILL_LEVEL_TRAINED)
	var/skills_speed_bonus = -0.30 // -30% for each surplus level
	var/msg = null
	var/self_msg = null
	var/cp_msg = null

// returns how well I is suited for this step
/datum/surgery_step/proc/tool_quality(obj/item/I, mob/living/carbon/C, target_zone)
	if((!organic_allowed_qualities && !synth_allowed_qualities) || !length(I.qualities))
		return FALSE
	
	for(var/quality in I.qualities)
		if(get_suiteble_quality(quality, C, target_zone))
			return I.get_quality(quality)

	return FALSE

/datum/surgery_step/proc/get_suiteble_quality(quality, mob/living/carbon/C, target_zone)
	if(isslime(C))
		return quality in organic_allowed_qualities
		
	var/mob/living/carbon/human/H = C
	var/obj/item/organ/external/bodypart = H.get_bodypart(target_zone)
	if(bodypart.controller.bodypart_type == BODYPART_ROBOTIC)
		return quality in synth_allowed_qualities
	else
		return quality in organic_allowed_qualities

/datum/surgery_step/proc/tool_allowed(obj/item/I)
	for(var/T in allowed_tools)
		if(istype(I, T))
			return allowed_tools[T]
	return FALSE

/datum/surgery_step/proc/can_infect(obj/item/organ/external/bodypart)
	if(bodypart.status & ORGAN_ROBOT)
		return FALSE
	return TRUE

// Checks if this step applies to the mutantrace of the user.
/datum/surgery_step/proc/is_valid_mutantrace(mob/living/carbon/human/target)
	if(ishuman(target) && allowed_species)
		if(("exclude" in allowed_species) == (target.get_species() in allowed_species))
			return FALSE
	return TRUE

// checks whether this step can be applied with the given user and target
/datum/surgery_step/proc/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/I, silent = FALSE)
	if(!ishuman(target))
		return FALSE
	var/obj/item/organ/external/bodypart = target.get_bodypart(target_zone)
	if(!bodypart)
		return FALSE
	if(bodypart.status & ORGAN_BLEEDING && !I.get_quality(QUALITY_SURGERY_CLAMP) && !I.get_quality(QUALITY_SURGERY_CAUTER))
		msg = "<span class='warning'>[target]`s [bodypart.name] bleeding!</span>"
		self_msg = "<span class='warning'>You try to reach operation zone, but [target]`s [bodypart.name] bleeding!</span>"
		user.visible_message(msg, self_msg)
		return FALSE
	return TRUE

/datum/surgery_step/proc/prepare_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/I)
	return TRUE

// does stuff to begin the step, usually just printing messages. Moved germs transfering and bloodying here too
/datum/surgery_step/proc/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/I)
	var/obj/item/organ/external/bodypart = target.get_bodypart(target_zone)
	if(can_infect(bodypart) && bodypart)
		spread_germs_to_organ(bodypart, user, I)
	if(ishuman(user) && prob(60))
		var/mob/living/carbon/human/H = user
		if(blood_level == HANDS_BLOOD_STEP)
			H.bloody_hands(target, 0)
		if(blood_level == FULLBBODY_BLOOD_STEP)
			H.bloody_body(target, 0)
	return TRUE

// does stuff to end the step, which is normally print a message + do whatever this step changes
/datum/surgery_step/proc/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/I)
	return TRUE

// stuff that happens when the step fails
/datum/surgery_step/proc/fail_step(mob/living/user, mob/living/carbon/target, target_zone, obj/item/I)
	if(isslime(target))
		msg = "<span class='warning'>[user]'s hand [pick("slips", "dragged", "spasms")], causing \him to miss the core!</span>"
		self_msg = "<span class='warning'>Your`s hand [pick("slips", "dragged", "spasms")], causing \him to miss the core!</span>"

	else if(ishuman(target))
		var/mob/living/carbon/human/surgery_victim = target
		var/obj/item/organ/external/bodypart = surgery_victim.get_bodypart(target_zone)
		msg = "<span class='warning'>[user]'s hand [pick("slips", "dragged", "spasms")], when you operate [surgery_victim]!</span>"
		self_msg = "<span class='warning'>Your hand [pick("slips", "dragged", "spasms")], when you operate [surgery_victim]!</span>"

		bodypart.take_damage(pick(5, 10, 20), 0, DAM_SHARP|DAM_EDGE, I)
		bodypart.trauma_kit = FALSE
		bodypart.burn_kit = FALSE
		if((I.get_quality(QUALITY_SURGERY_SAW) || I.get_quality(QUALITY_SURGERY_RETRACT)) && !isstump(bodypart) && pick(0, 1))
			bodypart.fracture()
		if((I.get_quality(QUALITY_SURGERY_CUTTING) ||  I.get_quality(QUALITY_SURGERY_SAW)) && bodypart.open == BP_RIBCAGE_OS)
			if(pick(0, 1))
				for(var/obj/item/organ in bodypart.bodypart_organs)
					if(isorgan(organ))
						if(pick(0, 1))
							organ.take_damage(10, 0, DAM_SHARP|DAM_EDGE, I)
		if(bodypart.open >= BP_RETRACT_OS && check_inside(bodypart))
		//implant remove
			bodypart.take_damage(20, 0, DAM_SHARP|DAM_EDGE, I)
			if(length(bodypart.embedded_objects))
				var/fail_prob = 10
				fail_prob += 100 - tool_quality(I, surgery_victim, target_zone)
				var/obj/item/weapon/implant/imp = locate(/obj/item/weapon/implant) in bodypart.embedded_objects
				if(prob(fail_prob))
					user.visible_message("<span class='warning'>Something cheeps inside [CASE(bodypart, GENITIVE_CASE)] [surgery_victim]!</span>")
					playsound(imp, 'sound/items/countdown.ogg', VOL_EFFECTS_MASTER, null, FALSE, null, -3)
					addtimer(CALLBACK(imp, TYPE_PROC_REF(/obj/item/weapon/implant, use_implant)), 3 SECONDS)

	if(msg && self_msg)
		user.visible_message(msg, self_msg)

/// Outputs a consolidated warning about necrotic organs that can't be treated by "fix" step.
/datum/surgery_step/proc/necrotic_organs_warning(mob/living/user, mob/living/carbon/human/target, list/dead_organs)
	if(!length(dead_organs))
		return
	var/list/organ_names = list()
	for(var/obj/item/organ/internal/IO as anything in dead_organs)
		organ_names += IO.name
	if(organ_names.len == 1)
		to_chat(user, "<span class='warning'>[target]'s [organ_names[1]] is necrotic and can't be treated this way.</span>")
	else
		to_chat(user, "<span class='warning'>[target]'s [get_english_list(organ_names)] are necrotic and can't be treated this way.</span>")

/proc/spread_germs_to_organ(obj/item/organ/external/bodypart, mob/living/carbon/human/user, obj/item/I)
	if(!istype(user) || !istype(bodypart))
		return

	var/germ_level = 0
	if(user.gloves)
		germ_level += user.gloves.germ_level
	else
		germ_level += user.germ_level

	if(I.blood_DNA && I.blood_DNA.len) //germs from blood-stained tools
		germ_level += GERM_LEVEL_AMBIENT * 0.25

	if(HAS_TRAIT(I, TRAIT_XENO_FUR))
		germ_level += GERM_LEVEL_AMBIENT * 0.25

	if(ishuman(user) && !user.is_skip_breathe() && !user.wear_mask) //wearing a mask helps preventing people from breathing germs into open incisions
		germ_level += user.germ_level * 0.25

	bodypart.germ_level = max(germ_level, bodypart.germ_level)
	if(bodypart.germ_level)
		bodypart.owner.bad_bodyparts |= bodypart

/proc/checks_for_surgery(mob/living/carbon/M, mob/living/user, check_covering = TRUE)
	if(!user.Adjacent(M))
		return FALSE
	if(!can_operate(M, user))
		return FALSE
	if(!istype(M))
		return FALSE
	if(user.a_intent == INTENT_HARM)	//check for Hippocratic Oath
		return FALSE
	if(user.is_busy(null)) // No target so we allow multiple players to do surgeries on one pawn.
		return FALSE
	if(ishuman(M) && check_covering)
		return check_human_covering(M, user)
	return TRUE

/proc/get_human_covering(mob/living/carbon/human/T)
	var/covered
	for(var/obj/item/I in list(T.wear_suit, T.w_uniform, T.gloves, T.glasses, T.head, T.wear_mask, T.shoes))
		if(I && I.body_parts_covered)
			covered |= I.body_parts_covered
	return covered

/proc/check_covered_bodypart(mob/living/carbon/human/T, covered)
	for(var/obj/item/I in list(T.wear_suit, T.w_uniform, T.gloves, T.glasses, T.head, T.wear_mask, T.shoes))
		if(I && I.body_parts_covered & covered)
			return TRUE
	return FALSE

/proc/get_clothing_by_covered_bodypart(mob/living/carbon/human/T, covered)
	var/static/list/zone_by_clothing_part = list(
		BP_CHEST = UPPER_TORSO,
		BP_GROIN = LOWER_TORSO,
		BP_L_LEG = LEG_LEFT,
		BP_R_LEG = LEG_RIGHT,
		BP_L_ARM = ARM_LEFT,
		BP_R_ARM = ARM_RIGHT,
		BP_HEAD = HEAD,
	)
	var/zone = zone_by_clothing_part[covered]
	for(var/obj/item/clothing/I in list(T.wear_suit, T.w_uniform, T.gloves, T.glasses, T.head, T.wear_mask, T.shoes))
		if(I && (I.body_parts_covered & zone))
			return I
	return FALSE

/proc/check_human_covering(mob/living/carbon/human/T, mob/living/user, covered)
	var/static/list/zone_by_clothing_part = list(
		BP_CHEST = UPPER_TORSO,
		BP_GROIN = LOWER_TORSO,
		BP_L_LEG = LEG_LEFT,
		BP_R_LEG = LEG_RIGHT,
		BP_L_ARM = ARM_LEFT,
		BP_R_ARM = ARM_RIGHT,
		BP_HEAD = HEAD,
		O_MOUTH = FACE,
		O_EYES = EYES,
	)

	var/zone = zone_by_clothing_part[user.get_targetzone()]
	if(!zone)
		return TRUE

	return !check_covered_bodypart(T, zone)

/proc/has_medical_hud(mob/living/user)
	return user.has_atom_hud(DATA_HUD_MEDICAL) || user.has_atom_hud(DATA_HUD_MEDICAL_ADV)

/proc/can_use_surgery_radial(mob/living/user)
	if(isrobot(user))
		return TRUE
	if(!ishuman(user))
		return FALSE
	return is_skill_competent(user, list(/datum/skill/surgery = SKILL_LEVEL_PRO))

/proc/get_surgery_environment_items(mob/living/user, list/robot_slots, list/robot_carriers)
	var/list/items = list()

	if(isrobot(user))
		var/mob/living/silicon/robot/R = user
		var/list/active_modules = list(R.module_state_1, R.module_state_2, R.module_state_3)
		for(var/slot in 1 to active_modules.len)
			var/obj/item/carrier = active_modules[slot]
			if(!carrier)
				continue
			var/obj/item/I = SEND_SIGNAL(carrier, COMSIG_HAND_GET_ITEM)
			if(!I)
				I = carrier
			items |= I
			if(robot_slots)
				robot_slots[I] = slot
			if(robot_carriers)
				robot_carriers[I] = carrier
		return items

	var/datum/personal_crafting/C = new
	for(var/obj/item/I in C.get_environment(user))
		items |= I
		if(istype(I, /obj/item/weapon/storage))
			var/obj/item/weapon/storage/S = I
			if(S.try_open(user, check_only = TRUE))
				for(var/obj/item/SI in S.contents)
					items |= SI
	qdel(C)
	return items

/proc/get_available_surgery_tools(mob/living/user, mob/living/carbon/human/target, target_zone, list/robot_slots, list/robot_carriers)
	var/list/best_for_step = list()
	var/list/items = get_surgery_environment_items(user, robot_slots, robot_carriers)

	if(!items.len)
		return best_for_step

	for(var/datum/surgery_step/S in surgery_steps)
		if(!S.is_valid_mutantrace(target))
			continue
		var/best_quality = 0
		var/obj/item/best_tool
		for(var/obj/item/I in items)
			if(isrobot(user) && istype(S, /datum/surgery_step/surgery_drill/place_item) && robot_carriers && robot_carriers[I] == I)
				continue
			var/quality = S.tool_quality(I, target, target_zone)
			if(!quality || quality <= best_quality)
				continue
			if(!S.can_use(user, target, target_zone, I, TRUE))
				continue
			best_tool = I
			best_quality = quality
			if(best_quality >= 100)
				break
		if(best_tool)
			best_for_step[S] = best_tool

	return best_for_step

/proc/build_surgery_radial_choices(list/best_for_step, list/choice_to_step, list/choice_to_tool_loc, list/choice_to_tool_parent_loc)
	var/list/step_choices = list()
	var/list/used_step_names = list()

	for(var/datum/surgery_step/S in best_for_step)
		var/obj/item/I = best_for_step[S]
		var/choice_name = avoid_assoc_duplicate_keys(S.name, used_step_names)
		step_choices[choice_name] = image(icon = I.icon, icon_state = I.icon_state)
		choice_to_step[choice_name] = S
		choice_to_tool_loc[choice_name] = I.loc
		if(istype(I.loc, /obj/item/weapon/storage))
			choice_to_tool_parent_loc[choice_name] = I.loc.loc

	return step_choices

/proc/restore_displaced_surgery_item(mob/living/carbon/human/user, list/tool_state)
	var/obj/item/dropped_item = tool_state["dropped_item"]
	var/turf/dropped_turf = tool_state["dropped_turf"]
	if(QDELETED(dropped_item) || dropped_item.loc != dropped_turf || !user.Adjacent(dropped_turf))
		return

	var/dropped_hand = tool_state["dropped_hand"]
	var/hand_slot = dropped_hand ? SLOT_L_HAND : SLOT_R_HAND
	if(!dropped_item.mob_can_equip(user, hand_slot, TRUE))
		return
	dropped_item.mob_pickup(user, dropped_hand)

/proc/is_surgery_tool_source_valid(mob/living/carbon/human/user, obj/item/I, atom/tool_original_loc, atom/tool_original_parent_loc)
	if(QDELETED(I) || I.loc != tool_original_loc)
		return FALSE
	if(istype(tool_original_loc, /obj/item/weapon/storage))
		var/obj/item/weapon/storage/S = tool_original_loc
		return S.loc == tool_original_parent_loc && S.try_open(user, check_only = TRUE)
	if(isturf(tool_original_loc))
		return user.Adjacent(I)
	return tool_original_loc == user && (user.l_hand == I || user.r_hand == I)

/proc/can_restore_surgery_tool_to_storage(mob/living/carbon/human/user, obj/item/I, obj/item/weapon/storage/S, atom/tool_original_parent_loc)
	if(QDELETED(I) || QDELETED(S) || S.loc != tool_original_parent_loc || !S.try_open(user, check_only = TRUE))
		return FALSE
	if(I.loc == S)
		return TRUE
	return S.can_be_inserted(I, TRUE)

/proc/try_restore_surgery_tool_to_storage(mob/living/carbon/human/user, obj/item/I, obj/item/weapon/storage/S, atom/tool_original_parent_loc)
	if(!can_restore_surgery_tool_to_storage(user, I, S, tool_original_parent_loc))
		return FALSE
	if(I.loc == S)
		return TRUE
	if(!isturf(I.loc))
		return FALSE
	return S.handle_item_insertion(I, prevent_warning = TRUE)

/proc/prepare_surgery_tool(mob/living/carbon/human/user, obj/item/I, atom/tool_original_loc, atom/tool_original_parent_loc)
	var/list/tool_state = list(
		"original_hand" = user.hand,
		"tool_original_loc" = tool_original_loc,
		"tool_original_parent_loc" = tool_original_parent_loc,
	)

	if(I.loc == user)
		var/chosen_hand
		if(user.l_hand == I)
			chosen_hand = 1
		else if(user.r_hand == I)
			chosen_hand = 0
		else
			return
		user.activate_hand(chosen_hand)
		if(user.hand != chosen_hand || user.get_active_hand() != I)
			return
		return tool_state

	var/chosen_hand
	for(var/i in 1 to 2)
		var/hand_index = i == 1 ? user.hand : !user.hand
		var/hand_slot = hand_index ? SLOT_L_HAND : SLOT_R_HAND
		if(I.mob_can_equip(user, hand_slot, TRUE))
			chosen_hand = hand_index
			break

	if(isnull(chosen_hand))
		for(var/i in 1 to 2)
			var/hand_index = i == 1 ? user.hand : !user.hand
			var/hand_slot = hand_index ? SLOT_L_HAND : SLOT_R_HAND
			var/obj/item/held_item = hand_index ? user.l_hand : user.r_hand
			if(!held_item || held_item == tool_original_loc || held_item.flags & (NODROP | DROPDEL | ABSTRACT))
				continue
			if(!user.has_bodypart_for_slot(hand_slot) || !user.specie_has_slot(hand_slot))
				continue

			user.activate_hand(hand_index)
			if(user.hand != hand_index)
				continue
			var/turf/dropped_turf = get_turf(user)
			if(!user.drop_item(dropped_turf) || held_item.loc != dropped_turf)
				return
			tool_state["dropped_item"] = held_item
			tool_state["dropped_turf"] = dropped_turf
			tool_state["dropped_hand"] = hand_index
			if(!I.mob_can_equip(user, hand_slot, TRUE))
				restore_displaced_surgery_item(user, tool_state)
				return
			chosen_hand = hand_index
			break

	if(isnull(chosen_hand))
		return

	user.activate_hand(chosen_hand)
	if(user.hand != chosen_hand)
		restore_displaced_surgery_item(user, tool_state)
		return

	var/picked_up = I.mob_pickup(user, chosen_hand)
	if(!picked_up || user.get_active_hand() != I)
		if(istype(tool_original_loc, /obj/item/weapon/storage))
			var/obj/item/weapon/storage/S = tool_original_loc
			try_restore_surgery_tool_to_storage(user, I, S, tool_original_parent_loc)
		restore_displaced_surgery_item(user, tool_state)
		return

	return tool_state

/proc/restore_surgery_tool(mob/living/carbon/human/user, obj/item/I, list/tool_state)
	var/atom/tool_original_loc = tool_state["tool_original_loc"]
	var/atom/tool_original_parent_loc = tool_state["tool_original_parent_loc"]

	if(!QDELETED(I) && (user.l_hand == I || user.r_hand == I))
		var/chosen_hand = user.l_hand == I ? 1 : 0
		user.activate_hand(chosen_hand)
		if(user.hand == chosen_hand && user.get_active_hand() == I)
			if(istype(tool_original_loc, /obj/item/weapon/storage))
				var/obj/item/weapon/storage/S = tool_original_loc
				var/returned = FALSE
				if(can_restore_surgery_tool_to_storage(user, I, S, tool_original_parent_loc))
					var/turf/drop_turf = get_turf(user)
					if(user.drop_item(drop_turf) && I.loc == drop_turf)
						returned = try_restore_surgery_tool_to_storage(user, I, S, tool_original_parent_loc)
				if(!returned && user.get_active_hand() == I)
					user.drop_item(get_turf(user))
				if(!returned)
					to_chat(user, "<span class='warning'>[I] can no longer be returned to [S], leaving it on the floor.</span>")
			else if(isturf(tool_original_loc))
				var/atom/drop_target = user.Adjacent(tool_original_loc) ? tool_original_loc : get_turf(user)
				user.drop_item(drop_target)
			else if(tool_original_loc != user)
				user.drop_item(get_turf(user))

	restore_displaced_surgery_item(user, tool_state)
	user.activate_hand(tool_state["original_hand"])

/proc/try_show_surgery_radial_menu(mob/living/user, mob/living/carbon/human/target, target_zone)
	set waitfor = FALSE

	if(QDELETED(user) || QDELETED(target))
		return
	if(!ishuman(user) && !isrobot(user))
		return
	if(!has_medical_hud(user))
		return
	if(!can_use_surgery_radial(user))
		return
	if(!ishuman(target))
		return
	if(!user.client)
		return
	if(!user.Adjacent(target) || user.incapacitated())
		return

	var/list/robot_slots = list()
	var/list/robot_carriers = list()
	var/list/best_for_step = get_available_surgery_tools(user, target, target_zone, robot_slots, robot_carriers)
	if(!best_for_step.len)
		return

	var/list/choice_to_step = list()
	var/list/choice_to_tool_loc = list()
	var/list/choice_to_tool_parent_loc = list()
	var/list/step_choices = build_surgery_radial_choices(best_for_step, choice_to_step, choice_to_tool_loc, choice_to_tool_parent_loc)

	var/chosen_name = show_radial_menu(user, target, step_choices, radius = 36, require_near = TRUE, tooltips = TRUE)

	if(!chosen_name || QDELETED(user) || QDELETED(target))
		return
	if(!user.client || !has_medical_hud(user) || !can_use_surgery_radial(user))
		return
	if(user.incapacitated() || HAS_TRAIT(user, TRAIT_IMMOBILIZED) || user.get_targetzone() != target_zone)
		return
	if(!checks_for_surgery(target, user, FALSE))
		return

	var/datum/surgery_step/chosen_step = choice_to_step[chosen_name]
	var/obj/item/I = best_for_step[chosen_step]
	if(QDELETED(I) || !(chosen_step in surgery_steps))
		return
	if(!chosen_step.tool_quality(I, target, target_zone) || !chosen_step.is_valid_mutantrace(target) || !chosen_step.can_use(user, target, target_zone, I, TRUE))
		return

	if(isrobot(user))
		var/mob/living/silicon/robot/R = user
		var/slot = robot_slots[I]
		var/obj/item/carrier = robot_carriers[I]
		var/list/active_modules = list(R.module_state_1, R.module_state_2, R.module_state_3)
		if(!slot || active_modules[slot] != carrier)
			return
		var/obj/item/current_tool = SEND_SIGNAL(carrier, COMSIG_HAND_GET_ITEM)
		if(!current_tool)
			current_tool = carrier
		if(current_tool != I)
			return
		R.select_module(slot)
		if(R.get_active_hand() != I)
			return
		if(do_surgery(target, user, I, from_radial = TRUE, forced_zone = target_zone, selected_step = chosen_step))
			INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(try_show_surgery_radial_menu), user, target, target_zone)
		return

	var/atom/tool_original_loc = choice_to_tool_loc[chosen_name]
	var/atom/tool_original_parent_loc = choice_to_tool_parent_loc[chosen_name]
	var/mob/living/carbon/human/H = user
	if(!is_surgery_tool_source_valid(H, I, tool_original_loc, tool_original_parent_loc))
		return
	var/list/tool_state = prepare_surgery_tool(H, I, tool_original_loc, tool_original_parent_loc)
	if(!tool_state)
		to_chat(user, "<span class='warning'>You can't safely pick up [I].</span>")
		return

	var/surgery_started = do_surgery(target, user, I, from_radial = TRUE, forced_zone = target_zone, selected_step = chosen_step)
	restore_surgery_tool(H, I, tool_state)
	if(surgery_started)
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(try_show_surgery_radial_menu), user, target, target_zone)

/proc/do_surgery(mob/living/carbon/M, mob/living/user, obj/item/I, from_radial = FALSE, forced_zone = null, datum/surgery_step/selected_step = null)
	if(from_radial && !selected_step)
		return FALSE
	if(selected_step && !(selected_step in surgery_steps))
		return FALSE
	var/target_zone = forced_zone || user.get_targetzone()
	var/covered
	if(ishuman(M))
		covered = get_human_covering(M)

	var/skillcheck = list(/datum/skill/surgery = SKILL_LEVEL_TRAINED)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/bodypart = H.get_bodypart(target_zone)
		if(bodypart.controller.bodypart_type == BODYPART_ROBOTIC)
			skillcheck = list(/datum/skill/engineering = SKILL_LEVEL_TRAINED)

	if(!handle_fumbling(user, M, SKILL_TASK_AVERAGE, skillcheck, "<span class='notice'>You fumble around figuring out how to operate [M].</span>"))
		return

	var/list/steps_to_try = selected_step ? list(selected_step) : surgery_steps
	for(var/datum/surgery_step/S in steps_to_try)
		//check, if target undressed for clothless operations
		if(S.clothless && ishuman(M) && !check_human_covering(M, user, covered))
			return FALSE

		//check if I is right or close enough and if this step is possible
		if((S.tool_allowed(I) || S.tool_quality(I, M, target_zone)) && S.can_use(user, M, target_zone, I) && S.is_valid_mutantrace(M))
			if(!S.prepare_step(user, M, target_zone, I))	//for some kind of checks
				return TRUE

			S.begin_step(user, M, target_zone, I)		//...start on it
			var/step_duration = rand(S.min_duration, S.max_duration)

			//We had proper tools! (or RNG smiled.) and User did not move or change hands.
			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				if(prob(H.traumatic_shock) && !H.incapacitated(NONE))
					to_chat(user, "<span class='warning'>The patient is writhing in pain, this interferes with the operation!</span>")

					S.fail_step(user, H, target_zone, I) //patient movements due to pain interfere with surgery
			var/datum/dirt_cover/blood_datum = M.get_blood_datum()
			var/blood_color = length(blood_datum::color) == 7 ? "[blood_datum::color]99" : blood_datum::color
			if((user.mood_prob(S.tool_quality(I, M, target_zone)) || user.mood_prob(S.tool_allowed(I))) && I.use_tool(M,user, step_duration, volume=100, required_skills_override = S.required_skills, skills_speed_bonus = S.skills_speed_bonus, particle_type = /particles/tool/surgery, particle_params = list("color" = blood_color)) && user.get_targetzone() && target_zone == user.get_targetzone())
				S.end_step(user, M, target_zone, I)		//finish successfully
			else if(user.get_active_hand() ==I && user.Adjacent(M))		//or (also check for tool in hands and being near the target)
				S.fail_step(user, M, target_zone, I)		//malpractice~
			else	// this failing silently was a pain.
				to_chat(user, "<span class='warning'>You must remain close to your patient to conduct surgery.</span>")

			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				H.update_surgery()
				// When called from manual I use, kick off the radial chain for the next step.
				// When called from radial, it re-opens itself after the step (via INVOKE_ASYNC).
				if(!from_radial)
					try_show_surgery_radial_menu(user, H, target_zone)
			return	TRUE	  		//don't want to do weapony things after surgery
	return FALSE

/proc/sort_surgeries()
	var/gap = surgery_steps.len
	var/swapped = 1
	while (gap > 1 || swapped)
		swapped = 0
		if(gap > 1)
			gap = round(gap / 1.247330950103979)
		if(gap < 1)
			gap = 1
		for(var/i = 1; gap + i <= surgery_steps.len; i++)
			var/datum/surgery_step/l = surgery_steps[i]		//Fucking hate
			var/datum/surgery_step/r = surgery_steps[gap+i]	//how lists work here
			if(l.priority < r.priority)
				surgery_steps.Swap(i, gap + i)
				swapped = 1

/datum/surgery_step/ipc
	name = "IPC surgery"
	allowed_species = list(IPC)
	required_skills = list(/datum/skill/engineering = SKILL_LEVEL_TRAINED, /datum/skill/surgery = SKILL_LEVEL_NOVICE)
	skills_speed_bonus = -0.2

/datum/surgery_step/proc/fix_eyes(mob/living/user, mob/living/carbon/human/surgery_victim, obj/item/I)
	var/obj/item/organ/internal/eyes/eyes = surgery_victim.organs_by_name[O_EYES]
	msg = "<span class='notice'>[user] finish mending the nerves and lenses in [surgery_victim]'s eyes with \the [I].</span>"
	self_msg = "<span class='notice'>You finish mending the nerves and lenses in [surgery_victim]'s eyes with \the [I].</span>"

	surgery_victim.cure_nearsighted(list(EYE_DAMAGE_TRAIT, EYE_DAMAGE_TEMPORARY_TRAIT))
	surgery_victim.sdisabilities &= ~BLIND
	eyes.damage = 0

/datum/surgery_step/proc/prepare_to_detach_brain(mob/living/user, mob/living/carbon/human/surgery_victim, obj/item/organ/external/bodypart, obj/item/I)
	var/mob/living/simple_animal/borer/borer = surgery_victim.has_brain_worms()
	if(borer)
		borer.detatch() //Should remove borer if the brain is removed - RR
	surgery_victim.log_combat(user, "debrained with [I.name] (INTENT: [uppertext(user.a_intent)])")
	SEND_SIGNAL(user, COMSIG_HUMAN_HARMED_OTHER, surgery_victim)

	if(surgery_victim.get_species() == IPC)
		var/obj/item/organ/external/chest/robot/ipc/ipc_chest = bodypart
		var/obj/item/device/mmi/mmi_positron = new ipc_chest.posibrain_type(surgery_victim.loc)
		if(ipc_chest.posibrain_species == DIONA)
			var/mob/living/carbon/monkey/diona/nymph = new(surgery_victim)
			nymph.real_name = surgery_victim.real_name
			nymph.name = surgery_victim.real_name
			nymph.dna = surgery_victim.dna.Clone()
			nymph.dna.SetSEState(MONKEYBLOCK, 1)
			nymph.dna.SetSEValueRange(MONKEYBLOCK, 0xDAC, 0xFFF)
			if(surgery_victim.mind)
				surgery_victim.mind.transfer_to(nymph)
			for(var/datum/language/L as anything in surgery_victim.languages)
				nymph.add_language(L.name, surgery_victim.languages[L])
			for(var/datum/quirk/Q in surgery_victim.roundstart_quirks)
				nymph.saved_quirks += Q.type
			mmi_positron.transfer_nymph(nymph)
		else
			mmi_positron.transfer_identity(surgery_victim)

	surgery_victim.death()//You want them to die after the brain was transferred, so not to trigger client death() twice.
