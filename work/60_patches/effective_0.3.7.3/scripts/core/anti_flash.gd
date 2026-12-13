extends CanvasLayer


















const GRID: = Vector2i(16, 9)


const RATE_HZ: = 30.0



const TAKE: = 0.12
const RISE: = 1.12
const FLOOR_ADD: = 0.04

const BASE_SHADER: = "\nshader_type canvas_item;\nrender_mode blend_mix, unshaded;\nuniform sampler2D frame : filter_linear;\nuniform float take = 0.25;\nuniform vec2 cells = vec2(16.0, 9.0);\nvoid fragment() {\n\tvec2 cell = floor(UV * cells);\n\tfloat sum = 0.0;\n\tfor (int y = 0; y < 4; y++) {\n\t\tfor (int x = 0; x < 4; x++) {\n\t\t\tvec2 uv = (cell + (vec2(float(x), float(y)) + 0.5) * 0.25) / cells;\n\t\t\tsum += dot(texture(frame, uv).rgb, vec3(0.2126, 0.7152, 0.0722));\n\t\t}\n\t}\n\tCOLOR = vec4(vec3(sum / 16.0), take);\n}\n"


















const OVER_SHADER: = "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;\nuniform sampler2D memory : filter_linear;\nuniform float lod = 7.0;\nuniform float rise = 1.3;\nuniform float floor_add = 0.05;\nvoid fragment() {\n\tvec3 c = texture(screen, SCREEN_UV).rgb;\n\tfloat now = dot(textureLod(screen, SCREEN_UV, lod).rgb, vec3(0.2126, 0.7152, 0.0722));\n\tfloat was = texture(memory, SCREEN_UV).r;\n\tfloat allow = was * rise + floor_add;\n\tCOLOR = vec4(c * min(1.0, allow / max(now, 0.0001)), 1.0);\n}\n"
















var _vp: SubViewport
var _base: ColorRect
var _over: ColorRect
var _t: = 0.0
var _fresh: = true


func _ready() -> void :
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_vp = SubViewport.new()
	_vp.size = GRID
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	_base = ColorRect.new()
	_base.size = Vector2(GRID)
	var bm: = ShaderMaterial.new()
	bm.shader = Shader.new()
	bm.shader.code = BASE_SHADER
	bm.set_shader_parameter("frame", get_viewport().get_texture())
	bm.set_shader_parameter("cells", Vector2(GRID))
	_base.material = bm
	_vp.add_child(_base)
	_over = ColorRect.new()
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var om: = ShaderMaterial.new()
	om.shader = Shader.new()
	om.shader.code = OVER_SHADER
	om.set_shader_parameter("memory", _vp.get_texture())
	om.set_shader_parameter("rise", RISE)
	om.set_shader_parameter("floor_add", FLOOR_ADD)
	_over.material = om
	add_child(_over)


func _process(delta: float) -> void :


	var w: = maxf(16.0, get_viewport().get_visible_rect().size.x)
	(_over.material as ShaderMaterial).set_shader_parameter("lod", log(w / float(GRID.x)) / log(2.0))
	_t -= delta
	if _t > 0.0 and not _fresh:
		return
	_t += 1.0 / RATE_HZ
	if _t < 0.0:
		_t = 0.0


	(_base.material as ShaderMaterial).set_shader_parameter("take", 1.0 if _fresh else TAKE)
	_fresh = false
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
