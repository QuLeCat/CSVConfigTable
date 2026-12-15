extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for data : PropInfo.Data in PropInfo.get_csv_data():
		print_data(data)
	print()
	for data : PropInfo.Data in PropInfo.get_csv_data_duplicate():
		print_data(data)
	print()
	print_data(PropInfo.get_csv_data_row(PropInfo.ID.DAGGER))
	print_data(PropInfo.get_csv_data_row(PropInfo.ID.SWORD))
	print_data(PropInfo.get_csv_data_row(PropInfo.ID.GUN))
	print()
	print_data(PropInfo.get_csv_data_row_duplicate(PropInfo.ID.DAGGER))
	print_data(PropInfo.get_csv_data_row_duplicate(PropInfo.ID.SWORD))
	print_data(PropInfo.get_csv_data_row_duplicate(PropInfo.ID.GUN))
	pass # Replace with function body.

func print_data(data: PropInfo.Data) -> void:
	print(
		data.unique_id, " ",
		data.unique_name, " ",
		data.damage, " ",
		data.is_melee_weapon, " ",
		data.pos_2d, " ",
		data.pos_3d, " ",
		data.message, " ",
		data.arr_coords, " "
	)
	pass
