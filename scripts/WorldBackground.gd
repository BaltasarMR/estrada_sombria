extends Node2D

const TILE_SIZE := 16

func _draw() -> void:
	# Fundo escuro
	draw_rect(Rect2(-9999, -9999, 19998, 19998), Color(0.13, 0.13, 0.13))
	# Pontos em cada cruzamento de tile — rola com a câmera mostrando movimento
	for x in range(-60, 61):
		for y in range(-45, 46):
			draw_rect(
				Rect2(x * TILE_SIZE - 1, y * TILE_SIZE - 1, 2, 2),
				Color(0.28, 0.28, 0.28)
			)
