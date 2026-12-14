extends Node3D

const LANES := [-3.0, 0.0, 3.0]
const ROAD_LENGTH := 120.0
const TRAFFIC_SPEED := 18.0

var lane_index := 1
var speed := 90.0
var distance := 0.0
var best_score := 0
var game_over := false
var spawn_timer := 0.0
var traffic: Array[Node3D] = []
var player: Node3D
var hud_label: Label
var message_label: Label
var left_button: Button
var right_button: Button
var restart_button: Button

func _ready() -> void:
    _build_world()
    _build_ui()
    best_score = int(ConfigFile.new().get_value("scores", "best", 0))

func _process(delta: float) -> void:
    if game_over:
        return
    distance += speed * delta / 3.6
    speed = minf(speed + delta * 1.2, 220.0)
    spawn_timer -= delta
    if spawn_timer <= 0.0:
        _spawn_traffic()
        spawn_timer = randf_range(0.85, 1.45)
    for car in traffic.duplicate():
        car.position.z += (speed / 3.6 + TRAFFIC_SPEED / 3.6) * delta
        if car.position.z > 12.0:
            traffic.erase(car)
            car.queue_free()
        elif player and car.position.distance_to(player.position) < 1.8:
            _end_game()
    if player:
        player.position.x = lerpf(player.position.x, LANES[lane_index], minf(delta * 9.0, 1.0))
    hud_label.text = "SPEED  %d km/h     DISTANCE  %d m     BEST  %d m" % [roundi(speed), roundi(distance), maxi(best_score, roundi(distance))]

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.45, 0.68, 0.88)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color.WHITE
    env.ambient_light_energy = 0.8
    world_env.environment = env
    add_child(world_env)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 7.5, 12)
    camera.rotation_degrees = Vector3(-24, 0, 0)
    camera.current = true
    add_child(camera)

    _make_box("Road", Vector3(10, 0.2, ROAD_LENGTH), Vector3(0, -0.15, -45), Color(0.12, 0.13, 0.15))
    _make_box("Left shoulder", Vector3(1.2, 0.25, ROAD_LENGTH), Vector3(-5.6, -0.1, -45), Color(0.25, 0.28, 0.25))
    _make_box("Right shoulder", Vector3(1.2, 0.25, ROAD_LENGTH), Vector3(5.6, -0.1, -45), Color(0.25, 0.28, 0.25))
    for z in range(-100, 15, 8):
        _make_box("Lane dash", Vector3(0.12, 0.03, 3.2), Vector3(-1.5, -0.02, z), Color(0.95, 0.9, 0.65))
        _make_box("Lane dash", Vector3(0.12, 0.03, 3.2), Vector3(1.5, -0.02, z), Color(0.95, 0.9, 0.65))
    player = _make_car(Color(0.9, 0.12, 0.08))
    player.position = Vector3(0, 0.65, 5)
    add_child(player)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.1
    add_child(sun)

func _make_box(label: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh_instance.material_override = material
    add_child(mesh_instance)
    return mesh_instance

func _make_car(color: Color) -> Node3D:
    var car := Node3D.new()
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.45, 0.65, 2.5)
    body.mesh = body_mesh
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = color
    body.material_override = body_mat
    car.add_child(body)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.05, 0.55, 1.15)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 0.55, -0.15)
    var cabin_mat := StandardMaterial3D.new()
    cabin_mat.albedo_color = Color(0.08, 0.15, 0.2)
    cabin.material_override = cabin_mat
    car.add_child(cabin)
    return car

func _spawn_traffic() -> void:
    var lane := randi_range(0, 2)
    var car := _make_car(Color(0.1, 0.35, 0.85) if randf() > 0.5 else Color(0.95, 0.65, 0.08))
    car.position = Vector3(LANES[lane], 0.65, -75)
    add_child(car)
    traffic.append(car)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := Control.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(panel)

    hud_label = Label.new()
    hud_label.position = Vector2(18, 24)
    hud_label.add_theme_font_size_override("font_size", 22)
    hud_label.add_theme_color_override("font_color", Color.WHITE)
    panel.add_child(hud_label)

    left_button = Button.new()
    left_button.text = "◀"
    left_button.position = Vector2(24, 1080)
    left_button.size = Vector2(130, 110)
    left_button.add_theme_font_size_override("font_size", 42)
    left_button.pressed.connect(_move_left)
    panel.add_child(left_button)

    right_button = Button.new()
    right_button.text = "▶"
    right_button.position = Vector2(566, 1080)
    right_button.size = Vector2(130, 110)
    right_button.add_theme_font_size_override("font_size", 42)
    right_button.pressed.connect(_move_right)
    panel.add_child(right_button)

    message_label = Label.new()
    message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    message_label.position += Vector2(-180, -100)
    message_label.size = Vector2(360, 100)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 34)
    message_label.add_theme_color_override("font_color", Color.WHITE)
    message_label.visible = false
    panel.add_child(message_label)

    restart_button = Button.new()
    restart_button.text = "RESTART"
    restart_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    restart_button.position += Vector2(-100, 20)
    restart_button.size = Vector2(200, 70)
    restart_button.visible = false
    restart_button.pressed.connect(_restart)
    panel.add_child(restart_button)

func _move_left() -> void:
    if not game_over:
        lane_index = maxi(0, lane_index - 1)

func _move_right() -> void:
    if not game_over:
        lane_index = mini(2, lane_index + 1)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_LEFT or event.keycode == KEY_A:
            _move_left()
        elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
            _move_right()

func _end_game() -> void:
    game_over = true
    var score := roundi(distance)
    if score > best_score:
        best_score = score
        var cfg := ConfigFile.new()
        cfg.set_value("scores", "best", best_score)
        cfg.save("user://scores.cfg")
    message_label.text = "GAME OVER\nDistance: %d m" % score
    message_label.visible = true
    restart_button.visible = true
    left_button.disabled = true
    right_button.disabled = true

func _restart() -> void:
    get_tree().reload_current_scene()
