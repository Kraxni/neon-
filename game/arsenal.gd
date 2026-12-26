extends RefCounted
## Four weapons, one for each school. Every stroke is
## [duration, contact, reach, half arc, power, step, pose, what it does].
## Poses: 0 and 1 cross cuts, 2 spin, 3 overhead, 4 thrust, 5 scissor, 6 rising.
const NAMES = ["Bellblade","High Tide","The Long Wait","Two Hands"]
const MESHES = ["WpnFire","WpnWater","WpnNature","WpnWind"]
const ARTS = ["Full Circle","Breakwater","The Fall of It","Gone By"]
const NOTES = [
	"The same metal as the bell. Four strokes, and the last one lifts.",
	"A long spear. Keep them at the far end of it.",
	"A scythe, still growing. Cut into the floor and the roots come up.",
	"The two short hands of a clock. Stop counting after six."]
const REST = [4.2,4.0,5.4,5.0]
const MOVES = [
	[[.36,.10,2.4,1.25,15,1.9,0,"cut"],[.36,.09,2.4,1.25,16,1.9,1,"cut"],[.42,.13,2.6,PI,17,1.2,2,"spin"],[.50,.18,3.1,1.75,34,3.3,6,"heavy"]],
	[[.34,.09,3.6,.36,13,2.2,4,"cut"],[.34,.085,3.6,.36,13,2.2,4,"cut"],[.44,.14,3.3,PI,17,.6,2,"spin"],[.34,.09,3.8,.36,15,2.6,4,"cut"],[.50,.18,4.3,.5,36,4.6,3,"heavy"]],
	[[.50,.18,2.9,1.7,30,2.2,0,"heavy_side"],[.50,.17,2.9,1.7,32,2.2,1,"heavy_side"],[.56,.20,3.1,PI,29,1.4,2,"spin"],[.84,.31,3.3,PI,56,2.4,3,"quake"]],
	[[.26,.065,2.1,1.2,8,2.8,0,"cut"],[.26,.065,2.1,1.2,8,2.8,0,"cut"],[.26,.065,2.1,1.2,9,2.8,0,"cut"],[.26,.065,2.1,1.2,9,2.8,0,"cut"],[.34,.10,2.5,PI,13,2.0,2,"spin"],[.44,.14,2.8,1.4,27,4.4,5,"heavy"]]]

# Two ways to have each weapon reworked. One is worn at a time.
const FORMS = [
	[["Long Flame","The last stroke leaves a fire on the floor."],["Second Spark","A stroke on the dot throws a spark."]],
	[["Undertow","The last stroke drags everything in."],["Riptide","Thrusts go further, and bite at the tip."]],
	[["Aftershock","The great blow lands a second time, wider."],["Early Riser","Every swing is a quarter faster."]],
	[["Echo","Every cut lands again, a moment late."],["Extra Hour","Keep hitting. Now and then a flame comes back."]]]
const FORM_COST = 120
