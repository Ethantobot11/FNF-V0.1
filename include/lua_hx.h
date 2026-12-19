#ifndef LUA_HX_H
#define LUA_HX_H

#include <limits.h>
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

static inline const char *lua_hx_tolstring(lua_State *L, int idx) {
    int t = lua_type(L, idx);
    if (t == LUA_TSTRING || t == LUA_TNUMBER) {
        return lua_tolstring(L, idx, NULL);
    }
    return lua_typename(L, t);
}

static inline int lua_hx_pcall(lua_State *L, int nargs, int nresults, int errfunc) {
    return lua_pcall(L, nargs, nresults, errfunc);
}

static inline void lua_hx_settop(lua_State *L, int idx) {
    lua_settop(L, idx);
}

static inline void lua_hx_createtable(lua_State *L, int narr, int nrec) {
    lua_createtable(L, narr, nrec);
}

static inline void lua_hx_newtable(lua_State *L) {
    lua_newtable(L);
}

static inline void lua_hx_pushvalue(lua_State *L, int idx) {
    lua_pushvalue(L, idx);
}

static inline void lua_hx_rawget(lua_State *L, int idx) {
    lua_rawget(L, idx);
}

static inline void lua_hx_rawset(lua_State *L, int idx) {
    lua_rawset(L, idx);
}

static inline void lua_hx_getfield(lua_State *L, int idx, const char *k) {
    lua_getfield(L, idx, k);
}

static inline void lua_hx_setfield(lua_State *L, int idx, const char *k) {
    lua_setfield(L, idx, k);
}

static inline int lua_hx_next(lua_State *L, int idx) {
    return lua_next(L, idx);
}

static inline int lua_hx_loadfilex(lua_State *L, const char *filename) {
    return luaL_loadfilex(L, filename, NULL);
}

static inline int lua_hx_loadstring(lua_State *L, const char *code) {
    return luaL_loadstring(L, code);
}

static inline int lua_hx_dostring(lua_State *L, const char *code) {
    return luaL_dostring(L, code);
}

static inline int lua_hx_absolute_index(lua_State *L, int idx) {
    if (idx > 0 || idx <= LUA_REGISTRYINDEX) return idx;
    return lua_gettop(L) + idx + 1;
}

static inline void lua_hx_pushglobaltable(lua_State *L) {
    lua_pushglobaltable(L);
}

#ifdef __cplusplus
}
#endif

#endif
