#include "TerminalInputFilter.h"
#include <Windows.h>

std::uintptr_t ContinueTerminalInput;

namespace {
	char nextTerminalChar;
	bool suppressTerminalChar;
}

char FilterTerminalInput(char* buffer, char currChar, int position) {
	UNREFERENCED_PARAMETER(buffer);

	suppressTerminalChar = position == 0 && (currChar == '`' || currChar == '~');
	return suppressTerminalChar ? '\0' : currChar;
}

void _declspec(naked) TerminalInputFilterStub() {
	__asm {
		pushfd
		pushad
		push ecx
		push eax
		push edx
		call FilterTerminalInput
		mov byte ptr [nextTerminalChar], al
		add esp, 0x0C
		popad
		popfd

		cmp byte ptr [suppressTerminalChar], 0
		jne Suppress

		mov al, byte ptr [nextTerminalChar]
		mov [ecx+edx], al
		add esp, 0x0C
		jmp ContinueTerminalInput

	Suppress:
		mov byte ptr [ecx+edx], 0
		sub word ptr [ebx+0x06], 1
		add esp, 0x0C
		jmp ContinueTerminalInput
	}
}
