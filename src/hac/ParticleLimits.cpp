#include "ParticleLimits.h"
#include "EngineTypes.h"
#include "console.h"
#include "Patcher.h"
#include "PatchGroup.h"
#include <array>
#include <memory>

namespace EngineLimits { namespace Particles {

namespace et = EngineTypes;

std::unique_ptr<PatchGroup> patches = nullptr;
std::unique_ptr<et::RenderedParticle[]> particles = nullptr;

static_assert(sizeof(void*) == 4, "Particle patch addresses must be 32-bit for Halo CE.");

std::array<std::uint8_t, 4> addressBytes(const void* ptr, std::uintptr_t offset = 0) {
	const std::uintptr_t address = reinterpret_cast<std::uintptr_t>(ptr) + offset;
	return {{
		static_cast<std::uint8_t>(address & 0xff),
		static_cast<std::uint8_t>((address >> 8) & 0xff),
		static_cast<std::uint8_t>((address >> 16) & 0xff),
		static_cast<std::uint8_t>((address >> 24) & 0xff)
	}};
}

void set(std::uint16_t limit) {
	patches = std::unique_ptr<PatchGroup>(new PatchGroup());
	particles.reset(new et::RenderedParticle[limit]);
	const auto particleBase = addressBytes(particles.get());
	const auto particleBasePlusOne = addressBytes(particles.get(), sizeof(et::RenderedParticle) / 2);

	{
		short signature[] = {0x68, 0x00, 0x04, 0x00, 0x00, 0x68, -1, -1, -1, -1, 0xBB, 0x70};
		std::uint8_t* newLimit = reinterpret_cast<std::uint8_t*>(&limit);
		std::uint8_t replacement[] = {0x68, newLimit[0], newLimit[1], 0x00, 0x00};
		patches->add(new PatchHook(signature, sizeof(signature) / 2, 0, replacement, sizeof(replacement)));
	}

	{
		short signature[] = {0x8D, 0x8C, 0xCC, 0x00, 0x05, 0x00, 0x00};
		std::uint8_t replacement[] = {0x8D, 0x0C, 0xCD, particleBase[0], particleBase[1], particleBase[2], particleBase[3]};
		patches->add(new PatchHook(signature, sizeof(signature) / 2, 0, replacement, sizeof(replacement)));
	}

	{
		short signature[] = {0x8D, 0x84, 0xC4, 0x04, 0x05, 0x00};
		std::uint8_t replacement[] = {0x8D, 0x04, 0xC5, particleBase[0], particleBase[1], particleBase[2], particleBase[3]};
		patches->add(new PatchHook(signature, sizeof(signature) / 2, 0, replacement, sizeof(replacement)));
	}

	{
		short signature[] = {0x8D, 0x8C, 0x24, 0x04, 0x05, 0x00};
		std::uint8_t replacement[] = {0x8D, 0x0D, particleBase[0], particleBase[1], particleBase[2], particleBase[3], 0x90};
		patches->add(new PatchHook(signature, sizeof(signature) / 2, 0, replacement, sizeof(replacement)));
	}

	{
		short signature[] = {0x8D, 0x84, 0x24, 0x04, 0x05, 0x00};
		std::uint8_t replacement[] = {0x8D, 0x05, particleBasePlusOne[0], particleBasePlusOne[1], particleBasePlusOne[2], particleBasePlusOne[3], 0x90};
		patches->add(new PatchHook(signature, sizeof(signature) / 2, 0, replacement, sizeof(replacement)));
	}

	{
		short signature[] = {0x8D, 0x84, 0x24, 0x00, 0x05, 0x00};
		std::uint8_t replacement[] = {0x8D, 0x05, particleBase[0], particleBase[1], particleBase[2], particleBase[3], 0x90};
		patches->add(new PatchHook(signature, sizeof(signature) / 2, 0, replacement, sizeof(replacement)));
	}

	if(!patches->install()) {
		restore();
	}
}

void restore() {
	std::uint16_t* lim = (std::uint16_t*)0x402BF97C;
	//If HAC buffer > 1024, restoring without resetting limit will crash.
	//If HAC buffer < 1024, resetting to 1024 before restoring buffer will crash.
	//Having said that, this function shouldn't be called after the game has been loaded.
	if(*lim > 1024) {
		*lim = 1024;
	}

	patches.reset();
	particles.reset();

	*lim = 1024;
}

}};
