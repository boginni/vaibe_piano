#include "open_with.h"

#include <shellapi.h>

#include "utils.h"

namespace {

// Marks the WM_COPYDATA as this app's: "VPOW".
constexpr ULONG_PTR kOpenWithData = 0x56504F57;

// win32_window.cpp's class, and main.cpp's title.
constexpr const wchar_t kWindowClassName[] = L"FLUTTER_RUNNER_WIN32_WINDOW";
constexpr const wchar_t kWindowTitle[] = L"vaibe_piano";

}  // namespace

std::vector<std::string> LaunchFilePaths() {
  std::vector<std::string> paths;
  int argc;
  wchar_t** argv = ::CommandLineToArgvW(::GetCommandLineW(), &argc);
  if (argv == nullptr) {
    return paths;
  }

  // Skip the first argument as it's the binary name.
  for (int i = 1; i < argc; i++) {
    if (argv[i][0] == L'-') {
      continue;
    }
    wchar_t full_path[MAX_PATH * 4];
    DWORD length = ::GetFullPathNameW(argv[i], MAX_PATH * 4, full_path, nullptr);
    if (length > 0 && length < MAX_PATH * 4) {
      paths.push_back(Utf8FromUtf16(full_path));
    }
  }

  ::LocalFree(argv);

  return paths;
}

bool SendToRunningApp(const std::vector<std::string>& paths) {
  // The first start may still be making its window.
  HWND window = nullptr;
  for (int tries = 0; window == nullptr && tries < 50; tries++) {
    window = ::FindWindowW(kWindowClassName, kWindowTitle);
    if (window == nullptr) {
      ::Sleep(100);
    }
  }
  if (window == nullptr) {
    return false;
  }

  if (!paths.empty()) {
    std::string joined;
    for (const std::string& path : paths) {
      joined += path;
      joined += '\n';
    }
    COPYDATASTRUCT data;
    data.dwData = kOpenWithData;
    data.cbData = static_cast<DWORD>(joined.size());
    data.lpData = joined.data();
    ::SendMessageW(window, WM_COPYDATA, 0, reinterpret_cast<LPARAM>(&data));
  }

  if (::IsIconic(window)) {
    ::ShowWindow(window, SW_RESTORE);
  }
  ::SetForegroundWindow(window);

  return true;
}

std::vector<std::string> ReceivedPaths(const COPYDATASTRUCT* data) {
  std::vector<std::string> paths;
  if (data == nullptr || data->dwData != kOpenWithData ||
      data->lpData == nullptr) {
    return paths;
  }

  std::string joined(static_cast<const char*>(data->lpData), data->cbData);
  size_t start = 0;
  for (size_t end = joined.find('\n'); end != std::string::npos;
       end = joined.find('\n', start)) {
    if (end > start) {
      paths.push_back(joined.substr(start, end - start));
    }
    start = end + 1;
  }

  return paths;
}

flutter::EncodableValue PathsValue(const std::vector<std::string>& paths) {
  flutter::EncodableList list;
  for (const std::string& path : paths) {
    list.push_back(flutter::EncodableValue(path));
  }
  return flutter::EncodableValue(list);
}
