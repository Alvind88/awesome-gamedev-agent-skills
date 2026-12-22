extends Node3D

const PLAYER_SCENE := preload("res://player/player.tscn")

@onready var player_spawn: Marker3D = $PlayerSpawn
@onready var title: Label = $HUD/Title

var arena_root: Node3D


func _ready() -> void:
	_setup_environment()
	_build_arena()
	_spawn_player()
	title.text = "NOVA SKY ARENA  |  WASD Move  |  Space Jump  |  Shift Fly  |  Esc Pause"


func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.06, 0.16, 0.36)
	sky_material.sky_horizon_color = Color(0.32, 0.62, 0.78)
	sky_material.ground_bottom_color = Color(0.035, 0.045, 0.08)
	sky_material.ground_horizon_color = Color(0.16, 0.24, 0.34)
	sky_material.sun_angle_max = 22.0
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_enabled = true
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.42, 0.58, 0.72)
	environment.fog_density = 0.002

	var world_environment: WorldEnvironment = $WorldEnvironment
	world_environment.environment = environment


func _build_arena() -> void:
	arena_root = Node3D.new()
	arena_root.name = "Arena"
	add_child(arena_root)

	_create_platform(arena_root, Vector3.ZERO, Vector3(42.0, 1.2, 42.0), Color(0.12, 0.20, 0.34))
	_create_platform(arena_root, Vector3(-35.0, -3.0, -18.0), Vector3(14.0, 1.0, 10.0), Color(0.10, 0.24, 0.30))
	_create_platform(arena_root, Vector3(34.0, 2.0, -24.0), Vector3(12.0, 1.0, 12.0), Color(0.18, 0.19, 0.38))
	_create_platform(arena_root, Vector3(18.0, 7.0, 31.0), Vector3(9.0, 1.0, 9.0), Color(0.12, 0.28, 0.36))
	_create_platform(arena_root, Vector3(-28.0, 9.0, 24.0), Vector3(11.0, 1.0, 11.0), Color(0.24, 0.16, 0.32))

	_create_tower(arena_root, Vector3(-14.0, 5.5, -12.0), 10.0)
	_create_tower(arena_root, Vector3(14.0, 5.5, 12.0), 10.0)
	_create_tower(arena_root, Vector3(-14.0, 8.5, 12.0), 16.0)
	_create_tower(arena_root, Vector3(14.0, 8.5, -12.0), 16.0)
	_create_energy_ring(arena_root)


func _create_platform(parent: Node, position: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = position
	body.collision_layer = 1

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	material.metallic = 0.35
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	collision.shape = box_shape
	body.add_child(collision)
	parent.add_child(body)


func _create_tower(parent: Node, position: Vector3, height: float) -> void:
	_create_platform(parent, position + Vector3(0.0, height * 0.5 - 0.5, 0.0), Vector3(3.0, height, 3.0), Color(0.18, 0.24, 0.42))

	var beacon := OmniLight3D.new()
	beacon.position = position + Vector3(0.0, height, 0.0)
	beacon.light_color = Color(0.25, 0.75, 1.0)
	beacon.light_energy = 3.0
	beacon.omni_range = 15.0
	parent.add_child(beacon)


func _create_energy_ring(parent: Node) -> void:
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		var pillar := MeshInstance3D.new()
		pillar.position = Vector3(cos(angle) * 20.0, 2.0, sin(angle) * 20.0)
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.22
		cylinder.bottom_radius = 0.22
		cylinder.height = 3.0
		pillar.mesh = cylinder
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.18, 0.85, 1.0)
		material.emission_enabled = true
		material.emission = Color(0.10, 0.55, 1.0)
		material.emission_energy_multiplier = 3.0
		pillar.material_override = material
		parent.add_child(pillar)


func _spawn_player() -> void:
	var player: CharacterBody3D = PLAYER_SCENE.instantiate()
	player.position = player_spawn.position
	add_child(player)
