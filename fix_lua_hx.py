#!/usr/bin/env python3
import sys

with open('.github/workflows/wiiu.yml', 'r') as f:
    content = f.read()

old = 'cp include/lua_hx.h ${DEVKITPRO}/portlibs/wiiu/include/'
new = 'cp ../source/include/lua_hx.h ${DEVKITPRO}/portlibs/wiiu/include/'

if old in content:
    content = content.replace(old, new)
    with open('.github/workflows/wiiu.yml', 'w') as f:
        f.write(content)
    print('Replaced lua_hx.h copy source - DONE')
    sys.exit(0)
else:
    print('Pattern NOT found')
    # Debug: find lua_hx.h
    idx = content.find('lua_hx.h')
    if idx >= 0:
        print(f'Found lua_hx.h at index {idx}: {repr(content[max(0,idx-30):idx+30])}')
    else:
        print('lua_hx.h not found in file at all')
    sys.exit(1)
