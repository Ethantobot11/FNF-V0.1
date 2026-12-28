import sys
with open('.github/workflows/wiiu.yml', 'r') as f:
    content = f.read()

old = """      - name: Install system deps
        run: |-
          apt-get update && apt-get install -y build-essential git wget curl make python3 default-jre-headless zip unzip

      - name: Install Wii U toolchain"""

new = """      - name: Install system deps
        run: |-
          apt-get update && apt-get install -y build-essential git wget curl make python3 default-jre-headless zip unzip

      - name: Build and Install Lua 5.4 for Wii U
        run: |-
          export DEVKITPRO=/opt/devkitpro
          export DEVKITPPC=${DEVKITPRO}/devkitPPC
          export PATH=${DEVKITPPC}/bin:${DEVKITPRO}/tools/bin:$PATH
          cd /tmp
          wget -q https://www.lua.org/ftp/lua-5.4.6.tar.gz
          tar xf lua-5.4.6.tar.gz
          cd lua-5.4.6
          make -C src liblua.a CC=powerpc-eabi-gcc AR="powerpc-eabi-ar rcu" RANLIB=powerpc-eabi-ranlib \\
            MYCFLAGS="-O2 -DLUA_USE_LONGJMP -mcpu=750 -mhard-float -mtune=750" MYLDFLAGS=""
          mkdir -p ${DEVKITPRO}/portlibs/wiiu/lib ${DEVKITPRO}/portlibs/wiiu/include
          cp src/liblua.a ${DEVKITPRO}/portlibs/wiiu/lib/liblua.a
          cp src/lua.h src/luaconf.h src/lualib.h src/lauxlib.h ${DEVKITPRO}/portlibs/wiiu/include/
          cp include/lua_hx.h ${DEVKITPRO}/portlibs/wiiu/include/
          cd .. && rm -rf lua-5.4.6 lua-5.4.6.tar.gz

      - name: Install Wii U toolchain"""

if old in content:
    content = content.replace(old, new)
    with open('.github/workflows/wiiu.yml', 'w') as f:
        f.write(content)
    print("Replaced successfully")
else:
    print("Old string not found!")
    lines = content.split('\n')
    for i in range(33, 45):
        print(f"{i+1}: {repr(lines[i])}")
