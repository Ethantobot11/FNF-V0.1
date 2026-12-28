#!/usr/bin/env python3
with open('.github/workflows/wiiu.yml', 'r') as f:
    lines = f.readlines()

# Remove line 55 (1-based) which is the duplicate Lua step
# That's index 54 in 0-based
del lines[54]  # Remove the duplicate

with open('.github/workflows/wiiu.yml', 'w') as f:
    f.writelines(lines)
print("Removed duplicate Lua step at line 55")
