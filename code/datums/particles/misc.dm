/particles/solar_dust
	icon = 'icons/effects/particles/clouds.dmi'
	icon_state = list("cloud1", "cloud2", "cloud3")

	count = 25
	spawning = 1

	lifespan = 25
	fadein = 5
	fade = 15

	position = generator("box", list(-8, -8, 0), list(8, 8, 0), "NORMAL_RAND")
	velocity = generator("circle", 10, 15, "NORMAL_RAND")

	friction = 0.5

	rotation = generator("num", -180, 180, "NORMAL_RAND")
	spin = generator("num", -30, 30, "NORMAL_RAND")

	color = "#826e5a99"

	scale = 0.5
	grow = generator("num", 0.025, 0.05, "NORMAL_RAND")
