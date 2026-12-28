import AppKit
import SwiftUI
import ScreenCaptureKit
import CoreAudio
import CoreImage
import Carbon.HIToolbox
import Combine
import UniformTypeIdentifiers
import AVFoundation
import IOKit

let qinPrefs = UserDefaults.standard

let qinEnglish: [String: String] = [
    "输入优先级": "Input priority",
    "输出优先级": "Output priority",
    "首选设备": "Preferred",
    "备选设备": "Fallback",
    "不指定": "None",
    "自动记住当前": "Remember current",
    "当前": "Current",
    "用途": "Purpose",
    "添加": "Add",
    "还没有用途": "No purposes yet",
    "用途名称": "Name",
    "选择 App": "Choose app",
    "系统": "System",
    "媒体": "Media",
    "应用": "App",
    "系统提示音走这里": "System sounds",
    "所有媒体走这里": "All media",
    "把系统提示音、媒体或指定 App 的声音指到对应扬声器": "Route system sounds, media, or an app to a speaker",
    "聚合比例": "Mix ratios",
    "勾选设备才按比例；不勾选就跟随主音量": "Check a device to use its ratio; unchecked follows master",
    "比例": "Ratio",
    "延迟": "Delay",
    "正数延后、负数提前；多台同时输出时生效": "Positive delays, negative advances; active when multiple outputs play together",
    "点击手动填写延迟": "Click to type a delay",
    "慢慢拖动更精细": "Drag slowly for fine steps",
    "拖动调整，按住 ⌥ 精细，点数值输入": "Drag to adjust; hold ⌥ for fine steps; click a value to type",
    "测试": "Test",
    "重新启用音量键": "Re-enable volume keys",
    "测试中": "Testing",
    "通过聚合设备播放短促咔哒声；对齐时每下只听到一声，有回声就是有延迟": "Play short ticks through the aggregate; one tick per beat means aligned, an echo means delay",
    "测试有回声 = 有延迟，把回声那台的延迟调大": "Echo in the test means delay — raise that device's delay",
    "减 1 ms": "−1 ms",
    "加 1 ms": "+1 ms",
    "播放三声测试音，听两台设备是否对齐": "Play three ticks to hear whether the devices are aligned",
    "归零": "Reset",
    "设备": "Devices",
    "在面板中显示": "Show in panel",
    "重新扫描": "Rescan",
    "显示器无声": "Display has no sound",
    "重置显示器音频采样率，修复 HDMI 没声音": "Reset display audio sample rate to fix silent HDMI",
    "一键修复": "Fix",
    "修复中…": "Fixing…",
    "正在重握手显示器音频…": "Re-handshaking display audio…",
    "未找到显示器音频设备": "No display audio device found",
    "重握手失败，请检查 HDMI 连接": "Re-handshake failed — check the HDMI connection",
    "已修复：": "Fixed: ",
    "盒": "Case",
    "聚合对象": "Aggregate devices",
    "未找到输出设备": "No output device found",
    "先在聚合对象里勾选支持音量的设备": "Pick devices with adjustable volume under Aggregate devices first",
    "聚合对象与聚合比例按组管理": "Manage aggregate devices and ratios per group",
    "勾选要一起出声的设备；在首选、备选或用途里选「聚合」时自动勾选这些设备": "Pick the devices that play together; choosing Aggregate in priority or usage checks them automatically",
    "至少勾选 2 台设备，聚合才会生效": "Pick at least 2 devices for Aggregate to take effect",
    "锁定聚合对象": "Lock aggregate devices",
    "聚合名称": "Aggregate name",
    "点击重命名聚合": "Click to rename aggregate",
    "新建聚合": "New aggregate",
    "自定义聚合对象与比例：点「聚合」时自动勾选这组设备": "Customize aggregate devices and ratios: choosing an aggregate checks this group automatically",
    "删除聚合": "Delete aggregate",
    "（需勾选 2 台以上）": " (select 2+ devices)",
    "按比例分配主音量": "Share master volume by ratio",
    "锁定后不可修改，手动多选也不会覆盖这组对象": "When locked, these devices cannot be edited or overwritten by manual multi-select",
    "（未连接）": " (disconnected)",
    "已断开设备": "Disconnected device",
    "输入": "Input",
    "输出": "Output",
    "外观": "Appearance",
    "面板玻璃": "Panel glass",
    "胶囊玻璃": "Capsule glass",
    "胶囊停留": "Capsule hold",
    "原生磨砂": "Frosted",
    "高透玻璃": "Clear",
    "打开系统声音设置": "Open Sound settings",
    "音频 MIDI 设置": "Audio MIDI Setup",
    "检查更新": "Check for updates",
    "反馈": "Feedback",
    "有你真好 👏": "You are the best 👏",
    "语言": "Language",
    "聚合": "Aggregate",
    "视频 / 音乐": "Video / Music",
    "添加个性化用途": "Add app-specific purpose",
    "预设": "Presets",
    "系统提示音": "System",
    "媒体播放": "Media",
    "会议": "Meeting",
    "游戏": "Games",
    "新用途": "New purpose",
    "还没有用途，点上面的预设": "No purposes yet — pick a preset above",
    "删除用途": "Delete purpose",
    "设置": "Settings",
    "退出琴瑟": "Quit QinSe",
    "选择输出设备": "Choose output",
    "去爱发电支持": "Support on Afdian",
    "或 微信扫码": "or scan WeChat",
    "自愿赞赏 · 不换取任何功能或服务 · 不支持退款": "Voluntary tip · No features or services in return · Non-refundable",
    "关闭": "Close",
    "已是最新版本": "Up to date",
    "发现新版本": "Update available",
    "检查更新失败": "Update check failed",
    "尚未配置更新源。上传后把 qinUpdateFeedURL 指向 Releases 或版本 JSON 即可。": "No update source yet. Point qinUpdateFeedURL at Releases or a version JSON.",
    "反馈渠道还没配置。给我一个邮箱或表单链接就能接上。": "Feedback channel not set yet. Give me an email or form link.",
    "网络返回异常": "Network error",
    "前往下载": "Download",
    "好": "OK",
    "未找到": "Not found",
    "未命名设备": "Unnamed device",
    "开机自动启动": "Launch at Login",
    "设置开机自动启动失败": "Failed to update Launch at Login",
]

var qinIsEN: Bool { (qinPrefs.string(forKey: "qinLanguage") ?? "zh") == "en" }

func T(_ zh: String) -> String {
    qinIsEN ? (qinEnglish[zh] ?? zh) : zh
}

func qinAggLabel(_ n: Int) -> String {
    if n >= 2 { return qinIsEN ? "Aggregate (\(n) selected)" : "聚合（已选 \(n) 台）" }
    return qinIsEN ? "Aggregate (select 2+ outputs)" : "聚合（需勾选 2 台以上）"
}


// MARK: - CoreAudio helpers

func propAddress(_ sel: AudioObjectPropertySelector,
                 _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: sel, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}

func deviceName(_ id: AudioDeviceID) -> String {
    var a = propAddress(kAudioObjectPropertyName)
    var name: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &name) == noErr,
          let n = name?.takeRetainedValue() else { return T("未命名设备") }
    return n as String
}

func deviceUID(_ id: AudioDeviceID) -> String? {
    var a = propAddress(kAudioDevicePropertyDeviceUID)
    var s: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &s) == noErr,
          let v = s?.takeRetainedValue() else { return nil }
    return v as String
}

func allDeviceIDs() -> [AudioDeviceID] {
    var a = propAddress(kAudioHardwarePropertyDevices)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &size) == noErr else { return [] }
    var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &size, &ids) == noErr else { return [] }
    return ids
}

func defaultInputDevice() -> AudioDeviceID? {
    var a = propAddress(kAudioHardwarePropertyDefaultInputDevice)
    var id = AudioDeviceID(0)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &size, &id) == noErr, id != 0 else { return nil }
    return id
}

func defaultOutputDevice() -> AudioDeviceID? {
    var a = propAddress(kAudioHardwarePropertyDefaultOutputDevice)
    var id = AudioDeviceID(0)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &size, &id) == noErr, id != 0 else { return nil }
    return id
}

func channelCount(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> Int {
    var a = propAddress(kAudioDevicePropertyStreamConfiguration, scope)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(id, &a, 0, nil, &size) == noErr, size > 0 else { return 0 }
    let buf = UnsafeMutableRawPointer.allocate(byteCount: Int(size), alignment: 16)
    defer { buf.deallocate() }
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, buf) == noErr else { return 0 }
    let buffers = UnsafeMutableAudioBufferListPointer(buf.assumingMemoryBound(to: AudioBufferList.self))
    return buffers.reduce(0) { $0 + Int($1.mNumberChannels) }
}

func hasChannels(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> Bool {
    var a = propAddress(kAudioDevicePropertyStreamConfiguration, scope)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(id, &a, 0, nil, &size) == noErr, size > 0 else { return false }
    let buf = UnsafeMutableRawPointer.allocate(byteCount: Int(size), alignment: 16)
    defer { buf.deallocate() }
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, buf) == noErr else { return false }
    let buffers = UnsafeMutableAudioBufferListPointer(buf.assumingMemoryBound(to: AudioBufferList.self))
    return buffers.contains { $0.mNumberChannels > 0 }
}

private var volumeElementCache: [String: [AudioObjectPropertyElement]] = [:]
func clearVolumeElementCache() { volumeElementCache.removeAll() }

func volumeElements(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> [AudioObjectPropertyElement] {
    let key = "\(id)-\(scope)"
    if let cached = volumeElementCache[key] { return cached }
    var base = propAddress(kAudioDevicePropertyVolumeScalar, scope)
    var main = base
    main.mElement = kAudioObjectPropertyElementMain
    var settable: DarwinBoolean = false
    if AudioObjectHasProperty(id, &main),
       AudioObjectIsPropertySettable(id, &main, &settable) == noErr, settable.boolValue {
        volumeElementCache[key] = [kAudioObjectPropertyElementMain]
        return [kAudioObjectPropertyElementMain]
    }
    var result: [AudioObjectPropertyElement] = []
    for ch in 1...8 {
        var ca = base
        ca.mElement = AudioObjectPropertyElement(ch)
        if AudioObjectHasProperty(id, &ca),
           AudioObjectIsPropertySettable(id, &ca, &settable) == noErr, settable.boolValue {
            result.append(AudioObjectPropertyElement(ch))
        }
    }
    volumeElementCache[key] = result
    return result
}

func isControllable(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> Bool {
    !volumeElements(id, scope).isEmpty
}

func getVolume(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> Float? {
    guard let el = volumeElements(id, scope).first else { return nil }
    var a = propAddress(kAudioDevicePropertyVolumeScalar, scope)
    a.mElement = el
    var v: Float32 = 0
    var size = UInt32(MemoryLayout<Float32>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &v) == noErr else { return nil }
    return v
}

@discardableResult
func setVolume(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope, _ value: Float) -> Bool {
    var ok = false
    for el in volumeElements(id, scope) {
        var a = propAddress(kAudioDevicePropertyVolumeScalar, scope)
        a.mElement = el
        var v = max(0, min(1, value))
        if AudioObjectSetPropertyData(id, &a, 0, nil, UInt32(MemoryLayout<Float32>.size), &v) == noErr { ok = true }
    }
    return ok
}

// 每次打开面板时采样其后方区域，并在本机模糊；不保存、不上传截图。
struct BackdropSample {
    let image: NSImage
    /// 收起态底图（真实后方 + 6pt 轻模糊，原色不压暗）
    let capsuleImage: NSImage?
    let isLight: Bool
    /// 面板正后方真实内容的平均亮度（0~1，含其他 App 窗口），用来决定暗底厚度
    let surfaceLuminance: Double
    /// 后方是否被窗口遮挡（纯壁纸 = false）
    let covered: Bool
    /// 后方平均亮度（0~1），用来决定用白字还是深色字
    let surfaceMean: Double
    /// 后方亮部占比（>0.72），有大块白底时换深色字
    let surfaceBright: Double
}

enum BackdropCapture {
    static func capture(frame: NSRect, probeRect: NSRect? = nil, wantCapsuleImage: Bool = false, screen: NSScreen, includeAllWindows: Bool = false) async -> BackdropSample? {
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
            NSLog("[琴瑟] Screen Recording permission is not granted")
            return nil
        }

        let content: SCShareableContent
        do {
            content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        } catch {
            NSLog("[琴瑟] Unable to list shareable screen content: %@", String(describing: error))
            return nil
        }
        guard let display = content.displays.first(where: { $0.displayID == screenNumber(screen) }) ?? content.displays.first else {
            NSLog("[琴瑟] No shareable display found")
            return nil
        }

        // 只留桌面与壁纸：排除所有普通窗口图层，玻璃里才不会透出别的 App 的白底
        // 只保留桌面：除 Dock/Finder/WindowManager 之外的窗口一律排除（含各种浮动面板）
        let desktopOwners: Set<String> = ["com.apple.dock", "com.apple.finder", "com.apple.WindowManager"]
        let foreign = content.windows.filter { w in
            guard let bid = w.owningApplication?.bundleIdentifier else { return true }
            return !desktopOwners.contains(bid)
        }
        let filter = SCContentFilter(display: display, excludingWindows: foreign)
        // 只排掉自己：背景模糊要显示真实后方（含其他 App 窗口）
        // 用「排除应用」而不是「排除窗口」：状态栏层级的无边框面板不一定出现在窗口列表里
        let ownBundleID = Bundle.main.bundleIdentifier
        let ownApps = content.applications.filter { $0.bundleIdentifier == ownBundleID }
        let ownWindows = content.windows.filter { w in
            guard let app = w.owningApplication else { return false }
            return app.bundleIdentifier == ownBundleID || app.processID == ProcessInfo.processInfo.processIdentifier
        }
        let behindFilterForCapture: SCContentFilter
        if includeAllWindows {
            behindFilterForCapture = SCContentFilter(display: display, including: content.windows)
        } else {
            behindFilterForCapture = ownApps.isEmpty
                ? SCContentFilter(display: display, excludingWindows: ownWindows)
                : SCContentFilter(display: display, excludingApplications: ownApps, exceptingWindows: [])
        }
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] ownApps=%d ownWindows=%d", ownApps.count, ownWindows.count)
        }
        let config = SCStreamConfiguration()
        let scale = screen.backingScaleFactor
        config.sourceRect = CGRect(x: frame.minX - screen.frame.minX,
                                   y: screen.frame.maxY - frame.maxY,
                                   width: frame.width,
                                   height: frame.height)
        config.width = max(1, Int(frame.width * scale))
        config.height = max(1, Int(frame.height * scale))
        config.showsCursor = false
        var captured: CGImage
        if let test = ProcessInfo.processInfo.environment["QIN_TESTBG"],
           let img = NSImage(contentsOfFile: test),
           let cg0 = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            captured = cg0
        } else {
            do {
                captured = try await SCScreenshotManager.captureImage(contentFilter: behindFilterForCapture, configuration: config)
            } catch {
                NSLog("[琴瑟] Screen snapshot failed: %@", String(describing: error))
                return nil
            }
        }

        let isLight = averageLuminance(of: captured) > 0.60

        // 面板正后方到底亮不亮：这里要包含其他 App 窗口（白底页面、图片），只排掉自己
        var surfaceLuma: Double?
        let behindFilter = ownApps.isEmpty
            ? SCContentFilter(display: display, excludingWindows: ownWindows)
            : SCContentFilter(display: display, excludingApplications: ownApps, exceptingWindows: [])
        let probe = SCStreamConfiguration()
        let probeFrame = probeRect ?? frame
        probe.sourceRect = CGRect(x: probeFrame.minX - screen.frame.minX,
                                  y: screen.frame.maxY - probeFrame.maxY,
                                  width: probeFrame.width,
                                  height: probeFrame.height)
        probe.width = 64
        probe.height = 64
        probe.showsCursor = false

        // 真实后方（含窗口）的亮度：壁纸很亮时也要压深，否则白字读不出来
        var covered = false
        var surfaceMean = 0.3
        var surfaceBright = 0.0
        let wallShot = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: probe)
        if let shot = try? await SCScreenshotManager.captureImage(contentFilter: behindFilter, configuration: probe) {
            let (mean, p95, bright) = luminanceStats(of: shot)
            surfaceMean = mean
            surfaceBright = bright
            surfaceLuma = 0.25 * mean + 0.75 * p95
            if let wall = wallShot {
                covered = meanAbsDiff(of: shot, wall) > 10
            } else {
                covered = true
            }
        }
        // 面板背景：直接存未模糊的原图，模糊交给 SwiftUI 按滑杆实时调
        let result = captured

        var capsuleImage: NSImage?
        if wantCapsuleImage {
            let capScale = screen.backingScaleFactor
            let capConfig = SCStreamConfiguration()
            capConfig.sourceRect = probe.sourceRect
            capConfig.width = max(1, Int(probeFrame.width * capScale))
            capConfig.height = max(1, Int(probeFrame.height * capScale))
            capConfig.showsCursor = false
            if let shot = try? await SCScreenshotManager.captureImage(contentFilter: behindFilter, configuration: capConfig) {
                let capInput = CIImage(cgImage: shot).clampedToExtent()
                let softBlur = CIFilter(name: "CIGaussianBlur")
                softBlur?.setValue(capInput, forKey: kCIInputImageKey)
                softBlur?.setValue(6.0 * capScale, forKey: kCIInputRadiusKey)
                let extent = CIImage(cgImage: shot).extent
                let softOut = softBlur?.outputImage?.cropped(to: extent) ?? capInput
                if let cg = CIContext().createCGImage(softOut, from: extent) {
                    capsuleImage = NSImage(cgImage: cg, size: probeFrame.size)
                }
            }
        }

        return BackdropSample(
            image: NSImage(cgImage: result, size: NSSize(width: frame.width, height: frame.height)),
            capsuleImage: capsuleImage,
            isLight: isLight,
            surfaceLuminance: surfaceLuma ?? (isLight ? 0.75 : 0.22),
            covered: covered,
            surfaceMean: surfaceMean,
            surfaceBright: surfaceBright
        )
    }

    /// 只测一块区域后方（含其他 App 窗口）的亮度，给胶囊决定压深多少；不存图、不做模糊。
    static func probe(rect: NSRect, screen: NSScreen) async -> (mean: Double, luma: Double, bright: Double)? {
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else { return nil }
        guard let content = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true),
              let display = content.displays.first(where: { $0.displayID == screenNumber(screen) }) ?? content.displays.first else { return nil }
        let ownApps = content.applications.filter { $0.bundleIdentifier == Bundle.main.bundleIdentifier }
        let filter: SCContentFilter
        if ownApps.isEmpty {
            let ownWindows = content.windows.filter { w in
                w.owningApplication?.processID == ProcessInfo.processInfo.processIdentifier
            }
            filter = SCContentFilter(display: display, excludingWindows: ownWindows)
        } else {
            filter = SCContentFilter(display: display, excludingApplications: ownApps, exceptingWindows: [])
        }
        let cfg = SCStreamConfiguration()
        cfg.sourceRect = CGRect(x: rect.minX - screen.frame.minX,
                                y: screen.frame.maxY - rect.maxY,
                                width: rect.width, height: rect.height)
        cfg.width = 96
        cfg.height = max(1, Int(96 * rect.height / max(rect.width, 1)))
        cfg.showsCursor = false
        guard let shot = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg) else { return nil }
        let (mean, p95, bright) = luminanceStats(of: shot)
        return (mean, 0.25 * mean + 0.75 * p95, bright)
    }

    private static func averageLuminance(of image: CGImage) -> Double {
        let bitmap = NSBitmapImageRep(cgImage: image)
        let stepX = max(1, bitmap.pixelsWide / 16)
        let stepY = max(1, bitmap.pixelsHigh / 16)
        var total = 0.0
        var count = 0
        for y in stride(from: 0, to: bitmap.pixelsHigh, by: stepY) {
            for x in stride(from: 0, to: bitmap.pixelsWide, by: stepX) {
                guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
                total += 0.2126 * color.redComponent + 0.7152 * color.greenComponent + 0.0722 * color.blueComponent
                count += 1
            }
        }
        return count > 0 ? total / Double(count) : 0
    }

    /// 两张同尺寸小图的平均亮度差（0~255），用来判断面板是否被窗口盖住
    static func meanAbsDiff(of a: CGImage, _ b: CGImage) -> Double {
        let ba = NSBitmapImageRep(cgImage: a)
        let bb = NSBitmapImageRep(cgImage: b)
        let w = min(ba.pixelsWide, bb.pixelsWide)
        let h = min(ba.pixelsHigh, bb.pixelsHigh)
        guard w > 0, h > 0 else { return 0 }
        var total = 0.0, count = 0
        let stepX = max(1, w / 32)
        let stepY = max(1, h / 32)
        for y in stride(from: 0, to: h, by: stepY) {
            for x in stride(from: 0, to: w, by: stepX) {
                guard let ca = ba.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB),
                      let cb = bb.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
                let la = 0.2126 * ca.redComponent + 0.7152 * ca.greenComponent + 0.0722 * ca.blueComponent
                let lb = 0.2126 * cb.redComponent + 0.7152 * cb.greenComponent + 0.0722 * cb.blueComponent
                total += abs(la - lb) * 255
                count += 1
            }
        }
        return count > 0 ? total / Double(count) : 0
    }

    /// 平均亮度与 90 分位（sRGB 0~1）：判断面板后面整体和局部有多亮
    static func luminanceStats(of image: CGImage) -> (mean: Double, p90: Double, bright: Double) {
        let bitmap = NSBitmapImageRep(cgImage: image)
        var values: [Double] = []
        let stepX = max(1, bitmap.pixelsWide / 64)
        let stepY = max(1, bitmap.pixelsHigh / 64)
        for y in stride(from: 0, to: bitmap.pixelsHigh, by: stepY) {
            for x in stride(from: 0, to: bitmap.pixelsWide, by: stepX) {
                guard let c = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
                values.append(0.2126 * c.redComponent + 0.7152 * c.greenComponent + 0.0722 * c.blueComponent)
            }
        }
        guard !values.isEmpty else { return (0, 0, 0) }
        values.sort()
        let mean = values.reduce(0, +) / Double(values.count)
        let idx = min(values.count - 1, Int(Double(values.count - 1) * 0.95))
        let bright = Double(values.filter { $0 > 0.72 }.count) / Double(values.count)
        return (mean, values[idx], bright)
    }


    private static func screenNumber(_ screen: NSScreen) -> CGDirectDisplayID {
        (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? CGMainDisplayID()
    }
}


// MARK: - DDC/CI（有 DDC 的显示器走这条，没 DDC 的保持灰槽）

@_silgen_name("IOAVServiceCreateWithService")
private func IOAVServiceCreateWithService(_ allocator: CFAllocator?, _ service: io_service_t) -> CFTypeRef?
@_silgen_name("IOAVServiceReadI2C")
private func IOAVServiceReadI2C(_ service: CFTypeRef, _ chipAddress: UInt32, _ offset: UInt32,
                                _ data: UnsafeMutableRawPointer, _ length: UInt32) -> IOReturn
@_silgen_name("IOAVServiceWriteI2C")
private func IOAVServiceWriteI2C(_ service: CFTypeRef, _ chipAddress: UInt32, _ offset: UInt32,
                                 _ data: UnsafeMutableRawPointer, _ length: UInt32) -> IOReturn

func ddcNormalize(_ s: String) -> String {
    s.lowercased().filter { $0.isLetter || $0.isNumber }
}

final class DDCService {
    private var service: CFTypeRef?
    var name: String
    private(set) var maxVolume: UInt16 = 0
    var current: Double = 0

    init(service: CFTypeRef, name: String) {
        self.service = service
        self.name = name
    }

    private func checksum(_ bytes: [UInt8], count: Int) -> UInt8 {
        var x: UInt8 = 0
        for i in 0..<count { x ^= bytes[i] }
        return x
    }

    /// 从 EDID 里读显示器型号名（和 CoreAudio 设备名对得上）
    func readEDIDName() -> String? {
        guard let service else { return nil }
        var b = [UInt8](repeating: 0, count: 128)
        let e = b.withUnsafeMutableBytes { IOAVServiceReadI2C(service, 0x50, 0x00, $0.baseAddress!, 128) }
        guard e == 0, b[0] == 0, b[1] == 0xFF, b[2] == 0xFF else { return nil }
        for off in [54, 72, 90, 108] where b[off] == 0 && b[off+1] == 0 && b[off+2] == 0 && b[off+3] == 0xFC {
            let bytes = b[(off+5)..<(off+18)].prefix { $0 != 0x0A && $0 != 0 }
            if let s = String(bytes: bytes, encoding: .ascii) {
                let name = s.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty { return name }
            }
        }
        return nil
    }

    /// 读 VCP 0x62（音量）；返回 0…1 和最大值
    func readVolume() -> (Double, UInt16)? {
        guard let service else { return nil }
        for _ in 0..<3 {
            var w: [UInt8] = [0x51, 0x82, 0x01, 0x62, 0x00]
            w[4] = checksum(w, count: 4)
            var r = [UInt8](repeating: 0, count: 12)
            let e1 = w.withUnsafeMutableBytes { IOAVServiceWriteI2C(service, 0x37, 0x51, $0.baseAddress!, 5) }
            usleep(50_000)
            let e2 = r.withUnsafeMutableBytes { IOAVServiceReadI2C(service, 0x37, 0x00, $0.baseAddress!, 12) }
            if e1 == 0, e2 == 0, r[0] == 0x6E, r[2] == 0x02, r[4] == 0x62 {
                let maxV = UInt16(r[6]) << 8 | UInt16(r[7])
                let cur = UInt16(r[8]) << 8 | UInt16(r[9])
                guard maxV > 0, cur <= maxV else { return nil }
                return (Double(cur) / Double(maxV), maxV)
            }
            usleep(30_000)
        }
        return nil
    }

    func detect() -> Bool {
        guard let (v, maxV) = readVolume() else { return false }
        current = v
        maxVolume = maxV
        return true
    }

    /// 写 VCP 0x62（音量）
    func writeVolume(_ v: Double) {
        guard let service, maxVolume > 0 else { return }
        let value = UInt16((max(0, min(1, v)) * Double(maxVolume)).rounded())
        var w: [UInt8] = [0x51, 0x84, 0x03, 0x62, 0x00,
                          UInt8(value >> 8), UInt8(value & 0xff), 0x00]
        w[7] = checksum(w, count: 7)
        _ = w.withUnsafeMutableBytes { IOAVServiceWriteI2C(service, 0x37, 0x51, $0.baseAddress!, 8) }
    }
}

final class DDCManager {
    static let shared = DDCManager()
    let queue = DispatchQueue(label: "com.xa.qin.ddc", qos: .userInitiated)
    private let lock = NSLock()
    private var displays: [String: DDCService] = [:]

    func refresh() {
        var found: [String: DDCService] = [:]
        var iter: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault,
                                           IOServiceMatching("DCPAVServiceProxy"), &iter) == KERN_SUCCESS else { return }
        defer { IOObjectRelease(iter) }
        while case let s = IOIteratorNext(iter), s != 0 {
            defer { IOObjectRelease(s) }
            let loc = IORegistryEntryCreateCFProperty(s, "Location" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? String
            guard loc == "External" else { continue }
            guard let svc = IOAVServiceCreateWithService(kCFAllocatorDefault, s) else { continue }
            let ddc = DDCService(service: svc, name: "")
            guard let name = ddc.readEDIDName() else {
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] DDC no EDID")
                }
                continue
            }
            ddc.name = name
            if ddc.detect() {
                found[ddcNormalize(name)] = ddc
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] DDC found %@ max=%d", name, ddc.maxVolume)
                }
            } else if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                NSLog("[琴瑟] DDC no reply %@", name)
            }
        }
        lock.lock()
        displays = found
        lock.unlock()
    }

    func service(for deviceName: String) -> DDCService? {
        lock.lock()
        defer { lock.unlock() }
        let n = ddcNormalize(deviceName)
        guard !n.isEmpty else { return nil }
        if let exact = displays[n] { return exact }
        return displays.first { n.contains($0.key) || $0.key.contains(n) }?.value
    }
}

// MARK: - Model

struct AudioItem: Identifiable {
    let id: AudioDeviceID
    let uid: String
    let name: String
    let hasOutput: Bool
    let hasInput: Bool
    let outVolume: Bool
    let inVolume: Bool
    var outChannels: Int = 0
    var isAggregate: Bool = false
    /// 声明可调、也确实读得到值；读不到的音量多为 DDC 显示器，置灰不可拖
    var outAdjustable: Bool = true
    /// 有 DDC 的显示器走 IOAVService，不依赖 CoreAudio 音量
    var ddc: DDCService? = nil
}

func audioSymbol(for item: AudioItem) -> String {
    if item.isAggregate { return "speaker.wave.2.fill" }
    let n = item.name.lowercased()
    if n.contains("mac mini") { return "hifispeaker.fill" }
    if n.contains("airpods") { return "airpodspro" }
    if n.contains("耳机") || n.contains("headphone") { return "headphones" }
    if n.contains("display") || n.contains("屏") || n.contains("redmi") || n.contains("zb156") { return "display" }
    if n.contains("mic") || (item.hasInput && !item.hasOutput) { return "mic" }
    return "speaker.wave.2.fill"
}

// MARK: - 蓝牙设备电量（AirPods L/R/盒等，macOS 通过 system_profiler 暴露）

struct BluetoothBattery: Equatable {
    var left: Int?
    var right: Int?
    var single: Int?
    var caseLevel: Int?
}

func batteryText(_ b: BluetoothBattery) -> String {
    var parts: [String] = []
    if let s = b.single { parts.append("\(s)%") }
    if let l = b.left { parts.append("L \(l)%") }
    if let r = b.right { parts.append("R \(r)%") }
    if let c = b.caseLevel { parts.append("\(T("盒")) \(c)%") }
    return parts.joined(separator: " · ")
}

/// 蓝牙快照：已连接设备的电量 + 配对设备名称（含未连接，用来显示已选但断开的设备名）
struct BluetoothSnapshot {
    var batteries: [String: BluetoothBattery] = [:]
    var names: [String: String] = [:]
    var connectedMACs: Set<String> = []
    var connectedNames: Set<String> = []
    var pairedMACs: Set<String> = []
    var pairedNames: Set<String> = []
}

func fetchBluetoothSnapshot() -> BluetoothSnapshot {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
    p.arguments = ["SPBluetoothDataType", "-json"]
    let out = Pipe()
    p.standardOutput = out
    p.standardError = FileHandle.nullDevice
    do { try p.run() } catch { return BluetoothSnapshot() }
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let sections = root["SPBluetoothDataType"] as? [[String: Any]] else { return BluetoothSnapshot() }

    func normMAC(_ s: String) -> String { s.lowercased().filter { $0.isHexDigit } }
    func pct(_ v: Any?) -> Int? {
        if let n = v as? NSNumber { return n.intValue }
        if let s = v as? String, let i = Int(s.filter { $0.isNumber }) { return i }
        return nil
    }
    var snap = BluetoothSnapshot()
    for sec in sections {
        for key in ["device_connected", "device_not_connected"] {
            guard let entries = sec[key] as? [[String: Any]] else { continue }
            for entry in entries {
                for (rawName, raw) in entry {
                    guard let props = raw as? [String: Any] else { continue }
                    let name = rawName.trimmingCharacters(in: .whitespaces)
                    let addr = normMAC(props["device_address"] as? String ?? "")
                    if !addr.isEmpty, !name.isEmpty { snap.names[addr] = name }
                    if !name.isEmpty { snap.names["name:" + name.lowercased()] = name }
                    let lowerName = name.lowercased()
                    if !addr.isEmpty { snap.pairedMACs.insert(addr) }
                    if !name.isEmpty { snap.pairedNames.insert(lowerName) }
                    if key == "device_connected" {
                        if !addr.isEmpty { snap.connectedMACs.insert(addr) }
                        if !name.isEmpty { snap.connectedNames.insert(lowerName) }
                    }
                    var b = BluetoothBattery()
                    for (k, v) in props where k.lowercased().contains("battery") {
                        let lk = k.lowercased()
                        let val = pct(v)
                        if lk.contains("left") { b.left = val }
                        else if lk.contains("right") { b.right = val }
                        else if lk.contains("case") { b.caseLevel = val }
                        else if lk.contains("single") || lk.contains("main") || lk == "device_batterylevel" { b.single = val }
                    }
                    guard b.left != nil || b.right != nil || b.single != nil || b.caseLevel != nil else { continue }
                    if !addr.isEmpty { snap.batteries[addr] = b }
                    if !name.isEmpty { snap.batteries["name:" + name.lowercased()] = b }
                }
            }
        }
    }
    return snap
}

/// 读取当前已连接的蓝牙设备电量；键：归一化 MAC 与 "name:<名称小写>"
func fetchBluetoothBatteries() -> [String: BluetoothBattery] {
    fetchBluetoothSnapshot().batteries
}

// MARK: - 自定义聚合组（名称 / 成员 / 锁定 / 比例）

struct AggregateGroup: Codable, Identifiable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var members: [String] = []
    var locked: Bool = false
    var ratios: [String: Double] = [:]
    var ratioEnabled: [String] = []
}

func loadAggregateGroups() -> [AggregateGroup] {
    if let data = qinPrefs.data(forKey: "qinAggregateGroups"),
       let saved = try? JSONDecoder().decode([AggregateGroup].self, from: data), !saved.isEmpty {
        return saved
    }
    // 迁移旧版单一聚合预设：成员、锁定、全局比例设置 -> 第一个聚合组
    let members = qinPrefs.stringArray(forKey: "qinAggregatePresetUIDs")
        ?? qinPrefs.stringArray(forKey: "qinRatioDeviceEnabled") ?? []
    let locked = qinPrefs.bool(forKey: "qinAggregatePresetLocked")
    let ratios = VolumeModel.loadRatios()
    let enabled = qinPrefs.stringArray(forKey: "qinRatioDeviceEnabled") ?? []
    let name = qinIsEN ? "Aggregate" : "聚合"
    let arr = [AggregateGroup(name: name, members: members, locked: locked, ratios: ratios, ratioEnabled: enabled)]
    if let data = try? JSONEncoder().encode(arr) { qinPrefs.set(data, forKey: "qinAggregateGroups") }
    return arr
}

let qinAggregateUID = "com.xa.alloutput"
let qinAggregateName = "全部输出"
/// 延迟调节范围（毫秒）：正数延后，负数提前
let qinDelayLimit: Double = 500

func destroyAggregate(uid: String) {
    for id in allDeviceIDs() where deviceUID(id) == uid {
        AudioHardwareDestroyAggregateDevice(id)
    }
    // 等待系统真正移除，否则紧接着创建会失败
    for _ in 0..<30 {
        if !allDeviceIDs().contains(where: { deviceUID($0) == uid }) { return }
        usleep(50_000)
    }
}

func createAggregate(members: [String], main: String?) -> AudioDeviceID? {
    var subs: [[String: Any]] = members.map { u in
        [kAudioSubDeviceUIDKey: u, kAudioSubDeviceDriftCompensationKey: 1] as [String: Any]
    }
    if subs.count < 2 { return nil }
    var desc: [String: Any] = [
        kAudioAggregateDeviceNameKey: qinAggregateName,
        kAudioAggregateDeviceUIDKey: qinAggregateUID,
        kAudioAggregateDeviceIsStackedKey: 1,
        kAudioAggregateDeviceSubDeviceListKey: subs
    ]
    if let m = main { desc[kAudioAggregateDeviceMainSubDeviceKey] = m }
    var devID = AudioDeviceID(0)
    let st = AudioHardwareCreateAggregateDevice(desc as CFDictionary, &devID)
    return st == noErr ? devID : nil
}

func aggregateMemberUIDs(_ id: AudioDeviceID) -> [String] {
    var a = propAddress(kAudioAggregateDevicePropertyFullSubDeviceList)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(id, &a, 0, nil, &size) == noErr, size > 0 else { return [] }
    var v: CFArray?
    size = UInt32(MemoryLayout<CFArray?>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &v) == noErr, let arr = v as? [String] else { return [] }
    return arr
}

/// 聚合设备当前的 composition（包含每台子设备的 latency-out 等状态）
func aggregateComposition(_ id: AudioDeviceID) -> [String: Any]? {
    var a = propAddress(kAudioAggregateDevicePropertyComposition)
    var v: CFDictionary?
    var size = UInt32(MemoryLayout<CFDictionary?>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &v) == noErr,
          let d = v as? [String: Any] else { return nil }
    return d
}

func nominalSampleRate(_ id: AudioDeviceID) -> Double {
    var a = propAddress(kAudioDevicePropertyNominalSampleRate)
    var v: Float64 = 0
    var size = UInt32(MemoryLayout<Float64>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &v) == noErr, v > 0 else { return 48000 }
    return v
}

/// 复位显示器类音频（HDMI / DisplayPort 或名称像显示器）的采样率：切换一次再切回，修复卡死无声
func displayAudioDevices() -> [(id: AudioDeviceID, name: String)] {
    allDeviceIDs().compactMap { id in
        guard !isAggregateDevice(id), channelCount(id, kAudioObjectPropertyScopeOutput) > 0 else { return nil }
        let n = deviceName(id)
        let lower = n.lowercased()
        let byName = lower.contains("zb156") || lower.contains("redmi") || lower.contains("display")
            || lower.contains("monitor") || n.contains("屏") || n.contains("显示器")
        var ta = propAddress(kAudioDevicePropertyTransportType)
        var t: UInt32 = 0
        var tsz = UInt32(MemoryLayout<UInt32>.size)
        let hasT = AudioObjectGetPropertyData(id, &ta, 0, nil, &tsz, &t) == noErr
        let byTransport = hasT && (t == kAudioDeviceTransportTypeHDMI || t == kAudioDeviceTransportTypeDisplayPort)
        guard byName || byTransport else { return nil }
        return (id, n)
    }
}

func setNominalSampleRate(_ id: AudioDeviceID, _ rate: Double) -> Bool {
    var a = propAddress(kAudioDevicePropertyNominalSampleRate)
    var v = rate
    return AudioObjectSetPropertyData(id, &a, 0, nil, UInt32(MemoryLayout<Float64>.size), &v) == noErr
}

@discardableResult
func rehandshakeDisplayAudio(_ id: AudioDeviceID) -> Bool {
    var a = propAddress(kAudioDevicePropertyNominalSampleRate)
    var cur: Float64 = 0
    var size = UInt32(MemoryLayout<Float64>.size)
    let got = AudioObjectGetPropertyData(id, &a, 0, nil, &size, &cur) == noErr && cur > 0
    let rate = got ? Double(cur) : 48000
    let alt: Double = abs(rate - 44100) < 1 ? 48000 : 44100
    let ok1 = setNominalSampleRate(id, alt)
    usleep(150_000)
    let ok2 = setNominalSampleRate(id, rate)
    return ok1 && ok2
}

/// 把每台设备的延迟（毫秒）写进聚合 composition 的 latency-out（采样帧）。
/// CoreAudio 只在聚合设备上有这个补偿位，改 composition 不必拆掉重建。
@discardableResult
func applyAggregateDelays(_ id: AudioDeviceID, delays: [String: Double]) -> Bool {
    guard var comp = aggregateComposition(id),
          var subs = comp[kAudioAggregateDeviceSubDeviceListKey] as? [[String: Any]] else { return false }
    let aggregateRate = nominalSampleRate(id)
    // latency-out 的单位是子设备自己的采样帧，按各设备采样率换算
    var rates: [String: Double] = [:]
    for dev in allDeviceIDs() {
        if let uid = deviceUID(dev) { rates[uid] = nominalSampleRate(dev) }
    }
    var changed = false
    for i in subs.indices {
        guard let uid = subs[i][kAudioSubDeviceUIDKey] as? String else { continue }
        let rate = rates[uid] ?? aggregateRate
        let frames = Int(((delays[uid] ?? 0) / 1000 * rate).rounded())
        let current = (subs[i][kAudioSubDeviceExtraOutputLatencyKey] as? NSNumber)?.intValue ?? 0
        if current != frames {
            subs[i][kAudioSubDeviceExtraOutputLatencyKey] = frames
            changed = true
        }
    }
    guard changed else { return true }
    comp[kAudioAggregateDeviceSubDeviceListKey] = subs
    var dict = comp as CFDictionary
    var a = propAddress(kAudioAggregateDevicePropertyComposition)
    let st = AudioObjectSetPropertyData(id, &a, 0, nil, UInt32(MemoryLayout<CFDictionary>.size), &dict)
    return st == noErr
}

func setDefaultOutput(_ id: AudioDeviceID) {
    var a = propAddress(kAudioHardwarePropertyDefaultOutputDevice)
    var v = id
    AudioObjectSetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, UInt32(MemoryLayout<AudioDeviceID>.size), &v)
}

func defaultSystemOutputDevice() -> AudioDeviceID? {
    var a = propAddress(kAudioHardwarePropertyDefaultSystemOutputDevice)
    var v = AudioDeviceID(0)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &size, &v) == noErr else { return nil }
    return v
}

func setDefaultSystemOutput(_ id: AudioDeviceID) {
    var a = propAddress(kAudioHardwarePropertyDefaultSystemOutputDevice)
    var v = id
    AudioObjectSetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil,
                               UInt32(MemoryLayout<AudioDeviceID>.size), &v)
}

func isAggregateDevice(_ id: AudioDeviceID) -> Bool {
    var a = propAddress(kAudioAggregateDevicePropertyFullSubDeviceList)
    var size: UInt32 = 0
    return AudioObjectGetPropertyDataSize(id, &a, 0, nil, &size) == noErr && size > 0
}

func listAudioDevices() -> [AudioItem] {
    let all: [AudioItem] = allDeviceIDs().compactMap { id in
        guard let uid = deviceUID(id) else { return nil }
        let agg = isAggregateDevice(id)
        if agg && uid != qinAggregateUID { return nil }
        let outCh = channelCount(id, kAudioObjectPropertyScopeOutput)
        let inCh = channelCount(id, kAudioObjectPropertyScopeInput)
        let ho = outCh > 0
        let hi = inCh > 0
        guard ho || hi else { return nil }
        let name = agg ? qinAggregateName : deviceName(id)
        let ddc = (!agg && ho) ? DDCManager.shared.service(for: name) : nil
        return AudioItem(id: id, uid: uid,
                         name: name,
                         hasOutput: ho, hasInput: hi,
                         outVolume: !agg && ho && isControllable(id, kAudioObjectPropertyScopeOutput),
                         inVolume: !agg && hi && isControllable(id, kAudioObjectPropertyScopeInput),
                         outChannels: outCh,
                         isAggregate: agg,
                         ddc: ddc)
    }
    // 纯录音设备附带的单声道“监听输出”（和麦克风同名）不当作扬声器，避免错杀真正的多声道输出
    let inputOnlyNames = Set(all.filter { $0.hasInput && !$0.hasOutput }.map { $0.name })
    return all.filter { item in
        if item.hasOutput, !item.hasInput, item.outChannels <= 1, inputOnlyNames.contains(item.name) {
            return false
        }
        return true
    }
}

func vk(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> String { "\(id)-\(scope)" }

struct UsageRule: Codable, Identifiable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var deviceUID: String
    var appBundleID: String
    var appName: String
    var enabled: Bool = true
    /// app / system / media；旧数据没有这个字段时按 app 处理
    var kind: String?
}

final class VolumeModel: ObservableObject {
    @Published var backdrop: NSImage?
    @Published var capsuleBackdrop: NSImage?
    @Published var capsuleCovered = false
    @Published var backdropIsLight = false
    @Published var backdropLuminance: Double = 0.30
    /// 后方有没有窗口（纯壁纸 = false）
    @Published var backdropCovered = false
    /// 背景模糊度（pt）：未遮挡 / 被遮挡 两档，右键菜单可调
    // 设置项（存 UserDefaults）
    @Published var panelClear: Bool = (qinPrefs.object(forKey: "qinPanelClear") as? Bool)
        ?? (qinPrefs.object(forKey: "qinGlassClear") as? Bool) ?? false
    /// 写着可调、实际写入失败的设备（多为 DDC 显示器）：置灰、不给拖
    @Published var unwritableOutputs: Set<String> = []
    /// 固定深色外观
    var effectiveLight: Bool { false }
    @Published var language: String = qinPrefs.string(forKey: "qinLanguage") ?? "zh" {
        didSet {
            qinPrefs.set(language, forKey: "qinLanguage")
            version += 1
        }
    }
    @Published var settingsTheme: String = (qinPrefs.string(forKey: "qinSettingsTheme")) ?? "system" {
        didSet { qinPrefs.set(settingsTheme, forKey: "qinSettingsTheme") }
    }
    @Published var capsuleSeconds: Double = (qinPrefs.object(forKey: "qinCapsuleSeconds") as? Double) ?? 2.0 {
        didSet { qinPrefs.set(capsuleSeconds, forKey: "qinCapsuleSeconds") }
    }
    // 设备优先级：首选 > 备选 > 自动记住当前（"auto"）
    @Published var preferredInputUID: String = qinPrefs.string(forKey: "qinPreferredInputUID") ?? "" {
        didSet { qinPrefs.set(preferredInputUID, forKey: "qinPreferredInputUID") }
    }
    @Published var fallbackInputUID: String = qinPrefs.string(forKey: "qinFallbackInputUID") ?? "" {
        didSet { qinPrefs.set(fallbackInputUID, forKey: "qinFallbackInputUID") }
    }
    @Published var preferredOutputUID: String = qinPrefs.string(forKey: "qinPreferredOutputUID") ?? "" {
        didSet { qinPrefs.set(preferredOutputUID, forKey: "qinPreferredOutputUID") }
    }
    @Published var fallbackOutputUID: String = qinPrefs.string(forKey: "qinFallbackOutputUID") ?? "" {
        didSet { qinPrefs.set(fallbackOutputUID, forKey: "qinFallbackOutputUID") }
    }
    @Published var inputPriorityEnabled: Bool = (qinPrefs.object(forKey: "qinInputPriorityEnabled") as? Bool) ?? true {
        didSet { qinPrefs.set(inputPriorityEnabled, forKey: "qinInputPriorityEnabled") }
    }
    @Published var outputPriorityEnabled: Bool = (qinPrefs.object(forKey: "qinOutputPriorityEnabled") as? Bool) ?? true {
        didSet { qinPrefs.set(outputPriorityEnabled, forKey: "qinOutputPriorityEnabled") }
    }
    @Published var usageRules: [UsageRule] = [] {
        didSet { saveUsageRules() }
    }
    @Published var activeUsageRuleID: String?
    @Published var systemOutputID: AudioDeviceID = 0
    @Published var systemDeviceUID: String = qinPrefs.string(forKey: "qinSystemDeviceUID") ?? "" {
        didSet { qinPrefs.set(systemDeviceUID, forKey: "qinSystemDeviceUID") }
    }
    @Published var mediaDeviceUID: String = qinPrefs.string(forKey: "qinMediaDeviceUID") ?? "" {
        didSet { qinPrefs.set(mediaDeviceUID, forKey: "qinMediaDeviceUID") }
    }
    private var usageRestoreUID: String?
    @Published var blurUncovered: Double = (qinPrefs.object(forKey: "qinBlurUncovered") as? Double) ?? 16
    @Published var blurCovered: Double = (qinPrefs.object(forKey: "qinBlurCovered") as? Double) ?? 34
    var panelBlur: Double { backdropCovered ? blurCovered : blurUncovered }
    /// 后方太亮就换深色字，否则白字看不见
    @Published var backdropMean: Double = 0.3
    @Published var backdropBright: Double = 0
    // 深色玻璃底：始终白字（QIN_LIGHT=1 时可再切回浅色+深字）
    var panelDarkText: Bool { effectiveLight }
    var capsuleBlur: Double { capsuleCovered ? blurCovered : blurUncovered }
    @Published var capsuleMean: Double = 0.2
    @Published var capsuleBright: Double = 0
    /// 是否已经测到胶囊后方的亮度（测不到时用保守压深）
    @Published var capsuleMeasured = false
    @Published var capsuleBrightFraction: Double = 0
    @Published var capsuleSessionTint: Double = 0.12
    @Published var capsulePendingTint: Double = 0.12
    @Published var capsulePendingValid = false
    @Published var capsuleLastTint: Double = 0.12
    var capsuleDarkText: Bool { effectiveLight }
    @Published var items: [AudioItem] = []
    @Published var master: Double = 0.5
    // 默认打开完整设备选择面板，与目标参考图保持一致。
    @Published var expanded = true
    @Published var version = 0
    @Published var hoveredUID: String?
    @Published var capsuleHovering = false
    @Published var volumeRowHovering = false
    @Published var defaultInputID: AudioDeviceID = 0
    @Published private(set) var hiddenDeviceUIDs: Set<String> = Set(qinPrefs.stringArray(forKey: "qinHiddenDevices") ?? [])
    @Published private(set) var shownDeviceUIDs: Set<String> = Set(qinPrefs.stringArray(forKey: "qinShownDevices") ?? [])
    // 收起动画用：内容先淡出，只剩玻璃，再整窗淡出
    @Published var capsuleContentOpacity: Double = 1
    @Published var frosted = false
    private let audioQueue = DispatchQueue(label: "com.xa.qin.audio", qos: .userInitiated)
    private var volumeCache: [String: Double] = [:]
    private var pendingTarget: Double?
    private var pendingWrites: [(AudioDeviceID, Double)] = []
    private var writeScheduled = false
    private var suppressSyncUntil: CFTimeInterval = 0
    @Published var volumeTargetUID: String?
    @Published var displayFixing = false
    @Published var displayFixMessage: String?
    @Published var bluetoothBatteries: [String: BluetoothBattery] = [:]
    @Published private(set) var bluetoothConnectedMACs: Set<String> = []
    @Published private(set) var bluetoothConnectedNames: Set<String> = []
    @Published private(set) var bluetoothPairedMACs: Set<String> = []
    @Published private(set) var bluetoothPairedNames: Set<String> = []
    @Published var knownDeviceNames: [String: String] = (qinPrefs.dictionary(forKey: "qinKnownDeviceNames") as? [String: String]) ?? [:]
    /// 自定义聚合组：名称、成员、锁定、组内比例
    @Published var editingAggregateGroupID: String?
    @Published var aggregateGroups: [AggregateGroup] = loadAggregateGroups() {
        didSet {
            if let data = try? JSONEncoder().encode(aggregateGroups) {
                qinPrefs.set(data, forKey: "qinAggregateGroups")
            }
        }
    }
    private var lastDeviceTopology = ""
    private var suppressVolumePopupUntil: CFTimeInterval = 0
    private var batteryFetchedAt: CFTimeInterval = 0
    private var batteryFetching = false
    private var batteryTimer: DispatchSourceTimer?
    @Published var defaultOutputID: AudioDeviceID = 0
    @Published var ratioLocked: Bool = UserDefaults.standard.bool(forKey: "ratioLocked")
    /// 聚合时每台设备的音量比例（按设备 UID 记）
    @Published var outputRatios: [String: Double] = VolumeModel.loadRatios() {
        didSet { qinPrefs.set(outputRatios, forKey: "qinOutputRatios") }
    }

    @Published var delayTesting = false
    private var delayTestWork: DispatchWorkItem?
    private var delayTestGen = 0

    /// 每台设备的额外延迟（毫秒），按 UID 记；只在多台聚合成一个输出时生效
    @Published var outputDelays: [String: Double] = VolumeModel.loadDelays() {
        didSet {
            qinPrefs.set(outputDelays, forKey: "qinOutputDelays")
            scheduleApplyDelays()
        }
    }

    static func loadDelays() -> [String: Double] {
        guard let raw = qinPrefs.dictionary(forKey: "qinOutputDelays") else { return [:] }
        var out: [String: Double] = [:]
        for (k, v) in raw {
            if let n = v as? NSNumber { out[k] = min(qinDelayLimit, max(-qinDelayLimit, n.doubleValue)) }
            else if let s = v as? String, let d = Double(s) { out[k] = min(qinDelayLimit, max(-qinDelayLimit, d)) }
        }
        return out
    }

    static func loadRatios() -> [String: Double] {
        guard let raw = qinPrefs.dictionary(forKey: "qinOutputRatios") else { return [:] }
        var out: [String: Double] = [:]
        for (k, v) in raw {
            if let n = v as? NSNumber { out[k] = min(1, n.doubleValue) }
            else if let s = v as? String, let d = Double(s) { out[k] = min(1, d) }
        }
        return out
    }


    /// 哪些设备启用了比例（没启用的跟随主音量 1:1）
    @Published var ratioDeviceEnabled: Set<String> = Set(qinPrefs.stringArray(forKey: "qinRatioDeviceEnabled") ?? []) {
        didSet { qinPrefs.set(Array(ratioDeviceEnabled), forKey: "qinRatioDeviceEnabled") }
    }
    @Published private(set) var selected: Set<String> = []

    private var lastNonZero: Double = 0.5
    private var deviceListeners: [(AudioDeviceID, AudioObjectPropertyScope, AudioObjectPropertyListenerBlock)] = []
    private var hardwareListeners: [AudioObjectPropertyListenerBlock] = []
    private let storageKey = "selectedOutputUIDs"

    init() {
        if let saved = UserDefaults.standard.stringArray(forKey: storageKey) {
            selected = Set(saved)
            // 启动时优先尊重用户上次手动选择，不被优先级/用途顶掉
            suppressInitialAutoApply = !saved.isEmpty
        }
        if let d = qinPrefs.data(forKey: "qinUsageRules"),
           let rules = try? JSONDecoder().decode([UsageRule].self, from: d) {
            var apps: [UsageRule] = []
            for r in rules {
                switch r.kind ?? "app" {
                case "system": if systemDeviceUID.isEmpty { systemDeviceUID = r.deviceUID }
                case "media": if mediaDeviceUID.isEmpty { mediaDeviceUID = r.deviceUID }
                default: apps.append(r)
                }
            }
            usageRules = apps
        }
        // 旧版 "aggregate" 统一迁移到第一个具名聚合组
        if let first = aggregateGroups.first {
            let val = "agg:\(first.id)"
            if preferredOutputUID == "aggregate" { preferredOutputUID = val }
            if fallbackOutputUID == "aggregate" { fallbackOutputUID = val }
            if systemDeviceUID == "aggregate" { systemDeviceUID = val }
            if mediaDeviceUID == "aggregate" { mediaDeviceUID = val }
            var migrated = false
            for i in usageRules.indices where usageRules[i].deviceUID == "aggregate" {
                usageRules[i].deviceUID = val
                migrated = true
            }
            if migrated { saveUsageRules() }
        }
        refresh()
        listenDefaultDevice()
        startBatteryMonitor()
        DispatchQueue.global(qos: .utility).async { [weak self] in
            DDCManager.shared.refresh()
            DispatchQueue.main.async { self?.refresh() }
        }
    }

    // MARK: selection

    func isSelected(_ item: AudioItem) -> Bool {
        if item.isAggregate { return defaultOutputID == item.id }
        return item.hasOutput && selected.contains(item.uid)
    }

    func isVolumeTarget(_ item: AudioItem) -> Bool {
        if let t = volumeTargetUID { return item.uid == t }
        return item.id == defaultOutputID
    }

    /// 点一行 = 加入/取消，多台自动聚合
    func activate(_ item: AudioItem, additive: Bool = true) {
        guard item.hasOutput, !item.isAggregate else { return }
        if selected.contains(item.uid) {
            selected.remove(item.uid)
            if selected.isEmpty { selected.insert(item.uid) }
        } else {
            selected.insert(item.uid)
        }
        volumeTargetUID = nil
        saveSelection()
        version += 1
        applyRouting()
    }

    func toggleSelection(_ item: AudioItem) {
        guard item.hasOutput else { return }
        if selected.contains(item.uid) { selected.remove(item.uid) } else { selected.insert(item.uid) }
        saveSelection()
        syncMaster()
        version += 1
    }

    /// 让选中的输出设备一起发声：>=2 台建多输出聚合并设为默认，=1 台直接设默认
    private var routingWork: DispatchWorkItem?
    private var routingGen = 0

    func applyRouting() {
        routingGen += 1
        let chosen = items.filter { $0.hasOutput && selected.contains($0.uid) && !isHiddenDevice($0) }
        let memberUIDs = chosen.map(\.uid)
        let mainUID = chosen.first(where: { $0.outVolume })?.uid ?? memberUIDs.first
        let delays = outputDelays
        // 连点合并：等 130ms 只跑最后一次，避免反复建/拆聚合
        routingWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            let existing = allDeviceIDs().first { deviceUID($0) == qinAggregateUID }

            if let ex = existing, memberUIDs.count >= 2,
               Set(aggregateMemberUIDs(ex)) == Set(memberUIDs) {
                applyAggregateDelays(ex, delays: delays)
                if defaultOutputDevice() != ex { setDefaultOutput(ex) }
                return
            }
            // 单台切换：只切默认输出，保留聚合设备不拆，避免任何额外停顿
            if existing != nil, memberUIDs.count < 2, let first = chosen.first {
                // 切换后 0.5s 内不读回音量，少一轮 CoreAudio 往返
                suppressSyncUntil = CACurrentMediaTime() + 0.5
                setDefaultOutput(first.id)
                return
            }
            // 重新组聚合：先挪开默认再拆，等 HAL 释放
            if existing != nil {
                if let first = chosen.first { setDefaultOutput(first.id) }
                usleep(200_000)
                destroyAggregate(uid: qinAggregateUID)
            }

            if memberUIDs.count >= 2, let mainUID {
                var created = createAggregate(members: memberUIDs, main: mainUID)
                if created == nil {
                    usleep(200_000)
                    created = createAggregate(members: memberUIDs, main: mainUID)
                }
                if let id = created {
                    applyAggregateDelays(id, delays: delays)
                    setDefaultOutput(id)
                }
            } else if let first = chosen.first {
                setDefaultOutput(first.id)
            }
            DispatchQueue.main.async { self.refresh() }
        }
        routingWork = work
        audioQueue.asyncAfter(deadline: .now() + 0.13, execute: work)
    }

    private func saveSelection() {
        qinPrefs.set(Array(selected), forKey: storageKey)
    }

    // MARK: devices

    private var refreshScheduled = false
    private var refreshAgain = false
    private var lastDeviceUIDs: Set<String> = []
    private var lastPrefInPresent = false
    private var lastPrefOutPresent = false
    private var didApplyUsageAtLaunch = false
    private var didInitialScan = false
    private var suppressInitialAutoApply = false

    func refresh() {
        if refreshScheduled { refreshAgain = true; return }
        refreshScheduled = true
        // 设备枚举是 CoreAudio 同步 IPC，挪到后台；主线程只负责发布结果
        audioQueue.async { [weak self] in
            guard let self else { return }
            let devs = listAudioDevices().sorted { a, b in
                func priority(_ item: AudioItem) -> Int {
                    if item.isAggregate { return 99 }
                    let name = item.name.lowercased()
                    if name.contains("mac mini") { return 0 }
                    if name.contains("耳机") || name.contains("headphone") { return 1 }
                    if name.contains("redmi") { return 2 }
                    if name.contains("samson") { return 3 }
                    if name.contains("zb156") { return 4 }
                    return item.hasOutput ? 10 : 20
                }
                if priority(a) != priority(b) { return priority(a) < priority(b) }
                return a.name.localizedStandardCompare(b.name) == .orderedAscending
            }
            let def = defaultOutputDevice() ?? 0
            let defIn = defaultInputDevice() ?? 0
            let defSys = defaultSystemOutputDevice() ?? 0
            DispatchQueue.main.async {
                self.refreshScheduled = false
                clearVolumeElementCache()
                let priorInputID = self.defaultInputID
                self.defaultOutputID = def
                self.defaultInputID = defIn
                self.systemOutputID = defSys
                self.items = devs
                var liveNames: [String: String] = [:]
                for d in devs where !d.isAggregate && !d.name.isEmpty && !self.isPlaceholderDeviceName(d.name) {
                    liveNames[d.uid] = d.name
                }
                self.mergeKnownDeviceNames(liveNames)
                let existing = Set(devs.map(\.uid))
                let presentSelected = self.selected.intersection(existing)
                if !self.didInitialScan {
                    self.didInitialScan = true
                    if presentSelected.isEmpty {
                        if let cur = devs.first(where: { $0.hasOutput && $0.id == def }) {
                            self.selected = [cur.uid]
                        } else if let first = devs.first(where: { $0.hasOutput && $0.outVolume }) {
                            self.selected = [first.uid]
                        }
                        self.saveSelection()
                    } else if !self.selectedOutputItems.contains(where: { $0.id == def }) {
                        // 系统默认和上次选择不一致时，以选择为准（聚合也一起恢复）
                        self.applyRouting()
                    }
                    self.scheduleApplyDelays()
                }
                // 设备临时掉线时保留选择，避免被系统默认设备顶掉；回来后自动恢复
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1", presentSelected.count != self.selected.count {
                    NSLog("[琴瑟] selection keeps %d, present %d", self.selected.count, presentSelected.count)
                }
                self.installListeners()
                self.reconcileDefaultWithSelection()
                let oldUIDs = self.lastDeviceUIDs
                let addedNow = Set(devs.map(\.uid)).subtracting(oldUIDs)
                if !addedNow.isEmpty {
                    self.recentAddedUIDs = addedNow
                    self.recentAddedUntil = CACurrentMediaTime() + 5.0
                }
                self.autoSwitchIfNeeded(devs)
                // 输入优先级：首选/备选在位时保持默认输入；新接入设备（如 AirPods）被系统自动抢成默认输入时恢复原输入
                if self.inputPriorityEnabled, CACurrentMediaTime() >= self.inputEnforceHoldUntil {
                    let prefItem = devs.first { $0.uid == self.preferredInputUID && $0.hasInput }
                    let fbItem = devs.first { $0.uid == self.fallbackInputUID && $0.hasInput }
                    let recentAdded = CACurrentMediaTime() < self.recentAddedUntil ? self.recentAddedUIDs : []
                    if let p = prefItem {
                        if self.defaultInputID != p.id { self.setDefaultInput(p) }
                    } else if let f = fbItem {
                        if self.defaultInputID != f.id { self.setDefaultInput(f) }
                    } else if let defItem = devs.first(where: { $0.id == self.defaultInputID }),
                              recentAdded.contains(defItem.uid),
                              let prior = devs.first(where: { $0.id == priorInputID && $0.hasInput }),
                              prior.id != self.defaultInputID {
                        self.setDefaultInput(prior)
                    }
                }
                // 设备接入/断开或默认输出切换（如 AirPods 连上）时，不弹音量胶囊：
                // 系统已有官方连接动画；这里只抑制由路由变化引起的音量回读弹窗
                let topology = devs.filter { !$0.isAggregate }.map(\.uid).sorted().joined(separator: "|")
                    + "|sel:" + self.selected.sorted().joined(separator: ",")
                    + "|def:\(def)/\(defIn)/\(defSys)"
                if !self.lastDeviceTopology.isEmpty, topology != self.lastDeviceTopology {
                    self.suppressVolumePopupUntil = CACurrentMediaTime() + 2.5
                }
                self.lastDeviceTopology = topology
                self.syncMaster()
                self.refreshBluetoothBatteries()
                self.version += 1
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    for d in devs where d.hasOutput {
                        NSLog("[琴瑟] device %@ out=%@ ovol=%@ in=%@ ivol=%@", d.name, d.hasOutput ? "1" : "0", d.outVolume ? "1" : "0", d.hasInput ? "1" : "0", d.inVolume ? "1" : "0")
                    }
                }
                if self.refreshAgain {
                    self.refreshAgain = false
                    self.refresh()
                }
            }
        }
    }

    private func listenDefaultDevice() {
        // 默认输出/输入变化，以及蓝牙耳机等设备接入/断开（设备列表变化）都立刻刷新
        let selectors: [AudioObjectPropertySelector] = [
            kAudioHardwarePropertyDefaultOutputDevice,
            kAudioHardwarePropertyDefaultInputDevice,
            kAudioHardwarePropertyDefaultSystemOutputDevice,
            kAudioHardwarePropertyDevices
        ]
        for sel in selectors {
            var a = propAddress(sel)
            let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
                DispatchQueue.main.async { self?.refresh() }
            }
            hardwareListeners.append(block)
            AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &a, DispatchQueue.main, block)
        }
    }

    private func installListeners() {
        for (id, scope, block) in deviceListeners {
            var a = propAddress(kAudioDevicePropertyVolumeScalar, scope)
            a.mElement = kAudioObjectPropertyElementMain
            AudioObjectRemovePropertyListenerBlock(id, &a, DispatchQueue.main, block)
        }
        deviceListeners.removeAll()
        for item in items {
            if item.outVolume { addListener(item.id, kAudioObjectPropertyScopeOutput) }
            if item.inVolume { addListener(item.id, kAudioObjectPropertyScopeInput) }
        }
    }

    private func addListener(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) {
        var a = propAddress(kAudioDevicePropertyVolumeScalar, scope)
        a.mElement = kAudioObjectPropertyElementMain
        var settable: DarwinBoolean = false
        guard AudioObjectHasProperty(id, &a),
              AudioObjectIsPropertySettable(id, &a, &settable) == noErr, settable.boolValue else { return }
        let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            DispatchQueue.main.async { self?.scheduleSync() }
        }
        AudioObjectAddPropertyListenerBlock(id, &a, DispatchQueue.main, block)
        deviceListeners.append((id, scope, block))
    }

    // MARK: volumes

    var controllableSelection: [AudioItem] {
        items.filter { isSelected($0) && $0.outVolume && !isHiddenDevice($0) }
    }

    var selectedCountForDebug: Int { controllableSelection.count }

    var selectableCount: Int {
        items.filter { $0.hasOutput && $0.outVolume }.count
    }

    /// 面板里列出的设备：排除聚合行与被忽略的设备（默认忽略没有音量控制的设备）
    /// 蓝牙层已断开但 CoreAudio 设备还没消失时，UI 先当作已断开（避免面板还显示着已断开的 AirPods）
    func isBluetoothDisconnected(_ item: AudioItem) -> Bool {
        guard !item.isAggregate else { return false }
        let base = item.uid
            .replacingOccurrences(of: ":output", with: "")
            .replacingOccurrences(of: ":input", with: "")
        let mac = base.lowercased().filter { $0.isHexDigit }
        let nk = item.name.trimmingCharacters(in: .whitespaces).lowercased()
        let paired = bluetoothPairedMACs.contains(mac) || bluetoothPairedNames.contains(nk)
        guard paired else { return false }
        return !(bluetoothConnectedMACs.contains(mac) || bluetoothConnectedNames.contains(nk))
    }

    var listedItems: [AudioItem] {
        items.filter { !$0.isAggregate && $0.hasOutput && !isHiddenDevice($0) && !isBluetoothDisconnected($0) }
    }

    /// 所有输入设备（有增益的可以拖，没有的只显示静态槽）
    var listedInputs: [AudioItem] {
        items.filter { !$0.isAggregate && $0.hasInput && !isHiddenDevice($0) && !isBluetoothDisconnected($0) }
    }

    /// 输入设备单选：设成系统默认输入
    private var inputEnforceHoldUntil: CFTimeInterval = 0
    private var recentAddedUIDs: Set<String> = []
    private var recentAddedUntil: CFTimeInterval = 0

    func setDefaultInput(_ item: AudioItem, manual: Bool = false) {
        guard item.hasInput else { return }
        if manual { inputEnforceHoldUntil = CACurrentMediaTime() + 8 }
        var a = propAddress(kAudioHardwarePropertyDefaultInputDevice)
        var v = item.id
        AudioObjectSetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil,
                                   UInt32(MemoryLayout<AudioDeviceID>.size), &v)
        defaultInputID = item.id
        version += 1
    }

    // MARK: 设备优先级

    var currentInputItem: AudioItem? { items.first { $0.id == defaultInputID } }
    var currentOutputItem: AudioItem? { items.first { $0.id == defaultOutputID } }
    var currentInputName: String { currentInputItem?.name ?? T("未找到") }
    var currentOutputName: String { currentOutputItem?.name ?? T("未找到") }

    func setPreferredInput(_ uid: String) {
        preferredInputUID = uid
        if let d = items.first(where: { $0.uid == uid && $0.hasInput }) {
            setDefaultInput(d)
            lastPrefInPresent = true
        } else {
            lastPrefInPresent = false
        }
    }

    func setFallbackInput(_ uid: String) { fallbackInputUID = uid }

    var selectedOutputItems: [AudioItem] {
        items.filter { $0.hasOutput && !$0.isAggregate && selected.contains($0.uid) && !isHiddenDevice($0) }
    }

    // MARK: 自定义聚合组

    func aggregateGroup(for value: String) -> AggregateGroup? {
        if value == "aggregate" { return aggregateGroups.first }
        guard value.hasPrefix("agg:") else { return nil }
        let id = String(value.dropFirst(4))
        return aggregateGroups.first { $0.id == id }
    }

    func onlineMembers(of group: AggregateGroup) -> [AudioItem] {
        items.filter { $0.hasOutput && !$0.isAggregate && !isHiddenDevice($0) && group.members.contains($0.uid) }
    }

    func newAggregateGroup() {
        let base = qinIsEN ? "Aggregate" : "聚合"
        var n = aggregateGroups.count + 1
        var name = aggregateGroups.isEmpty ? base : "\(base) \(n)"
        while aggregateGroups.contains(where: { $0.name == name }) {
            n += 1
            name = "\(base) \(n)"
        }
        aggregateGroups.append(AggregateGroup(name: name))
        version += 1
    }

    func renameAggregateGroup(id: String, name: String) {
        guard let i = aggregateGroups.firstIndex(where: { $0.id == id }) else { return }
        aggregateGroups[i].name = name
        version += 1
    }

    func deleteAggregateGroup(id: String) {
        guard aggregateGroups.count > 1,
              let i = aggregateGroups.firstIndex(where: { $0.id == id }) else { return }
        let val = "agg:\(id)"
        if preferredOutputUID == val { preferredOutputUID = "" }
        if fallbackOutputUID == val { fallbackOutputUID = "" }
        if systemDeviceUID == val { systemDeviceUID = "" }
        if mediaDeviceUID == val { mediaDeviceUID = "" }
        var changedRules = false
        for j in usageRules.indices where usageRules[j].deviceUID == val {
            usageRules[j].deviceUID = ""
            changedRules = true
        }
        if changedRules { saveUsageRules() }
        aggregateGroups.remove(at: i)
        version += 1
    }

    func toggleAggregateGroupLock(id: String) {
        guard let i = aggregateGroups.firstIndex(where: { $0.id == id }) else { return }
        aggregateGroups[i].locked.toggle()
        version += 1
    }

    func setAggregateGroupMember(id: String, item: AudioItem, on: Bool) {
        guard let i = aggregateGroups.firstIndex(where: { $0.id == id }) else { return }
        if on {
            if !aggregateGroups[i].members.contains(item.uid) { aggregateGroups[i].members.append(item.uid) }
        } else {
            aggregateGroups[i].members.removeAll { $0 == item.uid }
            aggregateGroups[i].ratios.removeValue(forKey: item.uid)
            aggregateGroups[i].ratioEnabled.removeAll { $0 == item.uid }
        }
        version += 1
    }

    func groupRatio(id: String, item: AudioItem) -> Double {
        guard let g = aggregateGroups.first(where: { $0.id == id }) else { return 1 }
        return g.ratios[item.uid] ?? 1
    }

    func groupRatioOn(id: String, item: AudioItem) -> Bool {
        guard let g = aggregateGroups.first(where: { $0.id == id }) else { return false }
        return g.ratioEnabled.contains(item.uid)
    }

    private func isGroupActive(_ group: AggregateGroup) -> Bool {
        let online = Set(onlineMembers(of: group).map(\.uid))
        return online.count >= 2 && Set(selectedOutputItems.map(\.uid)) == online
    }

    private func syncGroupToGlobalRatio(_ group: AggregateGroup) {
        guard isGroupActive(group) else { return }
        outputRatios = group.ratios
        ratioDeviceEnabled = Set(group.ratioEnabled)
        setMaster(master)
    }

    func setGroupRatio(id: String, item: AudioItem, _ r: Double) {
        guard let i = aggregateGroups.firstIndex(where: { $0.id == id }) else { return }
        aggregateGroups[i].ratios[item.uid] = r
        if isGroupActive(aggregateGroups[i]) {
            outputRatios[item.uid] = r
            setMaster(master)
        }
        version += 1
    }

    func setGroupRatioOn(id: String, item: AudioItem, _ on: Bool) {
        guard let i = aggregateGroups.firstIndex(where: { $0.id == id }) else { return }
        if on {
            if !aggregateGroups[i].ratioEnabled.contains(item.uid) { aggregateGroups[i].ratioEnabled.append(item.uid) }
        } else {
            aggregateGroups[i].ratioEnabled.removeAll { $0 == item.uid }
        }
        syncGroupToGlobalRatio(aggregateGroups[i])
        version += 1
    }

    /// 勾选该聚合组的在线成员并立即走聚合；至少 2 台才生效
    @discardableResult
    func activateAggregateGroup(_ value: String) -> Bool {
        guard let g = aggregateGroup(for: value) else { return false }
        let members = onlineMembers(of: g)
        guard members.count >= 2 else { return false }
        outputRatios = g.ratios
        ratioDeviceEnabled = Set(g.ratioEnabled)
        selected = Set(members.map(\.uid))
        saveSelection()
        version += 1
        if !g.ratioEnabled.isEmpty { setMaster(master) }
        applyRouting()
        return true
    }

    func setPreferredOutput(_ uid: String) {
        preferredOutputUID = uid
        if aggregateGroup(for: uid) != nil {
            let applied = activateAggregateGroup(uid)
            lastPrefOutPresent = selectedOutputItems.count >= 2
            version += 1
            if !applied, selected.count >= 2 { applyRouting() }
            return
        }
        lastPrefOutPresent = !uid.isEmpty && items.contains { $0.uid == uid && $0.hasOutput }
        guard let d = items.first(where: { $0.uid == uid && $0.hasOutput && !$0.isAggregate }) else { return }
        selected = [d.uid]
        volumeTargetUID = nil
        saveSelection()
        version += 1
        applyRouting()
    }

    func setFallbackOutput(_ uid: String) {
        fallbackOutputUID = uid
        if aggregateGroup(for: uid) != nil, activateAggregateGroup(uid) { version += 1 }
    }

    func reapplyPriorities() {
        lastDeviceUIDs = []
        autoSwitchIfNeeded(items)
    }

    /// 设备插拔时按「首选 → 备选 → 自动记住当前」兜底
    private func autoSwitchIfNeeded(_ devices: [AudioItem]) {
        let uids = Set(devices.map(\.uid))
        guard uids != lastDeviceUIDs else { return }
        lastDeviceUIDs = uids

        if let rid = activeUsageRuleID,
           let rule = usageRules.first(where: { $0.id == rid }),
           !devices.contains(where: { $0.uid == rule.deviceUID && $0.hasOutput }) {
            restoreUsage()
        }

        // 只在首选刚接入/刚断开时动作，避免抢用户手动选择
        let prefInNow = !preferredInputUID.isEmpty && devices.contains { $0.uid == preferredInputUID && $0.hasInput }
        let prefInAppeared = prefInNow && !lastPrefInPresent
        let prefInLost = !prefInNow && lastPrefInPresent
        lastPrefInPresent = prefInNow
        if inputPriorityEnabled {
            if prefInAppeared, let p = devices.first(where: { $0.uid == preferredInputUID && $0.hasInput }),
               defaultInputID != p.id {
                setDefaultInput(p)
            } else if prefInLost, !fallbackInputUID.isEmpty, fallbackInputUID != "auto",
                      let f = devices.first(where: { $0.uid == fallbackInputUID && $0.hasInput }),
                      defaultInputID != f.id {
                setDefaultInput(f)
            }
        }

        let prefGroup = aggregateGroup(for: preferredOutputUID)
        let prefOutNow: Bool
        if let g = prefGroup {
            prefOutNow = onlineMembers(of: g).count >= 2
        } else {
            prefOutNow = !preferredOutputUID.isEmpty &&
                devices.contains { $0.uid == preferredOutputUID && $0.hasOutput }
        }
        let prefOutAppeared = prefOutNow && !lastPrefOutPresent
        let prefOutLost = !prefOutNow && lastPrefOutPresent
        lastPrefOutPresent = prefOutNow
        // 断开首选时只有当前确实在用首选（或它的聚合组）才走备选，避免抢手动选择
        let usingPreferred: Bool = {
            if let g = prefGroup { return Set(selected) == Set(g.members) }
            return selected.count == 1 && selected.contains(preferredOutputUID)
        }()

        if suppressInitialAutoApply {
            suppressInitialAutoApply = false
            return
        }

        guard outputPriorityEnabled else { return }
        if prefOutAppeared {
            // 首选刚接入：即使当前在聚合输出也切到首选设备
            if let g = prefGroup {
                _ = activateAggregateGroup("agg:\(g.id)")
            } else if let p = devices.first(where: { $0.uid == preferredOutputUID && $0.hasOutput && !$0.isAggregate }) {
                selected = [p.uid]
                volumeTargetUID = nil
                saveSelection()
                applyRouting()
            }
        } else if prefOutLost, usingPreferred {
            if let g = aggregateGroup(for: fallbackOutputUID) {
                let online = onlineMembers(of: g).count
                if online >= 2 { _ = activateAggregateGroup("agg:\(g.id)") }
            } else if !fallbackOutputUID.isEmpty, fallbackOutputUID != "auto",
                      let f = devices.first(where: { $0.uid == fallbackOutputUID && $0.hasOutput && !$0.isAggregate }) {
                selected = [f.uid]
                volumeTargetUID = nil
                saveSelection()
                applyRouting()
            }
        }
    }

    /// 残留下来的「全部输出」聚合被系统重新设成默认时，拉回当前单台选择
    private var lastReconcile: CFTimeInterval = 0
    private func reconcileDefaultWithSelection() {
        guard didInitialScan else { return }
        let sel = selectedOutputItems
        guard sel.count == 1, let only = sel.first,
              let cur = items.first(where: { $0.id == defaultOutputID }),
              cur.isAggregate, cur.uid == qinAggregateUID else { return }
        let now = CACurrentMediaTime()
        guard now - lastReconcile > 1.0 else { return }
        lastReconcile = now
        setDefaultOutput(only.id)
    }

    // MARK: 聚合比例

    func ratio(for item: AudioItem) -> Double { outputRatios[item.uid] ?? 1 }

    func setRatio(_ r: Double, for item: AudioItem) {
        outputRatios[item.uid] = max(0, min(1, r))
        version += 1
        setMaster(master)
    }

    func ratioOn(_ item: AudioItem) -> Bool { ratioDeviceEnabled.contains(item.uid) }

    /// 相对权重：启用的最大比例归一成 1.0，未启用的跟随主音量（1.0）
    private func ratioWeights(_ devices: [AudioItem]) -> [String: Double] {
        guard devices.count >= 2 else { return [:] }
        var w: [String: Double] = [:]
        for it in devices {
            // 比例就是聚合总音量的份额：10% 永远是十分之一，不做最大值归一化
            w[it.uid] = ratioDeviceEnabled.contains(it.uid) ? (outputRatios[it.uid] ?? 1) : 1
        }
        return w
    }

    func setRatioOn(_ on: Bool, for item: AudioItem) {
        if on { ratioDeviceEnabled.insert(item.uid) } else { ratioDeviceEnabled.remove(item.uid) }
        version += 1
        setMaster(master)
    }

    // MARK: 延迟

    func delay(for item: AudioItem) -> Double { outputDelays[item.uid] ?? 0 }

    /// 确保测试音走真实的聚合输出，而不是碰巧的默认设备
    func testDelays() {
        guard !delayTesting, selectedOutputItems.count >= 2 else { return }
        delayTesting = true
        delayTestGen += 1
        let gen = delayTestGen
        if let id = ensureAggregateDevice() {
            setDefaultOutput(id)
            if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                NSLog("[琴瑟] delay test route=%@ id=%d", deviceName(id), id)
            }
        }
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.delayTestGen == gen else { return }
            let d = delayTester.play()
            DispatchQueue.main.asyncAfter(deadline: .now() + max(d, 3.2) + 0.1) { [weak self] in
                guard let self, self.delayTestGen == gen else { return }
                self.delayTesting = false
            }
        }
        delayTestWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
    }

    func stopDelayTest() {
        if delayTesting, ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] delay test stopped")
        }
        delayTestGen += 1
        delayTestWork?.cancel()
        delayTestWork = nil
        delayTester.stop()
        delayTesting = false
    }

    func setDelay(_ ms: Double, for item: AudioItem) {
        let v = min(qinDelayLimit, max(-qinDelayLimit, ms.rounded()))
        if v == 0 { outputDelays.removeValue(forKey: item.uid) }
        else { outputDelays[item.uid] = v }
        version += 1
    }

    private var delayWork: DispatchWorkItem?

    /// 拖动时合并写入，避免每一帧都改聚合 composition
    private func scheduleApplyDelays() {
        delayWork?.cancel()
        let delays = outputDelays
        let work = DispatchWorkItem {
            guard let agg = allDeviceIDs().first(where: { deviceUID($0) == qinAggregateUID }) else { return }
            applyAggregateDelays(agg, delays: delays)
        }
        delayWork = work
        audioQueue.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    // MARK: 用途

    private func saveUsageRules() {
        if let d = try? JSONEncoder().encode(usageRules) {
            qinPrefs.set(d, forKey: "qinUsageRules")
        }
    }

    @discardableResult
    func addUsageRule(name: String, kind: String) -> UsageRule {
        let uid = items.first(where: { $0.hasOutput && !$0.isAggregate && $0.uid == currentOutputItem?.uid })?.uid
            ?? items.first(where: { $0.hasOutput && !$0.isAggregate })?.uid ?? ""
        let rule = UsageRule(name: name, deviceUID: uid, appBundleID: "", appName: "", kind: kind)
        usageRules.append(rule)
        applyUsageRule(rule)
        return rule
    }

    func addUsageRule() {
        addUsageRule(name: T("新用途"), kind: "app")
    }

    func removeUsageRule(id: String) {
        usageRules.removeAll { $0.id == id }
        if activeUsageRuleID == id { restoreUsage() }
    }

    func updateUsageRule(_ rule: UsageRule) {
        guard let i = usageRules.firstIndex(where: { $0.id == rule.id }) else { return }
        usageRules[i] = rule
    }

    func setSystemDevice(_ uid: String) {
        systemDeviceUID = uid
        applySystemDevice()
    }

    private func applySystemDevice() {
        guard !systemDeviceUID.isEmpty else { return }
        if aggregateGroup(for: systemDeviceUID) != nil {
            if selectedOutputItems.count < 2 { _ = activateAggregateGroup(systemDeviceUID) }
            if let id = ensureAggregateDevice() {
                setDefaultSystemOutput(id)
                systemOutputID = id
                version += 1
            }
        } else if let d = items.first(where: { $0.uid == systemDeviceUID && $0.hasOutput }) {
            setDefaultSystemOutput(d.id)
            systemOutputID = d.id
            version += 1
        }
    }

    func setMediaDevice(_ uid: String) {
        mediaDeviceUID = uid
        applyMediaDevice()
    }

    private func applyMediaDevice() {
        guard !mediaDeviceUID.isEmpty else { return }
        if aggregateGroup(for: mediaDeviceUID) != nil {
            if selectedOutputItems.count >= 2 { applyRouting() } else { _ = activateAggregateGroup(mediaDeviceUID) }
        } else if let d = items.first(where: { $0.uid == mediaDeviceUID && $0.hasOutput && !$0.isAggregate }) {
            selected = [d.uid]
            volumeTargetUID = nil
            saveSelection()
            setDefaultOutput(d.id)
            version += 1
            syncMaster()
        }
    }

    /// 系统 / 媒体 类用途：立刻把声音指到对应设备
    func applyUsageRule(_ rule: UsageRule) {
        guard rule.enabled else { return }
        if aggregateGroup(for: rule.deviceUID) != nil {
            if selectedOutputItems.count < 2 { _ = activateAggregateGroup(rule.deviceUID) }
            guard selectedOutputItems.count >= 2 else { return }
            switch rule.kind ?? "app" {
            case "system":
                if let id = ensureAggregateDevice() {
                    setDefaultSystemOutput(id)
                    systemOutputID = id
                    version += 1
                }
            case "media":
                applyRouting()
                version += 1
            default:
                break
            }
            return
        }
        guard let dev = items.first(where: { $0.uid == rule.deviceUID && $0.hasOutput && !$0.isAggregate })
        else { return }
        switch rule.kind ?? "app" {
        case "system":
            setDefaultSystemOutput(dev.id)
            systemOutputID = dev.id
            version += 1
        case "media":
            selected = [dev.uid]
            volumeTargetUID = nil
            saveSelection()
            setDefaultOutput(dev.id)
            version += 1
            syncMaster()
        default:
            break
        }
    }

    /// 用当前已选的多台设备建聚合，返回聚合设备 ID（不设默认输出）
    func ensureAggregateDevice() -> AudioDeviceID? {
        let members = selectedOutputItems.map(\.uid)
        guard members.count >= 2 else { return nil }
        let delays = outputDelays
        if let ex = allDeviceIDs().first(where: { deviceUID($0) == qinAggregateUID }) {
            if Set(aggregateMemberUIDs(ex)) == Set(members) {
                applyAggregateDelays(ex, delays: delays)
                return ex
            }
            destroyAggregate(uid: qinAggregateUID)
        }
        let main = selectedOutputItems.first(where: { $0.outVolume })?.uid ?? members.first
        var created = createAggregate(members: members, main: main)
        if created == nil { usleep(200_000); created = createAggregate(members: members, main: main) }
        if let id = created { applyAggregateDelays(id, delays: delays) }
        return created
    }

    /// 指定 App 到前台时切到对应扬声器，离开后恢复
    func handleFrontmost(bundleID: String?) {
        guard let bid = bundleID, !bid.isEmpty, bid != Bundle.main.bundleIdentifier else { return }
        if let rule = usageRules.first(where: { $0.enabled && ($0.kind ?? "app") == "app" && !$0.appBundleID.isEmpty && $0.appBundleID == bid }),
           aggregateGroup(for: rule.deviceUID) != nil || items.contains(where: { $0.uid == rule.deviceUID && $0.hasOutput && !$0.isAggregate }) {
            if activeUsageRuleID == nil {
                usageRestoreUID = items.first(where: { $0.id == defaultOutputID })?.uid
            }
            activeUsageRuleID = rule.id
            if aggregateGroup(for: rule.deviceUID) != nil {
                if selectedOutputItems.count < 2 { _ = activateAggregateGroup(rule.deviceUID) }
                if selectedOutputItems.count >= 2 { applyRouting() }
            } else if let dev = items.first(where: { $0.uid == rule.deviceUID && $0.hasOutput && !$0.isAggregate }),
                      defaultOutputID != dev.id {
                setDefaultOutput(dev.id)
                refresh()
            }
        } else {
            restoreUsage()
        }
    }

    private func restoreUsage() {
        guard activeUsageRuleID != nil else { return }
        activeUsageRuleID = nil
        if let uid = usageRestoreUID,
           let dev = items.first(where: { $0.uid == uid && ($0.hasOutput || $0.isAggregate) }) {
            setDefaultOutput(dev.id)
            refresh()
        } else {
            reapplyPriorities()
        }
        usageRestoreUID = nil
    }

    func isHiddenDevice(_ item: AudioItem) -> Bool {
        // 只按用户在设置里的选择隐藏，不再自动判断“有没有音箱”
        hiddenDeviceUIDs.contains(item.uid)
    }

    func setDeviceHidden(_ item: AudioItem, _ hidden: Bool) {
        if hidden {
            hiddenDeviceUIDs.insert(item.uid)
            shownDeviceUIDs.remove(item.uid)
            // 隐藏即取消选中，避免它继续参与聚合/比例
            if selected.remove(item.uid) != nil {
                saveSelection()
                applyRouting()
            }
        } else {
            shownDeviceUIDs.insert(item.uid)
            hiddenDeviceUIDs.remove(item.uid)
        }
        qinPrefs.set(Array(hiddenDeviceUIDs), forKey: "qinHiddenDevices")
        qinPrefs.set(Array(shownDeviceUIDs), forKey: "qinShownDevices")
        version += 1
    }

    var topVolumeTarget: AudioItem? {
        items.first { $0.uid == volumeTargetUID && $0.outVolume }
    }

    var topVolume: Double {
        if let item = topVolumeTarget { return deviceVolume(item) }
        if selectedOutputItems.count == 1, let d = selectedOutputItems.first, let ddc = d.ddc {
            return ddc.current
        }
        return master
    }

    /// 顶部图标：单选 = 该设备类型图标（不看有没有音量控制）；多选 = 普通扬声器
    var topVolumeSymbol: String {
        let chosen = items.filter { isSelected($0) && !$0.isAggregate }
        if chosen.count == 1 { return audioSymbol(for: chosen[0]) }
        return "speaker.fill"
    }

    /// 菜单栏与收起胶囊共用同一状态：静音 = 斜杠、满格 = 三弧（不分单/多设备）；
    /// 其余单设备显示该设备类型图标，多设备/聚合按音量四档
    var topBarSymbol: String {
        let v = topVolume
        if v < 0.001 { return "speaker.slash.fill" }
        if v >= 0.995 { return "speaker.wave.3.fill" }
        let chosen = items.filter { isSelected($0) && !$0.isAggregate }
        if chosen.count == 1 { return audioSymbol(for: chosen[0]) }
        if v < 0.34 { return "speaker.wave.1.fill" }
        if v < 0.67 { return "speaker.wave.2.fill" }
        return "speaker.wave.3.fill"
    }

    func setTopVolume(_ value: Double) {
        if let item = topVolumeTarget { setDevice(item, value) }
        else if selectedOutputItems.count == 1, let d = selectedOutputItems.first, d.ddc != nil {
            setDevice(d, value)
        } else {
            setMaster(value)
        }
    }

    /// 音量被外部改动（键盘、系统面板）时回调；自己的写入不会重复触发
    var onVolumeChange: ((Double) -> Void)?
    private var didInitialSync = false

    private var syncWork: DispatchWorkItem?

    /// 设备回调会一连来好几次（每台设备各一次），合并成 40ms 内的一次刷新
    private func scheduleSync() {
        syncWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.syncMaster()
            self.version += 1
        }
        syncWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.04, execute: work)
    }

    func syncMaster() {
        let ids = controllableSelection.map { $0.id }
        guard !ids.isEmpty else { return }
        let primaryItem = topVolumeTarget ?? controllableSelection.first
        let primaryID = primaryItem?.id
        let weights = ratioWeights(controllableSelection)
        let primaryRatio = primaryItem.map { weights[$0.uid] ?? 1 } ?? 1
        audioQueue.async { [weak self] in
            var values: [Double] = []
            var cache: [String: Double] = [:]
            for id in ids {
                if let g = getVolume(id, kAudioObjectPropertyScopeOutput) {
                    values.append(Double(g)); cache[vk(id, kAudioObjectPropertyScopeOutput)] = Double(g)
                }
            }
            var primary = values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
            if let pid = primaryID, let g = getVolume(pid, kAudioObjectPropertyScopeOutput) {
                primary = Double(g)
            }
            if primaryRatio > 0.01 { primary = min(1, primary / primaryRatio) }
            DispatchQueue.main.async {
                guard let self, !values.isEmpty else { return }
                self.volumeCache.merge(cache) { _, new in new }
                // 刚写完设备的 0.3s 内，读回值可能还是旧的，别拿它覆盖 UI（否则会弹跳）
                if CACurrentMediaTime() < self.suppressSyncUntil { return }
                let changed = abs(primary - self.master) > 0.001
                if changed && ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] sync override %.3f -> %.3f", self.master, primary)
                }
                self.master = primary
                if primary > 0.001 { self.lastNonZero = primary }
                if self.didInitialSync && changed, CACurrentMediaTime() >= self.suppressVolumePopupUntil {
                    self.onVolumeChange?(primary)
                }
                self.didInitialSync = true
            }
        }
    }

    func setMaster(_ value: Double) {
        let v = max(0, min(1, value))
        suppressSyncUntil = CACurrentMediaTime() + 0.30
        master = v
        if v > 0.001 { lastNonZero = v }
        pendingTarget = v
        let weights = ratioWeights(controllableSelection)
        pendingWrites = controllableSelection.map {
            ($0.id, min(1, v * (weights[$0.uid] ?? 1)))
        }
        if !writeScheduled {
            writeScheduled = true
            audioQueue.asyncAfter(deadline: .now() + 0.012) { [weak self] in self?.flushWrite() }
        }
        version += 1
    }

    /// 后台写设备，主线程只更新 UI；连按会合并成一次写
    private func flushWrite() {
        writeScheduled = false
        guard pendingTarget != nil else { return }
        let writes = pendingWrites
        pendingTarget = nil
        pendingWrites = []
        for (id, v) in writes { setVolume(id, kAudioObjectPropertyScopeOutput, Float(v)) }
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            for (id, v) in writes { self.volumeCache[vk(id, kAudioObjectPropertyScopeOutput)] = v }
        }
    }

    func toggleRatioLock() {
        ratioLocked.toggle()
        qinPrefs.set(ratioLocked, forKey: "ratioLocked")
    }

    /// 写入并确认至少一台受控设备写成功（不读回，避免每次按键多一轮 CoreAudio）
    @discardableResult
    /// 没有可调设备时，音量键退回到控制系统默认输出
    func adjustDefaultOutputVolume(by delta: Double) -> Bool {
        guard let item = items.first(where: {
            $0.id == defaultOutputID && !$0.isAggregate && ($0.outVolume || $0.ddc != nil)
        }) else { return false }
        let v = min(1, max(0, deviceVolume(item) + delta))
        setDevice(item, v)
        return true
    }

    func setMasterVerified(_ value: Double) -> Bool {
        setMaster(value)
        return !controllableSelection.isEmpty
    }

    func setDevice(_ item: AudioItem, _ value: Double, scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeOutput) {
        if scope == kAudioObjectPropertyScopeOutput, let ddc = item.ddc {
            let v = max(0, min(1, value))
            ddc.current = v
            DDCManager.shared.queue.async { ddc.writeVolume(v) }
            version += 1
            return
        }
        // 已交给比例的设备，在面板里锁住，避免拖乱比例
        if scope == kAudioObjectPropertyScopeOutput,
           selectedOutputItems.count >= 2, ratioOn(item) { return }
        let v = Float(max(0, min(1, value)))
        let wrote = setVolume(item.id, scope, v)
        if scope == kAudioObjectPropertyScopeOutput {
            if item.outVolume {
                if wrote { unwritableOutputs.remove(item.uid) }
                else { unwritableOutputs.insert(item.uid) }
            }
            volumeCache[vk(item.id, scope)] = Double(v)
            syncMaster()
        } else if wrote {
            volumeCache[vk(item.id, scope)] = Double(v)
        }
        version += 1
    }

    /// 真正能拖动的输出设备：声明可调，且没在写入时失败过
    func deviceAdjustable(_ item: AudioItem) -> Bool {
        if item.ddc != nil { return true }
        return item.outVolume && item.outAdjustable && !unwritableOutputs.contains(item.uid)
    }

    func deviceVolume(_ item: AudioItem, scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeOutput) -> Double {
        if scope == kAudioObjectPropertyScopeOutput, let ddc = item.ddc { return ddc.current }
        let key = vk(item.id, scope)
        if let v = volumeCache[key] { return v }
        audioQueue.async { [weak self] in
            guard let self, let g = getVolume(item.id, scope) else { return }
            DispatchQueue.main.async {
                self.volumeCache[key] = Double(g)
                self.version += 1
            }
        }
        return 0
    }

    func toggleMute() {
        if master > 0.001 { setMaster(0) } else { setMaster(lastNonZero) }
    }

    private func startBatteryMonitor() {
        refreshBluetoothBatteries(force: true)
        let t = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .utility))
        t.schedule(deadline: .now() + 20, repeating: 20)
        t.setEventHandler { [weak self] in self?.refreshBluetoothBatteries(force: false) }
        t.resume()
        batteryTimer = t
    }

    func refreshBluetoothBatteries(force: Bool = false) {
        guard !batteryFetching else { return }
        let now = CACurrentMediaTime()
        if !force, now - batteryFetchedAt < 5 { return }
        batteryFetchedAt = now
        batteryFetching = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let snap = fetchBluetoothSnapshot()
            DispatchQueue.main.async {
                guard let self else { return }
                self.batteryFetching = false
                if self.bluetoothBatteries != snap.batteries { self.bluetoothBatteries = snap.batteries }
                if self.bluetoothConnectedMACs != snap.connectedMACs { self.bluetoothConnectedMACs = snap.connectedMACs }
                if self.bluetoothConnectedNames != snap.connectedNames { self.bluetoothConnectedNames = snap.connectedNames }
                if self.bluetoothPairedMACs != snap.pairedMACs { self.bluetoothPairedMACs = snap.pairedMACs }
                if self.bluetoothPairedNames != snap.pairedNames { self.bluetoothPairedNames = snap.pairedNames }
                self.mergeKnownDeviceNames(snap.names)
            }
        }
    }

    private func isPlaceholderDeviceName(_ name: String) -> Bool {
        name == "未命名设备" || name == "Unnamed device"
    }

    private func mergeKnownDeviceNames(_ pairs: [String: String]) {
        var next = knownDeviceNames
        var changed = false
        // 清理之前被「未命名设备」占位符写坏的缓存
        for (k, v) in next where isPlaceholderDeviceName(v) {
            next.removeValue(forKey: k)
            changed = true
        }
        for (k, v) in pairs where !k.isEmpty && !v.isEmpty && !isPlaceholderDeviceName(v) && next[k] != v {
            next[k] = v
            changed = true
        }
        guard changed else { return }
        knownDeviceNames = next
        qinPrefs.set(next, forKey: "qinKnownDeviceNames")
    }

    /// 已选但当前不在线的设备，用缓存名（CoreAudio UID 或蓝牙 MAC）显示
    func deviceDisplayName(for uid: String) -> String {
        if let g = aggregateGroup(for: uid) { return g.name }
        if let item = items.first(where: { $0.uid == uid }) { return item.name }
        if let n = knownDeviceNames[uid], !isPlaceholderDeviceName(n) { return n }
        let base = uid
            .replacingOccurrences(of: ":output", with: "")
            .replacingOccurrences(of: ":input", with: "")
        let mac = base.lowercased().filter { $0.isHexDigit }
        if let n = knownDeviceNames[mac], !isPlaceholderDeviceName(n) { return n }
        if let n = knownDeviceNames["name:" + T("未命名设备").lowercased()], !isPlaceholderDeviceName(n) { return n }
        return T("已断开设备")
    }

    /// 按蓝牙地址（CoreAudio UID 里的 MAC）匹配，退回到设备名
    func bluetoothBattery(for item: AudioItem) -> BluetoothBattery? {
        let base = item.uid
            .replacingOccurrences(of: ":output", with: "")
            .replacingOccurrences(of: ":input", with: "")
        let mac = base.lowercased().filter { $0.isHexDigit }
        if let b = bluetoothBatteries[mac] { return b }
        let nk = "name:" + item.name.trimmingCharacters(in: .whitespaces).lowercased()
        return bluetoothBatteries[nk]
    }

    /// 一键修复显示器无声：对显示器音频设备做 44100↔48000 采样率重握手
    func fixDisplayAudio() {
        guard !displayFixing else { return }
        displayFixing = true
        displayFixMessage = nil
        let targets = displayAudioDevices()
        guard !targets.isEmpty else {
            displayFixing = false
            displayFixMessage = T("未找到显示器音频设备")
            return
        }
        audioQueue.async { [weak self] in
            var fixed: [String] = []
            for t in targets where rehandshakeDisplayAudio(t.id) { fixed.append(t.name) }
            DispatchQueue.main.async {
                guard let self else { return }
                self.displayFixing = false
                self.displayFixMessage = fixed.isEmpty
                    ? T("重握手失败，请检查 HDMI 连接")
                    : T("已修复：") + fixed.joined(separator: "、")
                self.refresh()
            }
        }
    }

    var notes: [String] {
        items.filter { $0.hasOutput && !$0.outVolume && $0.ddc == nil }.map(\.name)
    }
}

/// 鼠标当前所在的屏幕（只移动鼠标就会更新，不需要点击）
func screenUnderMouse() -> NSScreen? {
    let p = NSEvent.mouseLocation
    return NSScreen.screens.first(where: { $0.frame.contains(p) })
}

/// 多屏：取前台 App 最前面的正常窗口所在屏幕；没有就退回 NSScreen.main。
/// CGWindow 的坐标原点在主屏左上，NSScreen 在左下，这里统一换算成左上再判断。
func screenForActiveWindow() -> NSScreen? {
    guard let front = NSWorkspace.shared.frontmostApplication else { return NSScreen.main }
    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
    let mainFrame = NSScreen.screens.first(where: { $0.frame.origin == .zero })?.frame
        ?? NSScreen.main?.frame ?? NSScreen.screens.first?.frame ?? .zero
    for w in list {
        guard let pid = w[kCGWindowOwnerPID as String] as? pid_t, pid == front.processIdentifier,
              let layer = w[kCGWindowLayer as String] as? Int, layer == 0,
              let alpha = w[kCGWindowAlpha as String] as? Double, alpha > 0.1,
              let b = w[kCGWindowBounds as String] as? [String: Any],
              let x = b["X"] as? CGFloat, let y = b["Y"] as? CGFloat,
              let width = b["Width"] as? CGFloat, let height = b["Height"] as? CGFloat,
              width >= 240, height >= 160 else { continue }
        let center = CGPoint(x: x + width / 2, y: y + height / 2)
        for s in NSScreen.screens {
            let top = mainFrame.maxY - (s.frame.origin.y + s.frame.height)
            let rect = CGRect(x: s.frame.minX, y: top, width: s.frame.width, height: s.frame.height)
            if rect.contains(center) { return s }
        }
    }
    return NSScreen.main
}

// MARK: - HUD

func cardHeight(for count: Int, inputs: Int = 0, hasFootnote: Bool = false) -> CGFloat {
    var h = 130 + CGFloat(max(count, 1)) * 32
    if inputs > 0 { h += 26 + CGFloat(inputs) * 32 }
    return h
}

struct HUDView: View {
    @Namespace private var rowNS
    @ObservedObject var model: VolumeModel
    var onExpand: () -> Void
    var onSettings: () -> Void

    var body: some View {
        Group {
            if model.expanded { controlPanel } else { CapsuleView(model: model, onExpand: onExpand) }
        }
        .frame(width: 308)
    }

    // MARK: 展开态：控制中心「声音」面板

    private var fg: Color { model.panelDarkText ? Color(red: 0.08, green: 0.09, blue: 0.11) : .white }

    /// 右侧喇叭图标跟随音量档位
    private var levelSymbol: String {
        let v = model.topVolume
        if v < 0.001 { return "speaker.slash.fill" }
        if v < 0.34 { return "speaker.wave.1.fill" }
        if v < 0.67 { return "speaker.wave.2.fill" }
        return "speaker.wave.3.fill"
    }
    private var fgShadow: Color { model.panelDarkText ? .clear : .black.opacity(0.25) }

    private var controlPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("声音")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(fg)
                .shadow(color: fgShadow, radius: 2, y: 0.5)
                .padding(.leading, 15)
                .padding(.top, 17)

            HStack(spacing: 12) {
                Image(systemName: model.topVolumeSymbol)
                    .font(.system(size: 14, weight: .medium))
                    .frame(width: 15, height: 20)
                    .foregroundStyle(fg.opacity(0.85))
                VolumeTrack(showKnob: true, value: model.topVolume, tint: fg, knobColor: fg, trackOpacity: 0.30) { model.setTopVolume($0) }
                    .frame(height: 20)
                Image(systemName: levelSymbol)
                    .font(.system(size: 14))
                    .frame(width: 15, height: 20)
                    .foregroundStyle(fg.opacity(0.85))
            }
            .padding(.horizontal, 15)
            .padding(.top, 4)
            .onHover { model.volumeRowHovering = $0 }

            Rectangle()
                .fill(fg.opacity(0.10))
                .frame(height: 0.5)
                .padding(.horizontal, 15)
                .padding(.top, 12)

            Text(T("输出"))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(fg.opacity(0.45))
                .padding(.leading, 15)
                .padding(.top, 8)
                .padding(.bottom, 4)

            ForEach(model.listedItems) { item in
                DeviceCardRow(model: model, item: item, ns: rowNS)
            }

            if !model.listedInputs.isEmpty {
                Text(T("输入"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(fg.opacity(0.45))
                    .padding(.leading, 15)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                ForEach(model.listedInputs) { item in
                    InputCardRow(model: model, item: item)
                }
            }

            Spacer(minLength: 0)

            Rectangle()
                .fill(fg.opacity(0.10))
                .frame(height: 0.5)
                .padding(.horizontal, 15)
                .offset(y: 4)

            Button {
                onSettings()
            } label: {
                Text("设置")
                    .font(.system(size: 13, weight: .medium))
                    .offset(y: -2)
                    .foregroundStyle(fg.opacity(0.98))
                    .shadow(color: fgShadow, radius: 2, y: 0.5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 15)
                    .frame(height: 46)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(width: 308, height: cardHeight(for: model.listedItems.count, inputs: model.listedInputs.count))
        .animation(.easeOut(duration: 0.18), value: model.panelDarkText)
        .background {
            panelMaterial.clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }

    }

    // QIN_SCRIM 暗底 / QIN_MILK 白雾 / QIN_GLASS clear|regular / QIN_TINT regular 的暗色 tint
    private func env(_ key: String, _ def: Double) -> Double {
        Double(ProcessInfo.processInfo.environment[key] ?? "") ?? def
    }

    private var milkOpacity: Double { env("QIN_MILK", 0) }

    private var panelGlass: Glass { model.panelClear ? .clear : .regular }

    private var panelMaterial: some View {
        GeometryReader { geo in
            let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
            let m = milkOpacity
            ZStack {
                // 原生液态玻璃：实时模糊后方（含窗口/视频），不再截图
                Rectangle()
                    .fill(Color.clear)
                    .glassEffect(panelGlass, in: shape)
                if m > 0 {
                    shape.fill(Color.white.opacity(m))
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private var outerRimGradient: LinearGradient {
        LinearGradient(stops: [
            .init(color: Color(red: 0.72, green: 0.97, blue: 1.00).opacity(0.85), location: 0),
            .init(color: Color(red: 0.55, green: 0.90, blue: 0.96).opacity(0.42), location: 0.20),
            .init(color: Color(red: 0.35, green: 0.72, blue: 0.80).opacity(0.26), location: 0.70),
            .init(color: Color(red: 0.60, green: 0.94, blue: 1.00).opacity(0.50), location: 1)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var innerRimGradient: LinearGradient {
        LinearGradient(stops: [
            .init(color: .white.opacity(0.26), location: 0),
            .init(color: .white.opacity(0.08), location: 0.26),
            .init(color: .black.opacity(0.12), location: 0.78),
            .init(color: .white.opacity(0.14), location: 1)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - 收起态：音量胶囊（图标 + 分段音量条 + 百分比气泡）

/// 只接收 tint 的玻璃底：音量/悬停变化时不重建玻璃，避免出现白色残影
struct CapsuleGlassBackground: View {
    var tint: Double
    var body: some View {
        Capsule(style: .continuous)
            .fill(Color.clear)
            .glassEffect(tint > 0.005 ? .clear.tint(.black.opacity(tint)) : .clear,
                         in: Capsule(style: .continuous))
    }
}

struct CapsuleView: View {
    @ObservedObject var model: VolumeModel
    var onExpand: () -> Void

    private let barStart: CGFloat = 70
    private let barWidth: CGFloat = 215

    private var fg: Color { model.capsuleDarkText ? Color(red: 0.08, green: 0.09, blue: 0.11) : .white }
    private var fgShadow: Color { model.capsuleDarkText ? .clear : .black.opacity(0.30) }

    var body: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(model.capsuleDarkText ? Color.black.opacity(0.12) : Color.clear)
            CapsuleGlassBackground(tint: capsuleTint)
            content
        }
        .frame(width: 308, height: 65.5)
        .clipShape(Capsule(style: .continuous))
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(model.capsuleDarkText ? Color.black.opacity(0.16) : Color.white.opacity(0.10),
                              lineWidth: 0.8)
        }
    }

    private var content: some View {
        ZStack(alignment: .topLeading) {
            Button(action: onExpand) {
                Image(systemName: capsuleSymbol)
                    .font(.system(size: 30, weight: .regular))
                    .foregroundStyle(fg.opacity(0.96))
                    .shadow(color: fgShadow, radius: 2.5, y: 0.5)
                    .frame(width: 42, height: 42)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(x: 31, y: 32.75)
            .help(T("选择输出设备"))

            if model.capsuleHovering {
                // 悬停：合成一条连续滑杆，可拖
                VolumeTrack(showKnob: true, value: model.topVolume, tint: fg, knobColor: fg, trackOpacity: 0.28) { model.setTopVolume($0) }
                    .frame(width: barWidth, height: 18)
                    .position(x: barStart + barWidth / 2, y: 32.75)
                .transition(.opacity)
            } else {
                SegmentedVolumeBar(value: model.topVolume, segments: 16, color: fg) { model.setTopVolume($0) }
                    .frame(width: barWidth, height: 18)
                    .position(x: barStart + barWidth / 2, y: 33)
                    .animation(nil, value: model.topVolume)
                    .transition(.opacity)
            }

            percentBubble
                .position(x: bubbleX, y: 15.5)
                .animation(nil, value: model.topVolume)

                .opacity(model.capsuleHovering ? 0 : 1)
                .animation(.easeOut(duration: 0.12), value: model.capsuleHovering)

            Button(action: onExpand) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(fg.opacity(0.65))
                    .frame(width: 22, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(x: 274, y: 48)
            .opacity(model.capsuleHovering || ProcessInfo.processInfo.environment["QIN_HOVER"] == "1" ? 1 : 0)
            .animation(.easeOut(duration: 0.15), value: model.capsuleHovering)
            .help(T("选择输出设备"))
        }
        .frame(width: 308, height: 65.5)
        .opacity(model.capsuleContentOpacity)
        .animation(.easeInOut(duration: 0.18), value: model.capsuleContentOpacity)
    }

    /// 与菜单栏、展开面板共用同一状态：单输出显示设备图标，多输出按音量四档
    private var capsuleSymbol: String { model.topBarSymbol }


    /// 胶囊固定高透（不提供磨砂）
    private var capsuleTint: Double {
        model.capsulePendingValid
            ? max(model.capsuleSessionTint, model.capsulePendingTint)
            : model.capsuleSessionTint
    }

    /// 平时清透；悬停只是压深一点（不换磨砂材质），看得清就行
    private var capsuleGlass: Glass {
        model.capsuleHovering
            ? .clear.tint(.black.opacity(0.26))
            : .clear.tint(.white.opacity(0.05))
    }


    /// 与面板一致：只有被遮挡（采样非 0）时才压深
    private var capsuleScrim: Double {
        if let raw = ProcessInfo.processInfo.environment["QIN_SCRIM"], let v = Double(raw) { return v }
        let l = max(model.backdropLuminance, 0.001)
        return min(0.55, max(0, 1 - 0.46 / l))
    }

    private var bubbleX: CGFloat {
        min(barStart + barWidth - 16, max(barStart + 16, barStart + 7 + (barWidth - 14) * CGFloat(model.topVolume)))
    }

    private var percentBubble: some View {
        Text("\(Int((model.topVolume * 100).rounded()))%")
            .font(.system(size: 9.5, weight: .semibold))
            .foregroundStyle(fg)
            .shadow(color: fgShadow, radius: 2.5, y: 0.5)
            .allowsHitTesting(false)
    }
}

/// 圆角矩形 + 底部小三角，一次成型的单一轮廓（避免两层叠加出现接缝）
struct BubbleShape: Shape {
    static let tailWidth: CGFloat = 7
    static let tailHeight: CGFloat = 3.5
    var cornerRadius: CGFloat = 8

    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY,
                          width: rect.width, height: max(1, rect.height - Self.tailHeight))
        var path = Path(roundedRect: body, cornerRadius: min(cornerRadius, body.height / 2))
        let cx = rect.midX
        var tail = Path()
        tail.move(to: CGPoint(x: cx - Self.tailWidth / 2, y: body.maxY - 0.5))
        tail.addLine(to: CGPoint(x: cx, y: rect.maxY))
        tail.addLine(to: CGPoint(x: cx + Self.tailWidth / 2, y: body.maxY - 0.5))
        tail.closeSubpath()
        path.addPath(tail)
        return path
    }
}

struct TriangleDown: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct SegmentedVolumeBar: View {
    private func opacity(_ i: Int, whole: Int, frac: Double) -> Double {
        if i < whole { return 0.95 }
        if i == whole { return 0.18 + 0.77 * frac }
        return 0.18
    }

    var value: Double
    var segments: Int = 16
    var color: Color = .white
    var onChange: (Double) -> Void

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 1
            let w = max(2, (geo.size.width - gap * CGFloat(segments - 1)) / CGFloat(segments))
            let exact = value * Double(segments)
            let whole = Int(exact)
            let frac = exact - Double(whole)
            HStack(spacing: gap) {
                ForEach(0..<segments, id: \.self) { i in
                    // 只有整条的两个外端是圆的，中间保持方角
                    UnevenRoundedRectangle(cornerRadii: .init(
                        topLeading: i == 0 ? 2 : 0,
                        bottomLeading: i == 0 ? 2 : 0,
                        bottomTrailing: i == segments - 1 ? 2 : 0,
                        topTrailing: i == segments - 1 ? 2 : 0
                    ), style: .continuous)
                        .fill(color.opacity(opacity(i, whole: whole, frac: frac)))
                        .frame(width: w, height: 4)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        let t = Double(v.location.x / max(geo.size.width, 1))
                        onChange(min(1, max(0, t)))
                    }
            )

        }
    }
}

struct InputCardRow: View {
    @ObservedObject var model: VolumeModel
    let item: AudioItem

    private var fg: Color { model.panelDarkText ? Color(red: 0.08, green: 0.09, blue: 0.11) : .white }
    private var selected: Bool { item.id == model.defaultInputID }

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(selected ? Color.white : fg.opacity(0.20))
                    .frame(width: 24, height: 24)
                Image(systemName: "mic.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(selected ? Color.blue : fg.opacity(0.95))
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(item.name)
                    .font(.system(size: 13))
                    .foregroundStyle(fg.opacity(0.98))
                    .lineLimit(1)
                    .truncationMode(.middle)
                if let b = model.bluetoothBattery(for: item) {
                    Text(batteryText(b))
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(fg.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .help(batteryText(b))
                }
            }
            Spacer(minLength: 0)
            if item.inVolume {
                VolumeTrack(showKnob: true,
                            value: model.deviceVolume(item, scope: kAudioObjectPropertyScopeInput),
                            compact: true, tint: fg, knobColor: fg, trackOpacity: 0.25) {
                    model.setDevice(item, $0, scope: kAudioObjectPropertyScopeInput)
                }
                .frame(width: 92, height: 16)
            } else {
                VolumeTrack(showKnob: false, showFill: false, value: 0, compact: true,
                            tint: fg.opacity(0.5), knobColor: fg, trackOpacity: 0.10) { _ in }
                    .frame(width: 92, height: 16)
                    .allowsHitTesting(false)
            }
        }
        .padding(.leading, 15)
        .padding(.trailing, 15)
        .frame(height: 32)
        .contentShape(Rectangle())
        .onTapGesture { model.setDefaultInput(item, manual: true) }
    }
}

struct DeviceCardRow: View {
    @ObservedObject var model: VolumeModel
    let item: AudioItem
    var ns: Namespace.ID

    private var selected: Bool { model.isSelected(item) }
    private var adjustable: Bool { model.deviceAdjustable(item) }
    private var ratioLocked: Bool {
        item.outVolume && model.selectedOutputItems.count >= 2 && model.ratioOn(item)
    }
    private var fg: Color { model.panelDarkText ? Color(red: 0.08, green: 0.09, blue: 0.11) : .white }
    private var fgShadow: Color { model.panelDarkText ? .clear : .black.opacity(0.25) }

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 11) {
                ZStack {
                    Circle()
                        .fill(selected ? Color.white : fg.opacity(0.26))
                        .frame(width: 24, height: 24)
                    Image(systemName: symbol)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(selected ? Color.blue : fg.opacity(0.96))
                }

                VStack(alignment: .leading, spacing: 0) {
                    Text(item.name)
                        .font(.system(size: 13))
                        .foregroundStyle(fg.opacity(0.98))
                        .shadow(color: fgShadow, radius: 2, y: 0.5)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    if let b = model.bluetoothBattery(for: item) {
                        Text(batteryText(b))
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(fg.opacity(0.62))
                            .shadow(color: fgShadow, radius: 2, y: 0.5)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .help(batteryText(b))
                    }
                }

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
            .onTapGesture { model.activate(item) }

            if adjustable {
                if ratioLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(fg.opacity(0.55))
                        .frame(width: 10)
                }
                VolumeTrack(showKnob: true, value: model.deviceVolume(item), compact: true,
                            tint: fg, knobColor: fg, trackOpacity: 0.25) { model.setDevice(item, $0) }
                    .frame(width: ratioLocked ? 82 : 92, height: 16)
                    .opacity(ratioLocked ? 0.45 : 1)
                    .allowsHitTesting(!ratioLocked)
            } else {
                // 调不了的设备：整行照常，槽和其他设备一样清楚，但没有圆钮、不可拖动
                VolumeTrack(showKnob: false, showFill: false, value: 0, compact: true,
                            tint: fg, knobColor: fg, trackOpacity: 0.25) { _ in }
                    .frame(width: 92, height: 16)
                    .allowsHitTesting(false)
            }
        }
        .padding(.leading, 15)
        .padding(.trailing, 15)
        .frame(height: 32)
        .onHover { inside in
            if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                NSLog("[琴瑟] row hover %@ %d", item.name, inside ? 1 : 0)
            }
            if inside { model.hoveredUID = item.uid }
            else if model.hoveredUID == item.uid { model.hoveredUID = nil }
        }
    }

    private var symbol: String {
        // 默认输入设备就是麦克风：显示麦克风图标
        if item.hasInput && item.id == model.defaultInputID { return "mic.fill" }
        return audioSymbol(for: item)
    }
}

struct SpeakerGlyph: View {
    var muted: Bool
    var color: Color = .white

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let sx = w / 34.0
            let sy = h / 23.5
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: -0.5 * sx, y: 9.25 * sy))
                    p.addLine(to: CGPoint(x: 15 * sx, y: 1.25 * sy))
                    p.addLine(to: CGPoint(x: 15 * sx, y: 22.25 * sy))
                    p.addLine(to: CGPoint(x: -0.5 * sx, y: 17.25 * sy))
                    p.closeSubpath()
                }
                .fill(color)

                if !muted {
                    ForEach(0..<3, id: \.self) { i in
                        let r = CGFloat([6.9, 12.5, 18.25][i])
                        let a = [47.0, 41.0, 38.0][i]
                        Path { p in
                            p.addArc(center: CGPoint(x: 15 * sx, y: 11.75 * sy),
                                     radius: r * sx,
                                     startAngle: .degrees(-a),
                                     endAngle: .degrees(a),
                                     clockwise: false)
                        }
                        .stroke(color, style: StrokeStyle(lineWidth: 2 * sx, lineCap: .round))
                    }
                }
            }
        }
    }
}

struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = material
        v.blendingMode = .behindWindow
        v.state = .active
        v.isEmphasized = false
        return v
    }
    func updateNSView(_ v: NSVisualEffectView, context: Context) { v.material = material }
}

struct GlassCapsule: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(
                        LinearGradient(stops: [
                            .init(color: .white.opacity(0.85), location: 0),
                            .init(color: .white.opacity(0.34), location: 0.18),
                            .init(color: .white.opacity(0.18), location: 0.68),
                            .init(color: .white.opacity(0.38), location: 1)
                        ], startPoint: .top, endPoint: .bottom),
                        lineWidth: 0.9
                    )
                    .allowsHitTesting(false)
            )
    }
}

struct VolumeTrack: View {
    var showKnob: Bool = true
    var showFill: Bool = true
    var value: Double
    var compact = false
    var tint: Color = .white
    var knobColor: Color = .white
    var trackOpacity: Double = 0.15
    var onChange: (Double) -> Void

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let trackHeight = compact ? 2.5 : 5.0
            let knob = compact ? 10.0 : 16.0
            let knobH: CGFloat = compact ? 9 : 11
            // 圆钮中心只能在 [knob/2, w-knob/2] 之间走，两端才真正到 0 / 100
            let inset = knob / 2
            let usable = max(w - knob, 1)
            let fill = inset + min(1, max(0, value)) * usable
            ZStack(alignment: .leading) {
                Capsule(style: .continuous).fill((tint == .white ? Color.white : Color.black).opacity(trackOpacity)).frame(height: trackHeight)
                Capsule(style: .continuous).fill(tint).frame(width: max(trackHeight, fill), height: trackHeight)
                    .opacity(showFill ? 1 : 0)
                RoundedRectangle(cornerRadius: knobH * 0.38, style: .continuous)
                    .fill(knobColor)
                    .frame(width: knob, height: knobH)
                    .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
                    .offset(x: fill - knob / 2)
                    .opacity(showKnob ? 1 : 0)
                    .animation(.easeOut(duration: 0.12), value: showKnob)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        let f = min(1, max(0, (g.location.x - inset) / usable))
                        onChange(Double(f))
                    }
            )
        }
    }
}

private func delayAppendLE(_ data: inout Data, _ v: UInt32) {
    data.append(UInt8(v & 0xff))
    data.append(UInt8((v >> 8) & 0xff))
    data.append(UInt8((v >> 16) & 0xff))
    data.append(UInt8((v >> 24) & 0xff))
}

private func delayAppendLE16(_ data: inout Data, _ v: UInt16) {
    data.append(UInt8(v & 0xff))
    data.append(UInt8((v >> 8) & 0xff))
}

/// 三声测试音：走当前默认输出（也就是聚合），用来听两台设备是否对齐
final class DelayTestPlayer {
    private var player: AVAudioPlayer?

    @discardableResult
    func play() -> Double {
        guard let data = Self.clickWav() else { return 0 }
        player = try? AVAudioPlayer(data: data)
        player?.volume = 0.75
        player?.prepareToPlay()
        player?.play()
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] delay test duration=%.2f playing=%d", player?.duration ?? -1, player?.isPlaying == true ? 1 : 0)
        }
        return player?.duration ?? 0
    }

    func stop() {
        player?.stop()
        player = nil
    }

    private static func clickWav() -> Data? {
        let sr = 48_000, channels = 2
        let interval = 0.5
        let clicks = 8
        let total = Int(Double(sr) * (Double(clicks) * interval + 0.2))
        var pcm = [Int16](repeating: 0, count: total * channels)
        for k in 0..<clicks {
            let s0 = Int(Double(k) * interval * Double(sr))
            let n = Int(0.006 * Double(sr))
            for i in 0..<n where s0 + i < total {
                let t = Double(i) / Double(sr)
                let v = sin(2 * .pi * 2200 * t) * exp(-t * 420) * 0.65
                let s = Int16(max(-1, min(1, v)) * 32767)
                pcm[(s0 + i) * 2] = s
                pcm[(s0 + i) * 2 + 1] = s
            }
        }
        var body = Data(capacity: pcm.count * 2)
        for s in pcm {
            let u = UInt16(bitPattern: s)
            body.append(UInt8(u & 0xff))
            body.append(UInt8((u >> 8) & 0xff))
        }
        var d = Data()
        d.append(contentsOf: Array("RIFF".utf8))
        delayAppendLE(&d, UInt32(36 + body.count))
        d.append(contentsOf: Array("WAVE".utf8))
        d.append(contentsOf: Array("fmt ".utf8))
        delayAppendLE(&d, 16)
        delayAppendLE16(&d, 1)
        delayAppendLE16(&d, UInt16(channels))
        delayAppendLE(&d, UInt32(sr))
        delayAppendLE(&d, UInt32(sr * channels * 2))
        delayAppendLE16(&d, UInt16(channels * 2))
        delayAppendLE16(&d, 16)
        d.append(contentsOf: Array("data".utf8))
        delayAppendLE(&d, UInt32(body.count))
        d.append(body)
        return d
    }
}

let delayTester = DelayTestPlayer()

final class DelayTrackNSView: NSView {
    var value: Double = 0
    var onChange: ((Double) -> Void)?
    private(set) var isDragging = false
    private var startValue: Double = 0
    private var startX: CGFloat = 0
    private var fineMode = false

    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        let knobW: CGFloat = 14, knobH: CGFloat = 12
        let inset = knobW / 2
        let usable = max(bounds.width - knobW, 1)
        let f = min(1, max(0, (value + qinDelayLimit) / (qinDelayLimit * 2)))
        NSColor.white.withAlphaComponent(0.22).setFill()
        NSBezierPath(roundedRect: NSRect(x: inset, y: (bounds.height - 2.5) / 2,
                                         width: usable, height: 2.5),
                     xRadius: 1.25, yRadius: 1.25).fill()
        NSColor.white.setFill()
        NSBezierPath(roundedRect: NSRect(x: inset + CGFloat(f) * usable - knobW / 2,
                                         y: (bounds.height - knobH) / 2,
                                         width: knobW, height: knobH),
                     xRadius: 4.5, yRadius: 4.5).fill()
    }

    private func value(atX x: CGFloat) -> Double {
        let inset: CGFloat = 7
        let usable = max(bounds.width - 14, 1)
        let f = min(1, max(0, (x - inset) / usable))
        return (Double(f) * qinDelayLimit * 2 - qinDelayLimit).rounded()
    }

    // 普通拖动 = 跟手；按住 Option = 1ms/pt 精调，点数值也能直接输入
    override func mouseDown(with event: NSEvent) {
        isDragging = true
        let p = convert(event.locationInWindow, from: nil)
        fineMode = event.modifierFlags.contains(.option)
        startValue = value
        startX = p.x
        if !fineMode {
            let v = value(atX: p.x)
            value = v
            onChange?(v)
            needsDisplay = true
        }
    }

    override func mouseDragged(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        let raw = fineMode ? startValue + Double(p.x - startX) : value(atX: p.x)
        let v = min(qinDelayLimit, max(-qinDelayLimit, raw)).rounded()
        if v != value {
            value = v
            onChange?(v)
            needsDisplay = true
        }
    }

    override func mouseUp(with event: NSEvent) {
        isDragging = false
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .pointingHand)
    }
}

struct DelayTrack: NSViewRepresentable {
    var value: Double
    var onChange: (Double) -> Void

    func makeNSView(context: Context) -> DelayTrackNSView {
        let v = DelayTrackNSView()
        v.value = value
        v.onChange = onChange
        return v
    }

    func updateNSView(_ v: DelayTrackNSView, context: Context) {
        v.onChange = onChange
        if !v.isDragging { v.value = value }
        v.needsDisplay = true
    }
}

private final class DelayFieldState: ObservableObject {
    @Published var text: String
    init(_ text: String = "") { self.text = text }
}

/// 延迟数值：点一下可以直接输入，「ms」只是后缀。回车或失焦生效。
struct DelayValueField: View {
    @ObservedObject var model: VolumeModel
    let item: AudioItem

    @StateObject private var state: DelayFieldState
    @FocusState private var focused: Bool

    private var value: Double { model.delay(for: item) }

    init(model: VolumeModel, item: AudioItem) {
        self.model = model
        self.item = item
        let n = Int(model.delay(for: item))
        _state = StateObject(wrappedValue: DelayFieldState(n > 0 ? "+\(n)" : "\(n)"))
    }

    var body: some View {
        HStack(spacing: 2) {
            TextField("", text: $state.text)
                .textFieldStyle(.plain)
                .font(.system(size: 11).monospacedDigit())
                .multilineTextAlignment(.trailing)
                .focused($focused)
                .onSubmit { commit() }
                .onChange(of: focused) { on in
                    if on {
                        state.text = display(value)
                        DispatchQueue.main.async {
                            NSApp.sendAction(#selector(NSText.selectAll(_:)), to: nil, from: nil)
                        }
                    } else {
                        commit()
                    }
                }
                .onChange(of: value) { v in
                    if !focused { state.text = display(v) }
                }
                .onAppear {
                    state.text = display(value)
                    // 设置窗口打开时 AppKit 会自动聚焦第一个文本框；延迟输入框不该抢焦点
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        if focused { focused = false }
                    }
                }
            Text("ms")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 4)
        .frame(width: 64, height: 18, alignment: .trailing)
        .background {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.white.opacity(focused ? 0.12 : 0.07))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(Color.white.opacity(focused ? 0.30 : 0), lineWidth: 0.8)
        }
        .help(T("点击手动填写延迟"))
    }

    private func display(_ ms: Double) -> String {
        let n = Int(ms)
        return n > 0 ? "+\(n)" : "\(n)"
    }

    private func commit() {
        let cleaned = state.text
            .replacingOccurrences(of: "ms", with: "")
            .replacingOccurrences(of: "毫秒", with: "")
            .replacingOccurrences(of: "−", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let raw = Double(cleaned) {
            let v = min(qinDelayLimit, max(-qinDelayLimit, raw.rounded()))
            model.setDelay(v, for: item)
            state.text = display(v)
        } else {
            state.text = display(value)
        }
        if focused { focused = false }
    }
}

// MARK: - Panel

final class HUDPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

func themeAppearance(_ theme: String) -> NSAppearance? {
    NSAppearance(named: .darkAqua)
}

final class HUDController: NSObject, NSWindowDelegate {
    var onOpenSettings: (() -> Void)?
    private var lastStatusRect: NSRect?

    func refreshAppearance() {
        guard let p = panel else { return }
        let appearance = themeAppearance(model.settingsTheme)
        p.appearance = appearance
        p.contentView?.appearance = appearance
    }

    /// 蓝牙设备接入/断开后面板行数变化，打开期间同步调整窗口高度
    func refitPanelIfNeeded() {
        guard let p = panel, p.isVisible else { return }
        let size = desiredSize()
        if abs(p.frame.width - size.width) > 0.5 || abs(p.frame.height - size.height) > 0.5 {
            var f = p.frame
            let top = f.maxY
            f.size = size
            f.origin.y = top - size.height
            p.setFrame(f, display: true, animate: false)
            if model.expanded { applyShape() }
        }
    }
    let model = VolumeModel()
    private var panel: HUDPanel?
    var isPanelShowing: Bool { panel?.isVisible == true }
    private var currentScreen: NSScreen?
    private var outsideMonitor: Any?
    private var hoverTimer: Timer?
    private var capsuleHideWork: DispatchWorkItem?
    private var fadeOutWork: DispatchWorkItem?
    private var batteryVisibleTimer: DispatchSourceTimer?
    private var deviceVisibleTimer: DispatchSourceTimer?
    private var autoHideArmed = false

    var isVisible: Bool { panel?.isVisible ?? false }

    override init() {
        super.init()
        // 不监听 didResignActive：非激活面板一 makeKey 就会触发它，面板刚显示就被藏起来
    }

    @objc private func appResigned() {
        if ProcessInfo.processInfo.environment["QIN_FORCE_MAIN"] == "1" { return }
        hide(immediate: true)
    }

    func desiredSize() -> NSSize {
        let height = model.expanded ? cardHeight(for: model.listedItems.count, inputs: model.listedInputs.count) : 65.5
        return NSSize(width: 308, height: height)
    }

    private func applyShape() {
        guard let p = panel, let fx = p.contentView as? NSVisualEffectView else { return }
        fx.layer?.cornerRadius = model.expanded ? 20 : 32.75
        fx.layer?.masksToBounds = true
    }

    func toggle(relativeTo button: NSStatusBarButton) {
        if isVisible { hide() } else { show(relativeTo: button, captureBackdrop: false) }
    }

    /// 点状态栏图标：永远给完整面板
    func togglePanel(relativeTo button: NSStatusBarButton) {
        if isVisible && model.expanded { hide(); return }
        autoHideArmed = false
        model.frosted = true          // 点击打开：磨砂
        model.expanded = true
        show(relativeTo: button)
    }

    /// 按音量键时弹完整面板（和点击同一套外观），不抢焦点，过一会儿自己收
    func showCapsule(relativeTo button: NSStatusBarButton?) {
        autoHideArmed = true
        model.frosted = false         // 按键弹出：高透
        if isVisible && !model.expanded {
            // 多屏：胶囊已经开着但前台窗口换了屏幕时，跟着挪过去
            keepCapsuleOnActiveScreen()
            // 正在淡出时再按音量键：立即拉回，不要把这次按键吞掉
            fadeOutWork?.cancel()
            fadeOutWork = nil
            model.capsuleContentOpacity = 1
            panel?.alphaValue = 1
            scheduleCapsuleHide(after: model.capsuleSeconds)
            return
        }
        model.expanded = false
        // 胶囊要拿 key，玻璃才会按 active 状态渲染；设置窗由 delegate 保护不关
        show(relativeTo: button, captureBackdrop: false, takeFocus: true,
             preferredScreen: screenUnderMouse())
        scheduleCapsuleHide(after: model.capsuleSeconds)
    }

    private func keepCapsuleOnActiveScreen() {
        guard let p = panel, p.isVisible, !model.expanded,
              let s = screenUnderMouse() ?? screenForActiveWindow() else { return }
        let size = desiredSize()
        let f = NSRect(x: s.visibleFrame.maxX - size.width - 10,
                       y: s.visibleFrame.maxY - 4 - size.height,
                       width: size.width, height: size.height)
        if abs(p.frame.origin.x - f.origin.x) > 0.5 || abs(p.frame.origin.y - f.origin.y) > 0.5 {
            p.setFrame(f, display: true, animate: false)
            currentScreen = s
            probeCapsule(frame: f, screen: s)
        }
    }

    private func scheduleCapsuleHide(after delay: TimeInterval) {
        capsuleHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            // 鼠标停在面板/胶囊上（正在调节）就不收；离开后 0.6s 再收
            if self.model.capsuleHovering { return }
            if let p = self.panel, p.isVisible, p.frame.contains(NSEvent.mouseLocation) {
                self.scheduleCapsuleHide(after: 0.6)
                return
            }
            self.hide()
        }
        capsuleHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    /// 面板/胶囊打开期间加快监听：设备列表 0.6s 一刷（蓝牙断开/接入尽快反映），电量 2s 一刷
    private func startBatteryVisibleRefresh() {
        batteryVisibleTimer?.cancel()
        let bt = DispatchSource.makeTimerSource(queue: .main)
        bt.schedule(deadline: .now() + 0.4, repeating: 0.6)
        bt.setEventHandler { [weak self] in
            self?.model.refreshBluetoothBatteries(force: true)
        }
        bt.resume()
        batteryVisibleTimer = bt

        deviceVisibleTimer?.cancel()
        let dt = DispatchSource.makeTimerSource(queue: .main)
        dt.schedule(deadline: .now() + 0.15, repeating: 0.3)
        dt.setEventHandler { [weak self] in
            self?.model.refresh()
        }
        dt.resume()
        deviceVisibleTimer = dt
    }

    private func stopBatteryVisibleRefresh() {
        batteryVisibleTimer?.cancel()
        batteryVisibleTimer = nil
        deviceVisibleTimer?.cancel()
        deviceVisibleTimer = nil
    }

    func show(relativeTo button: NSStatusBarButton?, captureBackdrop: Bool = true, takeFocus: Bool = true,
              preferredScreen: NSScreen? = nil) {
        model.refresh()
        model.refreshBluetoothBatteries(force: true)
        startBatteryVisibleRefresh()
        let size = desiredSize()
        let p = panel ?? makePanel()
        panel = p

        // 状态栏图标被折叠/菜单栏重建时 button.window 可能为 nil，不能因此不显示面板
        let buttonWindow = button?.window
        var screenRect: NSRect
        if let bw = buttonWindow, let button {
            let rectInWindow = button.convert(button.bounds, to: nil)
            screenRect = bw.convertToScreen(rectInWindow)
            lastStatusRect = screenRect
        } else if let last = lastStatusRect {
            // 状态栏窗口暂时拿不到时，用上次记住的图标位置，面板仍然出现在图标下方
            screenRect = last
        } else {
            let f = NSScreen.screens.first?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
            screenRect = NSRect(x: f.maxX - 30, y: f.maxY, width: 22, height: 22)
        }
        // 以鼠标所在屏幕为准，避免停用的副屏把面板放到屏幕外
        let mouse = NSEvent.mouseLocation
        let screen = (ProcessInfo.processInfo.environment["QIN_FORCE_MAIN"] == "1" ? NSScreen.screens.first : nil)
            ?? preferredScreen
            ?? buttonWindow?.screen
            ?? NSScreen.screens.first(where: { $0.frame.contains(mouse) })
            ?? NSScreen.screens.first
        var x = screenRect.midX - size.width / 2
        var top = screenRect.minY - 4
        if let s = screen {
            x = min(max(x, s.visibleFrame.minX + 8), s.visibleFrame.maxX - size.width - 8)
            // 状态栏图标位置不可靠时（休眠副屏等），退回屏幕右上角
            if !s.frame.contains(NSPoint(x: x, y: top - size.height)) {
                x = s.visibleFrame.maxX - size.width - 10
                top = s.visibleFrame.maxY - 4
            }
        }
        var forcedCG: CGPoint? = nil
        if let at = ProcessInfo.processInfo.environment["QIN_AT"] {
            let parts = at.split(separator: ",").compactMap { Double($0) }
            if parts.count == 2 { forcedCG = CGPoint(x: parts[0], y: parts[1]) }
        }
        currentScreen = screen
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] panel screen=%@ mouse=%@", NSStringFromRect(screen?.frame ?? .zero), NSStringFromPoint(mouse))
        }

        // 收起态（缩略图）固定贴屏幕右上角，不跟状态栏图标位置走
        if !model.expanded {
            if let s = screen {
                x = s.visibleFrame.maxX - size.width - 10
                top = s.visibleFrame.maxY - 4
            } else {
                x -= 9
                top -= 4
            }
        }
        var frame = NSRect(x: x, y: top - size.height, width: size.width, height: size.height)
        if let cg = forcedCG, let s = screen {
            frame.origin = NSPoint(x: cg.x, y: s.frame.maxY - cg.y - size.height)
        }
        p.setFrame(frame, display: true)
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] panelFrame=%@ expanded=%d button=%@", NSStringFromRect(frame), model.expanded ? 1 : 0, NSStringFromRect(screenRect))
        }
        fadeOutWork?.cancel()
        fadeOutWork = nil
        model.capsuleContentOpacity = 1
        // 新弹出时从透明淡入；已经可见（连按/中途回弹）就直接回到不透明
        let wasVisible = p.isVisible && p.alphaValue > 0.02
        if !wasVisible { p.alphaValue = 0 }
        p.orderFrontRegardless()
        if !model.expanded { probeCapsule(frame: frame, screen: screen) }
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.16
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            p.animator().alphaValue = 1
        }
        // 只有完整面板才拿键盘焦点；缩略图只当提示，不打断当前 App
        if takeFocus { p.makeKey() }
        self.installOutsideMonitor()
        guard captureBackdrop, ProcessInfo.processInfo.environment["QIN_BAK"] == "1" else {
            model.backdropLuminance = 0   // 按键弹出的缩略图不压深，保持清透
            return
        }
        let captureFrame = backdropCaptureRect(for: frame)
        let captureScreen = screen ?? NSScreen.screens.first
        backdropTask?.cancel()
        backdropTask = Task { [weak self] in
            var sample: BackdropSample? = nil
            if let captureScreen {
                sample = await BackdropCapture.capture(frame: captureFrame, probeRect: frame, wantCapsuleImage: true, screen: captureScreen)
            }
            await MainActor.run {
                guard let self, !Task.isCancelled else { return }
                self.model.backdrop = sample?.image
                self.model.backdropIsLight = sample?.isLight ?? false
                self.model.backdropCovered = sample?.covered ?? false
                self.model.backdropMean = sample?.surfaceMean ?? 0.3
                self.model.backdropBright = sample?.surfaceBright ?? 0
                self.model.backdropLuminance = sample?.surfaceLuminance ?? 0.70
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] surfaceLuminance=%.3f mean=%.2f bright=%.2f", sample?.surfaceLuminance ?? -1, sample?.surfaceMean ?? -1, sample?.surfaceBright ?? -1)
                    if let img = sample?.image, let tiff = img.tiffRepresentation,
                       let rep = NSBitmapImageRep(data: tiff),
                       let png = rep.representation(using: .png, properties: [:]) {
                        try? png.write(to: URL(fileURLWithPath: "/tmp/qin_backdrop.png"))
                    }
                }
            }
        }
    }

    func showAtTestPoint() {
        model.refresh()
        model.expanded = (ProcessInfo.processInfo.environment["QIN_CAP"] != "1")
        let size = desiredSize()
        let p = panel ?? makePanel()
        panel = p
        if let at = ProcessInfo.processInfo.environment["QIN_AT"] {
            let parts = at.split(separator: ",").compactMap { Double($0) }
            if parts.count == 2, let sc = NSScreen.screens.first {
                p.setFrame(NSRect(x: parts[0], y: sc.frame.maxY - parts[1] - size.height,
                                  width: size.width, height: size.height), display: true)
            }
        } else {
            p.setFrame(NSRect(x: 1580, y: 300, width: size.width, height: size.height), display: true)
        }
        p.orderFrontRegardless()
        installOutsideMonitor()
        refreshBackdrop()
        if !model.expanded { probeCapsule(frame: p.frame, screen: p.screen ?? currentScreen) }
    }

    func hide(immediate: Bool = false) {
        stopBatteryVisibleRefresh()
        if immediate {
            fadeOutWork?.cancel()
            fadeOutWork = nil
            panel?.orderOut(nil)
            model.capsuleContentOpacity = 1
            removeOutsideMonitor()
            capsuleHideWork?.cancel()
            capsuleHideWork = nil
            autoHideArmed = false
            model.capsuleHovering = false
            return
        }
        if let p = panel, p.isVisible {
            if model.expanded {
                NSAnimationContext.runAnimationGroup { ctx in
                    ctx.duration = 0.16
                    p.animator().alphaValue = 0
                }
                fadeOutWork?.cancel()
                let work = DispatchWorkItem { [weak self] in self?.panel?.orderOut(nil) }
                fadeOutWork = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.17, execute: work)
            } else {
                // 整窗淡出：不要先把内容抽掉，否则非激活窗口的玻璃会露出黑底
                fadeOutWork?.cancel()
                NSAnimationContext.runAnimationGroup { ctx in
                    ctx.duration = 0.22
                    ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                    p.animator().alphaValue = 0
                }
                let out = DispatchWorkItem { [weak self] in
                    self?.panel?.orderOut(nil)
                    self?.model.capsuleContentOpacity = 1
                }
                fadeOutWork = out
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.32, execute: out)
            }
        }
        removeOutsideMonitor()
        capsuleHideWork?.cancel()
        capsuleHideWork = nil
        autoHideArmed = false
        model.capsuleHovering = false
    }

    func toggleExpanded() {
        model.expanded.toggle()
        guard let p = panel, p.isVisible else { return }
        let top = p.frame.maxY
        let size = desiredSize()
        var f = p.frame
        f.size = size
        f.origin.y = top - size.height
        p.setFrame(f, display: true, animate: false)
        applyShape()
        // 从缩略图展开时没有采样过背景，先给一个保守压深保证可读，再补真实采样
        if model.expanded {
            if model.backdropLuminance <= 0.001 { model.backdropLuminance = 0.45 }
            // 先用胶囊那次采样的结果，展开瞬间字色就不会闪
            model.backdropMean = model.capsuleMean
            model.backdropBright = model.capsuleBright
            refreshBackdrop()
        }
    }

    private var backdropTask: Task<Void, Never>?
    private var capsuleBackdropTask: Task<Void, Never>?
    private var capsuleProbeTask: Task<Void, Never>?

    /// 胶囊弹出后异步测一次后方亮度，用来决定暗底厚度；不阻塞弹出
    private func probeCapsule(frame: NSRect, screen: NSScreen?) {
        capsuleProbeTask?.cancel()
        guard let screen else { return }
        capsuleProbeTask = Task { [weak self] in
            var sample = await BackdropCapture.probe(rect: frame, screen: screen)
            if sample == nil, !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 120_000_000)
                sample = await BackdropCapture.probe(rect: frame, screen: screen)
            }
            guard let sample, !Task.isCancelled else { return }
            await MainActor.run {
                guard let self, !Task.isCancelled else { return }
                self.model.capsuleMean = sample.mean
                self.model.capsuleBright = sample.luma
                self.model.capsuleBrightFraction = sample.bright
                self.model.capsuleMeasured = true
                let b = sample.bright
                let t = max(0, min(1, (b - 0.10) / 0.25)) * 0.30
                self.model.capsulePendingTint = t
                self.model.capsulePendingValid = true
                self.model.capsuleLastTint = t
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] capsule probe mean=%.2f luma=%.2f bright=%.2f tint=%.2f",
                          sample.mean, sample.luma, b, t)
                }
            }
        }
    }

    private func backdropCaptureRect(for frame: NSRect) -> NSRect {
        var capture = frame
        let screenMaxY = (currentScreen ?? NSScreen.screens.first)?.frame.maxY ?? 1080
        capture.size.height = min(max(frame.height, 360), screenMaxY - frame.minY)
        capture.origin.y = frame.maxY - capture.size.height
        return capture
    }

    private func refreshBackdrop() {
        guard ProcessInfo.processInfo.environment["QIN_BAK"] == "1" else { return }
        guard let p = panel,
              let screen = p.screen ?? currentScreen ?? NSScreen.screens.first else { return }
        let captureFrame = backdropCaptureRect(for: p.frame)
        backdropTask?.cancel()
        backdropTask = Task { [weak self] in
            let sample = await BackdropCapture.capture(frame: captureFrame, probeRect: p.frame, wantCapsuleImage: true, screen: screen)
            await MainActor.run {
                guard let self, !Task.isCancelled else { return }
                self.model.backdrop = sample?.image
                self.model.backdropIsLight = sample?.isLight ?? false
                self.model.backdropCovered = sample?.covered ?? false
                self.model.backdropMean = sample?.surfaceMean ?? 0.3
                self.model.backdropBright = sample?.surfaceBright ?? 0
                self.model.backdropLuminance = sample?.surfaceLuminance ?? 0.70
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] surfaceLuminance=%.3f mean=%.2f bright=%.2f", sample?.surfaceLuminance ?? -1, sample?.surfaceMean ?? -1, sample?.surfaceBright ?? -1)
                    if let img = sample?.image, let tiff = img.tiffRepresentation,
                       let rep = NSBitmapImageRep(data: tiff),
                       let png = rep.representation(using: .png, properties: [:]) {
                        try? png.write(to: URL(fileURLWithPath: "/tmp/qin_backdrop.png"))
                    }
                }
            }
        }
    }

    private func makePanel() -> HUDPanel {
        let p = HUDPanel(contentRect: NSRect(origin: .zero, size: desiredSize()),
                         styleMask: [.borderless, .nonactivatingPanel],
                         backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false   // 不要系统投影：圆角外那圈粗黑边就是它
        p.level = .statusBar
        p.isMovable = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        p.hidesOnDeactivate = false
        p.delegate = self
        // 不要 NSVisualEffectView：本机会把它渲染成实色，玻璃感全靠 SwiftUI 自己画
        let host = NSHostingView(rootView: HUDView(model: model, onExpand: { [weak self] in self?.toggleExpanded() }, onSettings: { [weak self] in self?.onOpenSettings?() }))
        host.wantsLayer = true
        host.layer?.backgroundColor = NSColor.clear.cgColor
        host.frame = NSRect(origin: .zero, size: desiredSize())
        host.autoresizingMask = [.width, .height]
        p.appearance = themeAppearance(model.settingsTheme)
        host.appearance = p.appearance
        p.contentView = host
        return p
    }

    private func installOutsideMonitor() {
        removeOutsideMonitor()
        outsideMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            guard let self, let panel = self.panel, panel.isVisible else { return }
            if !panel.frame.contains(NSEvent.mouseLocation) { self.hide(immediate: true) }
        }

        // 悬停判定用轮询（App 不在前台时 SwiftUI onHover 收不到鼠标移动）
        hoverTimer?.invalidate()
        let timer = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in
            guard let self, let panel = self.panel, panel.isVisible else { return }
            let inside = panel.frame.contains(NSEvent.mouseLocation)
            guard inside != self.model.capsuleHovering else { return }
            if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                NSLog("[琴瑟] hover inside=%d mouse=%@ frame=%@", inside ? 1 : 0, NSStringFromPoint(NSEvent.mouseLocation), NSStringFromRect(panel.frame))
            }
            self.model.capsuleHovering = inside
            if !inside && self.autoHideArmed {
                self.scheduleCapsuleHide(after: 0.6)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        hoverTimer = timer
    }

    private func removeOutsideMonitor() {
        if let m = outsideMonitor { NSEvent.removeMonitor(m); outsideMonitor = nil }
        hoverTimer?.invalidate()
        hoverTimer = nil
    }
}

// MARK: - App

fileprivate var activeMediaTap: CFMachPort?

// MARK: - 设置窗口

final class DraggableHostingView<Content: View>: NSHostingView<Content> {
    // 背景拖动会抢走自定义滑杆的 DragGesture；设置窗改由标题栏移动
    override var mouseDownCanMoveWindow: Bool { false }
}

final class SettingsWindowDelegate: NSObject, NSWindowDelegate {
    var onResign: (() -> Void)?
    var onClose: (() -> Void)?
    var shownAt: CFTimeInterval = 0

    func windowWillClose(_ notification: Notification) {
        onClose?()
    }

    func windowDidResignKey(_ notification: Notification) {
        // 打开面板内的文件选择/弹窗时不要误关设置窗；刚显示的头 0.6s 也忽略
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            guard NSApp.modalWindow == nil else { return }
            guard CACurrentMediaTime() - self.shownAt > 0.6 else { return }
            // 键盘焦点只是转到自家音量面板/胶囊时，不关设置窗
            if NSApp.keyWindow is HUDPanel { return }
            self.onResign?()
        }
    }
}

/// 行内重命名输入框：出现时自动聚焦并把光标放到末尾，不默认全选
struct InlineRenameField: NSViewRepresentable {
    let text: String
    let font: NSFont
    let onCommit: (String) -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onCommit: onCommit, onCancel: onCancel) }

    func makeNSView(context: Context) -> NSTextField {
        let tf = NSTextField(string: text)
        tf.isBordered = false
        tf.drawsBackground = false
        tf.focusRingType = .none
        tf.font = font
        tf.textColor = .labelColor
        tf.lineBreakMode = .byTruncatingTail
        tf.usesSingleLineMode = true
        tf.cell?.isScrollable = true
        tf.delegate = context.coordinator
        DispatchQueue.main.async { [weak tf] in
            guard let tf, let w = tf.window else { return }
            w.makeFirstResponder(tf)
            if let e = tf.currentEditor() {
                e.selectedRange = NSRange(location: (tf.stringValue as NSString).length, length: 0)
            }
        }
        return tf
    }

    func updateNSView(_ tf: NSTextField, context: Context) {
        context.coordinator.onCommit = onCommit
        context.coordinator.onCancel = onCancel
        if tf.currentEditor() == nil, tf.stringValue != text { tf.stringValue = text }
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var onCommit: (String) -> Void
        var onCancel: () -> Void
        private var finished = false
        init(onCommit: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
            self.onCommit = onCommit
            self.onCancel = onCancel
        }
        private func finish(_ tf: NSTextField, commit: Bool) {
            guard !finished else { return }
            finished = true
            let window = tf.window
            if commit { onCommit(tf.stringValue) } else { onCancel() }
            if let w = window, w.firstResponder === tf.currentEditor() { w.makeFirstResponder(nil) }
        }
        func controlTextDidEndEditing(_ obj: Notification) {
            guard let tf = obj.object as? NSTextField else { return }
            finish(tf, commit: true)
        }
        func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            guard let tf = control as? NSTextField else { return false }
            if commandSelector == #selector(NSResponder.insertNewline(_:)) {
                finish(tf, commit: true)
                return true
            }
            if commandSelector == #selector(NSResponder.cancelOperation(_:)) {
                finish(tf, commit: false)
                return true
            }
            return false
        }
    }
}

struct SettingsView: View {
    @ObservedObject var model: VolumeModel
    var onOpenSound: () -> Void
    var onOpenMIDI: () -> Void
    var onCheckUpdate: () -> Void
    var onFeedback: () -> Void
    var onDonate: () -> Void
    var onClose: () -> Void

    private func str(_ v: Double, _ fmt: String) -> some View {
        Text(String(format: fmt, v)).monospacedDigit()
            .font(.system(size: 11))
            .frame(width: 42, alignment: .trailing)
            .foregroundStyle(.secondary)
    }

    private var panelClearBinding: Binding<Bool> {
        Binding(get: { model.panelClear },
                set: { model.panelClear = $0; qinPrefs.set($0, forKey: "qinPanelClear") })
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                combinedCard
                aggregateGroupsCard
                usageCard
                if model.selectedOutputItems.count >= 2 {
                    delayCard
                }
                deviceCard
                appearanceCard

                HStack(spacing: 14) {
                    Button(T("打开系统声音设置")) { onOpenSound() }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    Button(T("音频 MIDI 设置")) { onOpenMIDI() }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 8)
                    Button(T("检查更新")) { onCheckUpdate() }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    Button(T("反馈")) { onFeedback() }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    Button(T("有你真好 👏")) { onDonate() }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                }
                .font(.system(size: 11))
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            VisualEffectBlur(material: .underWindowBackground)
                .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }

    // MARK: 卡片

    private func card<Content: View>(_ title: String, icon: String, badge: String? = nil,
                                     @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !title.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 18)
                    Text(title).font(.system(size: 14, weight: .semibold))
                    Spacer(minLength: 6)
                    if let badge {
                        Text(badge).font(.system(size: 10)).foregroundStyle(.secondary)
                    }
                }
            }
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.07))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.8)
        }
    }

    private func priorityRow<Content: View>(_ title: String, _ content: Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            content
        }
    }

    private var aggregateGroupsCard: some View {
        let devices = model.items.filter { $0.hasOutput && !$0.isAggregate && !model.isHiddenDevice($0) }
        return card(T("聚合"), icon: "square.stack.3d.up") {
            Text(T("自定义聚合对象与比例：点「聚合」时自动勾选这组设备"))
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
            if devices.isEmpty {
                Text(T("未找到输出设备"))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(model.aggregateGroups.enumerated()), id: \.element.id) { index, group in
                if index > 0 { Divider().opacity(0.35) }
                aggregateGroupBlock(groupID: group.id, devices: devices)
            }
            Divider().opacity(0.35)
            HStack {
                Spacer()
                Button { model.newAggregateGroup() } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "plus")
                            .font(.system(size: 9, weight: .bold))
                        Text(T("新建聚合"))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background { Capsule().fill(Color.white.opacity(0.10)) }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private func aggregateGroupBlock(groupID: String, devices: [AudioItem]) -> some View {
        if let group = model.aggregateGroups.first(where: { $0.id == groupID }) {
            let memberCount = devices.filter { group.members.contains($0.uid) }.count
            let ratioDevices = devices.filter { group.members.contains($0.uid) && $0.outVolume }
            VStack(alignment: .leading, spacing: 10) {
                // 组标题：名称 + 锁定 + 删除
                HStack(spacing: 8) {
                    if model.editingAggregateGroupID == groupID {
                        InlineRenameField(
                            text: group.name,
                            font: .systemFont(ofSize: 12.5, weight: .semibold),
                            onCommit: { newName in
                                let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty { model.renameAggregateGroup(id: groupID, name: trimmed) }
                                model.editingAggregateGroupID = nil
                            },
                            onCancel: { model.editingAggregateGroupID = nil })
                            .frame(maxWidth: 200, minHeight: 22, maxHeight: 22, alignment: .leading)
                    } else {
                        Text(group.name)
                            .font(.system(size: 12.5, weight: .semibold))
                            .lineLimit(1)
                            .contentShape(Rectangle())
                            .onTapGesture { model.editingAggregateGroupID = groupID }
                            .help(T("点击重命名聚合"))
                        Button { model.editingAggregateGroupID = groupID } label: {
                            Image(systemName: "pencil")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .frame(width: 20, height: 20)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(T("点击重命名聚合"))
                    }
                    Spacer(minLength: 6)
                    if model.aggregateGroups.count > 1 {
                        Button { model.deleteAggregateGroup(id: groupID) } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                                .frame(width: 22, height: 22)
                        }
                        .buttonStyle(.plain)
                        .help(T("删除聚合"))
                    }
                }

                // 子板块 1：聚合对象
                Text(T("聚合对象"))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
                ForEach(devices) { item in
                    let isMember = group.members.contains(item.uid)
                    HStack(spacing: 9) {
                        Image(systemName: audioSymbol(for: item))
                            .font(.system(size: 11))
                            .frame(width: 16)
                            .foregroundStyle(isMember ? Color.blue : Color.secondary)
                        Text(item.name)
                            .font(.system(size: 12))
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Toggle("", isOn: Binding(
                            get: { model.aggregateGroups.first(where: { $0.id == groupID })?.members.contains(item.uid) ?? false },
                            set: { model.setAggregateGroupMember(id: groupID, item: item, on: $0) }))
                            .toggleStyle(.checkbox)
                            .controlSize(.small)
                            .labelsHidden()
                    }
                    .frame(height: 26)
                }
                if devices.isEmpty {
                    Text(T("未找到输出设备"))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                } else if memberCount < 2 {
                    Text(T("至少勾选 2 台设备，聚合才会生效"))
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                }

                Divider().opacity(0.25)

                // 子板块 2：聚合比例
                Text(T("聚合比例"))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(T("比例是聚合音量的份额：勾选才生效，至少两台；不勾选跟随主音量"))
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                if ratioDevices.isEmpty {
                    Text(T("先在聚合对象里勾选支持音量的设备"))
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                }
                ForEach(ratioDevices) { item in
                    let ratioOn = group.ratioEnabled.contains(item.uid)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 9) {
                            Image(systemName: audioSymbol(for: item))
                                .font(.system(size: 11))
                                .frame(width: 16)
                                .foregroundStyle(ratioOn ? Color.blue : Color.secondary)
                            Text(item.name)
                                .font(.system(size: 12))
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Toggle("", isOn: Binding(
                                get: { model.aggregateGroups.first(where: { $0.id == groupID })?.ratioEnabled.contains(item.uid) ?? false },
                                set: { model.setGroupRatioOn(id: groupID, item: item, $0) }))
                                .toggleStyle(.checkbox)
                                .controlSize(.small)
                                .labelsHidden()
                                .help(T("按比例分配主音量"))
                        }
                        HStack(spacing: 8) {
                            Text(T("比例"))
                                .font(.system(size: 10.5))
                                .foregroundStyle(.secondary)
                            Menu {
                                ForEach([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0], id: \.self) { r in
                                    Button("\(Int(r * 100))%") { model.setGroupRatio(id: groupID, item: item, r) }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text("\(Int(model.groupRatio(id: groupID, item: item) * 100))%")
                                        .font(.system(size: 11))
                                        .monospacedDigit()
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.system(size: 8, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 9)
                                .frame(height: 22)
                                .background { Capsule().fill(Color.white.opacity(0.08)) }
                            }
                            .menuStyle(.button)
                            .buttonStyle(.plain)
                            .menuIndicator(.hidden)
                            .disabled(!ratioOn)
                            .opacity(ratioOn ? 1 : 0.35)
                            if ratioOn {
                                Text("→ \(Int((model.master * model.groupRatio(id: groupID, item: item) * 100).rounded()))%")
                                    .font(.system(size: 10.5))
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.leading, 25)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var combinedCard: some View {
        card("", icon: "") {
            HStack(alignment: .top, spacing: 16) {
                priorityColumn(input: true)
                priorityColumn(input: false)
            }
        }
    }

    private func priorityColumn(input: Bool) -> some View {
        let devices = model.items.filter { input ? $0.hasInput : ($0.hasOutput && !$0.isAggregate) }
        let pref = input ? model.preferredInputUID : model.preferredOutputUID
        let fallback = input ? model.fallbackInputUID : model.fallbackOutputUID
        let current = input ? model.currentInputName : model.currentOutputName
        var prefOptions: [(String, String)] = [("", T("不指定"))]
        if !input {
            for g in model.aggregateGroups {
                prefOptions.append(("agg:\(g.id)", g.name))
            }
        }
        prefOptions += devices.map { ($0.uid, $0.name) }
        if !pref.isEmpty, model.aggregateGroup(for: pref) == nil, !prefOptions.contains(where: { $0.0 == pref }) {
            prefOptions.append((pref, model.deviceDisplayName(for: pref) + T("（未连接）")))
        }
        var fallbackOptions: [(String, String)] = [("", T("不指定")), ("auto", T("自动记住当前"))]
        if !input {
            for g in model.aggregateGroups {
                fallbackOptions.append(("agg:\(g.id)", g.name))
            }
        }
        fallbackOptions += devices.map { ($0.uid, $0.name) }
        if !fallback.isEmpty, model.aggregateGroup(for: fallback) == nil, fallback != "auto",
           !fallbackOptions.contains(where: { $0.0 == fallback }) {
            fallbackOptions.append((fallback, model.deviceDisplayName(for: fallback) + T("（未连接）")))
        }
        let enabled = Binding(
            get: { input ? model.inputPriorityEnabled : model.outputPriorityEnabled },
            set: {
                if input { model.inputPriorityEnabled = $0 } else { model.outputPriorityEnabled = $0 }
                if $0 { model.reapplyPriorities() }
            })

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: input ? "mic.fill" : "hifispeaker.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 16)
                Text(input ? T("输入优先级") : T("输出优先级"))
                    .font(.system(size: 13.5, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Toggle("", isOn: enabled)
                    .toggleStyle(.checkbox)
                    .controlSize(.small)
                    .labelsHidden()
                    .help("启用\(input ? T("输入") : T("输出"))优先级")
            }
            priorityRow(T("首选设备"), menuField(prefOptions, selection: pref) { uid in
                if input { model.setPreferredInput(uid) } else { model.setPreferredOutput(uid) }
            })
            priorityRow(T("备选设备"), menuField(fallbackOptions, selection: fallback) { uid in
                if input { model.setFallbackInput(uid) } else { model.setFallbackOutput(uid) }
            })
            Divider().opacity(0.35)
            HStack(spacing: 6) {
                Circle().fill(Color.green).frame(width: 6, height: 6)
                Text(T("当前") + ": \(current)")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func menuField(_ options: [(String, String)], selection: String,
                           onSelect: @escaping (String) -> Void) -> some View {
        Menu {
            ForEach(options, id: \.0) { opt in
                Button {
                    onSelect(opt.0)
                } label: {
                    if opt.0 == selection {
                        Label(opt.1, systemImage: "checkmark")
                    } else {
                        Text(opt.1)
                    }
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text(options.first(where: { $0.0 == selection })?.1 ?? T("不指定"))
                    .font(.system(size: 12))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 30, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(0.10))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.09), lineWidth: 0.8)
            }
            .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .frame(maxWidth: .infinity)
    }

    private var usageCard: some View {
        card(T("用途"), icon: "square.stack.3d.up") {
            Text(T("把系统提示音、媒体或指定 App 的声音指到对应扬声器"))
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
            builtinUsageRow(T("系统"), icon: "speaker.wave.1", uid: model.systemDeviceUID) {
                model.setSystemDevice($0)
            }
            builtinUsageRow(T("视频 / 音乐"), icon: "play.rectangle", uid: model.mediaDeviceUID) {
                model.setMediaDevice($0)
            }
            ForEach(model.usageRules) { rule in
                usageRow(rule)
            }
            HStack {
                Spacer()
                Button(T("添加个性化用途")) { model.addUsageRule() }
                    .buttonStyle(.plain)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 2)
        }
    }

    private func builtinUsageRow(_ title: String, icon: String, uid: String,
                                 onSelect: @escaping (String) -> Void) -> some View {
        let devices = model.items.filter { $0.hasOutput && !$0.isAggregate }
        var opts: [(String, String)] = [("", T("不指定"))]
        for g in model.aggregateGroups {
            opts.append(("agg:\(g.id)", g.name))
        }
        opts += devices.map { ($0.uid, $0.name) }
        let name = model.aggregateGroup(for: uid)?.name
            ?? (devices.first(where: { $0.uid == uid })?.name ?? T("不指定"))
        return HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .frame(width: 16)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.system(size: 12))
                .lineLimit(1)
            Spacer(minLength: 8)
            Menu {
                ForEach(opts, id: \.0) { opt in
                    Button(opt.1) { onSelect(opt.0) }
                }
            } label: {
                fieldLabel(name, icon: "speaker.wave.2")
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .frame(width: 190)
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.05))
        }
    }

    private func usageRow(_ rule: UsageRule) -> some View {
        let devices = model.items.filter { $0.hasOutput && !$0.isAggregate }
        var deviceOptions: [(String, String)] = [("", T("不指定"))]
        for g in model.aggregateGroups {
            deviceOptions.append(("agg:\(g.id)", g.name))
        }
        deviceOptions += devices.map { ($0.uid, $0.name) }
        let deviceName = model.aggregateGroup(for: rule.deviceUID)?.name
            ?? (devices.first(where: { $0.uid == rule.deviceUID })?.name ?? T("不指定"))

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 6, height: 6)
                TextField(T("用途名称"), text: Binding(
                    get: { model.usageRules.first(where: { $0.id == rule.id })?.name ?? "" },
                    set: { v in
                        if var r = model.usageRules.first(where: { $0.id == rule.id }) {
                            r.name = v; model.updateUsageRule(r)
                        }
                    }))
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                Spacer(minLength: 8)
                Toggle("", isOn: Binding(
                    get: { model.usageRules.first(where: { $0.id == rule.id })?.enabled ?? true },
                    set: { v in
                        if var r = model.usageRules.first(where: { $0.id == rule.id }) {
                            r.enabled = v; model.updateUsageRule(r)
                            if v { model.applyUsageRule(r) }
                        }
                    }))
                    .toggleStyle(.checkbox)
                    .controlSize(.small)
                    .labelsHidden()
                    .tint(.gray)
                Button { model.removeUsageRule(id: rule.id) } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help(T("删除用途"))
            }
            HStack(spacing: 8) {
                Menu {
                    ForEach(deviceOptions, id: \.0) { opt in
                        Button(opt.1) {
                            if var r = model.usageRules.first(where: { $0.id == rule.id }) {
                                r.deviceUID = opt.0; model.updateUsageRule(r)
                                model.applyUsageRule(r)
                            }
                        }
                    }
                } label: {
                    fieldLabel(deviceName, icon: "speaker.wave.2")
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .frame(maxWidth: .infinity)

                Menu {
                    Button(T("选择 App")) { pickApp(rule) }
                    if !rule.appName.isEmpty {
                        Divider()
                        Text(rule.appName)
                    }
                } label: {
                    fieldLabel(rule.appName.isEmpty ? T("选择 App") : rule.appName, icon: "macwindow")
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.05))
        }
    }

    private func fieldLabel(_ text: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Text(text)
                .font(.system(size: 11.5))
                .lineLimit(1)
            Spacer(minLength: 4)
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 9)
        .frame(minHeight: 26)
        .background {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.white.opacity(0.08))
        }
        .contentShape(Rectangle())
    }

    private func pickApp(_ rule: UsageRule) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.prompt = "选择"
        guard panel.runModal() == .OK, let url = panel.url, let b = Bundle(url: url) else { return }
        var r = rule
        r.appName = (b.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
            ?? (b.object(forInfoDictionaryKey: "CFBundleName") as? String)
            ?? url.deletingPathExtension().lastPathComponent
        r.appBundleID = b.bundleIdentifier ?? ""
        model.updateUsageRule(r)
    }

    private var delayCard: some View {
        let devices = model.selectedOutputItems
        return card(T("延迟"), icon: "timer") {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("正数延后、负数提前；多台同时输出时生效"))
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                    Text(T("拖动调整，按住 ⌥ 精细，点数值输入"))
                        .font(.system(size: 9.5))
                        .foregroundStyle(.secondary.opacity(0.7))
                    Text(T("测试有回声 = 有延迟，把回声那台的延迟调大"))
                        .font(.system(size: 9.5))
                        .foregroundStyle(.secondary.opacity(0.7))
                }
                Spacer(minLength: 4)
                Button { model.testDelays() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: model.delayTesting ? "waveform" : "play.fill")
                            .font(.system(size: 8, weight: .bold))
                        Text(T(model.delayTesting ? "测试中" : "测试"))
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .padding(.horizontal, 9)
                    .frame(height: 22)
                    .background {
                        Capsule().fill(Color.white.opacity(0.10))
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(model.selectedOutputItems.count < 2 || model.delayTesting)
                .opacity(model.selectedOutputItems.count < 2 ? 0.4 : 1)
                .help(T("通过聚合设备播放短促咔哒声；对齐时每下只听到一声，有回声就是有延迟"))
            }
            ForEach(devices) { item in
                HStack(spacing: 8) {
                    Image(systemName: audioSymbol(for: item))
                        .font(.system(size: 11))
                        .frame(width: 16)
                        .foregroundStyle(.secondary)
                    Text(item.name)
                        .font(.system(size: 12))
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button { model.setDelay(model.delay(for: item) - 1, for: item) } label: {
                        Image(systemName: "arrowtriangle.left.fill")
                            .font(.system(size: 7, weight: .bold))
                            .frame(width: 14, height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .disabled(model.delay(for: item) <= -qinDelayLimit)
                    .opacity(model.delay(for: item) <= -qinDelayLimit ? 0.25 : 1)
                    .help(T("减 1 ms"))
                    DelayTrack(value: model.delay(for: item)) { v in
                        model.setDelay(v, for: item)
                    }
                    .frame(width: 104, height: 24)
                    .help(T("慢慢拖动更精细"))
                    Button { model.setDelay(model.delay(for: item) + 1, for: item) } label: {
                        Image(systemName: "arrowtriangle.right.fill")
                            .font(.system(size: 7, weight: .bold))
                            .frame(width: 14, height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .disabled(model.delay(for: item) >= qinDelayLimit)
                    .opacity(model.delay(for: item) >= qinDelayLimit ? 0.25 : 1)
                    .help(T("加 1 ms"))
                    DelayValueField(model: model, item: item)
                    Button(T("归零")) { model.setDelay(0, for: item) }
                        .buttonStyle(.plain)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, alignment: .trailing)
                        .disabled(model.delay(for: item) == 0)
                        .opacity(model.delay(for: item) == 0 ? 0.35 : 1)
                }
                .frame(height: 26)
            }
        }
    }

    private var appearanceCard: some View {
        card(T("外观"), icon: "circle.lefthalf.filled") {
            HStack(spacing: 10) {
                Text(T("面板玻璃")).font(.system(size: 12)).foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: panelClearBinding) {
                    Text(T("原生磨砂")).tag(false)
                    Text(T("高透玻璃")).tag(true)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 160)
            }
            HStack(spacing: 10) {
                Text(T("语言")).font(.system(size: 12)).foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: Binding(get: { model.language }, set: { model.language = $0 })) {
                    Text("中文").tag("zh")
                    Text("English").tag("en")
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 160)
            }
            HStack(spacing: 10) {
                Text(T("胶囊停留")).font(.system(size: 12)).foregroundStyle(.secondary)
                Slider(value: Binding(
                    get: { model.capsuleSeconds },
                    set: { model.capsuleSeconds = $0; qinPrefs.set($0, forKey: "qinCapsuleSeconds") }),
                       in: 1.0...6.0, step: 0.2)
                str(model.capsuleSeconds, "%.1fs")
            }
        }
    }

    private var deviceCard: some View {
        card(T("设备"), icon: "hifispeaker.fill") {
            HStack {
                Text(T("在面板中显示")).font(.system(size: 12)).foregroundStyle(.secondary)
                Spacer()
                Button(T("重新扫描")) { model.refresh() }
                    .buttonStyle(.plain)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 10) {
                Image(systemName: "display")
                    .font(.system(size: 12))
                    .frame(width: 18)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("显示器无声")).font(.system(size: 12, weight: .medium))
                    Text(T("重置显示器音频采样率，修复 HDMI 没声音"))
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Button(model.displayFixing ? T("修复中…") : T("一键修复")) { model.fixDisplayAudio() }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.white.opacity(0.10)))
                    .disabled(model.displayFixing)
            }
            if model.displayFixing {
                Text(T("正在重握手显示器音频…"))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            } else if let msg = model.displayFixMessage {
                Text(msg)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            deviceGroup(T("输入"), devices: model.items.filter { $0.hasInput && !$0.isAggregate && !model.isBluetoothDisconnected($0) })
            deviceGroup(T("输出"), devices: model.items.filter { $0.hasOutput && !$0.isAggregate && !model.isBluetoothDisconnected($0) })
        }
    }

    @ViewBuilder
    private func deviceGroup(_ title: String, devices: [AudioItem]) -> some View {
        if !devices.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
                ForEach(devices) { item in
                    HStack(spacing: 10) {
                        Image(systemName: audioSymbol(for: item))
                            .font(.system(size: 12))
                            .frame(width: 18)
                            .foregroundStyle(.secondary)
                        Text(item.name)
                            .font(.system(size: 13))
                            .lineLimit(1)
                        if let b = model.bluetoothBattery(for: item) {
                            Text(batteryText(b))
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 8)
                        Toggle("", isOn: Binding(
                            get: { !model.isHiddenDevice(item) },
                            set: { model.setDeviceHidden(item, !$0) }))
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .labelsHidden()
                    }
                    .frame(height: 26)
                }
            }
        }
    }
}

// MARK: - 更新检查

/// 上传后填这里：GitHub Releases API（…/releases/latest）或自定义 JSON（version / url / notes）。
let qinUpdateFeedURL = ""
/// 反馈地址：可填 mailto:you@example.com 或表单链接。
let qinFeedbackURL = ""

var qinAppVersion: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
}

func qinVersionGreater(_ a: String, _ b: String) -> Bool {
    func parts(_ s: String) -> [Int] {
        s.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            .split(separator: ".").map { Int($0) ?? 0 }
    }
    let x = parts(a), y = parts(b)
    for i in 0..<max(x.count, y.count) {
        let l = i < x.count ? x[i] : 0
        let r = i < y.count ? y[i] : 0
        if l != r { return l > r }
    }
    return false
}

func checkQinUpdate(_ done: @escaping (String, String, URL?) -> Void) {
    guard !qinUpdateFeedURL.isEmpty, let url = URL(string: qinUpdateFeedURL) else {
        done((qinIsEN ? "Current version " : "当前版本 ") + qinAppVersion,
             T("尚未配置更新源。上传后把 qinUpdateFeedURL 指向 Releases 或版本 JSON 即可。"), nil)
        return
    }
    var req = URLRequest(url: url)
    req.timeoutInterval = 10
    URLSession.shared.dataTask(with: req) { data, _, err in
        var title = T("检查更新失败")
        var body = err?.localizedDescription ?? T("网络返回异常")
        var link: URL?
        if let data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            let remote = (obj["version"] as? String) ?? (obj["tag_name"] as? String) ?? "0"
            let href = (obj["url"] as? String) ?? (obj["html_url"] as? String)
            link = href.flatMap { URL(string: $0) }
            if qinVersionGreater(remote, qinAppVersion) {
                title = (qinIsEN ? "Update available \(remote)" : "发现新版本 \(remote)")
                body = (obj["notes"] as? String) ?? (obj["body"] as? String) ?? "当前版本 \(qinAppVersion)"
            } else {
                title = T("已是最新版本")
                body = (qinIsEN ? "Current version " : "当前版本 ") + qinAppVersion
            }
        }
        DispatchQueue.main.async { done(title, body, link) }
    }.resume()
}

// MARK: - 打赏

let qinPraiseLines = [
    "你真好看",
    "今天的你，比昨天更好看",
    "你的品味，真的很在线",
    "你一笑，天气都变好了",
    "你认真生活的样子，很迷人",
    "你值得所有温柔和好运",
    "你一来，整个房间都亮了",
    "你的眼光，从来不会让人失望",
    "你不仅好看，还很有眼光",
    "有你在，平凡的一天也会发光"
]

let qinPraiseLinesEN = [
    "You look great",
    "You look even better today than yesterday",
    "Your taste is impeccable",
    "Your smile makes the weather better",
    "The way you live is charming",
    "You deserve all the kindness and luck",
    "The room lights up when you walk in",
    "Your taste never disappoints",
    "You're not just good-looking; you have great taste",
    "With you around, an ordinary day shines"
]

/// 赞赏码自动裁正：忽略金色徽章，取深色像素包围盒，裁成正方形并留 1/12 边距
func loadDonateQR() -> NSImage? {
    guard let img = Bundle.main.image(forResource: "DonateQR") else { return nil }
    var rect = CGRect(origin: .zero, size: img.size)
    guard let cg = img.cgImage(forProposedRect: &rect, context: nil, hints: nil),
          let data = cg.dataProvider?.data, let p = CFDataGetBytePtr(data) else { return img }
    let w = cg.width, h = cg.height
    let bpr = cg.bytesPerRow, bpp = max(1, cg.bitsPerPixel / 8)
    var minX = w, minY = h, maxX = 0, maxY = 0
    for y in stride(from: 0, to: h, by: 2) {
        for x in stride(from: 0, to: w, by: 2) {
            let o = y * bpr + x * bpp
            let rr = Int(p[o]), gg = Int(p[o + 1]), bb = Int(p[o + 2])
            if rr < 90 && gg < 90 && bb < 90 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
    }
    guard maxX > minX, maxY > minY else { return img }
    let side = max(maxX - minX, maxY - minY)
    let pad = max(2, side / 12)
    let target = min(max(side + pad * 2, 16), min(w, h))
    var sx = (minX + maxX) / 2 - target / 2
    var sy = (minY + maxY) / 2 - target / 2
    sx = max(0, min(sx, w - target)); sy = max(0, min(sy, h - target))
    guard let cropped = cg.cropping(to: CGRect(x: sx, y: sy, width: target, height: target)) else { return img }
    return NSImage(cgImage: cropped, size: NSSize(width: 120, height: 120))
}

final class DonationModel: ObservableObject {
    @Published var praise: String = (qinIsEN ? qinPraiseLinesEN : qinPraiseLines).randomElement() ?? ""
    @Published var message: String = ""
    let qr: NSImage? = loadDonateQR()
}

struct DonationView: View {
    @ObservedObject var model: DonationModel
    var onClose: () -> Void
    var onAfdian: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text(model.praise)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.85))
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onAfdian) {
                HStack(spacing: 7) {
                    Image(systemName: "heart.fill")
                    Text(T("去爱发电支持"))
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color(red: 0.56, green: 0.66, blue: 1.0)))
            }
            .buttonStyle(.plain)

            if let qr = model.qr {
                HStack(spacing: 8) {
                    Rectangle().fill(Color.black.opacity(0.10)).frame(height: 0.5)
                    Text(T("或 微信扫码"))
                        .font(.system(size: 10))
                        .foregroundStyle(Color.black.opacity(0.35))
                        .fixedSize()
                    Rectangle().fill(Color.black.opacity(0.10)).frame(height: 0.5)
                }
                .frame(maxWidth: 300)
                Image(nsImage: qr)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            Text(model.message)
                .font(.system(size: 11))
                .foregroundStyle(Color.black.opacity(0.75))
                .lineLimit(1)
                .frame(height: 20)

            Text(T("自愿赞赏 · 不换取任何功能或服务 · 不支持退款"))
                .font(.system(size: 9))
                .foregroundStyle(Color.black.opacity(0.38))

            Button(T("关闭")) { onClose() }
                .buttonStyle(.plain)
                .font(.system(size: 10))
                .foregroundStyle(Color.black.opacity(0.35))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .frame(width: 340)
        .background(Color.white)
        .preferredColorScheme(.light)
    }
}

/// C5→E5→G5→C6 琶音 + 柔和和弦，16-bit WAV，约 1.6s
func makeCheerWAV() -> Data? {
    let sr = 44100
    let n = Int(Double(sr) * 1.6)
    var buf = [Float](repeating: 0, count: n)
    for (i, f) in [523.25, 659.25, 783.99, 1046.5].enumerated() {
        let start = Int(Double(i) * 0.16 * Double(sr))
        for j in 0..<Int(0.5 * Double(sr)) where start + j < n {
            let t = Double(j) / Double(sr)
            let env = min(1, t / 0.01) * exp(-3.4 * t)
            buf[start + j] += Float(sin(2 * .pi * f * t) * env * 0.22)
        }
    }
    let chordStart = Int(0.55 * Double(sr))
    for f in [523.25, 659.25, 783.99] {
        for j in 0..<Int(0.95 * Double(sr)) where chordStart + j < n {
            let t = Double(j) / Double(sr)
            let env = min(1, t / 0.02) * exp(-2.2 * t)
            buf[chordStart + j] += Float(sin(2 * .pi * f * t) * env * 0.10)
        }
    }
    var pcm = Data(capacity: 44 + n * 2)
    pcm.append(contentsOf: Array("RIFF".utf8))
    var v32 = UInt32(36 + n * 2).littleEndian
    withUnsafeBytes(of: &v32) { pcm.append(contentsOf: $0) }
    pcm.append(contentsOf: Array("WAVEfmt ".utf8))
    for x in [UInt32(16), UInt32(1), UInt32(1), UInt32(sr), UInt32(sr * 2)] {
        var v = x.littleEndian; withUnsafeBytes(of: &v) { pcm.append(contentsOf: $0) }
    }
    for x in [UInt16(2), UInt16(16)] {
        var v = x.littleEndian; withUnsafeBytes(of: &v) { pcm.append(contentsOf: $0) }
    }
    pcm.append(contentsOf: Array("data".utf8))
    var dl = UInt32(n * 2).littleEndian
    withUnsafeBytes(of: &dl) { pcm.append(contentsOf: $0) }
    for x in buf {
        var s = UInt16(bitPattern: Int16(max(-1, min(1, x)) * 32767)).littleEndian
        withUnsafeBytes(of: &s) { pcm.append(contentsOf: $0) }
    }
    return pcm
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let hud = HUDController()
    var statusItem: NSStatusItem!
    private var settingsWindow: NSWindow?
    private var settingsClickMonitor: Any?
    private let settingsDelegate = SettingsWindowDelegate()
    private var donationWindow: NSWindow?
    private var donationModel: DonationModel?
    private var donationWork: [DispatchWorkItem] = []
    private var donationGen = 0
    private var escMonitor: Any?
    private var cheerSound: NSSound?
    private var cancellables = Set<AnyCancellable>()
    private var mediaTap: CFMachPort?
    private var mediaTapWatch: Timer?
    private var mediaTapRetry: Timer?
    private var mediaRunLoopSource: CFRunLoopSource?
    private var mediaActivity: NSObjectProtocol?

    private func startFallbackHotKeys() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var hk = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
            DispatchQueue.main.async {
                guard let app = NSApp.delegate as? AppDelegate else { return }
                let m = app.hud.model
                switch hk.id {
                case 1: m.setMaster(m.master + 0.03125)
                case 2: m.setMaster(m.master - 0.03125)
                case 3: m.toggleMute()
                default: break
                }
                app.hud.showCapsule(relativeTo: app.statusItem.button)
            }
            return noErr
        }, 1, &spec, nil, nil)

        let sig: OSType = 0x51494E31 // 'QIN1'
        let combos: [(UInt32, UInt32, UInt32)] = [
            (1, UInt32(kVK_UpArrow), UInt32(controlKey | optionKey)),
            (2, UInt32(kVK_DownArrow), UInt32(controlKey | optionKey)),
            (3, UInt32(kVK_ANSI_M), UInt32(controlKey | optionKey))
        ]
        for (id, key, mods) in combos {
            var ref: EventHotKeyRef?
            RegisterEventHotKey(key, mods, EventHotKeyID(signature: sig, id: id), GetApplicationEventTarget(), 0, &ref)
        }
    }

    private func startMediaKeys(prompt: Bool = false) {
        mediaTapRetry?.invalidate()
        mediaTapRetry = nil
        // 先停掉旧 tap，避免重启后两个 tap 同时吃音量键
        if let old = mediaTap { CGEvent.tapEnable(tap: old, enable: false) }
        if let src = mediaRunLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), src, .commonModes)
            mediaRunLoopSource = nil
        }
        mediaTapWatch?.invalidate()
        mediaTap = nil
        activeMediaTap = nil

        // 请求辅助功能权限（媒体键监听需要）
        let trusted: Bool
        if prompt {
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            trusted = AXIsProcessTrustedWithOptions(opts)
        } else {
            trusted = AXIsProcessTrusted()
        }
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] AX trusted=%d secureInput=%d", trusted ? 1 : 0, IsSecureEventInputEnabled() ? 1 : 0)
        }

        // NX_SYSDEFINED + 普通按键：部分无线键盘的音量键发 F16/F17/F18 的 keyDown，不是媒体事件
        let mask = CGEventMask(1 << 14) | CGEventMask(1 << CGEventType.keyDown.rawValue) | CGEventMask(1 << CGEventType.keyUp.rawValue)
        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                if let t = activeMediaTap { CGEvent.tapEnable(tap: t, enable: true) }
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] media tap disabled type=%d secure=%d", type.rawValue, IsSecureEventInputEnabled() ? 1 : 0)
                }
                return Unmanaged.passUnretained(event)
            }
            let key: Int
            let isDown: Bool
            if type.rawValue == 14,
               let ns = NSEvent(cgEvent: event), ns.subtype.rawValue == 8 {
                let data1 = ns.data1
                key = Int((data1 >> 16) & 0xFF)
                isDown = (data1 & 0x0100) == 0
                // 音量/静音键自己处理，返回 nil 吃掉，系统 OSD 就不会再弹
                guard key == 0 || key == 1 || key == 7 else { return Unmanaged.passUnretained(event) }
            } else if type == .keyDown || type == .keyUp {
                // 带 fn 的 F17(64)=音量-、F18(79)=音量+、F16(106)=静音
                let code = event.getIntegerValueField(.keyboardEventKeycode)
                switch code {
                case 79: key = 0
                case 64: key = 1
                case 106: key = 7
                default: return Unmanaged.passUnretained(event)
                }
                isDown = type == .keyDown
            } else {
                return Unmanaged.passUnretained(event)
            }
            if isDown {
                // 回调必须立刻返回：弹胶囊、建窗口都很慢，放在这里会让系统把 tap 超时禁掉
                DispatchQueue.main.async {
                    guard let app = NSApp.delegate as? AppDelegate else { return }
                    let started = CACurrentMediaTime()
                    let m = app.hud.model
                    let before = m.master
                    let target = min(1, max(0, key == 1 ? before - 0.03125 : before + 0.03125))
                    switch key {
                    case 0:
                        if !m.setMasterVerified(target) { _ = m.adjustDefaultOutputVolume(by: 0.03125) }
                    case 1:
                        if !m.setMasterVerified(target) { _ = m.adjustDefaultOutputVolume(by: -0.03125) }
                    case 7:
                        m.toggleMute()
                    default: break
                    }
                    app.hud.showCapsule(relativeTo: app.statusItem.button)
                    if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                        NSLog("[琴瑟] media key=%d before=%.3f after=%.3f show=%.1fms",
                              key, before, m.topVolume, (CACurrentMediaTime() - started) * 1000)
                    }
                }
        }
            // 音量键一律吃掉：不让系统 OSD 和其他 App 抢
            return nil
        }
        guard let tap = CGEvent.tapCreate(tap: .cghidEventTap,
                                          place: .headInsertEventTap,
                                          options: .defaultTap,
                                          eventsOfInterest: mask,
                                          callback: callback,
                                          userInfo: nil) else {
            NSLog("[琴瑟] media key tap unavailable (accessibility?)")
            return
        }
        mediaTap = tap
        activeMediaTap = tap
        let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
        mediaRunLoopSource = src
        CGEvent.tapEnable(tap: tap, enable: true)
        // 1 秒检查一次；tap 被顶掉立刻重开，端口失效就重建
        let watch = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let t = activeMediaTap else { return }
            if !CFMachPortIsValid(t) {
                NSLog("[琴瑟] media tap invalid, restarting")
                self.startMediaKeys()
            } else if !CGEvent.tapIsEnabled(tap: t) {
                CGEvent.tapEnable(tap: t, enable: true)
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
                    NSLog("[琴瑟] media tap re-enabled")
                }
            }
        }
        RunLoop.main.add(watch, forMode: .common)
        mediaTapWatch = watch
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let a = mediaActivity { ProcessInfo.processInfo.endActivity(a) }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        hud.onOpenSettings = { [weak self] in self?.openSettings() }
        hud.model.$version
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.updateStatusIcon(volumeChanging: true) }
            .store(in: &cancellables)
        hud.model.$items
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.hud.refitPanelIfNeeded() }
            .store(in: &cancellables)
        hud.model.$bluetoothConnectedMACs
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.hud.refitPanelIfNeeded() }
            .store(in: &cancellables)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "speaker.slash.fill", accessibilityDescription: "琴瑟")
            updateStatusIcon()
            button.toolTip = nil
            button.target = self
            button.action = #selector(onStatusClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                if let b = self.statusItem.button, let w = b.window {
                    NSLog("[琴瑟] statusRect=%@", NSStringFromRect(w.convertToScreen(b.convert(b.bounds, to: nil))))
                }
            }
        }
        if ProcessInfo.processInfo.environment["QIN_STRESS"] == "1" {
            var last = CFAbsoluteTimeGetCurrent()
            let watch = Timer(timeInterval: 0.05, repeats: true) { _ in
                let now = CFAbsoluteTimeGetCurrent()
                let gap = (now - last) * 1000
                if gap > 80 { NSLog("[琴瑟] stall %.0fms", gap) }
                last = now
            }
            RunLoop.main.add(watch, forMode: .common)
            var n = 0
            let t = Timer(timeInterval: 1.0/30.0, repeats: true) { timer in
                n += 1
                if n > 600 { timer.invalidate(); watch.invalidate(); NSLog("[琴瑟] stress done"); return }
                let m = self.hud.model
                let t0 = CFAbsoluteTimeGetCurrent()
                m.setMaster(m.master >= 0.9 ? 0.2 : m.master + 0.02)
                let t1 = CFAbsoluteTimeGetCurrent()
                self.hud.showCapsule(relativeTo: self.statusItem.button)
                let t2 = CFAbsoluteTimeGetCurrent()
                if n % 60 == 0 { NSLog("[琴瑟] stress write=%.1fms show=%.1fms", (t1-t0)*1000, (t2-t1)*1000) }
            }
            RunLoop.main.add(t, forMode: .common)
        }
        hud.model.refresh()
        hud.model.onVolumeChange = { [weak self] _ in
            guard let self, !self.hud.isPanelShowing else { return }
            self.hud.showCapsule(relativeTo: self.statusItem.button)
        }
        mediaActivity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .automaticTerminationDisabled],
            reason: "Keep volume key tap responsive"
        )
        startMediaKeys(prompt: true)
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            // 唤醒后系统可能把事件 tap 弄失效，重建一次
            self?.startMediaKeys()
        }
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            DispatchQueue.global(qos: .utility).async {
                DDCManager.shared.refresh()
                DispatchQueue.main.async { self?.hud.model.refresh() }
            }
        }
        startFallbackHotKeys()
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            self?.hud.model.handleFrontmost(bundleID: app?.bundleIdentifier)
            // 切 App 后顺手检查音量键 tap：被系统/安全输入停掉时立刻恢复
            if let t = activeMediaTap, CFMachPortIsValid(t) {
                if !CGEvent.tapIsEnabled(tap: t) { CGEvent.tapEnable(tap: t, enable: true) }
            } else {
                self?.startMediaKeys()
            }
        }
        hud.model.handleFrontmost(bundleID: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
        NSApp.setActivationPolicy(.accessory)
        if ProcessInfo.processInfo.environment["QIN_SETTINGS"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.openSettings() }
        }
        if ProcessInfo.processInfo.environment["QIN_CLOSE"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { self.settingsWindow?.close() }
        }
        if ProcessInfo.processInfo.environment["QIN_DONATE"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.openDonation() }
        }
        if ProcessInfo.processInfo.environment["QIN_MENU_DUMP"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                func dumpMenu(_ tag: String, _ m: NSMenu) {
                    for it in m.items where !it.isSeparatorItem {
                        print("[menu:\(tag)] \(it.title) state=\(it.state == .on ? "on" : "off")")
                    }
                }
                let m = self.makeSettingsMenu()
                dumpMenu("now", m)
                if ProcessInfo.processInfo.environment["QIN_TOGGLE_LOGIN"] == "1",
                   let idx = m.items.firstIndex(where: { $0.title == T("开机自动启动") }) {
                    m.performActionForItem(at: idx)
                    dumpMenu("after-toggle", self.makeSettingsMenu())
                }
                exit(0)
            }
        }
        if ProcessInfo.processInfo.environment["QIN_UPDATE"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.checkForUpdates() }
        }
        if ProcessInfo.processInfo.environment["QIN_TESTPLAY"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.hud.model.testDelays() }
        }
        if ProcessInfo.processInfo.environment["QIN_EXPAND"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.hud.model.expanded = true
                self.hud.showAtTestPoint()
            }
        }
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(onRemoteToggle),
            name: NSNotification.Name("com.xa.qin.toggle"), object: nil)
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(onRemoteExpand),
            name: NSNotification.Name("com.xa.qin.expand"), object: nil)
    }

    private func makeSettingsMenu() -> NSMenu {
        let menu = NSMenu()
        let prefs = NSMenuItem(title: T("设置"), action: #selector(openSettings), keyEquivalent: ",")
        prefs.target = self
        menu.addItem(prefs)
        let keys = NSMenuItem(title: T("重新启用音量键"), action: #selector(restartMediaKeys), keyEquivalent: "")
        keys.target = self
        menu.addItem(keys)
        let login = NSMenuItem(title: T("开机自动启动"), action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        login.target = self
        login.state = qinLaunchAtLoginEnabled() ? .on : .off
        menu.addItem(login)
        let upd = NSMenuItem(title: T("检查更新"), action: #selector(checkForUpdates), keyEquivalent: "")
        upd.target = self
        menu.addItem(upd)
        let langItem = NSMenuItem(title: T("语言"), action: nil, keyEquivalent: "")
        let langMenu = NSMenu()
        for (code, name) in [("zh", "中文"), ("en", "English")] {
            let it = NSMenuItem(title: name, action: #selector(setLanguage(_:)), keyEquivalent: "")
            it.target = self
            it.representedObject = code
            it.state = hud.model.language == code ? .on : .off
            langMenu.addItem(it)
        }
        langItem.submenu = langMenu
        menu.addItem(langItem)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: T("退出琴瑟"), action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        return menu
    }

    @objc func onStatusClick() {
        guard let button = statusItem.button else { return }
        let isRight = NSApp.currentEvent?.type == .rightMouseUp
        if isRight {
            let menu = makeSettingsMenu()
            statusItem.menu = menu
            button.performClick(nil)
            statusItem.menu = nil
        } else {
            hud.togglePanel(relativeTo: button)
        }
    }


    private func makeBlurItem(title: String, key: String, value: Double) -> NSMenuItem {
        let item = NSMenuItem()
        let w: CGFloat = 250
        let container = NSView(frame: NSRect(x: 0, y: 0, width: w, height: 46))
        let label = NSTextField(labelWithString: title)
        label.font = .systemFont(ofSize: 12)
        label.frame = NSRect(x: 14, y: 26, width: 130, height: 16)
        let valueLabel = NSTextField(labelWithString: "\(Int(value.rounded()))")
        valueLabel.font = .monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        valueLabel.alignment = .right
        valueLabel.tag = 99
        valueLabel.frame = NSRect(x: w - 62, y: 26, width: 44, height: 16)
        let slider = NSSlider(value: value, minValue: 0, maxValue: 60, target: self, action: #selector(blurSliderChanged(_:)))
        slider.identifier = NSUserInterfaceItemIdentifier(key)
        slider.isContinuous = true
        slider.controlSize = .small
        slider.frame = NSRect(x: 14, y: 4, width: w - 28, height: 18)
        container.addSubview(label)
        container.addSubview(valueLabel)
        container.addSubview(slider)
        item.view = container
        return item
    }

    @objc func blurSliderChanged(_ sender: NSSlider) {
        let v = sender.doubleValue
        let key = sender.identifier?.rawValue ?? ""
        if key == "qinBlurUncovered" { hud.model.blurUncovered = v } else { hud.model.blurCovered = v }
        qinPrefs.set(v, forKey: key)
        if let label = sender.superview?.viewWithTag(99) as? NSTextField {
            label.stringValue = "\(Int(v.rounded()))"
        }
    }

    /// 与胶囊同一套图标状态：单输出显示该设备图标，多输出按音量四档
    private func updateStatusIcon(volumeChanging: Bool = false) {
        statusItem.button?.image = NSImage(systemSymbolName: hud.model.topBarSymbol, accessibilityDescription: "琴瑟")
    }

    private func applySettingsAppearance() {
        guard let w = settingsWindow else { return }
        w.appearance = themeAppearance(hud.model.settingsTheme)
        w.contentView?.appearance = w.appearance
    }

    /// 窗口高度跟着设备数量走，不用滚动条
    private func fitSettingsWindow(on screen: NSScreen? = nil) {
        guard let w = settingsWindow, let cv = w.contentView else { return }
        let target = screen ?? w.screen ?? NSScreen.main
        let maxH = min(680, ((target?.visibleFrame.height ?? 900) * 0.82) - 20)
        let h = min(max(cv.fittingSize.height, 420), maxH)
        var frame = w.frame
        let top = frame.maxY
        frame.size = NSSize(width: 460, height: h)
        frame.origin.y = top - h
        w.setFrame(frame, display: true)
    }

    private func placeSettingsWindow(force: Bool) {
        guard let w = settingsWindow else { return }
        guard let s = screenUnderMouse() ?? screenForActiveWindow() ?? NSScreen.main else { return }
        fitSettingsWindow(on: s)
        if !force, w.screen == s { return }
        let f = s.visibleFrame
        let size = w.frame.size
        w.setFrameOrigin(NSPoint(x: f.midX - size.width / 2, y: f.midY - size.height / 2))
    }

    @objc func restartMediaKeys() {
        startMediaKeys(prompt: true)
    }

    @objc func toggleLaunchAtLogin() {
        if !qinSetLaunchAtLogin(!qinLaunchAtLoginEnabled()) {
            let alert = NSAlert()
            alert.messageText = T("设置开机自动启动失败")
            alert.runModal()
        }
    }

    @objc func openSettings() {
        var needsShow = false
        if settingsWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 460, height: 600),
                             styleMask: [.titled, .closable, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
            w.title = "琴瑟"
            w.titleVisibility = .hidden
            w.titlebarAppearsTransparent = true
            w.isOpaque = false
            w.backgroundColor = .clear
            w.hasShadow = false   // 外圈那圈“粗线”主要是投影，关掉只剩系统 1px 描边
            w.isMovableByWindowBackground = false
            w.isReleasedWhenClosed = false
            w.level = .floating
            w.minSize = NSSize(width: 400, height: 400)
            w.standardWindowButton(.closeButton)?.isHidden = false
            w.standardWindowButton(.miniaturizeButton)?.isHidden = true
            w.standardWindowButton(.zoomButton)?.isHidden = true
            w.contentView = DraggableHostingView(rootView: SettingsView(model: hud.model, onOpenSound: { [weak self] in
                self?.openSoundSettings()
            }, onOpenMIDI: { [weak self] in
                self?.openAudioMIDI()
            }, onCheckUpdate: { [weak self] in
                self?.checkForUpdates()
            }, onFeedback: { [weak self] in
                self?.openFeedback()
            }, onDonate: { [weak self] in
                self?.openDonation()
            }, onClose: { [weak self] in
                self?.settingsWindow?.close()
            }))
            settingsWindow = w
            // 点设置窗里别的地方时，结束延迟输入框的编辑并收起蓝色选区
            if settingsClickMonitor == nil {
                settingsClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown]) { [weak self] event in
                    guard let self, let win = self.settingsWindow, event.window === win else { return event }
                    if let editor = win.firstResponder as? NSTextView {
                        let p = editor.convert(event.locationInWindow, from: nil)
                        if !editor.bounds.contains(p) {
                            win.makeFirstResponder(nil)
                        }
                    }
                    return event
                }
            }
            w.delegate = settingsDelegate
            settingsDelegate.onResign = { [weak self] in
                if ProcessInfo.processInfo.environment["QIN_FORCE_MAIN"] == "1" { return }
                self?.hud.model.stopDelayTest()
                self?.settingsWindow?.orderOut(nil)
            }
            settingsDelegate.onClose = { [weak self] in self?.hud.model.stopDelayTest() }
            DispatchQueue.main.async { [weak self] in
                guard let self, let w = self.settingsWindow else { return }
                self.placeSettingsWindow(force: true)
                w.makeKeyAndOrderFront(nil)
            }
            needsShow = true
        }
        settingsDelegate.shownAt = CACurrentMediaTime()
        applySettingsAppearance()
        NSApp.activate(ignoringOtherApps: true)
        if !needsShow {
            placeSettingsWindow(force: false)
            settingsWindow?.makeKeyAndOrderFront(nil)
        }
    }

    @objc func setLanguage(_ sender: NSMenuItem) {
        if let code = sender.representedObject as? String {
            hud.model.language = code
        }
    }

    @objc func checkForUpdates() {
        checkQinUpdate { title, body, link in
            let alert = NSAlert()
            alert.messageText = title
            alert.informativeText = body
            alert.addButton(withTitle: T("好"))
            if let link {
                alert.addButton(withTitle: T("前往下载"))
                if alert.runModal() == .alertSecondButtonReturn {
                    NSWorkspace.shared.open(link)
                }
            } else {
                alert.runModal()
            }
        }
    }

    @objc func openFeedback() {
        if !qinFeedbackURL.isEmpty, let u = URL(string: qinFeedbackURL) {
            NSWorkspace.shared.open(u)
            return
        }
        let alert = NSAlert()
        alert.messageText = T("反馈")
        alert.informativeText = T("反馈渠道还没配置。给我一个邮箱或表单链接就能接上。")
        alert.addButton(withTitle: T("好"))
        alert.runModal()
    }

    @objc func openDonation() {
        donationGen += 1
        let gen = donationGen
        donationWork.forEach { $0.cancel() }
        donationWork = []
        cheerSound?.stop()

        if donationWindow == nil {
            let m = DonationModel()
            donationModel = m
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 340, height: 520),
                             styleMask: [.titled, .closable, .fullSizeContentView],
                             backing: .buffered, defer: false)
            w.title = "有你真好"
            w.titleVisibility = .hidden
            w.titlebarAppearsTransparent = true
            w.isOpaque = false
            w.backgroundColor = .white
            w.hasShadow = true
            w.isMovableByWindowBackground = true
            w.isReleasedWhenClosed = false
            w.level = .floating
            w.standardWindowButton(.closeButton)?.isHidden = true
            w.standardWindowButton(.miniaturizeButton)?.isHidden = true
            w.standardWindowButton(.zoomButton)?.isHidden = true
            w.contentView = DraggableHostingView(rootView: DonationView(model: m,
                onClose: { [weak self] in self?.closeDonation() },
                onAfdian: {
                    if let u = URL(string: "https://afdian.com/a/tack123") { NSWorkspace.shared.open(u) }
                }))
            w.layoutIfNeeded()
            if let cv = w.contentView {
                w.setContentSize(NSSize(width: 340, height: cv.fittingSize.height))
            }
            donationWindow = w
            escMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
                guard e.keyCode == 53, self?.donationWindow?.isKeyWindow == true else { return e }
                self?.closeDonation()
                return nil
            }
        } else {
            donationModel?.praise = (qinIsEN ? qinPraiseLinesEN : qinPraiseLines).randomElement() ?? ""
            donationModel?.message = ""
        }

        guard let w = donationWindow else { return }
        positionDonation(w)
        NSApp.activate(ignoringOtherApps: true)
        w.makeKeyAndOrderFront(nil)

        func schedule(_ delay: Double, _ action: @escaping () -> Void) {
            let item = DispatchWorkItem { [weak self] in
                guard let self, self.donationGen == gen else { return }
                action()
            }
            donationWork.append(item)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
        }
        schedule(1.0) { [weak self] in
            self?.playCheer()
            self?.donationModel?.message = "天气从未如此明媚"
        }
        schedule(4.0) { [weak self] in self?.donationModel?.message = "" }
        schedule(10.0) { [weak self] in self?.donationModel?.message = "你这么好看，在犹豫什么" }
        schedule(14.0) { [weak self] in self?.donationModel?.message = "" }
    }

    private func closeDonation() {
        donationGen += 1
        donationWork.forEach { $0.cancel() }
        donationWork = []
        cheerSound?.stop()
        cheerSound = nil
        donationModel?.message = ""
        donationWindow?.orderOut(nil)
        if let m = escMonitor {
            NSEvent.removeMonitor(m)
            escMonitor = nil
        }
    }

    private func playCheer() {
        guard let data = makeCheerWAV() else { return }
        let s = NSSound(data: data)
        s?.volume = 0.4
        cheerSound = s
        s?.play()
    }

    private func positionDonation(_ w: NSWindow) {
        let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main
        guard let vf = screen?.visibleFrame else { return }
        var f = w.frame
        f.origin.x = vf.midX - f.width / 2
        f.origin.y = vf.midY - f.height / 2
        f.origin.x = max(vf.minX + 8, min(f.origin.x, vf.maxX - f.width - 8))
        f.origin.y = max(vf.minY + 8, min(f.origin.y, vf.maxY - f.height - 8))
        w.setFrame(f, display: true)
    }

    @objc func openSoundSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Sound-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func openAudioMIDI() {
        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Utilities/Audio MIDI Setup.app"))
    }

    @objc func quitApp() {
        NSApp.terminate(nil)
    }

    @objc func onRemoteExpand() {
        DispatchQueue.main.async { self.hud.toggleExpanded() }
    }

    @objc func onRemoteToggle() {
        DispatchQueue.main.async {
            guard let button = self.statusItem.button else { return }
            self.hud.toggle(relativeTo: button)
        }
    }
}

// MARK: - 开机自动启动（LaunchAgent）

let qinLoginAgentLabel = "com.xa.qin"
var qinLoginAgentURL: URL {
    FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/LaunchAgents/\(qinLoginAgentLabel).plist")
}

func qinLaunchAtLoginEnabled() -> Bool {
    FileManager.default.fileExists(atPath: qinLoginAgentURL.path)
}

@discardableResult
func qinSetLaunchAtLogin(_ enabled: Bool) -> Bool {
    let fm = FileManager.default
    let url = qinLoginAgentURL
    if !enabled {
        try? fm.removeItem(at: url)
        return !fm.fileExists(atPath: url.path)
    }
    guard let exe = Bundle.main.executablePath else { return false }
    let plist: [String: Any] = [
        "Label": qinLoginAgentLabel,
        "ProgramArguments": [exe],
        "RunAtLoad": true,
        "ProcessType": "Interactive",
        "LimitLoadToSessionType": "Aqua"
    ]
    do {
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try data.write(to: url, options: .atomic)
        return true
    } catch {
        return false
    }
}

// 调试入口：Qin --set 0.42 / --print / --devices
let cli = CommandLine.arguments
if let i = cli.firstIndex(of: "--launch-at-login"), i + 1 < cli.count {
    let on = ["on", "1", "true"].contains(cli[i + 1].lowercased())
    let ok = qinSetLaunchAtLogin(on)
    print("launch-at-login", qinLaunchAtLoginEnabled() ? "on" : "off", ok ? "ok" : "fail")
    exit(ok ? 0 : 1)
}
if let i = cli.firstIndex(of: "--set"), i + 1 < cli.count, let v = Double(cli[i + 1]) {
    let m = VolumeModel()
    m.setMaster(v)
    print("set", v)
    exit(0)
}
if let i = cli.firstIndex(of: "--select"), i + 1 < cli.count {
    let needle = cli[i + 1]
    let m = VolumeModel()
    if let item = m.items.first(where: { $0.name.localizedCaseInsensitiveContains(needle) }) {
        m.toggleSelection(item)
        print("toggled", item.name, "selected=", m.isSelected(item))
    } else {
        print("not found", needle)
    }
    exit(0)
}
if cli.contains("--route") {
    let m = VolumeModel()
    m.applyRouting()
    print("routed")
    exit(0)
}
if cli.contains("--print") || cli.contains("--devices") {
    let m = VolumeModel()
    for item in m.items {
        let out = item.outVolume ? String(format: "%.2f", m.deviceVolume(item)) : "-"
        print("\(m.isSelected(item) ? "●" : "○") \(item.name)  out=\(item.hasOutput) in=\(item.hasInput) vol=\(out)")
    }
    exit(0)
}

if cli.contains("--battery") {
    for (k, v) in fetchBluetoothBatteries().sorted(by: { $0.key < $1.key }) {
        print(k, "=>", batteryText(v))
    }
    exit(0)
}

if cli.contains("--fix-display") {
    let targets = displayAudioDevices()
    if targets.isEmpty { print("no display audio device") }
    for t in targets {
        let ok = rehandshakeDisplayAudio(t.id)
        print("fix", t.name, ok ? "ok" : "fail")
    }
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
