extends Node

var interface: PanelContainer
var current_node: Node2D
var offset: Vector2 = Vector2(0, -50)  # Offset para ficar acima do item
var namelbl: Label
var hplbl: Label
var canvas_layer: CanvasLayer

func _process(_delta: float) -> void:
	if current_node and is_instance_valid(current_node):
		var viewport = get_viewport()
		
		# Converte posição do mundo 2D para coordenadas da UI
		var canvas_transform = viewport.get_canvas_transform()
		var screen_pos = canvas_transform * current_node.global_position
		
		# Centraliza o painel
		interface.position = screen_pos - (interface.size / 2) + offset

func show(info, node: Node2D):
	if not interface:
		return
	
	# Força o cálculo do tamanho antes de mostrar
	interface.visible = true
	namelbl.text = info.name
	hplbl.text = "HP: " + str(info.hp)
	
	# Aguarda um frame para o tamanho ser calculado
	await get_tree().process_frame
	
	current_node = node


func empty() -> void:
	interface.visible = false
	current_node = null

func _ready() -> void:
	prepare_hud()

func prepare_hud() -> void:
	canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 10  # Garante que fica na frente
	add_child(canvas_layer)
	
	interface = PanelContainer.new()
	interface.custom_minimum_size = Vector2(100, 50)  # Tamanho mínimo garantido
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	
	var vbox = VBoxContainer.new()
	
	margin.add_child(vbox)
	interface.add_child(margin)
	canvas_layer.add_child(interface)
	
	namelbl = Label.new()
	namelbl.name = "NameLbl"
	namelbl.text = "Teste"
	vbox.add_child(namelbl)
	
	hplbl = Label.new()
	hplbl.name = "HpLbl"
	hplbl.text = "HP: 100"
	vbox.add_child(hplbl)
	
	# Força o cálculo do tamanho inicial
	interface.visible = false
