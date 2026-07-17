#pragma once

#include <cstdint>

extern std::uintptr_t ContinueTerminalInput;
char FilterTerminalInput(char* buffer, char currChar, int position);
void TerminalInputFilterStub();
