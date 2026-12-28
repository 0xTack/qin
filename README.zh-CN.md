<div align="center">

<img src="site/img/appicon.png" width="104" alt="琴瑟 QIN">

# 琴瑟 QIN

**一个总音量，分给每一台设备。**

Mac 菜单栏里的音量与输出控制：勾选的设备按比例分配总音量；提示音、媒体和指定 App 各走各的去处；首选断开时自动落到备选。

[English](README.md) · [简体中文](README.zh-CN.md)

[![release](https://img.shields.io/github/v/release/0xTack/qin?color=b06a4a&label=release)](https://github.com/0xTack/qin/releases/latest)
[![platform](https://img.shields.io/badge/platform-macOS%2013%2B%20%7C%20Apple%20Silicon-b06a4a)](https://0xtack.github.io/qin/)
[![license](https://img.shields.io/github/license/0xTack/qin?color=b06a4a)](LICENSE)

<img src="site/img/hero.png" width="960" alt="琴瑟 QIN — 一个总音量，分给每一台设备">

</div>

## 安装

**macOS 13 起 · Apple Silicon**

从 [Releases](https://github.com/0xTack/qin/releases/latest) 下载 `QIN-0.41-AppleSilicon.zip`，解压后把 `琴瑟.app` 拖进「应用程序」，打开一次。

安装包是 ad-hoc 签名，没有 Apple 公证。第一次打开被拦下时，去 **系统设置 → 隐私与安全性 → 仍要打开**。ZIP 里附了 `README.html`，也可以看[按症状索引的安装说明](https://0xtack.github.io/qin/macos-open.html)。

不登录、不联网、无遥测。

## 为什么

Mac 可以同时向多个输出发声，但系统只给一个总音量和一个默认输出。扬声器、耳机和 USB 声卡一起用时，每次换设备都要进系统设置。

琴瑟把这套安排放进菜单栏：哪些设备出声、每台分多少、提示音和 App 各自去哪里。

## 功能

- **比例锁定** — 勾选的设备按权重分总音量，最高归一为 100%；调低一台只是变小，不会关掉它。
- **用途路由** — 系统提示音、视频与音乐、指定 App 各走各的设备。
- **首选与备选** — 输入和输出各有一套首选与备选；首选断开时自动落到备选，不会跑到系统默认。
- **只留在用的设备** — 选择哪些输入和输出出现在面板里；插上新设备点重新扫描。
- **音量键** — 音量加、减、静音由琴瑟接管，包括松开的瞬间；系统 OSD 不再弹出。
- **菜单栏胶囊** — 总音量常驻菜单栏；点开是声音、输出、输入、设置四页。
- **蓝牙电量** — AirPods 等支持电量上报的蓝牙设备，在面板和设置里显示电量。
- **显示器无声修复** — 一键重置 HDMI/DisplayPort 显示器音频采样率，修复外接显示器不出声。
- **自定义聚合** — 新建命名聚合组，分别设置成员与比例；首选、备选和用途按名称选择。
- **只存本机** — 设置、比例和锚点都留在这台 Mac。

## 权限

- **输入监控** — 接管音量键需要。
- **屏幕录制** — 只用于面板背后的模糊效果；不截取、不保存、不上传。

## 从源码构建

需要 macOS 13 起和 Xcode 命令行工具。

```bash
./build.sh
```

脚本用 `swiftc` 编译 `Sources/main.swift`，生成 `琴瑟.app` 并做 ad-hoc 签名。用到 AppKit、SwiftUI、CoreAudio、CoreImage 和 ScreenCaptureKit。

## 链接

- [官网](https://0xtack.github.io/qin/)
- [发布记录](https://0xtack.github.io/qin/releases.html)
- [安装问题](https://0xtack.github.io/qin/macos-open.html)
- [所有版本](https://github.com/0xTack/qin/releases)

## 许可

[MIT](LICENSE)
