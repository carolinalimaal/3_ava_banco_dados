extends Node

signal columns_loaded(data: Array)
signal tasks_loaded(data: Array)
signal task_created(success: bool, new_task: Tarefa)
signal task_updated(success: bool, task_updated: Tarefa)
signal task_deleted(success: bool, task_updated: Tarefa)

const BD_URL = "https://blvicnisofiqrtigxayl.supabase.co/rest/v1"
const API_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJsdmljbmlzb2ZpcXJ0aWd4YXlsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIyMTgzNjIsImV4cCI6MjA4Nzc5NDM2Mn0.YtTm-SPEWSJl25EfRIbza_Nz8y32SSvtChkuIDUNTT8"

func _get_headers() -> PackedStringArray:
	return [
		"apikey: " + API_KEY,
		"Authorization: Bearer " + API_KEY,
		"Content-Type: application/json" 
	]

func get_columns() -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(_on_get_columns_completed.bind(http))
	
	var url = BD_URL + "/colunas?select=*"
	
	var err = http.request(url, _get_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		push_error("Ocorreu um erro na requisição HTTP.")

func get_tasks() -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(_on_get_tasks_completed.bind(http))
	
	var url = BD_URL + "/tarefas?select=*"
	
	var err = http.request(url, _get_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		push_error("Ocorreu um erro na requisição HTTP.")

func create_task(task: Tarefa) -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(_on_create_task_completed.bind(http, task))
	
	var headers = _get_headers()
	headers.append("Prefer: return=representation")
	
	var url = BD_URL + "/tarefas?"
	
	var body = JSON.stringify({
		"titulo": task.tarefa_struct["titulo"],
		"descricao": task.tarefa_struct["descricao"],
		"id_coluna": task.tarefa_struct["id_coluna"]
		})
	
	var err = http.request(url, headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		push_error("Ocorreu um erro na requisição HTTP.")

func update_task(task: Tarefa) -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(_on_update_task_completed.bind(http, task))
	
	var headers = _get_headers()
	headers.append("Prefer: return=representation")
	
	var url = BD_URL + "/tarefas?id_tarefa=eq." + str(int(task.tarefa_struct["id_tarefa"]))
	
	var body = JSON.stringify({
		"titulo": task.tarefa_struct["titulo"],
		"descricao": task.tarefa_struct["descricao"],
		"id_coluna": task.tarefa_struct["id_coluna"]
		})
	
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		push_error("Ocorreu um erro na requisição HTTP.")

func delete_task(task: Tarefa) -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(_on_delete_task_completed.bind(http, task))
	
	var url = BD_URL + "/tarefas?id_tarefa=eq." + str(int(task.tarefa_struct["id_tarefa"]))
	
	var err = http.request(url, _get_headers(), HTTPClient.METHOD_DELETE, "")
	if err != OK:
		push_error("Ocorreu um erro na requisição HTTP.")

func _on_get_columns_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	if response_code == 200:
		var json = JSON.new()
		var err_parse = json.parse(body.get_string_from_utf8())
		
		if err_parse == OK:
			var data = json.data
			columns_loaded.emit(data)
		else:
			push_error("Erro ao tentar ler o formato JSON da resposta.")
	else: 
		push_error("O Supabase retornou um erro. Código: " + str(response_code))

func _on_get_tasks_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	if response_code == 200:
		var json = JSON.new()
		var err_parse = json.parse(body.get_string_from_utf8())
		
		if err_parse == OK:
			var data = json.data
			tasks_loaded.emit(data)
		else:
			push_error("Erro ao tentar ler o formato JSON da resposta.")
	else: 
		push_error("O Supabase retornou um erro. Código: " + str(response_code))

func _on_create_task_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http_node: HTTPRequest, task: Tarefa) -> void:
	http_node.queue_free()
	
	if response_code == 201:
		var json = JSON.new()
		var err_parse = json.parse(body.get_string_from_utf8())
		
		if err_parse == OK:
			var data = json.data
			if data.size() > 0:
				task.tarefa_struct["id_tarefa"] = data[0]["id_tarefa"]
			task_created.emit(true, task)
		else:
			push_error("Erro ao tentar ler o formato JSON da resposta.")
	else:
		task_created.emit(false, task)
		push_error("O Supabase retornou um erro. Código: " + str(response_code))

func _on_update_task_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http_node: HTTPRequest, task: Tarefa) -> void:
	http_node.queue_free()
	
	if response_code == 200:
		var json = JSON.new()
		var err_parse = json.parse(body.get_string_from_utf8())
		
		if err_parse == OK:
			var data = json.data
			if data.size() > 0:
				task.tarefa_struct["id_tarefa"] = data[0]["id_tarefa"]
			task_updated.emit(true, task)
		else:
			push_error("Erro ao tentar ler o formato JSON da resposta.")
	else:
		task_updated.emit(false, task)
		push_error("O Supabase retornou um erro. Código: " + str(response_code))

func _on_delete_task_completed(_result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray, http_node: HTTPRequest, task: Tarefa) -> void:
	http_node.queue_free()
	
	if response_code in [200, 204]:
		task_deleted.emit(true, task)
	else:
		task_deleted.emit(false, task)
		push_error("O Supabase retornou um erro. Código: " + str(response_code))
