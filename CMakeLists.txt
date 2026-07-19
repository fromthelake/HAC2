cmake_minimum_required(VERSION 3.25)
project(HAC2 VERSION 2.0.0 LANGUAGES C CXX RC)

set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR}/bin/$<CONFIG>)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR}/bin/$<CONFIG>)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR}/bin/$<CONFIG>/lib)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(HAC_GAME_DIR "C:/Program Files (x86)/Microsoft Games/Halo Custom Edition" CACHE PATH "Halo Custom Edition install directory")

if(CMAKE_SIZEOF_VOID_P AND NOT CMAKE_SIZEOF_VOID_P EQUAL 4)
	message(FATAL_ERROR "HAC2 must be built as 32-bit. Use a Win32 generator/platform, e.g. cmake -S . -B build -A Win32")
endif()

if(${CMAKE_CXX_COMPILER_ID} STREQUAL MSVC)
	if(CMAKE_CXX_COMPILER_VERSION VERSION_LESS 19.30)
		message(FATAL_ERROR "HAC2 is maintained for Visual Studio 2022 Build Tools or newer.")
	endif()
endif()

if (WIN32)
    macro(get_WIN32_WINNT version)
        if (CMAKE_SYSTEM_VERSION)
            set(ver ${CMAKE_SYSTEM_VERSION})
            string(REGEX MATCH "^([0-9]+).([0-9])" ver ${ver})
            string(REGEX MATCH "^([0-9]+)" verMajor ${ver})
            # Check for Windows 10, b/c we'll need to convert to hex 'A'.
            if ("${verMajor}" MATCHES "10")
                set(verMajor "A")
                string(REGEX REPLACE "^([0-9]+)" ${verMajor} ver ${ver})
            endif ("${verMajor}" MATCHES "10")
            # Remove all remaining '.' characters.
            string(REPLACE "." "" ver ${ver})
            # Prepend each digit with a zero.
            string(REGEX REPLACE "([0-9A-Z])" "0\\1" ver ${ver})
            set(${version} "0x${ver}")
        endif(CMAKE_SYSTEM_VERSION)
    endmacro(get_WIN32_WINNT)

    get_WIN32_WINNT(ver)
    add_definitions(-D_WIN32_WINNT=${ver})
endif(WIN32)

add_subdirectory(src)

set(HAC_DEPLOY_COMMANDS
	COMMAND ${CMAKE_COMMAND} -E make_directory "${HAC_GAME_DIR}/controls"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "$<TARGET_FILE:hac>" "${HAC_GAME_DIR}/hac.dll"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "$<TARGET_FILE:loader>" "${HAC_GAME_DIR}/controls/loader.dll"
)

if(D3DX9_RUNTIME_DLL)
	list(APPEND HAC_DEPLOY_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${D3DX9_RUNTIME_DLL}" "${HAC_GAME_DIR}/D3DX9_43.dll"
	)
endif()

add_custom_target(deploy
	${HAC_DEPLOY_COMMANDS}
	DEPENDS hac loader
	COMMENT "Deploying HAC2 to ${HAC_GAME_DIR}"
)

set(HAC_STAGE_DIR "${PROJECT_BINARY_DIR}/package/HAC2-${PROJECT_VERSION}-$<CONFIG>")
set(HAC_PACKAGE_ZIP "${PROJECT_BINARY_DIR}/package/HAC2-${PROJECT_VERSION}-$<CONFIG>.zip")
set(HAC_STAGE_COMMANDS
	COMMAND ${CMAKE_COMMAND} -E rm -rf "${HAC_STAGE_DIR}"
	COMMAND ${CMAKE_COMMAND} -E rm -f "${HAC_PACKAGE_ZIP}"
	COMMAND ${CMAKE_COMMAND} -E make_directory "${HAC_STAGE_DIR}/controls"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "$<TARGET_FILE:hac>" "${HAC_STAGE_DIR}/hac.dll"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "$<TARGET_FILE:loader>" "${HAC_STAGE_DIR}/controls/loader.dll"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/README.md" "${HAC_STAGE_DIR}/README.md"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/BUILDING.md" "${HAC_STAGE_DIR}/BUILDING.md"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/RELEASE_NOTES.md" "${HAC_STAGE_DIR}/RELEASE_NOTES.md"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/CHANGELOG.md" "${HAC_STAGE_DIR}/CHANGELOG.md"
	COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/LICENSE" "${HAC_STAGE_DIR}/LICENSE"
)

if(EXISTS "${CMAKE_SOURCE_DIR}/THIRD_PARTY.md")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/THIRD_PARTY.md" "${HAC_STAGE_DIR}/THIRD_PARTY.md"
	)
endif()

if(D3DX9_RUNTIME_DLL)
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${D3DX9_RUNTIME_DLL}" "${HAC_STAGE_DIR}/D3DX9_43.dll"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/NOTICE.md")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/NOTICE.md" "${HAC_STAGE_DIR}/NOTICE.md"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/LICENSE-GPLv3.txt")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/LICENSE-GPLv3.txt" "${HAC_STAGE_DIR}/LICENSE-GPLv3.txt"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/THIRD_PARTY.yml")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/THIRD_PARTY.yml" "${HAC_STAGE_DIR}/THIRD_PARTY.yml"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/UNIFIED_SOURCES.yml")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/UNIFIED_SOURCES.yml" "${HAC_STAGE_DIR}/UNIFIED_SOURCES.yml"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/UNIFIED_CLIENT_PLAN.md")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/UNIFIED_CLIENT_PLAN.md" "${HAC_STAGE_DIR}/UNIFIED_CLIENT_PLAN.md"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/docs/unified")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E make_directory "${HAC_STAGE_DIR}/docs"
		COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/docs/unified" "${HAC_STAGE_DIR}/docs/unified"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/LICENSES")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/LICENSES" "${HAC_STAGE_DIR}/LICENSES"
	)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/scripts")
	list(APPEND HAC_STAGE_COMMANDS
		COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/scripts" "${HAC_STAGE_DIR}/scripts"
	)
endif()

list(APPEND HAC_STAGE_COMMANDS
	COMMAND ${CMAKE_COMMAND}
		-DHAC_STAGE_DIR="${HAC_STAGE_DIR}"
		-DHAC_PACKAGE_ZIP="${HAC_PACKAGE_ZIP}"
		-DHAC_SOURCE_DIR="${CMAKE_SOURCE_DIR}"
		-DHAC_PROJECT_VERSION="${PROJECT_VERSION}"
		-DHAC_BUILD_CONFIG="$<CONFIG>"
		-P "${CMAKE_SOURCE_DIR}/cmake/StageRelease.cmake"
)

add_custom_target(stage-release
	${HAC_STAGE_COMMANDS}
	DEPENDS hac loader
	COMMENT "Staging HAC2 release files in ${HAC_STAGE_DIR}"
)

if(WIN32 AND EXISTS "${CMAKE_SOURCE_DIR}/scripts/unified/Export-UnifiedInventory.ps1")
	add_custom_target(suite-inventory
		COMMAND powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CMAKE_SOURCE_DIR}/scripts/unified/Export-UnifiedInventory.ps1"
		WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
		COMMENT "Generating unified suite source inventory"
	)
endif()
