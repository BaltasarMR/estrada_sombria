extends Node

# Atlas coords no tilemap_packed.png (col, row) — grid de 27x18 tiles de 16px
const TILE_SIDEWALK  := Vector2i(13, 0)   # calçada cinza claro
const TILE_ROAD      := Vector2i(1, 16)   # asfalto escuro
const TILE_ROAD_LINE := Vector2i(0, 16)   # asfalto com faixa central
const TILE_WALL      := Vector2i(16, 0)   # parede de tijolo

func _ready() -> void:
	var tileset := _build_tileset()
	var ground: TileMapLayer = get_parent().get_node("GroundLayer")
	var walls:  TileMapLayer = get_parent().get_node("WallsLayer")
	ground.tile_set = tileset
	walls.tile_set  = tileset
	_paint_city(ground, walls)

func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/tiles/tilemap_packed.png")
	src.texture_region_size = Vector2i(16, 16)
	# Registra todos os tiles do atlas (27 cols x 18 rows)
	for row in 18:
		for col in 27:
			src.create_tile(Vector2i(col, row))
	ts.add_source(src, 0)
	return ts

func _paint_city(ground: TileMapLayer, walls: TileMapLayer) -> void:
	# Layout (Y cresce para baixo, câmera mostra Y ~ -1 a 12):
	#
	#  Y <= -4  : prédios ao norte (fora da tela)
	#  Y = -3   : calçada norte
	#  Y = -2,-1: rua norte
	#  Y =  0   : rua (faixa central norte)
	#  Y =  1,-2: rua norte
	#  Y =  2,3 : calçada (player e NPC aqui em Y=5 → veja abaixo)
	#  Y =  4,5 : calçada sul  ← player (5,5) e NPC (8,5)
	#  Y =  6   : rua sul
	#  Y =  7   : rua (faixa central sul)
	#  Y =  8   : rua sul
	#  Y =  9   : calçada sul
	#  Y >= 10  : prédios ao sul (bloqueia)
	for x in range(-14, 34):
		for y in range(-6, 16):
			var c := Vector2i(x, y)
			if y <= -4:
				walls.set_cell(c, 0, TILE_WALL)
			elif y == -3:
				ground.set_cell(c, 0, TILE_SIDEWALK)
			elif y == -2:
				ground.set_cell(c, 0, TILE_ROAD)
			elif y == -1:
				ground.set_cell(c, 0, TILE_ROAD_LINE)
			elif y == 0:
				ground.set_cell(c, 0, TILE_ROAD)
			elif y <= 5:
				ground.set_cell(c, 0, TILE_SIDEWALK)
			elif y == 6:
				ground.set_cell(c, 0, TILE_ROAD)
			elif y == 7:
				ground.set_cell(c, 0, TILE_ROAD_LINE)
			elif y == 8:
				ground.set_cell(c, 0, TILE_ROAD)
			elif y == 9:
				ground.set_cell(c, 0, TILE_SIDEWALK)
			else:
				walls.set_cell(c, 0, TILE_WALL)
