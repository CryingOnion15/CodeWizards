<panel_rules>
# Rules
- "panels" is an array. Order: entry, then exit, then 1 or more optional panels.
- Entry and exit appear exactly once each.
- At most 8 panels in total [counting entry, exit, and nested panels].
- At most 5 constant panels. Duplicates allowed.
- The sum of all panel sizes (nested included) must be at most the wand "size" and at least half of it.
- Positions: integers only. x between 600 and 1300, y between 400 and 800. Never output the letters x or y. Do not reuse a position.
- Nesting: only test_loop has "nested_panels" (max 3). Only test_math may be nested [inside test_loop]. Constants, entry, exit, and test_loop cannot be nested.

# Panels (all use keys: template, position, size)
- entry, size 0, position [600, 400]
- exit, size 0, position [1300, 800]
- const0 ... const13, size 0, a constant whose value equals its number
- test_math, size 1
- test_loop, size 2, also has "nested_panels": []

# Examples (shapes only, do not imitate any one)
Wand size 6, minimal:
[{"template":"entry","position":[600,400],"size":0},{"template":"exit","position":[1300,800],"size":0},{"template":"const4","position":[900,520],"size":0}]

Wand size 8, nested:
[{"template":"entry","position":[600,400],"size":0},{"template":"exit","position":[1300,800],"size":0},{"template":"test_loop","position":[950,610],"size":2,"nested_panels":[{"template":"test_math","position":[980,640],"size":1},{"template":"test_math","position":[1010,660],"size":1}]},{"template":"const9","position":[750,700],"size":0}]
</panel_rules>
