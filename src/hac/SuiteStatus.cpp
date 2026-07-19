#include "SuiteStatus.h"

#include "BuildInfo.h"
#include "console.h"
#include "logger.h"

#include <Windows.h>
#include <array>
#include <cstddef>
#include <cstdio>
#include <string>

namespace {

struct FeatureOwner {
	const char* feature;
	const char* owner;
	const char* state;
};

constexpr std::array<FeatureOwner, 10> kFeatureOwners = {{
	{ "loader", "HAC2", "active" },
	{ "package/install", "HAC2", "active" },
	{ "Optic medals/audio", "HAC2", "active" },
	{ "map downloader", "HAC2", "active; Chimera merge candidate" },
	{ "server browser", "Chimera candidate", "deferred" },
	{ "high-FPS/interpolation", "Chimera candidate", "deferred" },
	{ "D3D/render service", "HAC2 initially", "active; compose candidate" },
	{ "custom chat", "undecided", "merge candidate" },
	{ "FOV/widescreen/HUD", "undecided", "merge candidate" },
	{ ".yelo/modding", "OpenSauce candidate", "deferred" },
}};

std::string gameRoot() {
	char modulePath[MAX_PATH] = {};
	const DWORD length = GetModuleFileNameA(nullptr, modulePath, MAX_PATH);
	if(length == 0 || length == MAX_PATH) {
		return ".\\";
	}

	std::string path(modulePath);
	const std::string::size_type slash = path.find_last_of("\\/");
	if(slash == std::string::npos) {
		return ".\\";
	}

	return path.substr(0, slash + 1);
}

bool pathExists(const std::string& path) {
	return GetFileAttributesA(path.c_str()) != INVALID_FILE_ATTRIBUTES;
}

bool wildcardExists(const std::string& pattern) {
	WIN32_FIND_DATAA data = {};
	HANDLE find = FindFirstFileA(pattern.c_str(), &data);
	if(find == INVALID_HANDLE_VALUE) {
		return false;
	}

	FindClose(find);
	return true;
}

void printLine(const char* text, C_TEXT_COLOUR colour = C_TEXT_GREEN) {
	hkDrawText(text, colour);
	HacLog::info(std::string("suite_status: ") + text);
}

void printFormatted(C_TEXT_COLOUR colour, const char* format, const char* value) {
	char buffer[192] = {};
	sprintf_s(buffer, format, value);
	printLine(buffer, colour);
}

void printFeatureOwners() {
	char buffer[192] = {};
	sprintf_s(buffer, "Suite feature registry: %zu tracked surfaces", kFeatureOwners.size());
	printLine(buffer, C_TEXT_GREEN);

	for(const FeatureOwner& feature : kFeatureOwners) {
		sprintf_s(buffer, "%s -> %s (%s)", feature.feature, feature.owner, feature.state);
		const bool active = std::string(feature.state).find("active") != std::string::npos;
		printLine(buffer, active ? C_TEXT_GREEN : C_TEXT_YELLOW);
	}
}

}

namespace Suite {

void printStatus() {
	const std::string root = gameRoot();

	printLine("Halo CE 2026 Suite: GPLv3 research shell", C_TEXT_GREEN);
	printFormatted(C_TEXT_GREEN, "Suite branch: %s", HAC_UNIFIED_BRANCH);
	printFormatted(C_TEXT_GREEN, "Suite research: %s", HAC_UNIFIED_RESEARCH_STATUS);
	printFormatted(C_TEXT_GREEN, "HAC2 baseline pin: %s", HAC_UNIFIED_HAC2_BASELINE_SHA);
	printFormatted(C_TEXT_GREEN, "Chimera pin: %s", HAC_UNIFIED_CHIMERA_SHA);
	printFormatted(C_TEXT_GREEN, "OpenSauce pin: %s", HAC_UNIFIED_OPENSAUCE_SHA);
	printFormatted(C_TEXT_YELLOW, "Chimera runtime ports: %s", HAC_CHIMERA_PORTS_STATUS);
	printFormatted(C_TEXT_YELLOW, "OpenSauce runtime ports: %s", HAC_OPENSAUCE_PORTS_STATUS);

	const bool chimeraDetected =
		pathExists(root + "chimera.ini") ||
		pathExists(root + "fonts") ||
		pathExists(root + "mods");
	const bool chimeraStringsDetected = pathExists(root + "strings.dll");
	const bool openSauceDetected =
		pathExists(root + "OpenSauce") ||
		pathExists(root + "YeloSettings.xml") ||
		wildcardExists(root + "OS_*.dll") ||
		wildcardExists(root + "*.yelo");

	if(chimeraDetected || chimeraStringsDetected) {
		printLine("Detected Chimera install traces. Suite will not auto-load or modify them.", C_TEXT_YELLOW);
	}

	if(openSauceDetected) {
		printLine("Detected OpenSauce/Yelo traces. Suite will not auto-load or modify them.", C_TEXT_YELLOW);
	}

	if(!chimeraDetected && !chimeraStringsDetected && !openSauceDetected) {
		printLine("No Chimera/OpenSauce install traces detected in the Halo CE root.", C_TEXT_GREEN);
	}

	printFeatureOwners();
	printLine("Runtime owner: HAC2 loader/package baseline. External hooks are disabled.", C_TEXT_GREEN);
}

}
