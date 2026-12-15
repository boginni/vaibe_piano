#ifndef RUNNER_OPEN_WITH_H_
#define RUNNER_OPEN_WITH_H_

#include <flutter/encodable_value.h>
#include <windows.h>

#include <string>
#include <vector>

// "Open with": the files the app is started with, and those a second start
// hands to the running app (WM_COPYDATA) before it ends.

// The files among the command line's arguments, as absolute UTF-8 paths.
std::vector<std::string> LaunchFilePaths();

// Hands the paths to the running app's window and brings it to the front.
// False when no window of the app was found.
bool SendToRunningApp(const std::vector<std::string>& paths);

// The paths in a WM_COPYDATA from SendToRunningApp; none when it is another's.
std::vector<std::string> ReceivedPaths(const COPYDATASTRUCT* data);

flutter::EncodableValue PathsValue(const std::vector<std::string>& paths);

#endif  // RUNNER_OPEN_WITH_H_
