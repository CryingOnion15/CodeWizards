class_name WandManager extends Control

var set_panel_scene = preload("res://Scenes/CodePanels/SetVariablePanel.tscn");

@export var wand_root: Node = null;
@export var wand_var_root: Node = null;
@export var graph_root: Node = null;
@export var create_set_button: Button = null;

var wands: Array[Wand] = [];
var wand_graph: WandGraph = null;
var current_wand: Wand = null;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
			
	var graph_children = graph_root.find_children("*", "WandGraph", true, false);
	for graph in graph_children:
		if graph is WandGraph:
			wand_graph = graph;
			break;
			
	hide_grid();
	
	#SaveDataUtility.load_data_from_file("res://Data/player_save.json");
	
	var wand_data = SaveDataUtility.get_data("wands");
	var wand_scene = load(SaveDataUtility.get_data("wand_scene"));
	
	for data in wand_data:
		var new_wand: Wand = wand_scene.instantiate();
		add_wand(new_wand, data);
	wand_graph.reset_graph();
	
	PinConnectionManager.verify_values();
	PinConnectionManager.verify_connections();
	
	if create_set_button:
		create_set_button.button_up.connect(create_set);
		
func _input(event: InputEvent) -> void:		
	if(Input.is_action_just_pressed("Save")):
		save_wands();

func create_set():
	var new_set = set_panel_scene.instantiate();
	wand_graph.add_panel_to_graph(new_set);
	new_set.position = wand_graph.get_view_center() - new_set.size / 2;

func on_wand_selected(wand: Wand):
	if CodePanel.selected_panel:
		CodePanel.selected_panel.unselect();
		CodePanel.selected_panel = null;
	
	if wand && wand != current_wand:
		if current_wand:
			hide_wand_vars();
			current_wand.reset_wand();
			current_wand.remove_listener_to_graph(wand_graph);
		
		wand_graph.reset_graph();
		current_wand = wand;
		
		
		# Add all existing panels.
		set_graph_panels();
		wand_graph.update_wand_capacity(wand.capacity);
		show_grid();
		
		
		# Set variables.
		set_wand_variables();
		
		# Select wand and add listeners for panel events.
		current_wand.select_wand();
		current_wand.add_listener_to_graph(wand_graph);
	else:
		wand_graph.reset_graph();
		hide_wand_vars();
		hide_grid();
		
		if current_wand:
			current_wand.reset_wand();
			current_wand.remove_listener_to_graph(wand_graph);
			current_wand = null;
		
func set_graph_panels():
	wand_graph.add_panel_to_graph(current_wand.entry_panel);
	wand_graph.add_panel_to_graph(current_wand.exit_panel);
		
	for panel in current_wand.code_panels:
		wand_graph.add_panel_to_graph(panel);
		
func set_wand_variables():
	for w_var: WandVariable in current_wand.wand_variables:
		if w_var.get_parent() != wand_var_root:
			if(w_var.get_parent() != null):
				w_var.reparent(wand_var_root);
			else:
				wand_var_root.add_child(w_var);
		
		w_var.show();
		w_var.wand_graph = wand_graph;
		w_var.get_created.connect(on_get_created);

func hide_wand_vars():
	for w_var in current_wand.wand_variables:
		w_var.hide();
		w_var.get_created.disconnect(on_get_created);
	
func on_get_created(variable: WandVariable, panel: GetVariablePanel):
	wand_graph.add_panel_to_graph(panel);
	panel.set_wand_variable(variable.wand, variable.var_name);
	panel.position = wand_graph.get_view_center() - panel.size / 2;

func show_grid():
	graph_root.show();
	create_set_button.show();
	
func hide_grid():
	graph_root.hide();
	create_set_button.hide();
	
func save_wands():
	for wand in wands:
		SaveDataUtility.add_or_update_wand(wand.id, wand.get_save_data());
	SaveDataUtility.update_save_file();
	
func add_wand(wand: Wand, data = null):
	
	if current_wand:
		hide_wand_vars();
		current_wand.reset_wand();
		current_wand.remove_listener_to_graph(wand_graph);
	
	wands.push_back(wand);

	if data:
		wand.set_meta_data(data);
		
	wand_root.add_child(wand);
	wand.wand_selected.connect(on_wand_selected);
	
	wand_graph.add_panel_to_graph(wand.entry_panel);
	wand_graph.add_panel_to_graph(wand.exit_panel);
	for panel in wand.code_panels:
		wand_graph.add_panel_to_graph(panel);
		if panel.is_nested:
			var area = NestedPanelUtility.get_nest(panel.nested_under);
			DropManager.drop_by_event(panel, area);
		
	wand.reset_wand();

func get_new_empty_wand():
	var wand_scene = load(SaveDataUtility.get_data("wand_scene"));
	return wand_scene.instantiate();
