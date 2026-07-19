#include "SuiteRegistry.h"

#include <array>

namespace {

constexpr std::array<Suite::FeatureOwner, 10> kFeatureOwners = {{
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

}

namespace Suite {

const FeatureOwner* featureOwners() {
	return kFeatureOwners.data();
}

std::size_t featureOwnerCount() {
	return kFeatureOwners.size();
}

const char* runtimeOwnerSummary() {
	return "Runtime owner: HAC2 loader/package baseline. External hooks are disabled.";
}

}
