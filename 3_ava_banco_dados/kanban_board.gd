extends Control

enum actions {CREATE, EDIT, DELETE}
var current_action: actions

var columns_dict: Dictionary = {}

var target_column_id: int = -1
var target_task: Tarefa = null

var column_scene: PackedScene = preload("res://coluna.tscn")
var task_scene: PackedScene = preload("res://tarefa.tscn")

var color_palette: Array[Color] = [
	Color.html("#e1a8457f"), # Yellow
	Color.html("#b236577f"), # Pink
	Color.html("#2f4c6c7f")  # Blue
]

@onready var columns_container: HBoxContainer = $MarginContainer/ScrollContainer/ColumnsContainer

@onready var input_dialog: ConfirmationDialog = $InputDialog
@onready var title_input: LineEdit = $InputDialog/VBoxContainer/TitleInput
@onready var description_input: TextEdit = $InputDialog/VBoxContainer/DescriptionInput

@onready var delete_dialog: ConfirmationDialog = $DeleteDialog

func _ready() -> void:
	DBManager.columns_loaded.connect(_on_columns_loaded_from_db)
	DBManager.tasks_loaded.connect(_on_tasks_loaded_from_db)
	DBManager.task_created.connect(_on_task_created_in_db)
	DBManager.task_updated.connect(_on_task_updated_in_db)
	DBManager.task_deleted.connect(_on_task_deleted_in_db)
	
	input_dialog.confirmed.connect(_on_input_dialog_confirmed)
	delete_dialog.confirmed.connect(_on_delete_dialog_confirmed)
	
	DBManager.get_columns()

func _on_columns_loaded_from_db(data: Array) -> void:
	for c in data:
		var new_column = column_scene.instantiate()
		if new_column:
			columns_container.add_child(new_column)
			var db_id = int(c["id_coluna"])
			columns_dict[db_id] = new_column
			
			columns_dict[db_id]._init_column(c["id_coluna"], c["nome"])
			columns_dict[db_id].new_task_requested.connect(_on_new_task_requested)
			
			var color_idx = (columns_dict.size() - 1) % color_palette.size()
			columns_dict[db_id].apply_color(color_palette[color_idx])
	DBManager.get_tasks()

func _on_tasks_loaded_from_db(data: Array) -> void:
	for t in data:
		var new_task = task_scene.instantiate()
		if new_task:
			new_task.set_data_task(t["titulo"], t["descricao"], t["id_coluna"])
			new_task.tarefa_struct["id_tarefa"] = int(t["id_tarefa"])
			var c_id = new_task.tarefa_struct["id_coluna"]
			columns_dict[c_id].tasks_container.add_child(new_task)
			new_task.setup_dropdown(columns_dict)
			new_task.update_ui()
			
			new_task.apply_color(columns_dict[c_id].theme_color)
			
			new_task.edit_requested.connect(_on_edit_task_requested)
			new_task.delete_requested.connect(_on_delete_task_requested)
			new_task.status_move_requested.connect(_on_status_move_requested)

func _on_task_created_in_db(success: bool, new_task: Tarefa) -> void:
	if success:
		var column_id = new_task.tarefa_struct["id_coluna"]
		columns_dict[column_id].tasks_container.add_child(new_task)
		
		new_task.setup_dropdown(columns_dict)
		new_task.update_ui()
		
		new_task.apply_color(columns_dict[column_id].theme_color)
	else:
		new_task.queue_free()

func _on_task_updated_in_db(success: bool, task_updated: Tarefa) -> void:
	if success:
		var task_parent = task_updated.get_parent()
		if task_parent:
			task_parent.remove_child(task_updated)
		
		columns_dict[task_updated.tarefa_struct["id_coluna"]].tasks_container.add_child(task_updated)
		
		task_updated.update_ui()
		
		task_updated.apply_color(columns_dict[task_updated.tarefa_struct["id_coluna"]].theme_color)

func _on_task_deleted_in_db(success: bool, task_deleted: Tarefa) -> void:
	if success:
		task_deleted.queue_free()

func _on_input_dialog_confirmed() -> void:
	var title = title_input.text.strip_edges()
	if title.is_empty():
		return
	
	var description = description_input.text
	
	if current_action == actions.CREATE:
		var new_task = task_scene.instantiate()
		if new_task:
			new_task.set_data_task(title, description, target_column_id)
			
			new_task.edit_requested.connect(_on_edit_task_requested)
			new_task.delete_requested.connect(_on_delete_task_requested)
			new_task.status_move_requested.connect(_on_status_move_requested)
			
			DBManager.create_task(new_task)
			
	elif current_action == actions.EDIT:
		target_task.set_data_task(title, description, target_task.tarefa_struct["id_coluna"])
		
		DBManager.update_task(target_task)

func _on_delete_dialog_confirmed() -> void:
	if current_action == actions.DELETE:
		DBManager.delete_task(target_task)

func _on_new_task_requested(column_id: int) -> void:
	current_action = actions.CREATE
	target_column_id = column_id
	title_input.text = ""
	description_input.text = ""
	input_dialog.popup_centered(Vector2(300, 250))

func _on_edit_task_requested(task: Tarefa) -> void:
	current_action = actions.EDIT
	target_task = task
	title_input.text = task.title.text
	description_input.text = task.description.text
	input_dialog.popup_centered(Vector2(300, 250))

func _on_delete_task_requested(task: Tarefa) -> void:
	current_action = actions.DELETE
	target_task = task
	delete_dialog.popup_centered()

func _on_status_move_requested(new_column_id: int, task: Tarefa) -> void:
	task.set_data_task(task.tarefa_struct["titulo"], task.tarefa_struct["descricao"], new_column_id)
	DBManager.update_task(task)
