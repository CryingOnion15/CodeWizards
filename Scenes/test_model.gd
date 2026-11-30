extends Button

@export var wand_gen: WandGenerator = null;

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
		wand_gen.generate_wand(ledgendary_rules.data);
