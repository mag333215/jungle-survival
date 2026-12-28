
extends Node3D

const CHUNK_SIZE = 100
const VIEW_DISTANCE = 2
const TREE_COUNT = 100

var player: CharacterBody3D
var generated_chunks = {}
var terrain_material: StandardMaterial3D
var tree_material: StandardMaterial3D

func _ready():
    create_environment()
    create_materials()
    create_player()
    generate_world()

func create_environment():
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-45, -30, 0)
    sun.light_energy = 1.4
    add_child(sun)

    var world_env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = environment
    add_child(world_env)

func create_materials():
    terrain_material = StandardMaterial3D.new()
    terrain_material.albedo_color = Color(0.20, 0.34, 0.13)
    terrain_material.roughness = 1.0

    tree_material = StandardMaterial3D.new()
    tree_material.albedo_color = Color(0.10, 0.25, 0.07)

func create_player():
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 3, 0)
    add_child(player)

    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.5
    capsule.height = 2.0
    body.mesh = capsule
    player.add_child(body)

    var collision = CollisionShape3D.new()
    collision.shape = CapsuleShape3D.new()
    player.add_child(collision)

    var camera = Camera3D.new()
    camera.position = Vector3(0, 3, 6)
    camera.rotation_degrees.x = -15
    player.add_child(camera)
    camera.current = true

func generate_world():
    for x in range(-VIEW_DISTANCE, VIEW_DISTANCE + 1):
        for z in range(-VIEW_DISTANCE, VIEW_DISTANCE + 1):
            create_chunk(Vector2i(x, z))

func create_chunk(chunk_position: Vector2i):
    if generated_chunks.has(chunk_position):
        return

    var chunk = Node3D.new()
    chunk.position = Vector3(
        chunk_position.x * CHUNK_SIZE,
        0,
        chunk_position.y * CHUNK_SIZE
    )
    add_child(chunk)
    generated_chunks[chunk_position] = chunk

    var ground = MeshInstance3D.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(CHUNK_SIZE, CHUNK_SIZE)
    ground.mesh = plane
    ground.material_override = terrain_material
    chunk.add_child(ground)

    var rng = RandomNumberGenerator.new()
    rng.seed = hash(chunk_position)

    for i in range(TREE_COUNT):
        var tree = MeshInstance3D.new()
        var mesh = CylinderMesh.new()
        mesh.top_radius = 0.1
        mesh.bottom_radius = 0.3
        mesh.height = 4.0
        tree.mesh = mesh
        tree.material_override = tree_material

        tree.position = Vector3(
            rng.randf_range(-45, 45),
            2,
            rng.randf_range(-45, 45)
        )
        chunk.add_child(tree)

func _physics_process(delta):
    if player == null:
        return

    var direction = Vector3.ZERO

    if Input.is_key_pressed(KEY_W):
        direction.z -= 1
    if Input.is_key_pressed(KEY_S):
        direction.z += 1
    if Input.is_key_pressed(KEY_A):
        direction.x -= 1
    if Input.is_key_pressed(KEY_D):
        direction.x += 1

    direction = direction.normalized()
    player.velocity.x = direction.x * 7.0
    player.velocity.z = direction.z * 7.0
    player.velocity.y -= 20.0 * delta

    player.move_and_slide()
