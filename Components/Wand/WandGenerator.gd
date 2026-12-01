class_name WandGenerator extends Node

var rules_data = preload('res://Assets/WandRuleFiles/WandRules.json');

var rules_copy;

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
	
	var wand = {
		"parameters": generate_parameters(),
		"variables": generate_variables(),
		"size": generate_size(),
		#"panels": generate_panels(),
		#"connections": generate_connections() #This might need to be done later not sure yet.
	}
	
	print(wand);
	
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
