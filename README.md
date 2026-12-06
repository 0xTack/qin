# 琴瑟 QIN

Mac menu bar volume and output control. Pick the devices that should play, set one master volume, and each device takes its share by ratio; alerts, media and chosen apps can each go their own way. ｜ 把 Mac 的声音分给每一台设备。

[Download](https://github.com/0xTack/qin/releases/latest) · [Website](https://0xtack.github.io/qin/) · macOS 13+ · Apple Silicon

## 功能 · What it does

- 多台设备按比例分配总音量，最高归一为 100%。 ｜ Multiple devices share the master volume by ratio; the highest normalises to 100%.
- 系统提示音、视频与音乐、指定 App 各走各的设备。 ｜ Alerts, media and chosen apps each route to their own device.
- 输入和输出各有一套首选与备选，首选断开自动落到备选。 ｜ Input and output each keep a first device and a backup.
- 音量加、减、静音由琴瑟接管，系统 OSD 不再弹出。 ｜ Volume up, down and mute are handled here; no system OSD.
- 菜单栏胶囊显示总音量；点开是声音、输出、输入、设置四页。 ｜ A menu bar capsule shows the master volume and opens a four-page panel.
- 设置只存本机，不联网，无遥测。 ｜ Settings stay on this Mac: no network, no telemetry.

## 安装 · Install

1. Download the zip from [Releases](https://github.com/0xTack/qin/releases/latest) and unzip it.
2. Move `琴瑟.app` to Applications. Open it once; if macOS blocks it, click **Open Anyway** in System Settings → Privacy & Security.
3. Allow QIN under System Settings → Privacy & Security → Input Monitoring if you want the volume keys.

The build is ad-hoc signed, not notarized. No data is uploaded. [安装问题 · Install help](https://0xtack.github.io/qin/macos-open.html)

## 构建 · Build

Requirements: macOS 13+, Xcode command line tools.

```bash
./build.sh
```

The script compiles `Sources/main.swift` with `swiftc` and ad-hoc signs `琴瑟.app`. The app uses AppKit, SwiftUI, CoreAudio, CoreImage and ScreenCaptureKit.

## 许可 · License

MIT. See [LICENSE](LICENSE).
