extends Button

@export var wand_gen: WandGenerator = null;
@export var wand_man: WandManager = null;

var addy_rules = preload('res://Assets/WandRuleFiles/AddyRules.json');
var ledgendary_rules = preload('res://Assets/WandRuleFiles/LegendaryRules.json');
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(on_pressed);
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func on_pressed():
	if wand_gen:
		var data = wand_gen.generate_wand(ledgendary_rules.data);
		var new_wand: Wand = wand_man.get_new_empty_wand();
		new_wand.init_from_generation_data(data);
		wand_man.add_wand(new_wand);
