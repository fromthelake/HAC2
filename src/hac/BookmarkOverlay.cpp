#include "BookmarkOverlay.h"
#include "Direct3D.h"
#include "EnginePointers.h"
#include "EngineTypes.h"
#include <Windows.h>
#include <algorithm>
#include <d3dx9.h>
#include <mutex>

namespace BookmarkOverlay {

namespace {

std::mutex overlayMutex;
std::vector<Line> activeLines;
DWORD visibleUntil = 0;
LPD3DXFONT font = NULL;
UINT currentFontHeight = 0;

D3DCOLOR toD3DColour(C_TEXT_COLOUR colour) {
	switch(colour) {
		case C_TEXT_RED:
			return D3DCOLOR_ARGB(255, 255, 72, 72);
		case C_TEXT_GREEN:
			return D3DCOLOR_ARGB(255, 96, 230, 120);
		case C_TEXT_BLUE:
			return D3DCOLOR_ARGB(255, 118, 174, 255);
		case C_TEXT_YELLOW:
		default:
			return D3DCOLOR_ARGB(255, 255, 232, 128);
	}
}

UINT desiredFontHeight() {
	if(pResolution && pResolution->height > 0) {
		return std::max<UINT>(14, std::min<UINT>(22, static_cast<UINT>(15.0 * pResolution->height / 1080.0)));
	}

	return 16;
}

bool ensureFont() {
	if(!D3DHook::pDevice) {
		return false;
	}

	UINT height = desiredFontHeight();
	if(font && currentFontHeight == height) {
		return true;
	}

	if(font) {
		font->Release();
		font = NULL;
	}

	currentFontHeight = height;
	HRESULT result = D3DXCreateFont(D3DHook::pDevice, height, 0, FW_NORMAL, 1, FALSE, DEFAULT_CHARSET,
									OUT_DEFAULT_PRECIS, ANTIALIASED_QUALITY,
									DEFAULT_PITCH | FF_DONTCARE, "Tahoma", &font);
	return result == S_OK && font;
}

void drawLine(const std::string& text, RECT rect, D3DCOLOR colour) {
	RECT shadow = rect;
	OffsetRect(&shadow, 1, 1);
	font->DrawTextA(NULL, text.c_str(), -1, &shadow, DT_LEFT | DT_NOCLIP, D3DCOLOR_ARGB(190, 0, 0, 0));
	font->DrawTextA(NULL, text.c_str(), -1, &rect, DT_LEFT | DT_NOCLIP, colour);
}

};

void show(const std::vector<Line>& lines, unsigned int durationMs) {
	std::lock_guard<std::mutex> lock(overlayMutex);
	activeLines = lines;
	visibleUntil = GetTickCount() + durationMs;
}

void draw() {
	std::vector<Line> lines;

	{
		std::lock_guard<std::mutex> lock(overlayMutex);
		if(activeLines.empty() || GetTickCount() > visibleUntil) {
			activeLines.clear();
			return;
		}

		lines = activeLines;
	}

	if(!ensureFont()) {
		return;
	}

	const LONG left = pResolution ? std::max<LONG>(18, static_cast<LONG>(pResolution->width * 0.015f)) : 24;
	const LONG top = pResolution ? std::max<LONG>(68, static_cast<LONG>(pResolution->height * 0.07f)) : 80;
	const LONG lineHeight = static_cast<LONG>(currentFontHeight + 3);

	for(std::size_t i = 0; i < lines.size(); ++i) {
		RECT rect;
		SetRect(&rect, left, top + static_cast<LONG>(i) * lineHeight, left + 1200,
				top + static_cast<LONG>(i + 1) * lineHeight);
		drawLine(lines[i].text, rect, toD3DColour(lines[i].colour));
	}
}

void lost() {
	if(font) {
		font->OnLostDevice();
	}
}

void reset() {
	if(font) {
		font->OnResetDevice();
	}
}

};
