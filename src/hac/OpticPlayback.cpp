#include "OpticPlayback.h"
#include "EnginePointers.h"
#include <algorithm>
#include <string>

namespace Optic {

#ifdef HAC_ENABLE_OPTIC_AUDIO
OpticPlayback::ActiveSound::ActiveSound(const OpticAudio& audio)
	: audio(audio), decoderInitialized(false), initialized(false) {
}

OpticPlayback::ActiveSound::~ActiveSound() {
	if(initialized) {
		ma_sound_uninit(&sound);
	}
	if(decoderInitialized) {
		ma_decoder_uninit(&decoder);
	}
}
#endif

OpticPlayback::OpticPlayback() {
#ifdef HAC_ENABLE_OPTIC_AUDIO
	engineReady = ma_engine_init(NULL, &engine) == MA_SUCCESS;
#endif
	playing = false;
}

OpticPlayback::~OpticPlayback() {
#ifdef HAC_ENABLE_OPTIC_AUDIO
	activeSounds.clear();
	if(engineReady) {
		ma_engine_uninit(&engine);
	}
#endif
}

bool OpticPlayback::play(OpticAudio audio) {
#ifdef HAC_ENABLE_OPTIC_AUDIO
	if(!engineReady) {
		return false;
	}

	pruneCompleted();

	auto active = std::make_unique<ActiveSound>(audio);
	const ma_decoder_config decoderConfig = ma_decoder_config_init_default();
	const ma_result decoderResult = ma_decoder_init_memory(
		active->audio.second.get(),
		static_cast<std::size_t>(active->audio.first),
		&decoderConfig,
		&active->decoder);

	if(decoderResult != MA_SUCCESS) {
		return false;
	}

	active->decoderInitialized = true;

	const ma_result initResult = ma_sound_init_from_data_source(
		&engine,
		&active->decoder,
		0,
		NULL,
		&active->sound);

	if(initResult != MA_SUCCESS) {
		return false;
	}

	active->initialized = true;
	ma_sound_set_volume(&active->sound, gameVolume());

	if(ma_sound_start(&active->sound) != MA_SUCCESS) {
		return false;
	}

	activeSounds.emplace_back(std::move(active));
	playing = true;
	return true;
#else
	(void)audio;
	return false;
#endif
}

bool OpticPlayback::idle() {
#ifdef HAC_ENABLE_OPTIC_AUDIO
	pruneCompleted();
	return activeSounds.empty();
#else
	return true;
#endif
}

#ifdef HAC_ENABLE_OPTIC_AUDIO
void OpticPlayback::pruneCompleted() {
	activeSounds.erase(
		std::remove_if(activeSounds.begin(), activeSounds.end(), [](const std::unique_ptr<ActiveSound>& active) {
			return !ma_sound_is_playing(&active->sound);
		}),
		activeSounds.end());
	playing = !activeSounds.empty();
}

float OpticPlayback::gameVolume() const {
	if(masterVolume == NULL) {
		return 1.0f;
	}

	return std::max(0.0f, std::min(1.0f, *masterVolume / 10.0f));
}
#endif

};
