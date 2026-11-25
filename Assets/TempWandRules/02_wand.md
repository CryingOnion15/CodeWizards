<wand_rules>
# Task
Output one JSON object and nothing else. No explanation, no markdown fences. No triple backtick character or json string at beginning or end of the output.

# Structure
The top-level keys are exactly: parameters. NEVER add more keys to this object. The values are the only thing that are dynamic for this generation.
- "parameters": An object based on <parameter_rules> task.

# Field rules:
- "parameters": An object with keys "Param1", "Param2", and/or "Type".
</wand_rules>
