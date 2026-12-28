#!/usr/bin/env python3
import sys

with open('.github/workflows/wiiu.yml', 'r') as f:
    content = f.read()

# Find the position of the apt-get line
idx = content.find('          apt-get update && apt-get install -y build-essential git wget curl make python3 default-jre-headless zip unzip')
if idx < 0:
    print('Pattern not found, searching alternatives...')
    # Try simpler pattern
    idx = content.find('apt-get update')
    
if idx < 0:
    sys.exit(1)

# Find the newline after this line
end_idx = content.find('\n', idx) + 1

# The Lua step as a raw string (preserving the YAML formatting)
lua_step = """      - name: Build and Install Lua 5.4 for Wii U
        run: |-
          export DEVKITPRO=/opt/devkitpro
          export DEVKITPPC=${DEVKITPRO}/devkitPPC
          export PATH=${DEVKITPPC}/bin:${DEVKITPRO}/tools/bin:$PATH
          cd /tmp
          wget -q https://www.lua.org/ftp/lua-5.4.6.tar.gz
          tar xf lua-5.4.6.tar.gz
          cd lua-5.4.6
          make -C src liblua.a CC=powerpc-eabi-gcc AR="powerpc-eabi-ar rcu" RANLIB=powerpc-eabi-ranlib
            MYCFLAGS="-O2 -DLUA_USE_LONGJMP -mcpu=750 -mhard-float -mtune=750" MYLDFLAGS=""
          mkdir -p ${DEVKITPRO}/portlibs/wiiu/lib ${DEVKITPRO}/portlibs/wiiu/include
          cp src/liblua.a ${DEVKITPRO}/portlibs/wiiu/lib/liblua.a
          cp src/lua.h src/luaconf.h src/lualib.h src/lauxlib.h ${DEVKITPRO}/portlibs/wiiu/include/
          cp include/lua_hx.h ${DEVKITPRO}/portlibs/wiiu/include/
          cd .. && rm -rf lua-5.4.6 lua-5.4.6.tar.gz

"""

new_content = content[:end_idx] + lua_step + content[end_idx:]

with open('.github/workflows/wiiu.yml', 'w') as f:
    f.write(new_content)

print("Lua step injected successfully")
print(f"Injected at position {end_idx}, total length now {len(new_content)}")
