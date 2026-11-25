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
	rules_copy.merge(rarity);
	rules_copy.merge(personality);
	
	var wand = {
		"parameters": generate_parameters(),
	}
	
	print(wand);
	
func generate_parameters():
	var params = {};
	var param_rules = rules_copy.get("parameters", null);
	
	if param_rules:
		var param1 = create_parameter(params, param_rules, "Param1");
		if param1:
			var param2 = create_parameter(params, param_rules, "Param2");
			
		var type = create_parameter(params, param_rules, "Type");
	
	return params;
		
func create_parameter(params, rules, param_name) -> bool:
	var param = rules.get(param_name, null);
	if param:
		var weight = param.get("weight", 0);
		var rand = randi() % 100 + 1
		if(weight >= rand):
			params.set(param_name, 4) #RandomValue later;
			return true;
		return false;	
	return false;
