#include "logger.h"
#include <Windows.h>
#include <cstdlib>
#include <fstream>
#include <mutex>
#include <string>

namespace {
	std::mutex logMutex;

	const char* levelName(HacLog::Level level) {
		switch(level) {
			case HacLog::Level::Info:
				return "INFO";
			case HacLog::Level::Warning:
				return "WARN";
			case HacLog::Level::Error:
				return "ERROR";
		}

		return "UNKNOWN";
	}

	bool fileLoggingEnabled() {
		char value[16] = {};
		DWORD length = GetEnvironmentVariableA("HAC_ENABLE_FILE_LOGGING", value, sizeof(value));
		return length > 0 && (_stricmp(value, "1") == 0 || _stricmp(value, "true") == 0);
	}

	std::string logPath() {
		char configured[MAX_PATH] = {};
		DWORD configuredLength = GetEnvironmentVariableA("HAC_LOG_FILE", configured, sizeof(configured));
		if(configuredLength > 0 && configuredLength < sizeof(configured)) {
			return configured;
		}

		char tempPath[MAX_PATH] = {};
		DWORD tempLength = GetTempPathA(sizeof(tempPath), tempPath);
		if(tempLength == 0 || tempLength >= sizeof(tempPath)) {
			return "hac2.log";
		}

		return std::string(tempPath) + "hac2.log";
	}
}

namespace HacLog {

void write(Level level, const std::string& message) {
	std::lock_guard<std::mutex> lock(logMutex);
	std::string line = std::string("[HAC2] [") + levelName(level) + "] " + message;
	OutputDebugStringA((line + "\n").c_str());

	if(!fileLoggingEnabled()) {
		return;
	}

	std::ofstream log(logPath(), std::ios::app);
	if(log) {
		log << line << "\n";
	}
}

void info(const std::string& message) {
	write(Level::Info, message);
}

void warning(const std::string& message) {
	write(Level::Warning, message);
}

void error(const std::string& message) {
	write(Level::Error, message);
}

}
