@tool
extends Control


@onready var line_edit_dir: LineEdit = %LineEditDir
@onready var line_edit_file: LineEdit = %LineEditFile


# 获取csv文件创建路径
func get_csv_file_path() -> String:
	if line_edit_dir.text.is_empty():
		printerr("[CSV Config Table] ERROR: CSV Dir is empty")
		return ""
	if line_edit_file.text.is_empty():
		printerr("[CSV Config Table] ERROR: CSV File is empty")
		return ""
	
	var path : String = ""
	path += line_edit_dir.text
	path += "/"
	path += line_edit_file.text
	path += ".csv"
	
	return path


func _on_button_choose_dir_pressed() -> void:
	var editor_file_dialog = EditorFileDialog.new()
	self.add_child(editor_file_dialog)
	
	editor_file_dialog.favorites_enabled = false #隐藏收藏按钮
	editor_file_dialog.recent_list_enabled = false #隐藏最近目录列表
	editor_file_dialog.folder_creation_enabled = false #隐藏新建文件夹按钮
	editor_file_dialog.file_filter_toggle_enabled = false #隐藏文件筛选按钮
	editor_file_dialog.file_sort_options_enabled = false #隐藏排序选项
	editor_file_dialog.hidden_files_toggle_enabled = false #隐藏显示隐藏文件的开关
	editor_file_dialog.layout_toggle_enabled = false #隐藏显示模式切换按钮
	editor_file_dialog.display_mode = FileDialog.DISPLAY_LIST #列表模式显示文件夹
	editor_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR #打开目录模式
	editor_file_dialog.access = FileDialog.ACCESS_RESOURCES #文件范围当前res://
	editor_file_dialog.filters = PackedStringArray(["*/"]) #只显示文件夹
	editor_file_dialog.title = "Choose Dir" #标题
	
	# 窗口不显示销毁
	editor_file_dialog.visibility_changed.connect(
			func() -> void:
				if editor_file_dialog.visible == false:
					editor_file_dialog.queue_free()
	)
	
	# 连接信号设置文件夹路径
	editor_file_dialog.dir_selected.connect(_choose_dir)
	
	editor_file_dialog.popup_file_dialog()
	pass # Replace with function body.


# 选择文件夹
func _choose_dir(dir_path: String) -> void:
	line_edit_dir.text = dir_path
	pass
