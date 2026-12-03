@tool
extends Node

const PackedSceneCreateCSVPath : PackedScene = \
		preload("res://addons/csv_config_table/create_csv/create_csv_path.tscn")
const CreateCSVPath : GDScript = \
		preload("res://addons/csv_config_table/create_csv/create_csv_path.gd")

# 显示窗口
func show_dialog() -> void:
	# 创建弹出窗口
	var dialog : ConfirmationDialog = ConfirmationDialog.new()
	dialog.title = "Create a new CSV config table"
	self.add_child(dialog)
	
	# 添加显示内容
	var create_csv_scene : CreateCSVPath = \
			PackedSceneCreateCSVPath.instantiate() as CreateCSVPath
	dialog.add_child(create_csv_scene)
	
	# 窗口不显示时释放
	dialog.visibility_changed.connect(
			func() -> void:
				if dialog.visible == false:
					dialog.queue_free()
	)
	# 连接信号，确定创建csv文件
	dialog.confirmed.connect(
			func() -> void:
				var csv_file_path : String = create_csv_scene.get_csv_file_path()
				_create_csv(csv_file_path)
	)
	
	dialog.popup_centered(Vector2(800, 160))
	pass


# 创建csv文件
func _create_csv(csv_file_path: String) -> void:
	if csv_file_path.is_empty():
		return
	if FileAccess.file_exists(csv_file_path):
		printerr("[CSV Config Table] ERROR: File already exist")
		return
	
	# 创建import文件设置keep模式
	var import_file : FileAccess = \
			FileAccess.open(csv_file_path + ".import", FileAccess.WRITE)
	import_file.store_line("[remap]")
	import_file.store_line("")
	import_file.store_line("importer=\"keep\"")
	import_file.close()
	
	# 创建csv文件
	var csv_file : FileAccess = FileAccess.open(csv_file_path, FileAccess.WRITE)
	# 写入默认数据
	csv_file.store_line("unique_id,unique_name")
	csv_file.store_line("int,String")
	csv_file.store_line("唯一id标识,唯一字符串标识")
	csv_file.close()
	
	# 刷新
	EditorInterface.get_resource_filesystem().scan()
	pass
