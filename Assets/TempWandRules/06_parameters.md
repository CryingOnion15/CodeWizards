<parameter_rules>
# Task
"parameters" is an object. Possible key combinations subsets are as follows:
	- "Param1"
	- "Type"
	- "Param1" & "Param2"
	- "Param1" & "Type"
	- "Param1" & "Param2" & "Type"
	- None

# Rules
- Pick one of the subsets above. Only the subsets defined are possible, including none.
- For Param1 or Param2: integers 0-13. 
- For Type: one value from <output_types>.
- Do not default to including all three. Across generations, every subset should appear.
</parameter_rules>
