---
name: adb-device-automation
description: Automate Android device navigation and screenshot capture via ADB with uiautomator dump and foreground package verification.
---
# ADB Device Automation

1. Verify device connection with `adb devices` before starting.
2. Before EVERY tap and EVERY screenshot, verify `com.healthmate.healthmate_ai` is in the foreground (`adb shell dumpsys window | findstr mCurrentFocus` or `dumpsys activity activities | findstr topResumedActivity`).
3. Use `adb shell uiautomator dump /sdcard/ui.xml` + `adb pull /sdcard/ui.xml` to locate exact element bounds `[x1,y1][x2,y2]` and tap the center instead of guessing coordinates.
4. Capture screenshots with `adb exec-out screencap -p > <path>.png` and inspect `adb logcat -d -s flutter` for zero overflows or exceptions.
