class_name Tarefa extends PanelContainer

signal edit_requested(task: Tarefa)
signal delete_requested(task: Tarefa)
signal status_move_requested(new_column_id: int, task: Tarefa)

var tarefa_struct: Dictionary = {
	"id_tarefa": -1,
	"titulo": "",
	"descricao": "",
	"id_coluna": -1
}

@onready var title: Label = $MarginContainer/VBoxContainer/Title
@onready var edit_button: Button = $MarginContainer/VBoxContainer/HBoxContainer/EditButton
@onready var delete_button: Button = $MarginContainer/VBoxContainer/HBoxContainer/DeleteButton
@onready var description: RichTextLabel = $MarginContainer/VBoxContainer/Description
@onready var status: OptionButton = $MarginContainer/VBoxContainer/Status

func _ready() -> void:
	edit_button.pressed.connect(_on_edit_button_pressed)
	delete_button.pressed.connect(_on_delete_button_pressed)
	status.item_selected.connect(_on_item_selected_changed)

func set_data_task(new_title: String, new_description: String, column_id: int ) -> void:
	tarefa_struct["titulo"] = new_title
	tarefa_struct["descricao"] = new_description
	tarefa_struct["id_coluna"] = column_id

func setup_dropdown(columns_dict: Dictionary) -> void:
	status.clear()
	for c_id in columns_dict.keys():
		var c_name = columns_dict[c_id].coluna_struct["nome"]
		status.add_item(c_name, c_id)

func update_ui() -> void:
	title.text = tarefa_struct["titulo"]
	description.text = tarefa_struct["descricao"]
	
	for i in range(status.item_count):
		if status.get_item_id(i) == tarefa_struct["id_coluna"]:
			status.select(i)
			break

func _on_edit_button_pressed() -> void:
	edit_requested.emit(self)

func _on_delete_button_pressed() -> void:
	delete_requested.emit(self)

func _on_item_selected_changed(index: int) -> void:
	var novo_id_banco = status.get_item_id(index)
	status_move_requested.emit(novo_id_banco, self)

func apply_color(color: Color) -> void:
	var new_style = get_theme_stylebox("panel").duplicate()
	new_style.bg_color = color.darkened(0.15)
	add_theme_stylebox_override("panel", new_style)
