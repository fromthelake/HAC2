#include <Windows.h>
#include <sstream>
#include <string>

#define PATH_BUFFER_SIZE MAX_PATH

bool LoadLocal(HMODULE module);
void ErrorDisplay(const char* error, unsigned int code);

DWORD* dwModuleBase = 0;
DWORD Register_ret = 0;

void OnRegister(LPDWORD lpModuleBase) {
	*lpModuleBase = (DWORD)GetModuleHandle("controls.dll");
}

extern "C" __declspec(dllexport, naked) bool Register() {
	__asm {
		pop Register_ret
		mov dwModuleBase, ebx
		add dwModuleBase, 20h
	}

	OnRegister(dwModuleBase);

	__asm {
		push Register_ret
		mov al, 0
		ret
	}
}

BOOL APIENTRY DllMain(HMODULE hModule, DWORD ulReason, LPVOID) {
	/* Halo loads all DLLs in /controls each time the window is lost, causing the
	   reference count for resident DLLs like HAC to increment. Avoid loading HAC
	   again if it is already resident in the process. */
	if(ulReason == DLL_PROCESS_ATTACH && GetModuleHandle("hac.dll") == NULL) {
		if(!LoadLocal(hModule)) {
			ErrorDisplay("Unable to load HAC. Expected hac.dll in the Halo Custom Edition install folder.", GetLastError());
		}
	}

	return TRUE;
}

bool tryLoad(const std::string& path) {
	return LoadLibraryA(path.c_str()) != NULL;
}

bool LoadLocal(HMODULE module) {
	char modulePath[PATH_BUFFER_SIZE] = {};
	if(GetModuleFileNameA(module, modulePath, sizeof(modulePath)) != 0) {
		std::string path(modulePath);
		const std::string::size_type loaderSlash = path.find_last_of("\\/");
		if(loaderSlash != std::string::npos) {
			std::string controlsDir = path.substr(0, loaderSlash);
			const std::string::size_type gameSlash = controlsDir.find_last_of("\\/");
			if(gameSlash != std::string::npos) {
				std::string hacPath = controlsDir.substr(0, gameSlash) + "\\hac.dll";
				if(tryLoad(hacPath)) {
					return true;
				}
			}
		}
	}

	char currentDirPath[PATH_BUFFER_SIZE] = {};
	if(GetFullPathNameA("hac.dll", sizeof(currentDirPath), currentDirPath, NULL) != 0) {
		if(tryLoad(currentDirPath)) {
			return true;
		}
	}

	return false;
}

void ErrorDisplay(const char* error, unsigned int code) {
	std::stringstream text;
	text << error << " Error code: " << code;
	OutputDebugStringA(text.str().c_str());
	MessageBoxA(NULL, text.str().c_str(), "HAC2 loader", MB_OK | MB_ICONERROR);
}
