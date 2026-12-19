#ifndef LUA_HX_H
#define LUA_HX_H

/*
 * Header used by source/llua/Lua.hx (hxcpp externs).
 * Links against liblua.a built for the 3DS (Lua 5.4, built by the GitHub workflow).
 */
#include <limits.h>
/* Newlib with -std=c++26 does not expose the C99 long long limits macros. */
#ifndef LLONG_MAX
#define LLONG_MAX __LONG_LONG_MAX__
#endif
#ifndef LLONG_MIN
#define LLONG_MIN (-__LONG_LONG_MAX__ - 1LL)
#endif
#ifndef ULLONG_MAX
#define ULLONG_MAX (__LONG_LONG_MAX__ * 2ULL + 1ULL)
#endif

#ifdef __cplusplus
extern "C" {
#endif
#include "lua.h"
#include "lauxlib.h"
#include "lualib.h"

/*
 * Safe string conversion for Haxe: lua_tolstring() returns NULL for nil,
 * booleans and tables, which would turn into a null C string. Fall back to
 * the type name instead so error messages / callbacks never crash.
 */
static inline const char *lua_hx_tolstring(lua_State *L, int idx) {
    int t = lua_type(L, idx);
    if (t == LUA_TSTRING || t == LUA_TNUMBER) {
        return lua_tolstring(L, idx, NULL);
    }
    return lua_typename(L, t);
}
#ifdef __cplusplus
}
#endif

#endif
