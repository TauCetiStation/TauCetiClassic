/particles/proc/change_dir(newDir)
	return

/particles/tool
	icon = 'icons/effects/particles/tools.dmi'

	width = 100
	height = 100

	count = 3
	spawning = 0.25

	lifespan = 10
	fadein = 2
	fade = 5

	position = generator("box", list(-2, -4, 0), list(2, -0, 0))
	velocity = generator("box", list(-3, 2, 0), list(3, 4, 0), "SQUARE_RAND")

	gravity = list(0, -0.85, 0)
	friction = 0.1
	spin = generator("num", -7, 7, "SQUARE_RAND")

/particles/tool/New(usageDir)
	..()

/particles/tool/change_dir(newDir)
	if(!newDir)
		return

	var/offsetX = X_OFFSET(8, newDir)
	var/offsetY = Y_OFFSET(8, newDir)

	position = generator("box", list(-2 + offsetX, -4 + offsetY, 0), list(2 + offsetX, -0 + offsetY, 0))

/particles/tool/wrench
	icon_state = list("wrench1", "wrench2", "wrench3", "wrench4", "wrench5")

/particles/tool/screw
	icon_state = list("screw1", "screw2", "screw3", "screw4", "screw5", "screw6")

/particles/tool/cut
	icon_state = list("cut1", "cut2", "cut3", "cut4", "cut5", "cut6", "cut7", "cut8", "cut9", "cut10", "cut11", "cut12")

/particles/tool/signal
	icon = 'icons/effects/particles/symbols.dmi'
	icon_state = list("0", "1")

	count = 10
	spawning = 0.5

	lifespan = 5
	fadein = 2
	fade = 5

	position = generator("box", list(-2, -4, 0), list(2, -0, 0))
	velocity = null

	gravity = list(0, 1.5, 0)
	friction = 0.1

	spin = null

	color = "#00ff00"

/particles/tool/signal/emag
	color = "#ff0000"

/particles/tool/generic
	icon_state = list("generic1")

/particles/tool/surgery
	icon = 'icons/effects/particles/clouds.dmi'
	icon_state = list("cloud1", "cloud2", "cloud3")

	count = 5
	spawning = 0.3

	lifespan = 15
	fadein = 2
	fade = 5

	velocity = null

	gravity = list(0, 0, 0)
	friction = 0

	rotation = generator("num", -180, 180, "NORMAL_RAND")

	spin = null
	color = "#dd000099"

	scale = generator("num", 1, 1.5, "UNIFORM_RAND")

/particles/tool/digging
	count = 5
	spawning = 5
	scale = list(0.75, 0.75)

	icon = 'icons/effects/particles/mining.dmi'
	icon_state = list("rock1", "rock2", "rock3", "rock4", "rock5", "rock6", "rock7", "rock8")

/particles/tool/drill_mineral
	icon = 'icons/effects/particles/mining.dmi'
	icon_state = list("rock1", "rock2", "rock3", "rock4", "rock5", "rock6", "rock7", "rock8")

/particles/tool/digging/trash
	icon = 'icons/obj/structures/scrap/trash.dmi'
	icon_state = list("base1", "base2", "base3", "base4", "base5", "base6", "base7", "base8", "base9", "base10", "base11", "base12", "base13", "base14", "base15", "base16", "base17", "base18")

/particles/tool/squeeze_trash
	icon = 'icons/obj/structures/scrap/trash.dmi'
	icon_state = list("base1", "base2", "base3", "base4", "base5", "base6", "base7", "base8", "base9", "base10", "base11", "base12", "base13", "base14", "base15", "base16", "base17", "base18")



/particles/tool/digging/wood
	icon = 'icons/effects/particles/woodhit.dmi'
	icon_state = list("wood1", "wood2", "wood3")

/particles/tool/digging/metal
	icon = 'icons/effects/particles/metalhit.dmi'
	icon_state = list("metal1", "metal2", "metal3")

/particles/tool/digging/glass
	icon = 'icons/effects/particles/glasshit.dmi'
	icon_state = list("glass1", "glass2", "glass3")

/particles/tool/digging/glass/phoron
	icon_state = list("phoronglass1", "phoronglass2", "phoronglass3")

/particles/tool/digging/watersplash
	count = 25
	spawning = 25

	gradient = list("#336699ff", "#ffffff55")
	color_change = 0.1

	icon = null
	icon_state = null

/particles/tool/digging/flowerpot
	count = 25
	spawning = 25

	color = generator("color", "#2a1e23", "#7d6756", "NORMAL_RAND")

	icon = null
	icon_state = null

	position = generator("box", list(-2, -12, 0), list(2, -8, 0))

/particles/tool/digging/snow
	icon = 'icons/effects/particles/clouds.dmi'
	icon_state = list("cloud1", "cloud2", "cloud3")

	count = 10
	spawning = 10

	scale = 0.4

/particles/tool/signal/music
	icon = 'icons/effects/particles/music.dmi'
	icon_state = list("1", "2", "3", "4")

	fade = 3
	lifespan = 7

	color = generator("color", "#ff0000", "#0080ee", UNIFORM_RAND)

	position = generator("box", list(-4, -4, 0), list(4, 4, 0))

/particles/tool/signal/music/New(usageDir)
	..()
	color = generator("color", "#000000", "#0000ff", LINEAR_RAND) + generator("color", "#000000", "#00ff00", LINEAR_RAND) + generator("color", "#000000", "#ff0000", LINEAR_RAND)
