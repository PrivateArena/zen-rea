extends Node






var world: Node
var sums: = {}
var frames: = 0
var _at: = 0
var _last: = ""
var _end: Node


class Mark extends Node:
	var split: Node
	var step: = ""
	func _process(_d: float) -> void :
		split.mark(step)


func start(w: Node) -> void :
	world = w

	process_priority = -1000000
	process_mode = Node.PROCESS_MODE_ALWAYS
	_end = Mark.new()
	_end.split = self
	_end.step = "nodes_after"
	_end.process_priority = 1000000
	_end.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_end)
	for s in ["before", "after"]:
		var m: = Mark.new()
		m.split = self
		m.step = "nodes_before" if s == "before" else "world"
		m.process_priority = w.process_priority + (-1 if s == "before" else 1)
		m.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(m)
	get_tree().physics_frame.connect( func(): mark("idle"))
	get_tree().process_frame.connect( func(): mark("physics"))
	RenderingServer.frame_pre_draw.connect( func(): mark("tweens"))
	RenderingServer.frame_post_draw.connect( func(): mark("draw"))

	var tw: = create_tween().set_loops()
	tw.tween_callback( func(): mark("timers")).set_delay(0.05)


func mark(step: String) -> void :
	var now: = Time.get_ticks_usec()
	if _at > 0:
		sums[step] = int(sums.get(step, 0)) + now - _at
	_at = now
	if step == "draw":
		frames += 1


func _process(_d: float) -> void :
	mark("messages")



func report() -> String:
	var out: = []
	for k in ["idle", "physics", "messages", "nodes_before", "world", "nodes_after", "timers", "tweens", "draw"]:
		out.append("%s=%.2f" % [k, int(sums.get(k, 0)) / 1000.0 / maxi(1, frames)])
	var text: = " ".join(out) + " live_tweens=%d" % get_tree().get_processed_tweens().size()
	sums.clear()
	frames = 0
	return text
