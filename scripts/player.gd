extends CharacterBody2D

const SPEED: float = 260.0
const ACCELERATION: float = 1800.0
const GRAVITY: float = 1100.0
const JUMP_FORCE: float = -500.0

var facing: float = 1.0


func _ready() -> void:
    collision_layer = 2
    collision_mask = 1

    var collision = CollisionShape2D.new()
    var shape = RectangleShape2D.new()

    shape.size = Vector2(28, 36)
    collision.shape = shape

    add_child(collision)


func _physics_process(delta: float) -> void:
    handle_gravity(delta)
    handle_jump()
    handle_movement(delta)

    move_and_slide()
    queue_redraw()


func handle_gravity(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * delta


func handle_jump() -> void:
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_FORCE


func handle_movement(delta: float) -> void:
    var direction = Input.get_axis(
        "move_left",
        "move_right"
    )

    velocity.x = move_toward(
        velocity.x,
        direction * SPEED,
        ACCELERATION * delta
    )

    if direction != 0:
        facing = sign(direction)


func _draw() -> void:
    # Character body
    draw_rect(
        Rect2(-14, -18, 28, 30),
        Color("#43E6D1")
    )

    # Helmet visor
    draw_rect(
        Rect2(-10, -13, 20, 12),
        Color("#101B32")
    )

    # Eye
    draw_rect(
        Rect2(facing * 5 - 2, -10, 4, 5),
        Color.WHITE
    )

    # Feet
    draw_rect(
        Rect2(-11, 12, 9, 6),
        Color("#279FA8")
    )

    draw_rect(
        Rect2(2, 12, 9, 6),
        Color("#279FA8")
    )