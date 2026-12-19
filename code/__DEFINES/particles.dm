// /obj/effect/abstract/particle_holder/var/particle_flags
// Flags that effect how a particle holder displays something

/// If we're inside something inside a mob, display off that mob too
#define PARTICLE_ATTACH_MOB (1<<0)
#define PARTICLE_FADEOUT (1<<1)
#define PARTICLE_FLICK (1<<2)
#define PARTICLE_NO_TRANSFORM (1<<3)
#define PARTICLE_LIGHT (1<<4)
#define PARTICLE_DISPLACE_EFFECT (1<<5)

#define PARTICLE_FADEOUT_SECONDS (3 SECONDS)
