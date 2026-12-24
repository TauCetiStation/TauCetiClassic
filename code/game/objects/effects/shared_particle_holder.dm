#define SHARED_PARTICLE_HOLDER_INDEX 1
#define SHARED_PARTICLE_USER_NUM_INDEX 2
// Assoc list of particle type/key -> list(list of particle holders, number of particle users)
var/global/list/shared_particles = list()

//A more abstract version of particle holder not bound to a specific object
/obj/effect/abstract/shared_particle_holder
	name = "shared particle holder"
	desc = "How are you reading this? Please make a bug report :)"
	appearance_flags = KEEP_APART|KEEP_TOGETHER|TILE_BOUND|PIXEL_SCALE|LONG_GLIDE
	vis_flags = VIS_INHERIT_PLANE
	layer = INFRONT_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	/// Holds info about how this particle emitter works
	/// See \code\__DEFINES\particles.dm
	var/particle_flags = NONE
	var/obj/effect/abstract/particle_holder/Holder

/obj/effect/abstract/shared_particle_holder/atom_init(mapload, particle_path = /particles/smoke, particle_flags = NONE)
	. = ..()
	// Shouldn't exist outside of nullspace
	loc = null
	src.particle_flags = particle_flags
	Holder = new /obj/effect/abstract/particle_holder(src, particle_path, particle_flags)

	if(particle_flags & PARTICLE_DISPLACE_EFFECT)
		vis_flags &= ~VIS_INHERIT_PLANE
		plane = DISTORTION_PLANE

	if(particle_flags & PARTICLE_NO_TRANSFORM)
		appearance_flags |= RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM

/obj/effect/abstract/shared_particle_holder/Destroy(force)
	Holder.delete_particle()
	Holder = null
	return ..()

/* Adds (or creates and adds) a shared particle holder
 * Shared particle holders are held in nullspace and added to vis_contents of all atoms using it
 * in order to save clientside performance by making clients only render 3-5 particle holders
 * for 400 objects using them. This should be prioritized over normal particles when possible if it is known
 * that there will be a lot of objects using certain particles.
 * custom_key can be used to create a new pool of already existing particle type in case you're planning to edit holder's color or properties
 * pool_size controls how many particle holders per type are created. Any objects over this cap will pick an existing holder from the pool
 */
var/global/list/delayed_shared_particles = list()
/proc/add_delayed_particles()
	for(var/list/particle_params in delayed_shared_particles)
		var/atom/movable/AM = particle_params[1]
		AM.add_shared_particles(particle_params[2], particle_params[3], particle_params[4], particle_params[5])

/atom/movable/proc/add_shared_particles(particle_type, custom_key = null, particle_flags = NONE, pool_size = 3)
	if(SSticker.current_state < GAME_STATE_PLAYING)
		global.delayed_shared_particles += list(list(src, particle_type, custom_key, particle_flags, pool_size))
		return

	var/particle_key = custom_key || "[particle_type]"
	if (!global.shared_particles[particle_key])
		global.shared_particles[particle_key] = list(list(new /obj/effect/abstract/shared_particle_holder(null, particle_type, particle_flags)), 1)
		vis_contents += global.shared_particles[particle_key][SHARED_PARTICLE_HOLDER_INDEX][1]
		return global.shared_particles[particle_key][SHARED_PARTICLE_HOLDER_INDEX][1]

	var/list/type_holders = global.shared_particles[particle_key][SHARED_PARTICLE_HOLDER_INDEX]
	for (var/obj/effect/abstract/shared_particle_holder/particle_holder as anything in type_holders)
		if (particle_holder in vis_contents)
			return particle_holder

	if (length(type_holders) < pool_size)
		var/obj/effect/abstract/shared_particle_holder/new_holder = new(null, particle_type, particle_flags)
		type_holders += new_holder
		vis_contents += new_holder
		global.shared_particles[particle_key][SHARED_PARTICLE_USER_NUM_INDEX] += 1
		return new_holder

	var/obj/effect/abstract/shared_particle_holder/particle_holder = pick(type_holders)
	vis_contents += particle_holder
	global.shared_particles[particle_key][SHARED_PARTICLE_USER_NUM_INDEX] += 1
	return particle_holder

/atom/movable/proc/has_shared_particles(particle_type, custom_key = null)
	var/particle_key = custom_key || "[particle_type]"
	if (!global.shared_particles[particle_key])
		return FALSE

	var/list/type_holders = global.shared_particles[particle_key][SHARED_PARTICLE_HOLDER_INDEX]
	for (var/obj/effect/abstract/shared_particle_holder/particle_holder as anything in type_holders)
		if (particle_holder in vis_contents)
			return TRUE
	return FALSE

/* Removes shared particles from object's vis_contents and disposes of it if nothing uses that type/key of particle
 * particle_key can be either a type (if no custom_key was passed) or said custom_key
 */
/atom/movable/proc/remove_shared_particles(particle_key, delete_on_empty = TRUE)
	if (!particle_key)
		return

	if (ispath(particle_key))
		particle_key = "[particle_key]"

	if (!global.shared_particles[particle_key])
		return

	var/list/type_holders = global.shared_particles[particle_key][SHARED_PARTICLE_HOLDER_INDEX]
	for (var/obj/effect/abstract/shared_particle_holder/particle_holder as anything in type_holders)
		if (!(particle_holder in vis_contents))
			continue

		vis_contents -= particle_holder
		global.shared_particles[particle_key][SHARED_PARTICLE_USER_NUM_INDEX] -= 1

		if (delete_on_empty && global.shared_particles[particle_key][SHARED_PARTICLE_USER_NUM_INDEX] <= 0)
			QDEL_LIST(type_holders)
			global.shared_particles -= particle_key
		return

#undef SHARED_PARTICLE_HOLDER_INDEX
#undef SHARED_PARTICLE_USER_NUM_INDEX
