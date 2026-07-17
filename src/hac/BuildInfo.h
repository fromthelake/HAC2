#pragma once

#ifndef HAC_BUILD_VERSION
#define HAC_BUILD_VERSION "dev"
#endif

#ifndef HAC_BUILD_CONFIG
#define HAC_BUILD_CONFIG "unknown"
#endif

#ifndef HAC_GIT_SHA
#define HAC_GIT_SHA "unknown"
#endif

#ifdef HAC_ENABLE_OPTIC_AUDIO
#define HAC_OPTIC_AUDIO_BACKEND "miniaudio"
#else
#define HAC_OPTIC_AUDIO_BACKEND "disabled"
#endif

