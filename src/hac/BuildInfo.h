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

#ifndef HAC_UNIFIED_BRANCH
#define HAC_UNIFIED_BRANCH "none"
#endif

#ifndef HAC_UNIFIED_HAC2_BASELINE_SHA
#define HAC_UNIFIED_HAC2_BASELINE_SHA "unknown"
#endif

#ifndef HAC_UNIFIED_CHIMERA_SHA
#define HAC_UNIFIED_CHIMERA_SHA "unknown"
#endif

#ifndef HAC_UNIFIED_OPENSAUCE_SHA
#define HAC_UNIFIED_OPENSAUCE_SHA "unknown"
#endif

#ifdef HAC_UNIFIED_RESEARCH
#define HAC_UNIFIED_RESEARCH_STATUS "enabled"
#else
#define HAC_UNIFIED_RESEARCH_STATUS "disabled"
#endif

#ifdef HAC_ENABLE_CHIMERA_PORTS
#define HAC_CHIMERA_PORTS_STATUS "enabled"
#else
#define HAC_CHIMERA_PORTS_STATUS "disabled"
#endif

#ifdef HAC_ENABLE_OPENSAUCE_PORTS
#define HAC_OPENSAUCE_PORTS_STATUS "enabled"
#else
#define HAC_OPENSAUCE_PORTS_STATUS "disabled"
#endif

#ifdef HAC_ENABLE_OPTIC_AUDIO
#define HAC_OPTIC_AUDIO_BACKEND "miniaudio"
#else
#define HAC_OPTIC_AUDIO_BACKEND "disabled"
#endif
