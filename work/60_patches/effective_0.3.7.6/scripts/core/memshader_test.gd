extends Node








var world: World

const CODE: = "shader_type canvas_item;\nuniform float t = 0.0;\nvoid fragment() {\n\tCOLOR = vec4(UV.x, UV.y, t, 0.5);\n}\n"







func run(w: World, args: Array) -> void :
	world = w
	var at: = args.find("--memshader-test")
	var n: = int(args[at + 1]) if args.size() > at + 1 else 600
	await get_tree().create_timer(2.0, true, false, true).timeout
	var layer: = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var shared: = Shader.new()
	shared.code = CODE
	for mode in ["new", "shared", "new"]:
		var m0: int = world.crash.mem_mb()[0]
		var last: ColorRect = null
		for i in n:
			var r: = ColorRect.new()
			r.size = Vector2(200, 200)
			r.position = Vector2(20 + i % 50, 20)
			var mat: = ShaderMaterial.new()
			if mode == "new":
				var sh: = Shader.new()
				sh.code = CODE
				mat.shader = sh
			else:
				mat.shader = shared
			mat.set_shader_parameter("t", float(i % 10) / 10.0)
			r.material = mat
			layer.add_child(r)
			if last != null:
				last.queue_free()
			last = r
			await get_tree().process_frame
			if i % 100 == 99:
				print("MEMSHADER %s frame=%d priv=%d (+%d)" % [mode, i + 1, world.crash.mem_mb()[0], world.crash.mem_mb()[0] - m0])
		if last != null:
			last.queue_free()
		await get_tree().create_timer(1.0, true, false, true).timeout
		print("MEMSHADER %s done priv=%d (+%d)" % [mode, world.crash.mem_mb()[0], world.crash.mem_mb()[0] - m0])
	get_tree().quit()
