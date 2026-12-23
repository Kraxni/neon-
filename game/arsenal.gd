extends RefCounted
## Four weapons, one for each school. Every stroke is
## [duration, contact, reach, half arc, power, step, pose, what it does].
## Poses: 0 and 1 cross cuts, 2 spin, 3 overhead, 4 thrust, 5 scissor.
const NAMES = ["Bellblade","High Tide","The Long Nap","Second Hands"]
const MESHES = ["WpnFire","WpnWater","WpnNature","WpnWind"]
const ARTS = ["Cartwheel","Breakwater","Wake-Up Call","Rush Hour"]
const NOTES = [
	"A fair sword. Four strokes, and the last one lifts.",
	"A long spear. Keep them at the far end of it.",
	"A slow hammer. Whoever it meets lies down.",
	"Two fast blades. Stop counting after six."]
const REST = [4.2,4.0,5.4,5.0]
const MOVES = [
	[[.27,.085,2.4,1.25,15,1.9,0,"cut"],[.25,.075,2.4,1.25,16,1.9,1,"cut"],[.33,.11,2.6,PI,17,1.2,2,"spin"],[.46,.18,3.1,1.75,34,3.3,3,"heavy"]],
	[[.24,.075,3.6,.36,13,2.2,4,"cut"],[.22,.07,3.6,.36,13,2.2,4,"cut"],[.36,.12,3.3,PI,17,.6,2,"spin"],[.24,.075,3.8,.36,15,2.6,4,"cut"],[.44,.17,4.3,.5,36,4.6,3,"heavy"]],
	[[.42,.17,2.6,1.6,31,2.2,0,"heavy_side"],[.42,.17,2.6,1.6,33,2.2,1,"heavy_side"],[.62,.29,3.5,PI,58,2.6,3,"quake"]],
	[[.17,.05,2.1,1.2,8,2.8,0,"cut"],[.16,.05,2.1,1.2,8,2.8,1,"cut"],[.16,.05,2.1,1.2,9,2.8,0,"cut"],[.16,.05,2.1,1.2,9,2.8,1,"cut"],[.24,.08,2.5,PI,13,2.0,2,"spin"],[.36,.13,2.8,1.4,27,4.4,5,"heavy"]]]
