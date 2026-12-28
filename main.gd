extends Node3D

var player: CharacterBody3D
var speed = 5.0
var gravity = 9.8

func _ready():
    create_world()
    create_player()
    create_ui()

func create_world():
    var ground = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = Vector3(100, 1, 100)
    ground.mesh = mesh
    add_child(ground)
    ground.position.y = -0.5

    var ground_body = StaticBody3D.new()
    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(100, 1, 100)
    collision.shape = shape
    ground_body.add_child(collision)
    add_child(ground_body)
    ground_body.position.y = -0.5

    for i in range(30):
        var tree = MeshInstance3D.new()
        var trunk = CylinderMesh.new()
        trunk.height = 4
        trunk.top_radius = 0.3
        trunk.bottom_radius = 0.5
        tree.mesh = trunk
        add_child(tree)
        tree.position = Vector3(randf_range(-40,40), 2, randf_range(-40,40))

func create_player():
    player = CharacterBody3D.new()
    add_child(player)

    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    body.mesh = capsule
    player.add_child(body)
    body.position.y = 1

    var shape = CollisionShape3D.new()
    var capsule_shape = CapsuleShape3D.new()
    shape.shape = capsule_shape
    player.add_child(shape)
    shape.position.y = 1

    player.position = Vector3(0, 1, 0)

    var camera = Camera3D.new()
    player.add_child(camera)
    camera.position = Vector3(0, 5, 8)
    camera.rotation_degrees.x = -25
    camera.current = true

func create_ui():
    var layer = CanvasLayer.new()
    add_child(layer)

    var button = Button.new()
    button.text = "MOVE FORWARD"
    button.position = Vector2(20, 400)
    button.size = Vector2(200, 70)
    layer.add_child(button)
    button.pressed.connect(move_forward)

func move_forward():
    if player:
        player.velocity.z = -speed

func _physics_process(delta):
    if player:
        if not player.is_on_floor():
            player.velocity.y -= gravity * delta
        player.move_and_slide()