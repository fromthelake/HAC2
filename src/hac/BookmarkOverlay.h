#pragma once

#include "console.h"
#include <string>
#include <vector>

namespace BookmarkOverlay {

struct Line {
	Line(const std::string& text, C_TEXT_COLOUR colour)
		: text(text), colour(colour) {}

	std::string text;
	C_TEXT_COLOUR colour;
};

void show(const std::vector<Line>& lines, unsigned int durationMs);
void draw();
void lost();
void reset();

};
