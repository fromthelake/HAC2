#pragma once

#include <string>

class QueryParser {
	const char* response;
	std::string parseQueryString(char* response, const std::string& key, bool lowercase);

public:
	QueryParser(const char* response);
	std::string getValue(const std::string& key);
	std::string getRawValue(const std::string& key);
	std::string getDisplayValue(const std::string& key);
};
