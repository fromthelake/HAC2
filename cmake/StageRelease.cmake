if(NOT DEFINED HAC_STAGE_DIR)
	message(FATAL_ERROR "HAC_STAGE_DIR is required")
endif()

if(NOT DEFINED HAC_PACKAGE_ZIP)
	message(FATAL_ERROR "HAC_PACKAGE_ZIP is required")
endif()

if(NOT EXISTS "${HAC_STAGE_DIR}")
	message(FATAL_ERROR "Stage directory does not exist: ${HAC_STAGE_DIR}")
endif()

if(NOT DEFINED HAC_PROJECT_VERSION)
	set(HAC_PROJECT_VERSION "unknown")
endif()

if(NOT DEFINED HAC_BUILD_CONFIG)
	set(HAC_BUILD_CONFIG "unknown")
endif()

if(NOT DEFINED HAC_SOURCE_DIR)
	set(HAC_SOURCE_DIR "")
endif()

set(required_files
	"hac.dll"
	"controls/loader.dll"
	"README.md"
	"BUILDING.md"
	"RELEASE_NOTES.md"
	"CHANGELOG.md"
	"THIRD_PARTY.md"
	"LICENSE"
)

foreach(relative_path IN LISTS required_files)
	if(NOT EXISTS "${HAC_STAGE_DIR}/${relative_path}")
		message(FATAL_ERROR "Missing staged release file: ${relative_path}")
	endif()
endforeach()

file(GLOB_RECURSE staged_files RELATIVE "${HAC_STAGE_DIR}" "${HAC_STAGE_DIR}/*")
list(SORT staged_files)

set(git_sha "unknown")
set(git_branch "unknown")
find_program(GIT_EXECUTABLE git)
if(GIT_EXECUTABLE AND HAC_SOURCE_DIR AND EXISTS "${HAC_SOURCE_DIR}/.git")
	execute_process(
		COMMAND "${GIT_EXECUTABLE}" rev-parse --short=12 HEAD
		WORKING_DIRECTORY "${HAC_SOURCE_DIR}"
		OUTPUT_VARIABLE git_sha
		ERROR_QUIET
		OUTPUT_STRIP_TRAILING_WHITESPACE
	)
	execute_process(
		COMMAND "${GIT_EXECUTABLE}" branch --show-current
		WORKING_DIRECTORY "${HAC_SOURCE_DIR}"
		OUTPUT_VARIABLE git_branch
		ERROR_QUIET
		OUTPUT_STRIP_TRAILING_WHITESPACE
	)
endif()

string(TIMESTAMP release_timestamp "%Y-%m-%dT%H:%M:%SZ" UTC)
set(manifest_files "")
set(manifest_first TRUE)
foreach(relative_path IN LISTS staged_files)
	if(relative_path STREQUAL "checksums.txt" OR relative_path STREQUAL "release-manifest.json")
		continue()
	endif()

	if(IS_DIRECTORY "${HAC_STAGE_DIR}/${relative_path}")
		continue()
	endif()

	file(SHA256 "${HAC_STAGE_DIR}/${relative_path}" file_hash)
	file(SIZE "${HAC_STAGE_DIR}/${relative_path}" file_size)
	string(REPLACE "\\" "/" json_path "${relative_path}")
	string(REPLACE "\"" "\\\"" json_path "${json_path}")

	if(manifest_first)
		set(manifest_first FALSE)
	else()
		string(APPEND manifest_files ",\n")
	endif()
	string(APPEND manifest_files "    { \"path\": \"${json_path}\", \"sha256\": \"${file_hash}\", \"bytes\": ${file_size} }")
endforeach()

set(release_manifest "{\n")
string(APPEND release_manifest "  \"name\": \"HAC2 2026 Win32 CMake Baseline\",\n")
string(APPEND release_manifest "  \"version\": \"${HAC_PROJECT_VERSION}\",\n")
string(APPEND release_manifest "  \"configuration\": \"${HAC_BUILD_CONFIG}\",\n")
string(APPEND release_manifest "  \"git_sha\": \"${git_sha}\",\n")
string(APPEND release_manifest "  \"git_branch\": \"${git_branch}\",\n")
string(APPEND release_manifest "  \"generated_utc\": \"${release_timestamp}\",\n")
string(APPEND release_manifest "  \"target_game\": \"Halo Custom Edition Patch 1.0.10\",\n")
string(APPEND release_manifest "  \"target_arch\": \"Win32/x86\",\n")
string(APPEND release_manifest "  \"install_layout\": {\n")
string(APPEND release_manifest "    \"hac.dll\": \"Halo Custom Edition/hac.dll\",\n")
string(APPEND release_manifest "    \"controls/loader.dll\": \"Halo Custom Edition/controls/loader.dll\",\n")
string(APPEND release_manifest "    \"D3DX9_43.dll\": \"Halo Custom Edition/D3DX9_43.dll\"\n")
string(APPEND release_manifest "  },\n")
string(APPEND release_manifest "  \"files\": [\n${manifest_files}\n  ]\n")
string(APPEND release_manifest "}\n")
file(WRITE "${HAC_STAGE_DIR}/release-manifest.json" "${release_manifest}")

file(GLOB_RECURSE staged_files RELATIVE "${HAC_STAGE_DIR}" "${HAC_STAGE_DIR}/*")
list(SORT staged_files)

set(checksums "")
foreach(relative_path IN LISTS staged_files)
	if(relative_path STREQUAL "checksums.txt")
		continue()
	endif()

	if(IS_DIRECTORY "${HAC_STAGE_DIR}/${relative_path}")
		continue()
	endif()

	file(SHA256 "${HAC_STAGE_DIR}/${relative_path}" file_hash)
	string(APPEND checksums "${file_hash}  ${relative_path}\n")
endforeach()

file(WRITE "${HAC_STAGE_DIR}/checksums.txt" "${checksums}")

get_filename_component(stage_parent "${HAC_STAGE_DIR}" DIRECTORY)
get_filename_component(stage_name "${HAC_STAGE_DIR}" NAME)

execute_process(
	COMMAND "${CMAKE_COMMAND}" -E tar cf "${HAC_PACKAGE_ZIP}" --format=zip "${stage_name}"
	WORKING_DIRECTORY "${stage_parent}"
	RESULT_VARIABLE zip_result
)

if(NOT zip_result EQUAL 0)
	message(FATAL_ERROR "Failed to create release ZIP: ${HAC_PACKAGE_ZIP}")
endif()

file(SHA256 "${HAC_PACKAGE_ZIP}" package_hash)
file(WRITE "${HAC_PACKAGE_ZIP}.sha256" "${package_hash}  ${stage_name}.zip\n")

set(release_body "# HAC2 ${HAC_PROJECT_VERSION} ${HAC_BUILD_CONFIG}\n\n")
string(APPEND release_body "Halo CE 2026 Win32/CMake baseline for Halo Custom Edition Patch 1.0.10.\n\n")
string(APPEND release_body "## Install\n\n")
string(APPEND release_body "Download `${stage_name}.zip`, extract it, close Halo Custom Edition, then run `scripts/Install-HAC2.ps1` from the extracted folder. The installer requests administrator rights when needed.\n\n")
string(APPEND release_body "Manual install layout:\n\n")
string(APPEND release_body "```text\n")
string(APPEND release_body "hac.dll             -> Halo Custom Edition/hac.dll\n")
string(APPEND release_body "controls/loader.dll -> Halo Custom Edition/controls/loader.dll\n")
string(APPEND release_body "D3DX9_43.dll        -> Halo Custom Edition/D3DX9_43.dll\n")
string(APPEND release_body "```\n\n")
string(APPEND release_body "## Verify\n\n")
string(APPEND release_body "Start Halo CE with `-console`, open the console, then run `hac_verify`, `suite_status`, and `seanaero`.\n\n")
string(APPEND release_body "## Assets\n\n")
string(APPEND release_body "- `${stage_name}.zip`\n")
string(APPEND release_body "- `${stage_name}.zip.sha256`\n")
string(APPEND release_body "- ZIP SHA-256: `${package_hash}`\n\n")
string(APPEND release_body "See `RELEASE_NOTES.md`, `CHANGELOG.md`, `release-manifest.json`, and `checksums.txt` inside the ZIP for details.\n")
file(WRITE "${HAC_PACKAGE_ZIP}.release.md" "${release_body}")

message(STATUS "Release staged at ${HAC_STAGE_DIR}")
message(STATUS "Release ZIP created at ${HAC_PACKAGE_ZIP}")
