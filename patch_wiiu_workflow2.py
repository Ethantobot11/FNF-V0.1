import sys
with open('.github/workflows/wiiu.yml', 'r') as f:
    content = f.read()

# Find the line with "Install system deps" and insert Lua step after it
lines = content.split('\n')
new_lines = []
i = 0
while i < len(lines):
    new_lines.append(lines[i])
    if 'Install system deps' in lines[i] and i + 1 < len(lines) and 'apt-get update' in lines[i+1]:
        # Insert Lua step after the apt-get line
        new_lines.append('')
        new_lines.append('      - name: Build and Install Lua 5.4 for Wii U')
        new_lines.append('        run: |')
        new_lines.append('          export DEVKITPRO=/opt/devkitpro')
        new_lines.append('          export DEVKITPPC=${DEVKITPRO}/devkitPPC')
        new_lines.append('          export PATH=${DEVKITPPC}/bin:${DEVKITPRO}/tools/bin:$PATH')
        new_lines.append('          cd /tmp')
        new_lines.append('          wget -q https://www.lua.org/ftp/lua-5.4.6.tar.gz')
        new_lines.append('          tar xf lua-5.4.6.tar.gz')
        new_lines.append('          cd lua-5.4.6')
        new_lines.append('          make -C src liblua.a CC=powerpc-eabi-gcc AR="powerpc-eabi-ar rcu" RANLIB=powerpc-eabi-ranlib')
        new_lines.append('            MYCFLAGS="-O2 -DLUA_USE_LONGJMP -mcpu=750 -mhard-float -mtune=750" MYLDFLAGS=""')
        new_lines.append('          mkdir -p ${DEVKITPRO}/portlibs/wiiu/lib ${DEVKITPRO}/portlibs/wiiu/include')
        new_lines.append('          cp src/liblua.a ${DEVKITPRO}/portlibs/wiiu/lib/liblua.a')
        new_lines.append('          cp src/lua.h src/luaconf.h src/lualib.h src/lauxlib.h ${DEVKITPRO}/portlibs/wiiu/include/')
        new_lines.append('          cp include/lua_hx.h ${DEVKITPRO}/portlibs/wiiu/include/')
        new_lines.append('          cd .. && rm -rf lua-5.4.6 lua-5.4.6.tar.gz')
    i += 1

content = '\n'.join(new_lines)
with open('.github/workflows/wiiu.yml', 'w') as f:
    f.write(content)
print("Patched successfully")
