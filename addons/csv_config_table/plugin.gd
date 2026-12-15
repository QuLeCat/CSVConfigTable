##---------------------------------------------------------------------##
##   #######  ##     ## ##       ########  ######     ###    ########  ##
##  ##     ## ##     ## ##       ##       ##    ##   ## ##      ##     ##
##  ##     ## ##     ## ##       ##       ##        ##   ##     ##     ##
##  ##     ## ##     ## ##       ######   ##       ##     ##    ##     ##
##  ##  ## ## ##     ## ##       ##       ##       #########    ##     ##
##  ##    ##  ##     ## ##       ##       ##    ## ##     ##    ##     ##
##   ##### ##  #######  ######## ########  ######  ##     ##    ##     ##
##---------------------------------------------------------------------##
# @Description: CSV配置表格创建与解析
#
# 1.创建CSV配置表格
# 项目 -> 工具 -> CSV Config Table -> Create CSV Table...
# 选择文件夹路径，填入CSV配置表格名称（例：item_info）
# 确定创建。
# 此行为将在选择的文件夹下创建CSV配置表文件和导入配置文件
# ChooseDir
#    |-item_info.csv
#    |-item_info.csv.import
# 
# 2.解析CSV配置表格生成脚本文件
# 项目 -> 工具 -> CSV Config Table -> Parse CSV Generate Script...
# 选择需要进行解析的CSV配置表格文件，确认解析。
# 此行为将在CSV配置表格文件的同级文件夹下生成一个新的脚本文件，如下所示
# ChooseDir
#    |-item_info.csv
#    |-item_info.csv.import
#    |-item_info.gd         （访问该脚本文件中的查询接口可以读取csv中配置的数据）
# 
# 3.如何在自己的代码中使用
# 生成的脚本中的查询接口都是静态函数，直接用类名访问使用
# 例（四种方式）：
# ①.获取全部数据，返回的引用，怕修改数据用duplicate版
# ItmeInfo.item_info.get_csv_data()
# ②.获取全部数据，返回的深拷贝，更消耗性能
# ItmeInfo.item_info.get_csv_data_duplicate() 
# ③.获取unique_id对应的一行数据，返回的引用，怕修改数据用duplicate版
# ItmeInfo.item_info.get_csv_data_row(id: int) 
# ④.获取unique_id对应的一行数据，返回的深拷贝，更消耗性能
# ItmeInfo.item_info.get_csv_data_row_duplicate(id: int) 
#
#
# *注：
#   请按如下方式组织您的配置表格，以防不能够顺利解析配置表格
#   行：
#     第一行（默认行）：字段名称
#     第二行（默认行）：字段类型
#     第三行（默认行）：字段注释
#     之后的行：数据行
#   列：
#     第一列（默认列）：唯一id
#     第二列（默认列）：唯一名称
#     注释列：第一行字段名称为"###"的列为注释列，注释列将会在解析时跳过
#   +-----------+-------------+-----+-------+--------+---------+-------------+
#   | unique_id | unique_name | ### | score | is_old | pos_2d  |   pos_3d    |
#   +-----------+-------------+-----+-------+--------+---------+-------------+
#   |    int    |   string    |     | float |  bool  | vector2 |   vector3   |
#   +-----------+-------------+-----+-------+--------+---------+------------ +
#   | 唯一id标识 | 唯一字符串标识 |     | 分数  |是否是旧的| 2d位置   |   3d位置    | 
#   +-----------+-------------+-----+-------+--------+---------+-------------+
#   |   10001   |   player_1  |玩家1 | 132.6 |  TRUE  | 1.0,2.5 | 1.0,1.0,1.0 | 
#   +-----------+-------------+-----+-------+--------+---------+-------------+
#   
#   +----------------------+
#   |        message       |
#   +----------------------+
#   |    Array[String]     |
#   +----------------------+
#   |         消息          | 
#   +----------------------+
#   |  hi|hello|fine|good  | 
#   +----------------------+
#   支持的类型（csv表格中字段类型大小写兼容）：
#     int : `1`  `10001`
#     float : `1.5`  `132.6`
#     String : `s_name`  `player_1`
#     bool : `true`  `1`  `false`  `0`
#     Vector2（逗号分割，全角半角兼容） : `1.0,2.5`  `100,3.3`
#     Vector3（逗号分割，全角半角兼容） : `1.0,1.0,1.0`  `1.1,2.2,3.3`
#     Vector2i（逗号分割，全角半角兼容）
#     Vector3i（逗号分割，全角半角兼容）
#     Array[int]（竖线|分割）
#     Array[float]（竖线|分割）
#     Array[String]（竖线|分割）： `hi|hello|fine|good`
#     Array[Vector2]（竖线|分割）:  `1.0,2.0|3.0,4.0`
#     Array[Vector3]（竖线|分割）
#     Array[Vector2i]（竖线|分割）
#     Array[Vector3i]（竖线|分割）  
#----------------------------------------------------##
# @Auther: 趣了猫
# @Date: 2024-10-18
# @LastEditTime: 2026-12-16
# @Tags: CSV, 配置, 解析
# @Version: 1.0.0
# @License: MIT license
# @ContactInformation:
#----------------------------------------------------##
@tool
extends EditorPlugin

const MENU_NAME : String = "CSV Config Table"

const PluginGlobals := preload("res://addons/csv_config_table/plugin_globals.gd")
const CreateCSV := preload("res://addons/csv_config_table/create_csv/create_csv.gd")
const ParseCSV := preload("res://addons/csv_config_table" +  
		"/parse_csv_generate_script/parse_csv_generate_script.gd")

var _create_csv : CreateCSV
var _parse_csv : ParseCSV


func _enter_tree() -> void:
	_plugin_init()
	_add_csv_config_table_menu()
	print("[CSV Config Table] Plugin enabled.")
	pass


func _exit_tree() -> void:
	_remove_csv_config_table_menu()
	_plugin_cleanup()
	print("[CSV Config Table] Plugin disabled.")
	pass


# 插件初始化
func _plugin_init() -> void:
	_create_csv = CreateCSV.new()
	self.add_child(_create_csv)
	
	_parse_csv = ParseCSV.new()
	self.add_child(_parse_csv)
	pass


# 插件退出清理
func _plugin_cleanup() -> void:
	_create_csv.queue_free()
	_parse_csv.queue_free()
	pass


# 添加工具菜单
func _add_csv_config_table_menu() -> void:
	var popup_menu : PopupMenu = PopupMenu.new()
	
	popup_menu.add_item("Create CSV Table...", 
			PluginGlobals.MENU_ITEM_ID_CREATE_CSV)
	popup_menu.add_item("Parse CSV Generate Script...", 
			PluginGlobals.MENU_ITEM_ID_PARSE_CSV)
	popup_menu.id_pressed.connect(_on_menu_id_pressed)
	
	add_tool_submenu_item(MENU_NAME, popup_menu)
	pass


# 移除工具菜单
func _remove_csv_config_table_menu() -> void:
	remove_tool_menu_item(MENU_NAME)
	pass


# 当菜单指定id选项被按下
func _on_menu_id_pressed(id: int) -> void:
	match id:
		PluginGlobals.MENU_ITEM_ID_CREATE_CSV:
			_create_csv.show_dialog()
		PluginGlobals.MENU_ITEM_ID_PARSE_CSV:
			_parse_csv.show_dialog()
	pass
