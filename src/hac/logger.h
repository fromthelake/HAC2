#pragma once

#include <string>

namespace HacLog {
	enum class Level {
		Info,
		Warning,
		Error
	};

	void write(Level level, const std::string& message);
	void info(const std::string& message);
	void warning(const std::string& message);
	void error(const std::string& message);
}
