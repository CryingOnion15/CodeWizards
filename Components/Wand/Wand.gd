class_name Wand extends Control
# Data container class for wand settings.

signal wand_selected(wand);

#Preload scenes.
var entry_scene = preload("res://Scenes/CodePanels/EntryPanel.tscn");
var exit_scene = preload("res://Scenes/CodePanels/ExitPanel.tscn");
var variable_scene = preload("res://Scenes/Wand/WandVariable.tscn");

#Vars
var is_entered: bool = false;
var meta_data: Dictionary = {};
var parameter_map: Dictionary = {}; #name, value
var variable_map: Dictionary = {}; #name, value
var local_variable_map: Dictionary = {};
var entry_panel: CodeEntryPanel = null;
var exit_panel: CodeExitPanel = null;
var code_panels: Array[CodePanel] = [];
var wand_variables: Array[Node] = [];
var capacity: int = 0;

const entry_start_location: Vector2 = Vector2(600,400);
const exit_start_location: Vector2 = Vector2(1300,800);

@export var selection_root: Node = null;

var _id: String = "";
	
var id: String = "":
	get:
		if _id == "":
			_id = SaveDataUtility.get_UUID();
			#TODO might cause dupes. Need to check for race conditions.
			WandDataUtility.register_wand(_id, self);
		return _id;
	set(value):
		_id = value;
		WandDataUtility.register_wand(_id, self);

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered);
	mouse_exited.connect(_on_mouse_exited);
	
	init_with_data();
	
	if(!entry_panel):
		entry_panel = entry_scene.instantiate();
		entry_panel.position = entry_start_location;
		entry_panel.execution_started.connect(on_execute);
		entry_panel.set_parameters(parameter_map);
	
	if(!exit_panel):
		exit_panel = exit_scene.instantiate();
		exit_panel.position = exit_start_location;
	
	
	
	create_variables();
	
	if selection_root:
		selection_root.hide();
			
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		handle_mouse_buttons(event);
		
	if(Input.is_action_just_pressed("Run")):
		print(get_save_data());
		
func on_execute():
	local_variable_map.clear();
	local_variable_map = variable_map.duplicate(true);

func handle_mouse_buttons(event):					
	if(is_entered && event.is_action_released("Click")):
		wand_selected.emit(self);
		
func _on_mouse_entered() -> void:
	is_entered = true;

func _on_mouse_exited() -> void:
	is_entered = false;
	
func add_parameter(name: String, value: Variant):
	parameter_map[name] = value;
	
func set_parameter_value(name: String, value: Variant):
	parameter_map.set(name, value);
	
func get_parameter_value(name: String):
	return parameter_map.get(name);
	
func get_parameter_count():
	return parameter_map.keys().size();
	
func add_variable(name: String, value: Variant):
	variable_map[name] = value;
	
func set_variable_value(name: String, value: Variant, is_default: bool = false):
	if is_default:
		variable_map.set(name, value);
	else:
		local_variable_map.set(name, value);
	
func get_variable_value(name: String, is_default: bool = false):
	if is_default:
		return variable_map.get(name);
	else:
		return local_variable_map.get(name);

func get_variable_count():
	return variable_map.keys().size();
	
func add_listener_to_graph(graph: WandGraph):
	graph.panel_added.connect(on_panel_added);
	graph.panel_removed.connect(on_panel_removed);
	
func remove_listener_to_graph(graph: WandGraph):
	graph.panel_added.disconnect(on_panel_added);
	graph.panel_removed.disconnect(on_panel_removed);

func select_wand():
	entry_panel.show();
	exit_panel.show();
	
	for panel in code_panels:
		panel.show();
		
	if selection_root:
		selection_root.show();

func reset_wand():
	entry_panel.hide();
	exit_panel.hide();
	
	for panel in code_panels:
		panel.hide();
		
	if selection_root:
		selection_root.hide();
		
func on_panel_added(panel: CodePanel):
	code_panels.push_back(panel);
	
func on_panel_removed(panel: CodePanel):
	var rIndex = code_panels.find(panel);
	if(rIndex != -1):
		code_panels.remove_at(rIndex);

func create_variables():
	for variable in variable_map.keys():
		var new_var = variable_scene.instantiate() as WandVariable;
		new_var.init_wand_variable(self, variable);
		wand_variables.push_back(new_var);

func get_save_data():
	return {
		"id": id,
		"parameters": parameter_map,
		"variables": variable_map,
		"entry_panel": entry_panel.get_save_data(),
		"exit_panel": exit_panel.get_save_data(),
		"panels": get_panel_data(),
		"capacity": capacity
	}

func get_panel_data():
	var data = [];
	
	for panel in code_panels:
		if panel:
			data.push_back(panel.get_save_data());
		
	return data;
	
func init_with_data():
	if not meta_data.is_empty():
		var save_id = meta_data.get("id");
		id = save_id if save_id else SaveDataUtility.get_UUID();
		
		var params = meta_data.get("parameters");
		
		for param in params.keys():
			add_parameter(param, params[param]);
		
		var vars = meta_data.get("variables");
		
		for vari in vars:
			add_variable(vari, vars[vari]);
			
		var entry_data = meta_data.get("entry_panel", null);
		if entry_data:
			var panel_data = PanelDatabase.get_panel(entry_data.get("template"))
			var entry = load(panel_data.get("panelPath"));
			entry_panel = entry.instantiate();
			entry_panel.set_meta_data(entry_data);
			entry_panel.execution_started.connect(on_execute);
			entry_panel.set_parameters(parameter_map);
		
		var exit_data = meta_data.get("exit_panel", null);
		if exit_data:
			var panel_data = PanelDatabase.get_panel(exit_data.get("template"))
			var exit = load(panel_data.get("panelPath"));
			exit_panel = exit.instantiate();
			exit_panel.set_meta_data(exit_data);
		
		var panels = meta_data.get("panels", []);
		for panel in panels:
			var panel_data = PanelDatabase.get_panel(panel.get("template"))
			var panel_scene = load(panel_data.get("panelPath"));
			var new_panel: CodePanel = panel_scene.instantiate();
			
			code_panels.push_back(new_panel);
			new_panel.set_meta_data(panel);
			
		capacity = meta_data.get("capacity", 4);
		
func init_from_generation_data(data: Dictionary):
	
	#var wand = {
		#"parameters": generate_parameters(),
		#"variables": generate_variables(),
		#"size": wand_size,
		#"panels": generate_panels(),
		##"connections": generate_connections() #This might need to be done later not sure yet.
	#}
	
	if not data.is_empty():
		parameter_map = data.get("parameters", {});
		variable_map = data.get("variables", {});
		capacity = data.get("size", 6);
		
		
		var panel_obj = data.get("panels", []);
		var columns = panel_obj.get("cols", 3);
		var templates = panel_obj.get("templates", []);
		
		#Find the amount of columns generated and then get x locations.
		var col_arrays = [];
		for col in columns:
			col_arrays.push_back([]);
		
		# Create all of the panels.
		for t_data in templates:
			var template = t_data.get("template", null);
			
			if template:
				var p_data = PanelDatabase.get_panel(template);
				var panel_scene = p_data.get("panelPath", "");
			
				if panel_scene != "":
					var panel: CodePanel = (load(panel_scene) as PackedScene).instantiate();
					var meta = p_data.get("data", {}).duplicate()
					meta.set("template", template);
					panel.set_meta_data(meta);
					
					
					if template == "entry":
						meta.set("position", [entry_start_location.x, entry_start_location.y]);
						entry_panel = panel;
						entry_panel.set_parameters(parameter_map);
						
						var column_assignment = t_data.get("col", 0);
						col_arrays[column_assignment].push_back(panel);
						
					elif template == "exit":
						meta.set("position", [exit_start_location.x, exit_start_location.y]);
						exit_panel = panel;
						
						var column_assignment = t_data.get("col", columns - 1);
						col_arrays[column_assignment].push_back(panel);
					else:
						var column_assignment = t_data.get("col", 1);
						
						var offset = (exit_start_location.x - entry_start_location.x) / columns;
						var x = entry_start_location.x + offset * column_assignment;
						var y = entry_start_location.y + (65.0 if column_assignment == 0 else 0.0);
						
						for col_panel in col_arrays[column_assignment]:
							y += col_panel.size.y;
							y += 10.0;
						
						col_arrays[column_assignment].push_back(panel);
						
						print("Position X: %s, Y: %s" % [x, y])
						
						meta.set("position", [x, y]);
						code_panels.push_back(panel);
					
					panel.init_panel();
					
			#connections TODO

func set_meta_data(data: Dictionary):
	meta_data = data;
