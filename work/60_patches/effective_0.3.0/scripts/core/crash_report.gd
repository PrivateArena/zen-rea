extends Node


























const FILE: = "user://session_note.json"
const EVERY: = 5.0

const HISTORY_EVERY: = 30.0
const HISTORY: = 12

const OLD_DAYS: = 7

var world: World

var prev: = {}
var _timer: Timer
var _hist: Array = []
var _machine: = {}
var _hist_at: = -999.0
var _mine: = false
var _sent: = false


const HANG_S: = 15.0

const WATCH_MS: = 250
var _ticks: = 0
var _tick_beat: = 0
var _beat: = 0
var _beat_at: = 0
var _stalls: = 0
var _stall_max: = 0.0
var _last_json: = ""
var _lock: = Mutex.new()
var _watch: Thread
var _watch_stop: = false

var _native: Object


static func on() -> bool:
	return OS.get_name() in ["Windows", "Linux", "macOS"] and not OS.has_feature("editor") and not OS.has_feature("web")\
	and DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().is_empty() and Save._name == "profile"\
	or GameData.has_meta("crash_test")


func _ready() -> void :
	name = "CrashReport"
	process_mode = Node.PROCESS_MODE_ALWAYS

	_native = load("res://scripts/core/native.gd").make("GridNative")
	if _native != null and not _native.has_method("process_mem"):
		_native = null
	if not on():
		return
	var old: = _read()
	var pid: = int(old.get("pid", 0))

	if pid > 0 and pid != OS.get_process_id() and OS.is_process_running(pid) and str(old.get("exe", "")) == OS.get_executable_path().get_file():
		return

	if pid != OS.get_process_id() and not old.is_empty()\
	and Time.get_unix_time_from_system() - float(old.get("at", 0.0)) < OLD_DAYS * 86400.0:
		prev = old
	_mine = true
	_timer = Timer.new()
	_timer.wait_time = EVERY
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_timer.timeout.connect(_write)
	add_child(_timer)
	_timer.start()
	_write()
	_beat_at = Time.get_ticks_msec()
	_watch = Thread.new()
	_watch.start(_watch_loop)




func _process(_delta: float) -> void :



	var awake: = (_ticks - _tick_beat) * WATCH_MS * 0.001
	if _beat > 0 and awake >= HANG_S:
		_stalls += 1
		_stall_max = maxf(_stall_max, awake)
	_tick_beat = _ticks
	_beat_at = Time.get_ticks_msec()
	_beat += 1




func mem_mb() -> Array:
	if _native == null:
		return [0, 0]
	var m: PackedInt64Array = _native.process_mem()
	return [int(m[0] / 1048576), int(m[1] / 1048576)] if m.size() >= 2 else [0, 0]




func _watch_loop() -> void :
	var seen: = -1
	var idle: = 0
	var told: = 0.0
	var mem0: = 0
	while not _watch_stop:
		OS.delay_msec(WATCH_MS)
		_ticks += 1
		if _beat != seen:
			seen = _beat
			idle = 0
			told = 0.0
			continue


		idle += 1
		var stalled: = idle * WATCH_MS * 0.001
		if stalled < HANG_S or stalled - told < 5.0:
			continue
		if told == 0.0:
			mem0 = int(mem_mb()[0])
		told = stalled
		_lock.lock()
		var text: = _last_json
		_lock.unlock()
		var d = JSON.parse_string(text) if text != "" else null
		if not (d is Dictionary):
			continue
		d["hang"] = roundi(stalled)
		d["hang_mem"] = [mem0, int(mem_mb()[0])]
		var f: = FileAccess.open(FILE, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(d))
			f.close()


func _exit_tree() -> void :
	if _watch != null:
		_watch_stop = true
		_watch.wait_to_finish()
		_watch = null
	if _mine and FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))


static func _read() -> Dictionary:
	if not FileAccess.file_exists(FILE):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return d if d is Dictionary else {}


func _write() -> void :
	var text: = JSON.stringify(note())
	_lock.lock()
	_last_json = text
	_lock.unlock()
	var f: = FileAccess.open(FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()



func note() -> Dictionary:
	var up: = Time.get_ticks_msec() * 0.001
	var mem: Dictionary = OS.get_memory_info()
	var ram: = int(OS.get_static_memory_usage() / 1048576)
	var vid: = int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)


	var free: = int(int(mem.get("free", mem.get("available", 0))) / 1048576)
	var n_mobs: = world.enemies.size() if world != null and world.running else 0
	var fps: = roundi(Engine.get_frames_per_second())
	var own: = mem_mb()
	if up - _hist_at >= HISTORY_EVERY:
		_hist_at = up

		_hist.append([roundi(up), ram, vid, free, n_mobs, fps, int(own[0])])
		if _hist.size() > HISTORY:
			_hist.pop_front()
	if _machine.is_empty():
		_machine = {"v": str(Updater.version), "pid": OS.get_process_id(), 
			"exe": OS.get_executable_path().get_file(), "os": OS.get_name(), "osv": OS.get_version().left(24), 
			"r": RenderingServer.get_current_rendering_method(), "drv": RenderingServer.get_current_rendering_driver_name(), 
			"gpu": RenderingServer.get_video_adapter_name().left(60), "api": RenderingServer.get_video_adapter_api_version().left(24), 
			"gput": RenderingServer.get_video_adapter_type(), "cores": OS.get_processor_count(), 
			"phys": int(int(mem.get("physical", 0)) / 1048576)}
	var d: = _machine.duplicate()
	d.merge({"at": Time.get_unix_time_from_system(), "up": roundi(up), "free": free, "ram": ram, "vid": vid, "fps": fps, 


		"mem": int(own[0]), "rss": int(own[1]), "native": load("res://scripts/core/native.gd").state(), 
		"stalls": _stalls, "stall_max": roundi(_stall_max), 
		"objs": int(Performance.get_monitor(Performance.OBJECT_COUNT)), "nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), 
		"hist": _hist})
	if world == null:
		return d
	d["menu"] = world.menus.mode() if world.menus != null else ""
	d["run"] = world.running
	if not world.running or world.player == null or not is_instance_valid(world.player):
		return d
	var p: Player = world.player
	var skills: = {}
	for id in p.skills:
		skills[id] = int(p.skills[id].level)
	var gear: = []
	for k in p.equipment.slots:
		if p.equipment.slots[k] != null:
			gear.append(str(p.equipment.slots[k].get("id", "")))
	d.merge({"cls": p.class_id, "job": str(p.job2.get("id", "")), "lv": p.level, "stage": world.stage_id, 
		"map": world.map.map_name if world.map != null else "", "danger": world.danger, "t": roundi(world.time), 
		"oath": world.oath_points() if world.has_method("oath_points") else 0, 
		"endless": world.endless, "speed": world.speed, "raid": world.raid.state if world.raid != null else "", 
		"mvp": world.raid.mvp if world.raid != null else "", "heroes": world.heroes.size(), "mobs": n_mobs, 
		"shots": world.projectiles.size(), "sched": world._sched.size(), "skills": skills, "gear": gear})
	if world.tower != null and is_instance_valid(world.tower):
		d["floor"] = int(world.tower.floor)
		d["hel"] = world.tower.hel != null
	return d



func at_login(menus) -> void :
	if prev.is_empty() or _sent or not (Leaderboard.enabled() or GameData.has_meta("crash_test")):
		return
	var chosen = Save.setting("share_crashes", null)
	if chosen == null:
		menus.show_crash_notice.call_deferred()
	elif bool(chosen):
		send()



func choose(yes: bool) -> void :
	Save.set_setting("share_crashes", yes)
	if yes:
		send()
	prev = {}


func send() -> void :
	if prev.is_empty() or _sent:
		return
	_sent = true
	var body: = prev.duplicate(true)
	body.erase("pid")
	prev = {}
	var got: = {}
	if OS.get_name() == "Windows":

		var task: = WorkerThreadPool.add_task( func(): got["win"] = windows_fault(str(body.get("exe", "")), float(body.get("at", 0.0))))
		while not WorkerThreadPool.is_task_completed(task):
			await get_tree().process_frame
		WorkerThreadPool.wait_for_task_completion(task)
	if not (got.get("win", {}) as Dictionary).is_empty():
		body["win"] = got.win
	if GameData.has_meta("crash_test"):
		GameData.set_meta("crash_sent", body)
		return
	world.board.send_crash(body)




static func windows_fault(exe: String, at: float) -> Dictionary:
	if exe == "":
		return {}
	var out: = []
	if OS.execute("wevtutil.exe", ["qe", "Application", "/q:*[System[Provider[@Name='Application Error' or @Name='Application Hang']]]", 
			"/c:12", "/rd:true", "/f:xml"], out) != 0 or out.is_empty():
		return {}
	return fault_of(str(out[0]), exe, at)



const FAULT_GAP: = 900.0
static func fault_of(xml: String, exe: String, at: float) -> Dictionary:
	var best: = {}
	var gap: = FAULT_GAP
	var stamp: = RegEx.create_from_string("SystemTime=['\"](\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\d)")
	var field: = RegEx.create_from_string("<Data[^>]*>([^<]*)</Data>")
	for ev in xml.split("</Event>"):
		var st: = stamp.search(ev)
		var data: = field.search_all(ev).map( func(m): return m.get_string(1))
		if st == null or data.size() < 2 or str(data[0]).to_lower() != exe.to_lower():
			continue
		var g: = absf(float(Time.get_unix_time_from_datetime_string(st.get_string(1))) - at)
		if g >= gap:
			continue
		gap = g
		if ev.contains("Application Hang"):
			best = {"type": "hang"}
		elif data.size() >= 8:
			best = {"type": "crash", "mod": str(data[3]).get_file().left(60), "code": str(data[6]).left(20), "off": str(data[7]).left(60)}
	return best
