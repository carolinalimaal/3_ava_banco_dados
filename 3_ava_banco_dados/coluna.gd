class_name Coluna extends PanelContainer

signal new_task_requested(id: int)

var coluna_struct: Dictionary = {
	"id_coluna": -1,
	"nome": ""
}

var theme_color: Color

@onready var title: Label = $MarginContainer/VBoxContainer/Title
@onready var add_task_button: Button = $MarginContainer/VBoxContainer/AddTaskButton
@onready var tasks_container: VBoxContainer = $MarginContainer/VBoxContainer/ScrollContainer/TasksContainer

func _ready() -> void:
	add_task_button.pressed.connect(_on_add_task_button_pressed)

func _init_column(id: int, c_name: String) -> void:
	coluna_struct["id_coluna"] = id
	coluna_struct["nome"] = c_name
	title.text = coluna_struct["nome"]

func _on_add_task_button_pressed() -> void:
	new_task_requested.emit(coluna_struct["id_coluna"])

func apply_color(color: Color) -> void:
	theme_color = color
	var new_style = get_theme_stylebox("panel").duplicate()
	new_style.bg_color = theme_color
	add_theme_stylebox_override("panel", new_style)
