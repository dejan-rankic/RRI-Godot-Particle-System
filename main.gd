extends Node3D

const NAMES = ["Ogenj", "Dim", "Dež", "Sneg", "Eksplozija"]
const COLORS = ["ff914f", "b6c4e7", "57cdff", "9ff7ef", "ffc561"]
const COUNTS = [600, 160, 1400, 850, 500]
const LIFE = [1.35, 3.2, 0.8, 4.5, 1.6]
const SPEED = [1.7, 0.9, 8.0, 1.2, 4.5]
const GRAVITY = [1.3, 0.25, -5.0, -0.15, -5.0]
const SIZE = [0.29, 1.1, 0.022, 0.075, 0.13]

@onready var emitter: GPUParticles3D = $Emitter
var selected := 0
var density := 4
var tabs: Array[Button] = []
var stats: Label
var ring := StandardMaterial3D.new()

func _ready():
	$Camera.position = Vector3(0, 4.55, 13)
	$Camera.look_at(Vector3(0, 1.52, 0))
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("091123")
	env.glow_enabled = true
	env.glow_bloom = 0.18
	$Camera.environment = env
	stage()
	interface_layer()
	show_effect(0)
	if "--capture" in OS.get_cmdline_user_args():
		capture()

func stage():
	ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var floor_box := GPUParticlesCollisionBox3D.new()
	floor_box.size = Vector3(30, 2, 30)
	floor_box.position.y = -1.02
	add_child(floor_box)
	emitter.collision_base_size = 0.02
	for i in 4:
		var obj := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.radial_segments = 128
		disc.top_radius = [3.65, 3.57, 3.55, 3.48][i]
		disc.bottom_radius = disc.top_radius
		disc.height = [0.32, 0.08, 0.06, 0.04][i]
		obj.mesh = disc
		obj.position.y = [-0.29, -0.12, -0.07, -0.02][i]
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(["101a31", "273852", "ffffff", "16243d"][i])
		obj.material_override = ring if i == 2 else mat
		add_child(obj)
	for i in 60:
		var tick := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.025, 0.01, 0.18 if i % 5 == 0 else 0.07)
		tick.mesh = box
		tick.rotation.y = TAU * i / 60
		tick.position = tick.basis.z * 3.28
		tick.material_override = ring
		add_child(tick)

func label_at(pos: Vector2, value: String, font_size: int, tint: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.text = value
	l.add_theme_font_size_override("font_size", font_size)
	l.modulate = tint
	add_child(l)
	return l

func interface_layer():
	label_at(Vector2(48, 34), "GODOT   /   3D", 15, Color("7ca6d4"))
	label_at(Vector2(46, 58), "Laboratorij delcev", 34, Color.WHITE)
	stats = label_at(Vector2(955, 38), "", 18, Color.WHITE)
	label_at(Vector2(48, 652), "PRESLEDNICA    Ponovi učinek", 16, Color("adbed7"))
	label_at(Vector2(884, 652), "−   /   +     Spremeni število delcev", 16, Color("adbed7"))
	for i in 5:
		var b := Button.new()
		b.position = Vector2(48 + 223 * i, 580)
		b.size = Vector2(212, 50)
		b.text = "%d     %s" % [i + 1, NAMES[i]]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(show_effect.bind(i))
		add_child(b)
		tabs.append(b)

func show_effect(i: int):
	selected = i
	var accent := Color(COLORS[i])
	ring.albedo_color = accent
	for j in 5:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(10)
		style.bg_color = accent if j == i else Color("1b2b45")
		tabs[j].add_theme_stylebox_override("normal", style)
		tabs[j].add_theme_color_override("font_color", Color("091123") if j == i else Color.WHITE)
	var weather := i in [2, 3]
	var p := ParticleProcessMaterial.new()
	p.direction = Vector3.DOWN if weather else Vector3.UP
	p.spread = [11, 24, 3, 16, 180][i]
	p.gravity = Vector3(0.18 if i == 3 else 0.0, GRAVITY[i], 0)
	p.initial_velocity_min = SPEED[i] * 0.8
	p.initial_velocity_max = SPEED[i] * 1.2
	p.scale_min = 0.45
	p.scale_max = 1.25
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 2.85 if weather else 0.55
	p.emission_ring_inner_radius = 0.0
	p.emission_ring_height = 0.04
	var ramp := GradientTexture1D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.offsets = PackedFloat32Array([0, 0.2, 0.65, 1])
	ramp.gradient.colors = PackedColorArray([
		Color("ffb735") if i in [0, 4] else Color(accent, 0),
		Color(accent, 0.105 if i == 1 else (0.32 if i == 0 else 1.0)),
		Color("eb341780") if i == 0 else Color(accent, 0.08 if i == 1 else 0.8),
		Color(accent, 0)])
	p.color_ramp = ramp
	var curve := CurveTexture.new()
	curve.curve = Curve.new()
	curve.curve.add_point(Vector2(0, 0.25 if i == 1 else 1.0))
	curve.curve.add_point(Vector2(1, 0.05 if i in [0, 4] else 1.0))
	p.scale_curve = curve
	if weather or i == 4:
		p.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	emitter.process_material = p
	emitter.position.y = 5.25 if weather else (2.1 if i == 4 else 0.12)
	emitter.one_shot = i == 4
	emitter.explosiveness = 1.0 if i == 4 else 0.0
	emitter.lifetime = LIFE[i]
	emitter.preprocess = 0.0 if i == 4 else LIFE[i]
	emitter.draw_pass_1 = sprite(i)
	refresh()

func sprite(i: int) -> QuadMesh:
	var texture := GradientTexture2D.new()
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1, 0.5)
	texture.gradient = Gradient.new()
	texture.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_keep_scale = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = texture
	if i in [0, 4]:
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var quad := QuadMesh.new()
	quad.size = Vector2(SIZE[i], 0.48 if i == 2 else SIZE[i])
	quad.material = mat
	return quad

func refresh():
	emitter.amount = roundi(COUNTS[selected] * density / 4.0)
	stats.text = "Število delcev    %d\nŽivljenjska doba    %s s\nGravitacija    %s m/s²" % [emitter.amount, LIFE[selected], GRAVITY[selected]]
	stats.modulate = Color(COLORS[selected])
	emitter.restart()

func _unhandled_key_input(event: InputEvent):
	if not event.pressed or event.echo:
		return
	var key = event.keycode
	if key >= KEY_1 and key <= KEY_5:
		show_effect(key - KEY_1)
	elif key == KEY_SPACE:
		emitter.restart()
	elif key in [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
		density = clampi(density + (-1 if key in [KEY_MINUS, KEY_KP_SUBTRACT] else 1), 1, 8)
		refresh()

func capture():
	for i in 5:
		show_effect(i)
		await get_tree().create_timer(0.48).timeout
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		frame.save_png("res://docs/%d.png" % (i + 1))
	get_tree().quit()
