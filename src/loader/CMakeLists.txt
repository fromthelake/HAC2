set(LOADER_SOURCES
    loader.cpp
    loader.rc
)

add_library(loader MODULE ${LOADER_SOURCES})
set_target_properties(loader PROPERTIES PREFIX "")

target_include_directories(loader PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(loader PRIVATE
    NOMINMAX
    _WINDLL
    _HAS_STD_BYTE=0
)

if(MSVC)
    target_compile_options(loader PRIVATE /MP /FS /wd4996 /wd4244 /wd4267 /wd4302 /wd4311 /wd4312)
    set_property(TARGET loader PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")
endif()

target_link_libraries(loader PRIVATE
    user32
)
