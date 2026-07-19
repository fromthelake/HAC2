#pragma once

#include <cstddef>

namespace Suite {

struct FeatureOwner {
	const char* feature;
	const char* owner;
	const char* state;
};

const FeatureOwner* featureOwners();
std::size_t featureOwnerCount();
const char* runtimeOwnerSummary();

}
