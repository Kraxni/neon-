extends "res://tests/keyboard_walk.gd"
const T=preload("res://game/tidemirrors.gd")
var a
var b

# Every move is reversible. Flood each goal's component in the mirror graph
# to prove that every saved orientation still has a route to all three goals.
func optics():
	var solver=T.new()
	var goals={T.WEST:[],T.EAST:[],T.NORTH:[]}
	var edges={}
	var paths_ok=true
	var encode_ok=true
	var reverse_ok=true
	for i in T.COUNT:
		solver.restore(i,1)
		encode_ok=encode_ok and solver.encode()==i
		paths_ok=paths_ok and solver.path.size()<=19 and solver.path[0]==T.SOURCE
		if solver.endpoint>=0: goals[solver.endpoint].append(i)
		edges[i]=[]
		for j in 6:
			solver.turn(j,0)
			edges[i].append(solver.encode())
			solver.turn(j,1)
			reverse_ok=reverse_ok and solver.encode()==i
	t.check(paths_ok and encode_ok and reverse_ok,"729 bounded paths, unique saves and inverse mirror turns")
	for receptor in goals:
		var work=goals[receptor]
		var marked={}
		while not work.is_empty():
			var state=work.pop_back()
			if marked.has(state): continue
			marked[state]=true
			for neighbor in edges[state]:
				if not marked.has(neighbor): work.append(neighbor)
		t.check(marked.size()==T.COUNT,"every state reaches receptor %d"%receptor)
	solver.restore(50121,8)
	t.check(not solver.visited and not solver.pearl and solver.facets==T.DEFAULT,"invalid rewards and facets rejected")

func reload_profile():
	g.config.clear()
	t.check(g.config.load(g.save_path)==OK,"load mirrors from disk")
	g.start(true)
	t.check(g.chapter==1 and g.opened==2 and g.verse==3 and not a.inside,"optional area preserves chapter")
	tap(KEY_V)
	tap(KEY_RIGHT)
	t.check(g.slot==7 and g.mode=="atlas","right selects the archive from the Baths")
	tap(KEY_ENTER)
	t.check(a.inside and g.mode=="play","atlas returns to the archive")

func reach(x,z):
	walk(T.CENTER+Vector3(x,T.height(z),z),.51)

func turn(index,form):
	walk(T.CENTER+T.position_at(index),1.29)
	g.attune(form,false)
	var previous=b.facets[index]
	use()
	t.tick(21)
	t.check(b.facets[index]!=previous,"mirror %d rotated"%index)

func run(suite):
	t=suite
	g=t.g
	a=g.archive
	b=a.board
	optics()
	g.start(false)
	g.battle.clear()
	g.chapter=1
	g.stage=1
	g.opened=1
	g.verse=0
	g.quiet=true
	g.player.position=T.POOL
	g.attune(1,false)
	use()
	t.check(not b.visited and not a.inside,"sentry protects the deep pool")
	g.verse=3
	g.opened=2
	g.update_runes()
	g.attune(0,false)
	use()
	t.check(not a.inside and g.message.contains("Water"),"only Water can dive")
	g.attune(1,false)
	t.tick(4)
	use()
	t.check(a.inside and a.chamber.visible and g.camera.environment==a.chamber.env,"a separate sky for the submerged archive")
	t.check(g.camera.obstacles.size()==a.chamber.props.size() and g.camera.obstacles.size()<g.island.blocks.size(),"local occlusion bounds")
	var exp_before=g.mastery.experience(g)
	reach(1.32,10.22)
	walk(T.CENTER+T.GUIDE,1.67)
	use()
	t.check(g.message.begins_with("Nemi") and a.hint==1,"guide has a hint")
	reach(1.47,6.12)
	reach(-3.11,6.17)
	turn(0,1)
	t.check(b.endpoint==T.CLOSED and b.memories==0,"first turn reaches a dark facet")
	reach(-3.29,2.51)
	turn(3,1)
	t.check(b.endpoint==T.WEST and b.memories==0,"wait for the ray to arrive")
	t.tick(42)
	t.check(b.memories==1 and not b.open(),"first echo")
	var prior=b.encode()
	reload_profile()
	t.check(b.memories==1 and b.encode()==prior,"first memory and mirror orientations persist")
	t.check(a.resolve(T.CENTER+Vector3(0,0,-13)).z>=T.CENTER.z-8.05,"curtain blocks the terrace")
	reach(-1.67,6.04)
	turn(1,1)
	reach(3.13,5.21)
	turn(2,0)
	reach(3.35,2.41)
	turn(5,0)
	t.tick(42)
	t.check(b.memories==3 and not b.open() and not b.pearl,"both memories require the north shell")
	reach(3.31,-1.43)
	turn(4,0)
	reach(1.26,-2.31)
	turn(1,1)
	t.check(b.endpoint==T.NORTH and not a.ready_to_claim,"north shell must charge")
	t.tick(80)
	t.check(a.ready_to_claim and a.chamber.opening>=.994,"water curtain drains")
	reach(-1.72,1.67)
	reach(-1.72,-7.4)
	reach(-1.6,-11.8)
	walk(T.CENTER+T.position_at(8),1.49)
	use()
	t.check(b.pearl and not b.claim() and g.mastery.experience(g)==exp_before+5,"one-time Ebb Pearl and five points")
	reload_profile()
	t.check(b.pearl and b.open() and a.chamber.opening==1,"restored shell stays open")
	walk(T.CENTER+T.FERRY,1.15)
	use()
	t.check(not a.inside and a.chamber.visible==false and g.camera.environment==null and g.camera.obstacles==g.island.blocks,"surface restores camera and light")
	t.check(g.player.position.distance_to(T.POOL)<2.2 and g.chapter==1 and g.opened==2 and g.verse==3,"return at the same pool")
	test_echo()
	g.start(false)
	t.check(not b.pearl and not b.visited and b.memories==0 and not a.inside,"archive clears for a new journey")

func test_echo():
	var fight=g.battle
	fight.clear()
	g.quiet=false
	fight.wave(1)
	var foe=fight.enemies[0]
	foe.hp=600
	fight.opportunity(foe)
	g.attune(1,false)
	fight.shoot()
	var main=fight.shots[1]
	fight.strike(foe,main)
	t.check(fight.pearl_delay>0 and main.riposte and main.primary,"successful counter schedules the pearl")
	var count=fight.shots.size()
	fight.echo(.31)
	var last=fight.shots.back()
	t.check(fight.shots.size()==count+1 and last.element==1 and not last.riposte and last.target==foe,"one delayed Water echo")
	fight.strike(foe,main)
	fight.echo(.35)
	t.check(fight.shots.size()==count+1,"piercing or returning counter cannot repeat the pearl")
	fight.pearl_target=foe
	fight.pearl_delay=.17
	fight.clear()
	fight.echo(.33)
	t.check(fight.shots.is_empty() and fight.pearl_target==null,"unresolved echo ends on cleanup")
