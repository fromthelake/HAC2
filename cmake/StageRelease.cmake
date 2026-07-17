if(NOT DEFINED HAC_STAGE_DIR)
	message(FATAL_ERROR "HAC_STAGE_DIR is required")
endif()

if(NOT DEFINED HAC_PACKAGE_ZIP)
	message(FATAL_ERROR "HAC_PACKAGE_ZIP is required")
endif()

if(NOT EXISTS "${HAC_STAGE_DIR}")
	message(FATAL_ERROR "Stage directory does not exist: ${HAC_STAGE_DIR}")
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

message(STATUS "Release staged at ${HAC_STAGE_DIR}")
message(STATUS "Release ZIP created at ${HAC_PACKAGE_ZIP}")
