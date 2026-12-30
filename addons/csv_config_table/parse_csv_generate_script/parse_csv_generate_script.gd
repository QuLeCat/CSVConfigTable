@tool
extends Node

const PluginGlobals := preload("res://addons/csv_config_table/plugin_globals.gd")


# 显示窗口
func show_dialog() -> void:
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
	editor_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE #打开文件模式
	editor_file_dialog.access = FileDialog.ACCESS_RESOURCES #文件范围当前res://
	editor_file_dialog.filters = PackedStringArray(["*.csv"]) #只显示文件夹
	editor_file_dialog.title = "Choose CSV File" #标题
	
	# 窗口不显示销毁
	editor_file_dialog.visibility_changed.connect(
			func() -> void:
				if editor_file_dialog.visible == false:
					editor_file_dialog.queue_free()
	)
	# 连接信号
	editor_file_dialog.file_selected.connect(_parse_csv_generate_script)
	
	editor_file_dialog.popup_file_dialog()
	pass


# 解析CSV文件，生成脚本文件，写入内容
func _parse_csv_generate_script(csv_file_path: String) -> void:
	# 读取csv数据表格
	var csv_file : FileAccess = FileAccess.open(csv_file_path, FileAccess.READ)
	var table_data : Array[PackedStringArray] 
	while csv_file.get_position() < csv_file.get_length():
		var data_row : PackedStringArray = csv_file.get_csv_line()
		table_data.push_back(data_row)
	csv_file.close()
	
	# 要生成的脚本文件路径
	var script_file_path : String = csv_file_path.trim_suffix(".csv") + ".gd"
	# 打开文件写入
	var script_file : FileAccess = FileAccess.open(script_file_path, FileAccess.WRITE)
	# 写入脚本开头
	script_file.store_string(PluginGlobals.SCRIPT_BEGIN_TEMPLATE.format({
			"class_name" : csv_file_path.get_file().trim_suffix(".csv").to_pascal_case(),
			"csv_file_path" : csv_file_path}))
	# 写入数据类型
	_write_data_struct(script_file, table_data)
	# 写入ID
	_write_id(script_file, table_data)
	# 写入查询接口
	script_file.store_string(PluginGlobals.QUERY_INTERFACE_TEMPLATE)
	# 写入解析方式
	_write_parse(script_file, table_data)
	
	# 关闭文件
	script_file.close()
	# 刷新
	EditorInterface.get_resource_filesystem().scan()
	EditorInterface.get_script_editor().reload_open_files()
	pass


# 写入数据结构
func _write_data_struct(script_file: FileAccess, 
		table_data: Array[PackedStringArray]) -> void:
	# 取得前三行内容
	var arr_field_name : PackedStringArray = table_data[0]
	var arr_field_type : PackedStringArray = table_data[1]
	var arr_field_comment : PackedStringArray = table_data[2]
	
	var data_struct : String = ""
	var data_struct_assignment : String = ""
	for index : int in range(arr_field_name.size()):
		# 注释列跳过
		if arr_field_name[index] == PluginGlobals.COMMENT_COLUMN_MARKER:
			continue
		
		var data_row : String = ""
		var data_row_assignment : String = ""
		var field_type : String = \
				PluginGlobals.parse_field_type(arr_field_type[index])
		data_row = "var {name} : {type} #{comment}".format({
				"name" : arr_field_name[index], 
				"type" : field_type, 
				"comment" : arr_field_comment[index]})
		# 如果是数组使用duplicate函数拷贝赋值，其他的直接赋值
		if field_type.begins_with("Array"):
			data_row_assignment = "data.{name} = {name}.duplicate(true)".format({
					"name":arr_field_name[index]})
		else:
			data_row_assignment = "data.{name} = {name}".format({
					"name":arr_field_name[index]})
		data_struct += data_row \
				+ ("\n\t" if index < arr_field_name.size() - 1 else "")
		data_struct_assignment += data_row_assignment \
				+ ("\n\t\t" if index < arr_field_name.size() - 1 else "")
	
	# 写入
	script_file.store_string(PluginGlobals.DATA_STRUCT_TEMPLATE.format({
			"data_struct" : data_struct,
			"data_struct_assignment" : data_struct_assignment,
	}))
	pass


# 写入ID
func _write_id(script_file: FileAccess, 
		table_data: Array[PackedStringArray]) -> void:
	var id_data : String = ""
	# 遍历直接从配置表第四行开始，前三行是默认行
	for index : int in range(3, table_data.size()):
		var id_row : String = "const {unique_name} : int = {unique_id}".format({
				"unique_name" : table_data[index][1].to_upper(),
				"unique_id" : table_data[index][0].to_int(),
		})
		id_data += id_row + ("\n\t" if index < table_data.size() - 1 else "")
	
	script_file.store_string(PluginGlobals.ID_TEMPLATE.format({"id_data" : id_data}))
	pass


# 写入解析
func _write_parse(script_file: FileAccess, 
		table_data: Array[PackedStringArray]) -> void:
	# 取得前两行内容
	var arr_field_name : PackedStringArray = table_data[0]
	
	var parse_data : String = ""
	for index : int in range(arr_field_name.size()):
		if arr_field_name[index] == PluginGlobals.COMMENT_COLUMN_MARKER:
			continue
		var parse_data_row : String = ""
		parse_data_row = "data.{field_name} = _parse_field({field}, {raw_type})" \
				.format({
					"field_name" : arr_field_name[index],
					"field" : "table_data_row[{index}]".format({"index" : index}),
					"raw_type" : "arr_field_type[{index}]".format({"index" : index}),
				})
		parse_data += parse_data_row \
				+ ("\n\t\t" if index < arr_field_name.size() - 1 else "")
		
	script_file.store_string(
			PluginGlobals.PARSE_TEMPLATE.format({"parse_data" : parse_data}))
	pass
