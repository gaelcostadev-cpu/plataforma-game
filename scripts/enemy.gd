extends Area2D

@export var speed: float = 120.0
@export var left_limit: float = 300.0
@export var right_limit: float = 580.0

var direction: float = 1.0


func _ready() -> void:
    collision_layer = 0
    collision_mask = 2

    var collision = CollisionShape2D.new()
    var shape = RectangleShape2D.new()

    shape.size = Vector2(34, 34)
    collision.shape = shape

    add_child(collision)


func _physics_process(delta: float) -> void:
    position.x += direction * speed * delta

    if position.x >= right_limit:
        position.x = right_limit
        direction = -1.0

    elif position.x <= left_limit:
        position.x = left_limit
        direction = 1.0


func _draw() -> void:
    # Enemy body
    draw_rect(
        Rect2(-17, -17, 34, 34),
        Color("#ED5573")
    )

    # Face
    draw_rect(
        Rect2(-12, -9, 24, 13),
        Color("#4C1429")
    )

    # Eyes
    draw_rect(
        Rect2(-9, -5, 6, 5),
        Color.WHITE
    )

    draw_rect(
        Rect2(3, -5, 6, 5),
        Color.WHITE
    )