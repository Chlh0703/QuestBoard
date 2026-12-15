#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <cstdarg>
#include <cstdio>
#include <cwchar>
#include <string>

#include "flutter_window.h"
#include "utils.h"

namespace {
std::wstring crash_path;

void WriteLog(HANDLE file, const char* format, ...) {
  char line[1200];
  va_list args;
  va_start(args, format);
  const int length = vsnprintf(line, sizeof(line), format, args);
  va_end(args);
  if (length > 0 && length < static_cast<int>(sizeof(line))) {
    DWORD written;
    WriteFile(file, line, static_cast<DWORD>(length), &written, nullptr);
  }
}

void LogFrame(HANDLE file, unsigned index, DWORD64 address) {
  HMODULE module = nullptr;
  wchar_t path[MAX_PATH];
  char name[MAX_PATH * 4] = "unknown";
  const auto flags = GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS |
                     GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT;
  if (GetModuleHandleExW(flags, reinterpret_cast<LPCWSTR>(address), &module)) {
    const DWORD size = GetModuleFileNameW(module, path, MAX_PATH);
    if (size > 0 && size < MAX_PATH) {
      const wchar_t* slash = std::wcsrchr(path, L'\\');
      WideCharToMultiByte(CP_UTF8, 0, slash ? slash + 1 : path, -1,
                          name, static_cast<int>(sizeof(name)), nullptr, nullptr);
    }
    WriteLog(file, "#%02u %s + 0x%llX (0x%llX)\r\n", index, name,
             address - reinterpret_cast<DWORD64>(module), address);
  } else {
    WriteLog(file, "#%02u unknown (0x%llX)\r\n", index, address);
  }
}

#if defined(_M_X64)
// Start at the faulting instruction, before Windows entered the crash handler.
void LogCallers(HANDLE file, const CONTEXT* original) {
  CONTEXT context = *original;
  for (unsigned index = 1; index < 32; ++index) {
    const DWORD64 previous_sp = context.Rsp;
    DWORD64 base = 0;
    auto* entry = RtlLookupFunctionEntry(context.Rip, &base, nullptr);
    if (entry) {
      void* handler_data = nullptr;
      DWORD64 frame = 0;
      RtlVirtualUnwind(UNW_FLAG_NHANDLER, base, context.Rip, entry,
                       &context, &handler_data, &frame, nullptr);
    } else {
      // Leaf functions and calls through a null pointer have no unwind entry.
      if (!ReadProcessMemory(GetCurrentProcess(),
                             reinterpret_cast<LPCVOID>(context.Rsp),
                             &context.Rip, sizeof(context.Rip), nullptr)) {
        break;
      }
      context.Rsp += sizeof(context.Rip);
    }
    if (!context.Rip || context.Rsp <= previous_sp) break;
    LogFrame(file, index, context.Rip);
  }
}
#endif

LONG WINAPI LogCrash(EXCEPTION_POINTERS* exception) {
  HANDLE file = CreateFileW(crash_path.c_str(), FILE_APPEND_DATA, FILE_SHARE_READ,
                            nullptr, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
  if (file == INVALID_HANDLE_VALUE) return EXCEPTION_CONTINUE_SEARCH;

  SYSTEMTIME time;
  GetSystemTime(&time);
  const auto* record = exception->ExceptionRecord;
  WriteLog(file, "\r\n%04d-%02d-%02dT%02d:%02d:%02d.%03dZ pid=%lu tid=%lu "
                 "code=0x%08lX address=%p\r\n",
           time.wYear, time.wMonth, time.wDay, time.wHour, time.wMinute,
           time.wSecond, time.wMilliseconds, GetCurrentProcessId(),
           GetCurrentThreadId(), record->ExceptionCode, record->ExceptionAddress);
  if (record->ExceptionCode == EXCEPTION_ACCESS_VIOLATION &&
      record->NumberParameters >= 2) {
    const auto type = record->ExceptionInformation[0];
    const char* operation = "UNKNOWN";
    if (type == 0) operation = "READ";
    if (type == 1) operation = "WRITE";
    if (type == 8) operation = "EXECUTE";
    WriteLog(file, "operation=%s invalid_address=0x%llX\r\n", operation,
             static_cast<DWORD64>(record->ExceptionInformation[1]));
  }

  // A damaged stack can also fault while collecting diagnostic information.
  __try {
    LogFrame(file, 0, reinterpret_cast<DWORD64>(record->ExceptionAddress));
#if defined(_M_X64)
    LogCallers(file, exception->ContextRecord);
#endif
  } __except (EXCEPTION_EXECUTE_HANDLER) {
    WriteLog(file, "Stack trace interrupted\r\n");
  }
  CloseHandle(file);
  return EXCEPTION_CONTINUE_SEARCH;
}
}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  wchar_t temp[MAX_PATH + 1];
  const DWORD length = GetTempPathW(MAX_PATH + 1, temp);
  if (length > 0 && length <= MAX_PATH) {
    const std::wstring directory = std::wstring(temp) + L"QuestBoard";
    CreateDirectoryW(directory.c_str(), nullptr);
    crash_path = directory + L"\\native.log";
    SetUnhandledExceptionFilter(LogCrash);
  }

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");
  project.set_impeller_switch(flutter::ImpellerSwitch::Disabled);

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"quest_board", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
