class_name WandGenerator extends Node

var rules_data = preload('res://Assets/WandRuleFiles/WandRules.json');

var rules_copy;
var wand_size: int = 6;
var current_capacity = 0;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass;
	
func _process(delta: float) -> void:
	pass
	
func generate_wand(rarity = {}, personality = {}):
	#Get base copy of rules then apply personality and rules.
	rules_copy = rules_data.data.duplicate(true);
	merge_rarity(rarity);
	rules_copy.merge(personality);
	wand_size = generate_size();
	current_capacity = 0;
	
	var wand = {
		"parameters": generate_parameters(),
		"variables": generate_variables(),
		"size": wand_size,
		"panels": generate_panels(),
		#"connections": generate_connections() #This might need to be done later not sure yet.
	}
	
	print(wand);
	
	return wand;
	
func generate_parameters():
	var params = {};
	var param_rules = rules_copy.get("parameters", null);
	
	if param_rules:
		if create_parameter(params, param_rules, "Param1"):
			create_parameter(params, param_rules, "Param2");
			
		create_parameter(params, param_rules, "Type");
	
	return params;
	
func generate_variables():
	var vars = {};
	var var_rules = rules_copy.get("variables", null);
	
	if var_rules:
		if create_variable(vars, var_rules, "Var1"):
			if create_variable(vars, var_rules, "Var2"):
				create_variable(vars, var_rules, "Var3");
				
	return vars;
	
func generate_size():
	var sizes = rules_copy.get("size", [6]);
	var weights = [];
	
	var total_weight: int = 0;
	for size in sizes:
		var weight = size.get("weight", 0);
		weights.push_back(weight + total_weight);
		total_weight += weight;
	
	
	var selected = randi() % total_weight;
	var index = 0;
	for i in range(weights.size()):
		if selected < weights[i]:
			index = i;
			break;
			
	return sizes[index].get("value", 6);
	
func generate_panels():
	var panels = [];
	var panel_rules = rules_copy.get("panels", null);
	var max_pan: int = panel_rules.get("max_panels", 3);
	var min_pan: int = panel_rules.get("min_panels", 3);
	var columns = randi() % 2 + 3;
	var templates = panel_rules.get("templates", []);
	
	add_panel_to_array_from_template("entry", panels, columns);
	add_panel_to_array_from_template("exit", panels, columns);
	
	if templates.size() > 0:
		var panel_amount:int = randi() % (max_pan + 1 - min_pan) + min_pan;
		
		for i in range(panel_amount):
			add_panel_to_array_from_template(create_panel_template(templates), panels, columns);		
	else:
		push_error("NO TEMPLATES TO PICK FROM");
		
	return {
		"cols": columns,
		"templates": panels,
	}

		
func create_parameter(params, rules, param_name) -> bool:
	var param = rules.get(param_name, null);
	if param:
		var weight = param.get("weight", 0);
		var rand = randi() % 100 + 1
		if(weight >= rand):
			var defaults = param.get("possible_defaults", []);
			if defaults.size() > 0:
				var index = randi() % defaults.size();
				params.set(param_name, defaults[index]);
			else:
				params.set(param_name, null);
			
			return true;
		return false;	
	return false;
	
func create_variable(vars, rules, var_name):
	var var_obj = rules.get(var_name, null);
	
	if var_obj:
		var weight = var_obj.get("weight", 0);
		var rand = randi() % 100 + 1
		if(weight >= rand):
			var starters = var_obj.get("starting_value", []);
			if starters.size() > 0:
				var index = randi() % starters.size();
				vars.set(var_name, starters[index]);
				return true;
			else:
				push_error("No Starting Value Found!");
				return false;
				
	return false;

func create_panel_template(templates):
	var filtered_t = templates.filter(check_valid_panel_size);
	var total_weight: int = 0;
	var weights = [];
	
	if filtered_t.size() > 0:
		for template in filtered_t:
			total_weight += template.get("weight", 0);
			weights.push_back(total_weight);
			
		var selected = randi() % total_weight;
		for i in range(weights.size()):
			if selected < weights[i]:
				current_capacity += filtered_t[i].get("size", 0);
				return filtered_t[i].get("template", "Broken");
			
func add_panel_to_array_from_template(template, panels, columns):
	if(template == "entry"):
		panels.push_back({'template': template, "col": 0});
	elif(template == "exit"):
		panels.push_back({'template': template, "col": columns - 1});
	else:
		panels.push_back({'template': template, "col": randi() % (columns - 1)})
	# Generate panel between the starting locations.
	# Create the nests if this is a panel that has it.
	
	# Check if nesting is possible for this panel.
	# If possible calculate the nest.
	# Add to panel array or nest array of the panel.
	
	#Construct the panel object here and or nest a panel. This where decisions can be made.
	#TODO much later when this want to be more gamified. There should be generation startegies made by the personalites. Maybe that could be defined by the nest chance. Not sure.
func check_valid_panel_size(template):
	var size = template.get("size", 0);
	
	return current_capacity + size < wand_size;
	
func merge_rarity(rarity):
	merge_by_key("parameters", rarity);
	merge_by_key("variables", rarity);
				
func merge_by_key(key_name, alt_dict):
	var params: Dictionary = rules_copy[key_name];
	var params_alt: Dictionary = alt_dict.get(key_name, null);
	
	if params && params_alt:
		for key in params_alt.keys():
			if params.has(key):
				params[key].merge(params_alt[key], true);
			else:
				params.set(key, params_alt[key].duplicate(true));

func merge_array(key_name, alt_dict):
	pass;
