#pragma once

#include "OpticPack.h"
#include <concurrent_queue.h>
#include <memory>
#include <vector>

#ifdef HAC_ENABLE_OPTIC_AUDIO
#include "miniaudio.h"
#endif

namespace Optic {

class OpticPlayback {
#ifdef HAC_ENABLE_OPTIC_AUDIO
	struct ActiveSound {
		OpticAudio audio;
		ma_decoder decoder;
		ma_sound sound;
		bool decoderInitialized;
		bool initialized;

		explicit ActiveSound(const OpticAudio& audio);
		~ActiveSound();

		ActiveSound& operator=(const ActiveSound&) = delete;
		ActiveSound(const ActiveSound&) = delete;
	};

	ma_engine engine;
	bool engineReady;
	std::vector<std::unique_ptr<ActiveSound>> activeSounds;

	void pruneCompleted();
	float gameVolume() const;
#endif

	bool playing;

	OpticPlayback& operator=(const OpticPlayback&);
	OpticPlayback(const OpticPlayback&);

public:
	bool idle();
	OpticPlayback();
	~OpticPlayback();
	bool play(OpticAudio audio);
};


};
