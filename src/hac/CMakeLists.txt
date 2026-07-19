option(HAC_ENABLE_DISCORD "Build Discord Rich Presence support" OFF)
option(HAC_ENABLE_OPTIC_AUDIO "Build Optic custom audio playback through miniaudio" ON)
option(HAC_ENABLE_TEST_COMMANDS "Build manual in-game verification commands such as seanaero" ON)
option(HAC_FETCH_D3DX "Fetch Microsoft.DXSDK.D3DX from NuGet when no local D3DX path is provided" ON)
option(HAC_BUNDLED_LUA "Fetch and build Lua 5.1.5 when HAC_LUA_DIR is not provided" ON)
option(HAC_UNIFIED_RESEARCH "Build GPLv3 unified-client research status and safety shell" ON)
option(HAC_FETCH_UNIFIED_SOURCES "Allow CMake to fetch unified-client source dependencies" OFF)
option(HAC_ENABLE_CHIMERA_PORTS "Enable ported Chimera runtime features" OFF)
option(HAC_ENABLE_OPENSAUCE_PORTS "Enable ported OpenSauce runtime features" OFF)

set(HAC_SOURCES
    AppSearch.cpp
    ArgContainer.cpp
    base64.cpp
    Benchmark.cpp
    Bookmarker.cpp
    BookmarkOverlay.cpp
    BSPPatcher.cpp
    BudgetDisplay.cpp
    CrashHandler.cpp
    CustomChat.cpp
    DebugHelper.cpp
    codefinder.cpp
    console.cpp
    ConsoleCommands.cpp
    consoleFix.cpp
    Direct3D.cpp
    DisplayModes.cpp
    DisplayUpdater.cpp
    EngineFunctions.cpp
    EnginePointers.cpp
    EngineState.cpp
    EngineTypes.cpp
    EventDispatcher.cpp
    EventSubscriber.cpp
    ExFlagHandler.cpp
    FancyPrint.cpp
    FoVControl.cpp
    GSRedirect.cpp
    happyhttp/happyhttp.cpp
    HUDColour.cpp
    HUDScale.cpp
    InitHooks.cpp
    InputHandler.cpp
    jsoncpp.cpp
    Eggs.cpp
    KeyMapper.cpp
    Language.cpp
    logger.cpp
    MapChecksum.cpp
    MapDownload.cpp
    MapControl.cpp
    MotdRedirect.cpp
    NetEvents.cpp
    ObjectLimit.cpp
    Optic.cpp
    OpticAnimation.cpp
    OpticAPI.cpp
    OpticHooks.cpp
    OpticMisc.cpp
    OpticPlayback.cpp
    OpticBezier.cpp
    OpticMedal.cpp
    OpticRender.cpp
    OpticEventHandler.cpp
    OpticLua.cpp
    OpticPack.cpp
    OpticSprite.cpp
    $<$<BOOL:${HAC_ENABLE_OPTIC_AUDIO}>:OpticMiniaudio.cpp>
    OverlayPatcher.cpp
    PacketTranslator.cpp
    ParticleLimits.cpp
    Patcher.cpp
    main.cpp
    mapcache.cpp
    misc.cpp
    networking.cpp
    PatchGroup.cpp
    PowerupTimer.cpp
    Preferences.cpp
    QueryActions.cpp
    QueryParser.cpp
    ScopeBlur.cpp
    ScoreboardTimer.cpp
    ServerInformation.cpp
    ServerQuery.cpp
    SettingsUI.cpp
    Shared.cpp
    SharedCaves.cpp
    SightJacker.cpp
    SlotQueue.cpp
    SuiteRegistry.cpp
    SuiteStatus.cpp
    TerminalInputFilter.cpp
    TimerManager.cpp
    UIControl.cpp
    URLEncode.cpp
    VersionChanger.cpp
    xde/xde.c
    xzip/XUnzip.cpp
    hacclient.rc
)

if(HAC_ENABLE_DISCORD)
    list(APPEND HAC_SOURCES
        DiscordHandlers.cpp
        discord_register_win.cpp
    )
endif()

add_library(hac MODULE ${HAC_SOURCES})
set_target_properties(hac PROPERTIES PREFIX "")

target_include_directories(hac PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/json
    ${CMAKE_CURRENT_SOURCE_DIR}/rapidxml
)

target_compile_definitions(hac PRIVATE
    NOMINMAX
    _WINDLL
    _HAS_STD_BYTE=0
    HAC_BUILD_VERSION="${PROJECT_VERSION}"
    HAC_BUILD_CONFIG="$<CONFIG>"
)

find_package(Git QUIET)
if(Git_FOUND)
    execute_process(
        COMMAND "${GIT_EXECUTABLE}" rev-parse --short=12 HEAD
        WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
        OUTPUT_VARIABLE HAC_GIT_SHA
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_QUIET
    )
endif()

if(NOT HAC_GIT_SHA)
    set(HAC_GIT_SHA "unknown")
endif()

target_compile_definitions(hac PRIVATE HAC_GIT_SHA="${HAC_GIT_SHA}")

if(HAC_ENABLE_DISCORD)
    target_compile_definitions(hac PRIVATE HAC_ENABLE_DISCORD)
endif()

if(HAC_ENABLE_OPTIC_AUDIO)
    target_compile_definitions(hac PRIVATE HAC_ENABLE_OPTIC_AUDIO)
endif()

if(HAC_ENABLE_TEST_COMMANDS)
    target_compile_definitions(hac PRIVATE HAC_ENABLE_TEST_COMMANDS)
endif()

if(HAC_UNIFIED_RESEARCH)
    target_compile_definitions(hac PRIVATE HAC_UNIFIED_RESEARCH HAC_UNIFIED_BRANCH="research/gplv3-unified-client")
endif()

if(HAC_ENABLE_CHIMERA_PORTS)
    target_compile_definitions(hac PRIVATE HAC_ENABLE_CHIMERA_PORTS)
endif()

if(HAC_ENABLE_OPENSAUCE_PORTS)
    target_compile_definitions(hac PRIVATE HAC_ENABLE_OPENSAUCE_PORTS)
endif()

function(hac_submodule_sha output_var relative_path)
    set(result "not-present")
    if(Git_FOUND AND EXISTS "${CMAKE_SOURCE_DIR}/${relative_path}/.git")
        execute_process(
            COMMAND "${GIT_EXECUTABLE}" rev-parse --short=12 HEAD
            WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}/${relative_path}"
            OUTPUT_VARIABLE result
            OUTPUT_STRIP_TRAILING_WHITESPACE
            ERROR_QUIET
        )
    endif()
    if(NOT result)
        set(result "unknown")
    endif()
    set(${output_var} "${result}" PARENT_SCOPE)
endfunction()

hac_submodule_sha(HAC_UNIFIED_HAC2_BASELINE_SHA "external/hac2-baseline")
hac_submodule_sha(HAC_UNIFIED_CHIMERA_SHA "external/chimera")
hac_submodule_sha(HAC_UNIFIED_OPENSAUCE_SHA "external/opensauce")
target_compile_definitions(hac PRIVATE
    HAC_UNIFIED_HAC2_BASELINE_SHA="${HAC_UNIFIED_HAC2_BASELINE_SHA}"
    HAC_UNIFIED_CHIMERA_SHA="${HAC_UNIFIED_CHIMERA_SHA}"
    HAC_UNIFIED_OPENSAUCE_SHA="${HAC_UNIFIED_OPENSAUCE_SHA}"
)

if(MSVC)
    target_compile_options(hac PRIVATE /MP /FS /wd4996 /wd4244 /wd4267 /wd4302 /wd4311 /wd4312)
    set_property(TARGET hac PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")
endif()

include(FetchContent)

set(HAC_DEPS_DIR "${CMAKE_SOURCE_DIR}/.deps" CACHE PATH "Local third-party dependency directory")
set(HAC_DIRECTX_SDK_DIR "$ENV{DXSDK_DIR}" CACHE PATH "DirectX SDK June 2010 root")
set(HAC_DXSDK_D3DX_NUGET_DIR "" CACHE PATH "Microsoft.DXSDK.D3DX NuGet package root")
set(DXSDK_D3DX_NUGET_VERSION "9.29.952.8")

set(DXSDK_D3DX_ROOTS
    "${HAC_DXSDK_D3DX_NUGET_DIR}"
    "${HAC_DEPS_DIR}/Microsoft.DXSDK.D3DX.${DXSDK_D3DX_NUGET_VERSION}"
    "$ENV{USERPROFILE}/.nuget/packages/microsoft.dxsdk.d3dx/${DXSDK_D3DX_NUGET_VERSION}"
)

if(HAC_FETCH_D3DX AND NOT HAC_DXSDK_D3DX_NUGET_DIR)
    FetchContent_Declare(dxsdk_d3dx
        URL "https://www.nuget.org/api/v2/package/Microsoft.DXSDK.D3DX/${DXSDK_D3DX_NUGET_VERSION}"
        URL_HASH SHA256=EAD0906AE8A26C18A7525DA7490127A2110F7C58F18293738283E30E97C6EA4B
        DOWNLOAD_EXTRACT_TIMESTAMP TRUE
    )
    FetchContent_MakeAvailable(dxsdk_d3dx)
    list(PREPEND DXSDK_D3DX_ROOTS "${dxsdk_d3dx_SOURCE_DIR}")
endif()

find_path(DIRECTX_INCLUDE_DIR d3dx9.h
    PATHS
        ${DXSDK_D3DX_ROOTS}
        "${HAC_DIRECTX_SDK_DIR}/Include"
        "C:/Program Files (x86)/Microsoft DirectX SDK (June 2010)/Include"
        "C:/Program Files/Microsoft DirectX SDK (June 2010)/Include"
    PATH_SUFFIXES build/native/include Include
)
find_library(D3DX9_LIBRARY d3dx9
    PATHS
        ${DXSDK_D3DX_ROOTS}
        "${HAC_DIRECTX_SDK_DIR}/Lib/x86"
        "C:/Program Files (x86)/Microsoft DirectX SDK (June 2010)/Lib/x86"
        "C:/Program Files/Microsoft DirectX SDK (June 2010)/Lib/x86"
    PATH_SUFFIXES build/native/release/lib/x86 Lib/x86
)
find_file(D3DX9_RUNTIME_DLL D3DX9_43.dll
    PATHS
        ${DXSDK_D3DX_ROOTS}
    PATH_SUFFIXES build/native/release/bin/x86
)

set(HAC_LUA_DIR "" CACHE PATH "Lua or LuaJIT root containing include and x86 lib folders")
if(HAC_LUA_DIR)
    find_path(LUA_INCLUDE_DIR lua.h
        PATHS
            "${HAC_LUA_DIR}/include"
            "${HAC_LUA_DIR}/src"
            "${HAC_LUA_DIR}"
    )
    find_library(LUA_LIBRARY NAMES lua lua51 lua5.1 luajit
        PATHS
            "${HAC_LUA_DIR}/lib"
            "${HAC_LUA_DIR}/src"
            "${HAC_LUA_DIR}"
    )
elseif(HAC_BUNDLED_LUA)
    FetchContent_Declare(lua
        URL "https://www.lua.org/ftp/lua-5.1.5.tar.gz"
        URL_HASH SHA256=2640FC56A795F29D28EF15E13C34A47E223960B0240E8CB0A82D9B0738695333
        DOWNLOAD_EXTRACT_TIMESTAMP TRUE
    )
    FetchContent_MakeAvailable(lua)
    set(LUA_INCLUDE_DIR "${lua_SOURCE_DIR}/src")
    set(LUA_LIBRARY lua51_static)
    add_library(lua51_static STATIC
        "${lua_SOURCE_DIR}/src/lapi.c"
        "${lua_SOURCE_DIR}/src/lcode.c"
        "${lua_SOURCE_DIR}/src/ldebug.c"
        "${lua_SOURCE_DIR}/src/ldo.c"
        "${lua_SOURCE_DIR}/src/ldump.c"
        "${lua_SOURCE_DIR}/src/lfunc.c"
        "${lua_SOURCE_DIR}/src/lgc.c"
        "${lua_SOURCE_DIR}/src/llex.c"
        "${lua_SOURCE_DIR}/src/lmem.c"
        "${lua_SOURCE_DIR}/src/lobject.c"
        "${lua_SOURCE_DIR}/src/lopcodes.c"
        "${lua_SOURCE_DIR}/src/lparser.c"
        "${lua_SOURCE_DIR}/src/lstate.c"
        "${lua_SOURCE_DIR}/src/lstring.c"
        "${lua_SOURCE_DIR}/src/ltable.c"
        "${lua_SOURCE_DIR}/src/ltm.c"
        "${lua_SOURCE_DIR}/src/lundump.c"
        "${lua_SOURCE_DIR}/src/lvm.c"
        "${lua_SOURCE_DIR}/src/lzio.c"
        "${lua_SOURCE_DIR}/src/lauxlib.c"
        "${lua_SOURCE_DIR}/src/lbaselib.c"
        "${lua_SOURCE_DIR}/src/ldblib.c"
        "${lua_SOURCE_DIR}/src/liolib.c"
        "${lua_SOURCE_DIR}/src/lmathlib.c"
        "${lua_SOURCE_DIR}/src/loslib.c"
        "${lua_SOURCE_DIR}/src/ltablib.c"
        "${lua_SOURCE_DIR}/src/lstrlib.c"
        "${lua_SOURCE_DIR}/src/loadlib.c"
        "${lua_SOURCE_DIR}/src/linit.c"
    )
    target_include_directories(lua51_static PUBLIC "${lua_SOURCE_DIR}/src")
    if(MSVC)
        target_compile_options(lua51_static PRIVATE /MP /FS)
        set_property(TARGET lua51_static PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")
    endif()
endif()

if(HAC_ENABLE_OPTIC_AUDIO)
    set(MINIAUDIO_VERSION "0.11.25")
    set(MINIAUDIO_INCLUDE_DIR "${HAC_DEPS_DIR}/miniaudio-${MINIAUDIO_VERSION}")
    set(MINIAUDIO_HEADER "${MINIAUDIO_INCLUDE_DIR}/miniaudio.h")

    if(NOT EXISTS "${MINIAUDIO_HEADER}")
        file(MAKE_DIRECTORY "${MINIAUDIO_INCLUDE_DIR}")
        file(DOWNLOAD
            "https://raw.githubusercontent.com/mackron/miniaudio/${MINIAUDIO_VERSION}/miniaudio.h"
            "${MINIAUDIO_HEADER}"
            EXPECTED_HASH SHA256=AC7AF4DE748B7E26B777F37E01CEE313A308A7296A3EB080E2906B320CC55C89
            TLS_VERIFY ON
            STATUS MINIAUDIO_DOWNLOAD_STATUS
        )
        list(GET MINIAUDIO_DOWNLOAD_STATUS 0 MINIAUDIO_DOWNLOAD_CODE)
        list(GET MINIAUDIO_DOWNLOAD_STATUS 1 MINIAUDIO_DOWNLOAD_MESSAGE)
        if(NOT MINIAUDIO_DOWNLOAD_CODE EQUAL 0)
            message(FATAL_ERROR "Failed to download miniaudio ${MINIAUDIO_VERSION}: ${MINIAUDIO_DOWNLOAD_MESSAGE}")
        endif()
    endif()
endif()

foreach(required_var
        DIRECTX_INCLUDE_DIR
        D3DX9_LIBRARY
        LUA_INCLUDE_DIR
        LUA_LIBRARY)
    if(NOT ${required_var})
        message(FATAL_ERROR "Missing ${required_var}. Set HAC_DXSDK_D3DX_NUGET_DIR, HAC_DIRECTX_SDK_DIR, or HAC_LUA_DIR as appropriate.")
    endif()
endforeach()

if(HAC_ENABLE_DISCORD)
    set(HAC_DISCORD_RPC_DIR "" CACHE PATH "discord-rpc root containing include and x86 lib folders")
    find_path(DISCORD_RPC_INCLUDE_DIR discord-rpc.h
        PATHS
            "${HAC_DISCORD_RPC_DIR}/include"
            "${HAC_DISCORD_RPC_DIR}/src"
            "${HAC_DISCORD_RPC_DIR}"
    )
    find_library(DISCORD_RPC_LIBRARY NAMES discord-rpc discord_rpc
        PATHS
            "${HAC_DISCORD_RPC_DIR}/lib"
            "${HAC_DISCORD_RPC_DIR}/lib/x86"
            "${HAC_DISCORD_RPC_DIR}/build/src/Release"
            "${HAC_DISCORD_RPC_DIR}/build/src/Debug"
            "${HAC_DISCORD_RPC_DIR}"
    )

    if(NOT DISCORD_RPC_INCLUDE_DIR OR NOT DISCORD_RPC_LIBRARY)
        message(FATAL_ERROR "Missing Discord RPC. Set HAC_DISCORD_RPC_DIR or disable HAC_ENABLE_DISCORD.")
    endif()
endif()

target_include_directories(hac PRIVATE
    ${DIRECTX_INCLUDE_DIR}
    ${LUA_INCLUDE_DIR}
)

if(HAC_ENABLE_OPTIC_AUDIO)
    target_include_directories(hac PRIVATE ${MINIAUDIO_INCLUDE_DIR})
endif()

if(HAC_ENABLE_DISCORD)
    target_include_directories(hac PRIVATE ${DISCORD_RPC_INCLUDE_DIR})
endif()

target_link_libraries(hac PRIVATE
    ${D3DX9_LIBRARY}
    ${LUA_LIBRARY}
    d3d9
    ws2_32
    psapi
    winmm
    advapi32
    shell32
    user32
    gdi32
)

if(HAC_ENABLE_DISCORD)
    target_link_libraries(hac PRIVATE ${DISCORD_RPC_LIBRARY})
endif()
