<wand_rules>
# Task
Output one JSON object and nothing else. No explanation, no markdown fences. No triple backtick character or json string at beginning or end of the output.

# Structure
The top-level keys are exactly: parameters, variables, size, panels, connections.

- "parameters": an object, built using <parameter_rules>.
- "variables": an object, built using <variable_rules>.
- "size": one of 6, 8, 10, 12, 16.
- "panels": an array. For now it MUST contain exactly two objects: the entry panel first, then the exit panel. Their format is in <panel_rules>. It is never empty.
- "connections": always [].

# Field rules:
- "Param1": integer 0-13 (a number, not a string)
- "Param2": integer 0-13 (a number, not a string)
- "Type": exactly one of value in <output_types>
- "Var 1", "Var 2", "Var 3": integer 0-100 (numbers, not strings)
- "size": integer, one of 6, 8, 10, 12, 16 (a number, not quoted)
- panels contain only: id, template, position, pins. No other keys.

# Example output
{
	"parameters": {"Param1": <integer 0-13>, "Type": <output_types>},
	"variables": {"Var 1": <integer 0-100>},
	"size": <6, 8, 10, 12, or 16>,
	"panels": [
		{"id": "entry", "template": "entry", "position": [600, 400], "pins": []},
		{"id": "exit", "template": "exit", "position": [1300, 800], "pins": []}
	],
	"connections": []
}

Follow this shape. Parameters, Variable, Size value, and Connections change per wand, but "panels" always holds the entry and exit panels.
</wand_rules>
