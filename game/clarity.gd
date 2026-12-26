extends RefCounted
## How finely the world is drawn before it is fitted to the window. It starts
## from what most machines manage, then moves one step at a time by how long
## the graphics card really takes, so a fast one gets a cleaner picture and a
## slow one stays quick. Words and menus are always drawn at full size.
const SCALES = [1.0,1.25,1.5,1.75,2.0]
# Frames left alone after a change, and frames measured before the next one.
const SETTLE = 40
const WATCH = 90
# The part of a frame the world may take before it is drawn less finely.
const SHARE = .58
var game
var step = 0
var most = SCALES.size()-1
# Below the first step only the edges are left to save on.
var tired = false
var wanted = false
# Set by whoever needs every picture alike.
var held = false
var seen = 0
var spent = 0.0
var waited = 0.0

func setup(world):
	game = world
	if DisplayServer.get_name()=="headless": return
	RenderingServer.viewport_set_measure_render_time(game.get_viewport().get_viewport_rid(),true)
	game.get_tree().process_frame.connect(tick)
	game.get_window().size_changed.connect(first)

func tall(): return maxf(1.0,game.get_window().size.y)

# About the detail of a full screen, whatever the window is.
func first():
	most = 0
	for i in SCALES.size():
		if SCALES[i]*tall()<=2200: most = i
	step = 0
	while step<most and SCALES[step]*tall()<1060: step += 1
	tired = false
	apply()

func use(on):
	var was = wanted
	wanted = on
	if on and not was: first()
	else: apply()

func apply():
	var view = game.get_viewport()
	view.msaa_3d = Viewport.MSAA_DISABLED if not wanted else (Viewport.MSAA_2X if tired else Viewport.MSAA_4X)
	view.scaling_3d_scale = SCALES[step] if wanted else 1.0
	seen = -SETTLE
	spent = 0.0
	waited = 0.0

func tick():
	if held or not wanted or not game.is_inside_tree(): return
	seen += 1
	if seen<=0: return
	spent += RenderingServer.viewport_get_measured_render_time_gpu(game.get_viewport().get_viewport_rid())
	waited += game.get_process_delta_time()*1000.0
	if seen<WATCH: return
	judge(spent/seen,waited/seen)

# gpu: what the card took over a frame, 0 where it cannot say. frame: how long
# the whole frame was. Both in milliseconds.
func judge(gpu,frame):
	seen = 0
	spent = 0.0
	waited = 0.0
	var room = 1000.0/clampf(DisplayServer.screen_get_refresh_rate(),60.0,165.0)*SHARE
	var slow = gpu>room*1.5 if gpu>.05 else frame>27.0 and Engine.max_fps!=30
	if slow:
		if step>0:
			step -= 1
			most = step
		elif not tired: tired = true
		else: return
		apply()
	elif gpu>.05 and not tired and step<most and not game.saga.arena and gpu*pow(SCALES[step+1]/SCALES[step],2.0)<room:
		step += 1
		apply()
