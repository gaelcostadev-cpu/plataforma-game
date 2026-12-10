extends Node2D

const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")

const SCREEN_SIZE = Vector2(960, 540)
const POINTS_PER_COIN: int = 100

const COIN_POSITIONS = [
    Vector2(185, 375),
    Vector2(365, 300),
    Vector2(540, 225),
    Vector2(720, 305),
    Vector2(850, 375),
    Vector2(470, 465)
]

var score: int = 0
var collected_coins: int = 0
var finished: bool = false

var player: CharacterBody2D
var enemy: Area2D

var score_label: Label
var overlay: ColorRect
var result_label: Label
var result_score: Label
var restart_button: Button


func _ready() -> void:
    setup_inputs()
    create_background()
    create_level()
    create_player()
    create_enemy()
    create_collectibles()
    create_ui()
    update_score()


func _physics_process(_delta: float) -> void:
    if not finished and player.position.y > 650:
        finish_game(false)


func _unhandled_input(event: InputEvent) -> void:
    if finished and event.is_action_pressed("restart"):
        restart_game()


# ========================================
# INPUT
# ========================================

func setup_inputs() -> void:
    register_action("move_left", [KEY_A, KEY_LEFT])
    register_action("move_right", [KEY_D, KEY_RIGHT])
    register_action("jump", [KEY_SPACE, KEY_W, KEY_UP])
    register_action("restart", [KEY_R])


func register_action(action: String, keys: Array) -> void:
    if InputMap.has_action(action):
        return

    InputMap.add_action(action)

    for key in keys:
        var event = InputEventKey.new()
        event.physical_keycode = key

        InputMap.action_add_event(action, event)


# ========================================
# LEVEL
# ========================================

func create_background() -> void:
    var background = ColorRect.new()

    background.size = SCREEN_SIZE
    background.color = Color("#10182E")
    background.z_index = -10
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE

    add_child(background)


func create_level() -> void:
    # Ground
    create_platform(
        Vector2(480, 520),
        Vector2(960, 40),
        false
    )

    # Level boundaries
    create_platform(Vector2(-10, 270), Vector2(20, 540), false)
    create_platform(Vector2(970, 270), Vector2(20, 540), false)

    # Floating platforms
    create_platform(Vector2(185, 415), Vector2(130, 20))
    create_platform(Vector2(365, 340), Vector2(140, 20))
    create_platform(Vector2(540, 265), Vector2(140, 20))
    create_platform(Vector2(720, 345), Vector2(130, 20))
    create_platform(Vector2(850, 415), Vector2(120, 20))

    # Dangerous obstacles
    create_spike(Vector2(650, 488))
    create_spike(Vector2(680, 488))
    create_spike(Vector2(710, 488))


func create_platform(
    pos: Vector2,
    dimensions: Vector2,
    one_way: bool = true
) -> void:

    var platform = StaticBody2D.new()

    platform.position = pos
    platform.collision_layer = 1
    platform.collision_mask = 0

    var collision = CollisionShape2D.new()
    var shape = RectangleShape2D.new()

    shape.size = dimensions
    collision.shape = shape
    collision.one_way_collision = one_way

    platform.add_child(collision)

    # Platform appearance
    var visual = ColorRect.new()

    visual.size = dimensions
    visual.position = -dimensions / 2
    visual.color = Color("#344C70")
    visual.mouse_filter = Control.MOUSE_FILTER_IGNORE

    platform.add_child(visual)

    # Neon top border
    var border = ColorRect.new()

    border.size = Vector2(dimensions.x, 3)
    border.position = -dimensions / 2
    border.color = Color("#43E6D1")
    border.mouse_filter = Control.MOUSE_FILTER_IGNORE

    platform.add_child(border)

    add_child(platform)


# ========================================
# PLAYER AND ENEMY
# ========================================

func create_player() -> void:
    player = Player.new()
    player.position = Vector2(65, 460)

    add_child(player)


func create_enemy() -> void:
    enemy = Enemy.new()
    enemy.position = Vector2(350, 483)

    add_child(enemy)

    enemy.body_entered.connect(on_hazard_entered)


# ========================================
# COLLECTIBLES
# ========================================

func create_collectibles() -> void:
    for pos in COIN_POSITIONS:
        create_coin(pos)


func create_coin(pos: Vector2) -> void:
    var coin = Area2D.new()

    coin.position = pos
    coin.collision_layer = 0
    coin.collision_mask = 2

    var collision = CollisionShape2D.new()
    var shape = CircleShape2D.new()

    shape.radius = 12
    collision.shape = shape

    coin.add_child(collision)

    # Circular coin visual
    var visual = Polygon2D.new()
    var points = PackedVector2Array()

    for i in range(24):
        var angle = float(i) * TAU / 24.0

        points.append(
            Vector2(cos(angle), sin(angle)) * 12
        )

    visual.polygon = points
    visual.color = Color("#FFD84C")

    coin.add_child(visual)

    # Coin detail
    var detail = ColorRect.new()

    detail.size = Vector2(4, 14)
    detail.position = Vector2(-2, -7)
    detail.color = Color("#C79110")
    detail.mouse_filter = Control.MOUSE_FILTER_IGNORE

    coin.add_child(detail)

    coin.body_entered.connect(
        on_coin_collected.bind(coin)
    )

    add_child(coin)


func on_coin_collected(
    body: Node2D,
    coin: Area2D
) -> void:

    if body != player or finished:
        return

    if coin.is_queued_for_deletion():
        return

    coin.queue_free()

    collected_coins += 1
    score += POINTS_PER_COIN

    update_score()

    if collected_coins == COIN_POSITIONS.size():
        finish_game(true)


# ========================================
# OBSTACLES
# ========================================

func create_spike(pos: Vector2) -> void:
    var spike = Area2D.new()

    spike.position = pos
    spike.collision_layer = 0
    spike.collision_mask = 2

    var points = PackedVector2Array([
        Vector2(-14, 12),
        Vector2(0, -12),
        Vector2(14, 12)
    ])

    var collision = CollisionPolygon2D.new()
    collision.polygon = points

    spike.add_child(collision)

    var visual = Polygon2D.new()

    visual.polygon = points
    visual.color = Color("#FF5577")

    spike.add_child(visual)

    spike.body_entered.connect(on_hazard_entered)

    add_child(spike)


func on_hazard_entered(body: Node2D) -> void:
    if body == player and not finished:
        finish_game(false)


# ========================================
# USER INTERFACE
# ========================================

func create_ui() -> void:
    var canvas = CanvasLayer.new()

    add_child(canvas)

    var title = Label.new()

    title.text = "NEON RUNNER"
    title.position = Vector2(20, 12)
    title.add_theme_font_size_override("font_size", 26)
    title.modulate = Color("#43E6D1")

    canvas.add_child(title)

    score_label = Label.new()

    score_label.position = Vector2(590, 15)
    score_label.add_theme_font_size_override("font_size", 20)

    canvas.add_child(score_label)

    var instructions = Label.new()

    instructions.text = "A/D or Arrows: Move | SPACE: Jump"
    instructions.position = Vector2(20, 52)
    instructions.modulate = Color("#9EAAC4")

    canvas.add_child(instructions)

    create_result_screen(canvas)


func create_result_screen(canvas: CanvasLayer) -> void:
    overlay = ColorRect.new()

    overlay.size = SCREEN_SIZE
    overlay.color = Color(0.02, 0.04, 0.09, 0.94)

    canvas.add_child(overlay)

    var container = VBoxContainer.new()

    container.position = Vector2(280, 175)
    container.size = Vector2(400, 180)
    container.add_theme_constant_override("separation", 20)

    overlay.add_child(container)

    result_label = Label.new()

    result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    result_label.add_theme_font_size_override("font_size", 42)

    container.add_child(result_label)

    result_score = Label.new()

    result_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    result_score.add_theme_font_size_override("font_size", 24)

    container.add_child(result_score)

    restart_button = Button.new()

    restart_button.text = "RESTART GAME"
    restart_button.custom_minimum_size = Vector2(0, 55)
    restart_button.add_theme_font_size_override("font_size", 20)

    restart_button.pressed.connect(restart_game)

    container.add_child(restart_button)

    overlay.hide()


func update_score() -> void:
    score_label.text = "Coins: %d/%d    Score: %d" % [
        collected_coins,
        COIN_POSITIONS.size(),
        score
    ]


# ========================================
# GAME STATE
# ========================================

func finish_game(victory: bool) -> void:
    if finished:
        return

    finished = true

    player.velocity = Vector2.ZERO
    player.set_physics_process(false)
    enemy.set_physics_process(false)

    if victory:
        result_label.text = "YOU WIN!"
        result_label.modulate = Color("#43E6D1")

    else:
        result_label.text = "GAME OVER"
        result_label.modulate = Color("#FF5577")

    result_score.text = "Final Score: %d" % score

    overlay.show()
    restart_button.grab_focus()


func restart_game() -> void:
    get_tree().reload_current_scene()