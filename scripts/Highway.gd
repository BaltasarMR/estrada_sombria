extends Node3D

const SEGMENTS     := 22
const SEGMENT_SIZE := 10.0

@export var track_segment : PackedScene
@export var deco_forest   : PackedScene

@onready var vehicle_node  : Vehicle = $Vehicle
@onready var dest_label    : Label   = $HUD/Panel/DestLabel
@onready var dist_label    : Label   = $HUD/Panel/DistLabel
@onready var arrival_zone  : Area3D  = $ArrivalZone

var arrived      := false
var road_end_z   := -(SEGMENTS - 1) * SEGMENT_SIZE

func _ready() -> void:
	_generate_road()
	dest_label.text = "Destino: Millfield, Pennsylvania"
	arrival_zone.position.z = road_end_z

func _generate_road() -> void:
	for i in SEGMENTS:
		var z := -i * SEGMENT_SIZE

		if track_segment:
			var seg := track_segment.instantiate()
			seg.position = Vector3(0, 0, z)
			add_child(seg)

		if deco_forest and i % 2 == 0:
			for side in [-1, 1]:
				var deco := deco_forest.instantiate()
				deco.position = Vector3(side * 14, 0, z)
				add_child(deco)

func _process(_delta: float) -> void:
	if arrived:
		return
	var vz: float     = vehicle_node.get_vehicle_position().z
	var dist_km: float = maxf(0.0, (vz - road_end_z) * 0.05)
	dist_label.text = "%.1f km" % dist_km

func _on_arrival_zone_body_entered(_body: Node3D) -> void:
	if arrived:
		return
	arrived = true
	dest_label.text = "Chegando em Millfield..."
	dist_label.text = "A investigação começa agora."
	await get_tree().create_timer(2.5).timeout
	get_tree().change_scene_to_file("res://scenes/World.tscn")
