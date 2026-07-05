extends CharacterBody2D

const TILE_SIZE := 16

const COL_SOUTH := 23
const COL_WEST  := 24
const COL_EAST  := 25
const COL_NORTH := 26
const ROW_IDLE  := 0
const ROW_WALK  := 1

@onready var walls_layer: TileMapLayer = $"../WallsLayer"
@onready var sprite: Sprite2D = $Sprite2D
@onready var pos_label: Label = $HUD/PosLabel
@onready var dialog_box = $HUD/DialogBox
@onready var interaction_zone: Area2D = $InteractionZone

var grid_pos := Vector2i(5, 5)
var facing   := Vector2i(0, 1)
var is_moving := false

func _ready() -> void:
	position = _grid_to_world(grid_pos)
	_refresh_sprite(false)
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	# E avança o diálogo ou inicia interação com NPC
	if event.keycode == KEY_E:
		_interact()
		return

	# Sem movimento enquanto diálogo está aberto
	if dialog_box.is_active or is_moving:
		return

	var dir := Vector2i.ZERO
	match event.keycode:
		KEY_RIGHT, KEY_D: dir = Vector2i(1, 0)
		KEY_LEFT,  KEY_A: dir = Vector2i(-1, 0)
		KEY_DOWN,  KEY_S: dir = Vector2i(0, 1)
		KEY_UP,    KEY_W: dir = Vector2i(0, -1)

	if dir != Vector2i.ZERO:
		facing = dir
		_try_move(dir)

func _interact() -> void:
	if dialog_box.is_active:
		dialog_box.advance()
		return
	for body in interaction_zone.get_overlapping_bodies():
		if body.has_method("get_dialog"):
			dialog_box.show_dialog(body.npc_name, body.get_dialog())
			return

func _try_move(dir: Vector2i) -> void:
	var target := grid_pos + dir
	_refresh_sprite(false)
	if walls_layer.get_cell_source_id(target) != -1:
		return
	grid_pos = target
	pos_label.text = "Tile: %d, %d" % [grid_pos.x, grid_pos.y]
	is_moving = true
	_refresh_sprite(true)
	var tween := create_tween()
	tween.tween_property(self, "position", _grid_to_world(target), 0.1)
	tween.tween_callback(func():
		is_moving = false
		_refresh_sprite(false)
	)

func _refresh_sprite(walking: bool) -> void:
	var col := _dir_to_col(facing)
	var row := ROW_WALK if walking else ROW_IDLE
	sprite.region_rect = Rect2(col * TILE_SIZE, row * TILE_SIZE, TILE_SIZE, TILE_SIZE)

func _dir_to_col(dir: Vector2i) -> int:
	match dir:
		Vector2i(0, 1):  return COL_SOUTH
		Vector2i(-1, 0): return COL_WEST
		Vector2i(1, 0):  return COL_EAST
		Vector2i(0, -1): return COL_NORTH
		_:               return COL_SOUTH

func _grid_to_world(gp: Vector2i) -> Vector2:
	return Vector2(gp.x * TILE_SIZE + TILE_SIZE / 2.0, gp.y * TILE_SIZE + TILE_SIZE / 2.0)
