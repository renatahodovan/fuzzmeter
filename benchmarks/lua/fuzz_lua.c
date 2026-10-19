/* Copyright 2020 Google LLC
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

      http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/


#define lua_c

#include "lprefix.h"


#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#include <signal.h>
#include <time.h>

#include "lua.h"

#include "lauxlib.h"
#include "lualib.h"


#if !defined(LUA_PROGNAME)
#define LUA_PROGNAME            "lua"
#endif

#if !defined(LUA_INIT_VAR)
#define LUA_INIT_VAR            "LUA_INIT"
#endif

#define LUA_INITVARVERSION      LUA_INIT_VAR LUA_VERSUFFIX


static lua_State *globalL = NULL;

static const char *progname = LUA_PROGNAME;

// This is your custom C function
static int my_custom_print(lua_State *L) {
    // Get the number of arguments passed from Lua
    int n = lua_gettop(L);

    //printf("--- MY CUSTOM PRINT ---\n");
    for (int i = 1; i <= n; i++) {
        // Convert the i-th argument to a string
        const char *s = luaL_tolstring(L, i, NULL);
        //printf("%s", s);
        //if (i < n) printf("\t"); // Add tabs between arguments
        lua_pop(L, 1); // Remove the string created by luaL_tolstring
    }
    //printf("\n-----------------------\n");

    return 0; // Number of return values sent back to Lua
}

static int dummy_io_noop(lua_State *L) {
    // Return 0 values to Lua.
    // This effectively makes functions like io.write() do nothing.
    return 0;
}

void overwrite_io_functions(lua_State *L) {
    // Create a new table to act as our fake 'io'
    lua_newtable(L);

    // List of functions to neuter
    const char* functions[] = {
        "open", "write", "close", "flush",
        "input", "output", "popen", "tmpfile", "type"
    };

    for (int i = 0; i < sizeof(functions) / sizeof(char*); i++) {
        lua_pushcfunction(L, dummy_io_noop);
        lua_setfield(L, -2, functions[i]); // table[function_name] = dummy_io_noop
    }

    // Overwrite the global 'io' table
    lua_setglobal(L, "io");
}

/*
** Replace functions of the standard library that would act on the process
** or its environment instead of computing something: loading C libraries,
** running programs, touching files, ending the process, reading stdin
** (dofile() and loadfile() without a name), or changing the global locale.
*/
static void neuter_functions (lua_State *L, const char *table,
                              const char *const *names) {
  if (table != NULL) {
    lua_getglobal(L, table);
    if (!lua_istable(L, -1)) {
      lua_pop(L, 1);
      return;
    }
  }
  else
    lua_pushglobaltable(L);
  for (; *names != NULL; names++) {
    lua_pushcfunction(L, dummy_io_noop);
    lua_setfield(L, -2, *names);
  }
  lua_pop(L, 1);
}

static void restrict_libraries (lua_State *L) {
  static const char *const base_fns[] = {"dofile", "loadfile", NULL};
  static const char *const os_fns[] = {
    "execute", "remove", "rename", "exit", "tmpname", "getenv", "setlocale", NULL};
  static const char *const debug_fns[] = {"sethook", "debug", NULL};
  static const char *const package_fns[] = {"loadlib", "searchpath", NULL};
  neuter_functions(L, NULL, base_fns);
  neuter_functions(L, "os", os_fns);
  neuter_functions(L, "debug", debug_fns);
  neuter_functions(L, "package", package_fns);
  /* require() still finds the loaded libraries, but looks for no file: only
     its searcher of the preloaded modules is kept. */
  lua_getglobal(L, "package");
  lua_getfield(L, -1, "searchers");
  for (lua_Integer i = luaL_len(L, -1); i > 1; i--) {
    lua_pushnil(L);
    lua_rawseti(L, -2, i);
  }
  lua_pop(L, 2);
}

/*
** Memory budget of a Lua state. Allocations above it fail, which Lua
** reports as a "not enough memory" error, instead of the process growing
** until libFuzzer's rss limit (or the OOM killer) ends it.
*/
#define MEMORY_LIMIT_BYTES (256UL * 1024 * 1024)

static void *limited_alloc (void *ud, void *ptr, size_t osize, size_t nsize) {
  size_t *used = (size_t *)ud;
  if (ptr == NULL)
    osize = 0;  /* osize is a type tag for new blocks */
  if (nsize == 0) {
    free(ptr);
    *used -= osize;
    return NULL;
  }
  if (nsize > osize && *used - osize + nsize > MEMORY_LIMIT_BYTES)
    return NULL;
  void *block = realloc(ptr, nsize);
  if (block != NULL)
    *used = *used - osize + nsize;
  return block;
}

/*
** Hook set by signal function to stop the interpreter.
*/
static void lstop (lua_State *L, lua_Debug *ar) {
  (void)ar;  /* unused arg. */
  lua_sethook(L, NULL, 0, 0);  /* reset hook */
  luaL_error(L, "interrupted!");
}


/*
** Function to be called at a C signal. Because a C signal cannot
** just change a Lua state (as there is no proper synchronization),
** this function only sets a hook that, when called, will stop the
** interpreter.
*/
static void laction (int i) {
  int flag = LUA_MASKCALL | LUA_MASKRET | LUA_MASKLINE | LUA_MASKCOUNT;
  signal(i, SIG_DFL); /* if another SIGINT happens, terminate process */
  lua_sethook(globalL, lstop, flag, 1);
}

/*
** Prints an error message, adding the program name in front of it
** (if present)
*/
static void l_message (const char *pname, const char *msg) {
  if (pname) fprintf(stderr, "%s: ", pname);
  fprintf(stderr, "%s\n", msg);
}


/*
** Check whether 'status' is not OK and, if so, prints the error
** message on the top of the stack. It assumes that the error object
** is a string, as it was either generated by Lua or by 'msghandler'.
*/
static int report (lua_State *L, int status) {
  if (status != LUA_OK) {
    const char *msg = lua_tostring(L, -1);
    l_message(progname, msg);
    lua_pop(L, 1);  /* remove message */
  }
  return status;
}

/*
** Message handler used to run all chunks
*/
static int msghandler (lua_State *L) {
  const char *msg = lua_tostring(L, 1);
  if (msg == NULL) {  /* is error object not a string? */
    if (luaL_callmeta(L, 1, "__tostring") &&  /* does it have a metamethod */
        lua_type(L, -1) == LUA_TSTRING)  /* that produces a string? */
      return 1;  /* that is the message */
    else
      msg = lua_pushfstring(L, "(error object is a %s value)",
                               luaL_typename(L, 1));
  }
  luaL_traceback(L, L, msg, 1);  /* append a standard traceback */
  return 1;  /* return the traceback */
}


/*
** Interface to 'lua_pcall', which sets appropriate message function
** and C-signal handler. Used to run all chunks.
*/
static int docall (lua_State *L, int narg, int nres) {
  int status;
  int base = lua_gettop(L) - narg;  /* function index */
  lua_pushcfunction(L, msghandler);  /* push message handler */
  lua_insert(L, base);  /* put it under function and args */
  globalL = L;  /* to be available to 'laction' */
  signal(SIGINT, laction);  /* set C-signal handler */
  status = lua_pcall(L, narg, nres, base);
  signal(SIGINT, SIG_DFL); /* reset C-signal handler */
  lua_remove(L, base);  /* remove message handler from the stack */
  return status;
}


static int dochunk (lua_State *L, int status) {
  if (status == LUA_OK) status = docall(L, 0, 0);
  return report(L, status);
}


/* mark in error messages for incomplete statements */
#define EOFMARK         "<eof>"
#define marklen         (sizeof(EOFMARK)/sizeof(char) - 1)

/*
** The Lua program of an input is stopped once it has executed this many VM
** instructions or run for this long (checked every INSTRUCTION_STEP). The
** limits are enforced here, because libFuzzer's own timeout handler can
** deadlock when its alarm interrupts the target inside malloc, which Lua
** programs do all the time. The time limit is needed in addition to the
** instruction limit, since an instruction that calls print() or string
** functions in a loop costs orders of magnitude more than a plain jump.
*/
#define INSTRUCTION_STEP  1000
#define INSTRUCTION_LIMIT 10000000
#define TIME_LIMIT_NS     300000000LL

static long instruction_steps;
static long long start_ns;

static long long now_ns (void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (long long)ts.tv_sec * 1000000000LL + ts.tv_nsec;
}

static void instruction_limit_hook (lua_State *L, lua_Debug *ar) {
  (void)ar;  /* unused arg. */
  if (++instruction_steps > INSTRUCTION_LIMIT / INSTRUCTION_STEP ||
      now_ns() - start_ns > TIME_LIMIT_NS) {
    /* A script can catch the error with pcall() and go on, so the hook stays
       installed and fires at every instruction from now on. */
    lua_sethook(L, instruction_limit_hook, LUA_MASKCOUNT, 1);
    luaL_error(L, "instruction limit exceeded");
  }
}

int
LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    size_t used = 0;
#if LUA_VERSION_NUM >= 505
    /* The fixed seed of the string hashes keeps the runs reproducible. */
    lua_State *L = lua_newstate(limited_alloc, &used, 0);
#else
    lua_State *L = lua_newstate(limited_alloc, &used);
#endif
    if (L == NULL) {
        return 0;
    }
    luaL_openlibs(L);
    // This line overwrites the global 'print' with your C function
    lua_pushcfunction(L, my_custom_print);
    lua_setglobal(L, "print");
    overwrite_io_functions(L);
    restrict_libraries(L);
    instruction_steps = 0;
    start_ns = now_ns();
    lua_sethook(L, instruction_limit_hook, LUA_MASKCOUNT, INSTRUCTION_STEP);

    dochunk(L, luaL_loadbufferx(L, (const char *)data, size, "test", "t"));

    lua_close(L);
    return 0;
}
