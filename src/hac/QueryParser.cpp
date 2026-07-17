#include "QueryParser.h"
#include "HacString.h"
#include <algorithm>

QueryParser::QueryParser(const char* response) {
	this->response = response;
}

/*
 * Basic parser to extract the currently running map from a server
 * query response.
*/
std::string QueryParser::parseQueryString(char* response, const std::string& key, bool lowercase) {
	char *token, *nextToken;
	char *delimiter = "\\";
	token = strtok_s(response, delimiter, &nextToken);

	while(token != NULL) {
		if(strcmp(token, key.c_str()) == 0) {
			token = strtok_s(NULL, delimiter, &nextToken);
			if(token == NULL) {
				return "";
			}
			std::string value(token);
			if(lowercase) {
				transform(value.begin(), value.end(), value.begin(), ::tolower);
			}
			return value;
		}
		token = strtok_s(NULL, delimiter, &nextToken);
	}

	return "";
}

/*
 * strtok modifies the original string so a copy is
 * passed rather than the original.
 */
std::string QueryParser::getValue(const std::string& key) {
	char* responseCopy = _strdup(this->response);
	std::string value = parseQueryString(responseCopy, key, true);
	free(responseCopy);
	return value;
}

std::string QueryParser::getRawValue(const std::string& key) {
	char* responseCopy = _strdup(this->response);
	std::string value = parseQueryString(responseCopy, key, false);
	free(responseCopy);
	return value;
}

std::string QueryParser::getDisplayValue(const std::string& key) {
	return HacString::sanitizeDisplayText(getRawValue(key));
}
