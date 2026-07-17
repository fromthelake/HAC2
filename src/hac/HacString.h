#pragma once

#include <algorithm>
#include <cctype>
#include <cwctype>
#include <sstream>
#include <stdexcept>
#include <string>

namespace HacString {

inline void trim(std::string& value) {
    auto is_space = [](unsigned char ch) {
        return std::isspace(ch) != 0;
    };

    value.erase(value.begin(), std::find_if_not(value.begin(), value.end(), is_space));
    value.erase(std::find_if_not(value.rbegin(), value.rend(), is_space).base(), value.end());
}

inline bool isUtf8FormatPrefix(const std::string& value, std::size_t index) {
    const unsigned char* data = reinterpret_cast<const unsigned char*>(value.data());
    const std::size_t remaining = value.size() - index;

    if(remaining >= 3 && data[index] == 0xEF && data[index + 1] == 0xBB && data[index + 2] == 0xBF) {
        return true;
    }

    return remaining >= 3 && data[index] == 0xE2 && data[index + 1] == 0x80 &&
        data[index + 2] >= 0x8B && data[index + 2] <= 0x8F;
}

inline bool isDisplayJunk(unsigned char ch) {
    return ch <= 0x20 || ch == 0x7F || ch == 0xA0;
}

inline bool isDisplayJunk(wchar_t ch) {
    return std::iswspace(ch) != 0 || ch < 0x20 || ch == 0x7F || ch == 0x00A0 ||
        (ch >= 0x200B && ch <= 0x200F) || ch == 0xFEFF;
}

inline std::string sanitizeDisplayText(const std::string& value) {
    std::string sanitized;
    sanitized.reserve(value.size());

    for(std::size_t i = 0; i < value.size();) {
        if(isUtf8FormatPrefix(value, i)) {
            i += 3;
            continue;
        }

        unsigned char ch = static_cast<unsigned char>(value[i++]);
        sanitized.push_back(isDisplayJunk(ch) ? ' ' : static_cast<char>(ch));
    }

    sanitized.erase(sanitized.begin(), std::find_if_not(sanitized.begin(), sanitized.end(),
        [](unsigned char ch) { return isDisplayJunk(ch); }));
    sanitized.erase(std::find_if_not(sanitized.rbegin(), sanitized.rend(),
        [](unsigned char ch) { return isDisplayJunk(ch); }).base(), sanitized.end());

    return sanitized;
}

inline std::wstring sanitizeDisplayText(const std::wstring& value) {
    std::wstring sanitized;
    sanitized.reserve(value.size());

    for(wchar_t ch : value) {
        sanitized.push_back(isDisplayJunk(ch) ? L' ' : ch);
    }

    sanitized.erase(sanitized.begin(), std::find_if_not(sanitized.begin(), sanitized.end(),
        [](wchar_t ch) { return isDisplayJunk(ch); }));
    sanitized.erase(std::find_if_not(sanitized.rbegin(), sanitized.rend(),
        [](wchar_t ch) { return isDisplayJunk(ch); }).base(), sanitized.end());

    return sanitized;
}

template<typename T>
T lexicalCast(const std::string& value) {
    std::stringstream stream(value);
    T result;
    stream >> result;

    if(stream.fail()) {
        throw std::invalid_argument("Invalid value");
    }

    stream >> std::ws;
    if(!stream.eof()) {
        throw std::invalid_argument("Trailing characters");
    }

    return result;
}

}
