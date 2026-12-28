<div align="center">

<img src="site/img/appicon.png" width="104" alt="琴瑟 QIN">

# 琴瑟 QIN

**One master volume, every device.**

Mac menu bar volume and output control: checked devices split the master volume by ratio, alerts, media and apps each route to their own output, and a backup takes over when the first device disconnects.

[English](README.md) · [简体中文](README.zh-CN.md)

[![release](https://img.shields.io/github/v/release/0xTack/qin?color=b06a4a&label=release)](https://github.com/0xTack/qin/releases/latest)
[![platform](https://img.shields.io/badge/platform-macOS%2013%2B%20%7C%20Apple%20Silicon-b06a4a)](https://0xtack.github.io/qin/)
[![license](https://img.shields.io/github/license/0xTack/qin?color=b06a4a)](LICENSE)

<img src="site/img/hero.png" width="960" alt="琴瑟 QIN — one volume, every device">

</div>

## Install

**macOS 13+ · Apple Silicon**

Download `QIN-0.41-AppleSilicon.zip` from [Releases](https://github.com/0xTack/qin/releases/latest) and unzip it. Move `琴瑟.app` to Applications, then open it once.

The build is ad-hoc signed, not notarized. If macOS blocks the first launch, open **System Settings → Privacy & Security → Open Anyway**. The zip includes `README.html` with the same steps, and there is a [symptom-by-symptom install guide](https://0xtack.github.io/qin/macos-open.html).

No account, no network, no telemetry.

## Why

A Mac can play to several outputs at once, but the system gives you one master volume and one default output. Once you use speakers, headphones and a USB interface together, every switch is a trip to System Settings.

QIN keeps the plan in the menu bar: which devices play, what share each one takes, and where alerts, media and apps go.

## Features

- **Ratio lock** — checked devices share the master volume by weight; the highest normalises to 100%. Turning one down never silences it.
- **Routing** — system alerts, video and music, and chosen apps can each go to a different device.
- **First and backup** — input and output each keep a preferred device and a backup; unplug the first and sound falls back to the backup, not the system default.
- **Only the devices you use** — choose which inputs and outputs appear in the panel; rescan when you plug something in.
- **Volume keys** — volume up, down and mute are handled by QIN, including key-up; the system OSD no longer appears.
- **Menu bar capsule** — the master volume lives in the menu bar; click it for the sound, output, input and settings pages.
- **Bluetooth battery** — AirPods and other battery-reporting Bluetooth devices show battery levels in the panel and settings.
- **Silent display fix** — one click resets HDMI/DisplayPort audio sample rate when an external display goes silent.
- **Custom aggregates** — create named aggregate groups with their own devices and mix ratios; priority and usage menus pick them by name.
- **Local only** — settings, ratios and anchors stay on this Mac.

## Permissions

- **Input Monitoring** — needed for the volume keys.
- **Screen Recording** — used only for the panel's background blur. Nothing is captured, saved or uploaded.

## Build from source

Requirements: macOS 13+, Xcode command line tools.

```bash
./build.sh
```

The script compiles `Sources/main.swift` with `swiftc`, builds `琴瑟.app`, and ad-hoc signs it. The app uses AppKit, SwiftUI, CoreAudio, CoreImage and ScreenCaptureKit.

## Links

- [Website](https://0xtack.github.io/qin/)
- [Release notes](https://0xtack.github.io/qin/releases.html)
- [Install help](https://0xtack.github.io/qin/macos-open.html)
- [All releases](https://github.com/0xTack/qin/releases)

## License

[MIT](LICENSE)
