import AppKit
import SwiftUI
import ScreenCaptureKit
import CoreAudio
import CoreImage
import Carbon.HIToolbox
import Combine
import UniformTypeIdentifiers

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
    "设备": "Devices",
    "在面板中显示": "Show in panel",
    "重新扫描": "Rescan",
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
    "未命名设备": "Unnamed device"
]

var qinIsEN: Bool { (qinPrefs.string(forKey: "qinLanguage") ?? "zh") == "en" }

func T(_ zh: String) -> String {
    qinIsEN ? (qinEnglish[zh] ?? zh) : zh
}

func qinAggLabel(_ n: Int) -> String {
    if n >= 2 { return qinIsEN ? "Aggregate (\(n))" : "聚合（已选 \(n) 台）" }
    return qinIsEN ? "Aggregate (current)" : "聚合（当前已选）"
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

let qinAggregateUID = "com.xa.alloutput"
let qinAggregateName = "全部输出"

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
        return AudioItem(id: id, uid: uid,
                         name: agg ? qinAggregateName : deviceName(id),
                         hasOutput: ho, hasInput: hi,
                         outVolume: !agg && ho && isControllable(id, kAudioObjectPropertyScopeOutput),
                         inVolume: !agg && hi && isControllable(id, kAudioObjectPropertyScopeInput),
                         outChannels: outCh,
                         isAggregate: agg)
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
    @Published var capsuleClear: Bool = (qinPrefs.object(forKey: "qinCapsuleClear") as? Bool) ?? true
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
    @Published var defaultOutputID: AudioDeviceID = 0
    @Published var ratioLocked: Bool = UserDefaults.standard.bool(forKey: "ratioLocked")
    /// 聚合时每台设备的音量比例（按设备 UID 记）
    @Published var outputRatios: [String: Double] = VolumeModel.loadRatios() {
        didSet { qinPrefs.set(outputRatios, forKey: "qinOutputRatios") }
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
    private var defaultListener: AudioObjectPropertyListenerBlock?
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
        refresh()
        listenDefaultDevice()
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
        // 连点合并：等 130ms 只跑最后一次，避免反复建/拆聚合
        routingWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            let existing = allDeviceIDs().first { deviceUID($0) == qinAggregateUID }

            if let ex = existing, memberUIDs.count >= 2,
               Set(aggregateMemberUIDs(ex)) == Set(memberUIDs) {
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
                if let id = created { setDefaultOutput(id) }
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
                self.defaultOutputID = def
                self.defaultInputID = defIn
                self.systemOutputID = defSys
                self.items = devs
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
                }
                // 设备临时掉线时保留选择，避免被系统默认设备顶掉；回来后自动恢复
                if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1", presentSelected.count != self.selected.count {
                    NSLog("[琴瑟] selection keeps %d, present %d", self.selected.count, presentSelected.count)
                }
                self.installListeners()
                self.reconcileDefaultWithSelection()
                self.autoSwitchIfNeeded(devs)
                self.syncMaster()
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
        var a = propAddress(kAudioHardwarePropertyDefaultOutputDevice)
        let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            DispatchQueue.main.async { self?.refresh() }
        }
        defaultListener = block
        AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &a, DispatchQueue.main, block)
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
    var listedItems: [AudioItem] {
        items.filter { !$0.isAggregate && $0.hasOutput && !isHiddenDevice($0) }
    }

    /// 所有输入设备（有增益的可以拖，没有的只显示静态槽）
    var listedInputs: [AudioItem] {
        items.filter { !$0.isAggregate && $0.hasInput && !isHiddenDevice($0) }
    }

    /// 输入设备单选：设成系统默认输入
    func setDefaultInput(_ item: AudioItem) {
        guard item.hasInput else { return }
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

    func setPreferredOutput(_ uid: String) {
        preferredOutputUID = uid
        lastPrefOutPresent = !uid.isEmpty && (uid == "aggregate" ? selectedOutputItems.count >= 2 : items.contains { $0.uid == uid && $0.hasOutput })
        if uid == "aggregate" {
            version += 1
            if selected.count >= 2 { applyRouting() }
            return
        }
        guard let d = items.first(where: { $0.uid == uid && $0.hasOutput && !$0.isAggregate }) else { return }
        selected = [d.uid]
        volumeTargetUID = nil
        saveSelection()
        version += 1
        applyRouting()
    }

    func setFallbackOutput(_ uid: String) { fallbackOutputUID = uid }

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

        let prefOutNow = !preferredOutputUID.isEmpty &&
            (preferredOutputUID == "aggregate"
                ? selectedOutputItems.count >= 2
                : devices.contains { $0.uid == preferredOutputUID && $0.hasOutput })
        let prefOutAppeared = prefOutNow && !lastPrefOutPresent
        let prefOutLost = !prefOutNow && lastPrefOutPresent
        lastPrefOutPresent = prefOutNow

        if suppressInitialAutoApply {
            suppressInitialAutoApply = false
            return
        }

        // 多输出聚合时不去抢系统默认
        guard outputPriorityEnabled,
              let cur = devices.first(where: { $0.id == defaultOutputID }),
              !cur.isAggregate, selected.count <= 1 else { return }
        if prefOutAppeared {
            if preferredOutputUID == "aggregate" {
                if selectedOutputItems.count >= 2 { applyRouting() }
            } else if let p = devices.first(where: { $0.uid == preferredOutputUID && $0.hasOutput && !$0.isAggregate }),
                      !selected.contains(p.uid) {
                selected = [p.uid]; saveSelection(); applyRouting()
            }
        } else if prefOutLost {
            if fallbackOutputUID == "aggregate" {
                if selectedOutputItems.count >= 2 { applyRouting() }
            } else if !fallbackOutputUID.isEmpty, fallbackOutputUID != "auto",
                      let f = devices.first(where: { $0.uid == fallbackOutputUID && $0.hasOutput && !$0.isAggregate }),
                      !selected.contains(f.uid) {
                selected = [f.uid]; saveSelection(); applyRouting()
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
        if systemDeviceUID == "aggregate" {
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
        if mediaDeviceUID == "aggregate" {
            if selectedOutputItems.count >= 2 { applyRouting() }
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
        if rule.deviceUID == "aggregate" {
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
        if let ex = allDeviceIDs().first(where: { deviceUID($0) == qinAggregateUID }) {
            if Set(aggregateMemberUIDs(ex)) == Set(members) { return ex }
            destroyAggregate(uid: qinAggregateUID)
        }
        let main = selectedOutputItems.first(where: { $0.outVolume })?.uid ?? members.first
        var created = createAggregate(members: members, main: main)
        if created == nil { usleep(200_000); created = createAggregate(members: members, main: main) }
        return created
    }

    /// 指定 App 到前台时切到对应扬声器，离开后恢复
    func handleFrontmost(bundleID: String?) {
        guard let bid = bundleID, !bid.isEmpty, bid != Bundle.main.bundleIdentifier else { return }
        if let rule = usageRules.first(where: { $0.enabled && ($0.kind ?? "app") == "app" && !$0.appBundleID.isEmpty && $0.appBundleID == bid }),
           rule.deviceUID == "aggregate" || items.contains(where: { $0.uid == rule.deviceUID && $0.hasOutput && !$0.isAggregate }) {
            if activeUsageRuleID == nil {
                usageRestoreUID = items.first(where: { $0.id == defaultOutputID })?.uid
            }
            activeUsageRuleID = rule.id
            if rule.deviceUID == "aggregate" {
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
        guard let item = topVolumeTarget else { return master }
        return deviceVolume(item)
    }

    /// 顶部图标：单选 = 该设备类型图标（不看有没有音量控制）；多选 = 普通扬声器
    var topVolumeSymbol: String {
        let chosen = items.filter { isSelected($0) && !$0.isAggregate }
        if chosen.count == 1 { return audioSymbol(for: chosen[0]) }
        return "speaker.fill"
    }

    func setTopVolume(_ value: Double) {
        if let item = topVolumeTarget { setDevice(item, value) }
        else { setMaster(value) }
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
                if self.didInitialSync && changed { self.onVolumeChange?(primary) }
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
        guard let item = items.first(where: { $0.id == defaultOutputID && $0.outVolume && !$0.isAggregate }) else { return false }
        let v = min(1, max(0, deviceVolume(item) + delta))
        setDevice(item, v)
        return true
    }

    func setMasterVerified(_ value: Double) -> Bool {
        setMaster(value)
        return !controllableSelection.isEmpty
    }

    func setDevice(_ item: AudioItem, _ value: Double, scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeOutput) {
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
        item.outVolume && item.outAdjustable && !unwritableOutputs.contains(item.uid)
    }

    func deviceVolume(_ item: AudioItem, scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeOutput) -> Double {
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

    var notes: [String] {
        items.filter { $0.hasOutput && !$0.outVolume }.map(\.name)
    }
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

struct CapsuleView: View {
    @ObservedObject var model: VolumeModel
    var onExpand: () -> Void

    private let barStart: CGFloat = 70
    private let barWidth: CGFloat = 215

    private var fg: Color { model.capsuleDarkText ? Color(red: 0.08, green: 0.09, blue: 0.11) : .white }
    private var fgShadow: Color { model.capsuleDarkText ? .clear : .black.opacity(0.30) }

    var body: some View {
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
                VolumeTrack(showKnob: true, value: model.master, tint: fg, knobColor: fg, trackOpacity: 0.28) { model.setMaster($0) }
                    .frame(width: barWidth, height: 18)
                    .position(x: barStart + barWidth / 2, y: 32.75)
                .transition(.opacity)
            } else {
                SegmentedVolumeBar(value: model.master, segments: 16, color: fg) { model.setMaster($0) }
                    .frame(width: barWidth, height: 18)
                    .position(x: barStart + barWidth / 2, y: 33)
                    .animation(nil, value: model.master)
                    .transition(.opacity)
            }

            percentBubble
                .position(x: bubbleX, y: 15.5)
                .animation(nil, value: model.master)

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
            .position(x: 279, y: 48)
            .opacity(model.capsuleHovering || ProcessInfo.processInfo.environment["QIN_HOVER"] == "1" ? 1 : 0)
            .animation(.easeOut(duration: 0.15), value: model.capsuleHovering)
            .help(T("选择输出设备"))
        }
        .frame(width: 308, height: 65.5)
        // 只淡内容，玻璃底不动：先文字/条消失，再整窗淡出
        .opacity(model.capsuleContentOpacity)
        .animation(.easeInOut(duration: 0.18), value: model.capsuleContentOpacity)
        .background {
            ZStack {
                Capsule(style: .continuous)
                    .fill(model.capsuleDarkText ? Color.black.opacity(0.12) : Color.clear)
                Capsule(style: .continuous)
                    .fill(Color.clear)
                    .glassEffect(capsuleBackgroundGlass, in: Capsule(style: .continuous))
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(model.capsuleDarkText ? Color.black.opacity(0.16) : Color.white.opacity(0.10),
                                  lineWidth: 0.8)
            }
            .clipShape(Capsule(style: .continuous))
        }
    }

    /// 三种状态：静音 / 正常 / 顶格
    private var capsuleSymbol: String {
        if model.master < 0.001 { return "speaker.slash.fill" }
        if model.master >= 0.99 { return "speaker.wave.3.fill" }
        return "speaker.wave.2.fill"
    }


    /// 浅色背景给一点深色底色，保证黑字和胶囊轮廓都看得见
    private var capsuleBackgroundGlass: Glass {
        // 跟随「胶囊玻璃」设置：原生磨砂 / 高透玻璃
        let base: Glass = model.capsuleClear ? .clear : .regular
        if model.capsuleDarkText { return base.tint(.black.opacity(0.22)) }
        // 白底误判时也能看清：浅色文字永远配一层深色底
        return base.tint(.black.opacity(0.34))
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
        min(barStart + barWidth - 16, max(barStart + 16, barStart + 7 + (barWidth - 14) * CGFloat(model.master)))
    }

    private var percentBubble: some View {
        Text("\(Int((model.master * 100).rounded()))%")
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
            Text(item.name)
                .font(.system(size: 13))
                .foregroundStyle(fg.opacity(0.98))
                .lineLimit(1)
                .truncationMode(.middle)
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
        .onTapGesture { model.setDefaultInput(item) }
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

                Text(item.name)
                    .font(.system(size: 13))
                    .foregroundStyle(fg.opacity(0.98))
                    .shadow(color: fgShadow, radius: 2, y: 0.5)
                    .lineLimit(1)
                    .truncationMode(.middle)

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
    let model = VolumeModel()
    private var panel: HUDPanel?
    var isPanelShowing: Bool { panel?.isVisible == true }
    private var currentScreen: NSScreen?
    private var outsideMonitor: Any?
    private var hoverTimer: Timer?
    private var capsuleHideWork: DispatchWorkItem?
    private var fadeOutWork: DispatchWorkItem?
    private var autoHideArmed = false

    var isVisible: Bool { panel?.isVisible ?? false }

    override init() {
        super.init()
        // 不监听 didResignActive：非激活面板一 makeKey 就会触发它，面板刚显示就被藏起来
    }

    @objc private func appResigned() {
        if ProcessInfo.processInfo.environment["QIN_FORCE_MAIN"] == "1" { return }
        hide()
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
        guard let button else { return }
        autoHideArmed = true
        model.frosted = false         // 按键弹出：高透
        if isVisible && !model.expanded {
            scheduleCapsuleHide(after: model.capsuleSeconds)
            return
        }
        model.expanded = false
        show(relativeTo: button, captureBackdrop: false, takeFocus: true)
        scheduleCapsuleHide(after: model.capsuleSeconds)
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

    func show(relativeTo button: NSStatusBarButton, captureBackdrop: Bool = true, takeFocus: Bool = true) {
        model.refresh()
        let size = desiredSize()
        let p = panel ?? makePanel()
        panel = p

        // 状态栏图标被折叠/菜单栏重建时 button.window 可能为 nil，不能因此不显示面板
        let buttonWindow = button.window
        var screenRect: NSRect
        if let bw = buttonWindow {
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
            ?? NSScreen.screens.first(where: { $0.frame.contains(mouse) })
            ?? NSScreen.screens.first
            ?? buttonWindow?.screen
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
                self.model.capsuleBackdrop = sample?.capsuleImage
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
    }

    func hide() {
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
                // 一次连续淡出：内容略早、玻璃随后，整体 0.30s ease-in-out
                fadeOutWork?.cancel()
                model.capsuleContentOpacity = 0
                NSAnimationContext.runAnimationGroup { ctx in
                    ctx.duration = 0.30
                    ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                    p.animator().alphaValue = 0
                }
                let out = DispatchWorkItem { [weak self] in
                    self?.panel?.orderOut(nil)
                    // 隐藏后再复位，下次弹出不会先闪一帧空玻璃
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
            if !panel.frame.contains(NSEvent.mouseLocation) { self.hide() }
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
    override var mouseDownCanMoveWindow: Bool { true }
}

final class SettingsWindowDelegate: NSObject, NSWindowDelegate {
    var onResign: (() -> Void)?
    var shownAt: CFTimeInterval = 0

    func windowDidResignKey(_ notification: Notification) {
        // 打开面板内的文件选择/弹窗时不要误关设置窗；刚显示的头 0.6s 也忽略
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            guard NSApp.modalWindow == nil else { return }
            guard CACurrentMediaTime() - self.shownAt > 0.6 else { return }
            self.onResign?()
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
    private var capsuleClearBinding: Binding<Bool> {
        Binding(get: { model.capsuleClear },
                set: { model.capsuleClear = $0; qinPrefs.set($0, forKey: "qinCapsuleClear") })
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                combinedCard
                usageCard
                if model.selectedOutputItems.filter({ $0.outVolume }).count >= 2 {
                    ratioCard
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
            Rectangle()
                .fill(.clear)
                .glassEffect(.regular, in: Rectangle())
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
            let sel = model.selectedOutputItems
            if sel.count >= 2 || pref == "aggregate" {
                prefOptions.append(("aggregate", qinAggLabel(sel.count)))
            }
        }
        prefOptions += devices.map { ($0.uid, $0.name) }
        var fallbackOptions: [(String, String)] = [("", T("不指定")), ("auto", T("自动记住当前"))]
        if !input, model.selectedOutputItems.count >= 2 || fallback == "aggregate" {
            fallbackOptions.append(("aggregate", qinAggLabel(0)))
        }
        fallbackOptions += devices.map { ($0.uid, $0.name) }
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
        if model.selectedOutputItems.count >= 2 {
            opts.append(("aggregate", T("聚合")))
        }
        opts += devices.map { ($0.uid, $0.name) }
        let name = uid == "aggregate"
            ? T("聚合")
            : (devices.first(where: { $0.uid == uid })?.name ?? T("不指定"))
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
        if model.selectedOutputItems.count >= 2 {
            deviceOptions.append(("aggregate", T("聚合")))
        }
        deviceOptions += devices.map { ($0.uid, $0.name) }
        let active = model.activeUsageRuleID == rule.id
        let deviceName = rule.deviceUID == "aggregate"
            ? T("聚合")
            : (devices.first(where: { $0.uid == rule.deviceUID })?.name ?? T("不指定"))

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Circle()
                    .fill(active ? Color.green : Color.white.opacity(0.18))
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
                .fill(active ? Color.green.opacity(0.10) : Color.white.opacity(0.05))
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

    private var ratioCard: some View {
        let devices = model.selectedOutputItems.filter { $0.outVolume }
        return card(T("聚合比例"), icon: "chart.pie") {
            Text(T("比例是聚合音量的份额：勾选才生效，至少两台；不勾选跟随主音量"))
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
            ForEach(devices) { item in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 9) {
                        Image(systemName: audioSymbol(for: item))
                            .font(.system(size: 11))
                            .frame(width: 16)
                            .foregroundStyle(model.ratioOn(item) ? Color.blue : Color.secondary)
                        Text(item.name)
                            .font(.system(size: 12))
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Toggle("", isOn: Binding(
                            get: { model.ratioOn(item) },
                            set: { model.setRatioOn($0, for: item) }))
                            .toggleStyle(.checkbox)
                            .controlSize(.small)
                            .labelsHidden()
                            .help("按比例分配主音量")
                    }
                    HStack(spacing: 8) {
                        Text(T("比例"))
                            .font(.system(size: 10.5))
                            .foregroundStyle(.secondary)
                        Menu {
                            ForEach([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0], id: \.self) { r in
                                Button("\(Int(r * 100))%") { model.setRatio(r, for: item) }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text("\(Int(model.ratio(for: item) * 100))%")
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
                        .disabled(!model.ratioOn(item))
                        .opacity(model.ratioOn(item) ? 1 : 0.35)
                        if model.ratioOn(item) {
                            Text("→ \(Int((model.master * model.ratio(for: item) * 100).rounded()))%")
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
                Text(T("胶囊玻璃")).font(.system(size: 12)).foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: capsuleClearBinding) {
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
            deviceGroup(T("输入"), devices: model.items.filter { $0.hasInput && !$0.isAggregate })
            deviceGroup(T("输出"), devices: model.items.filter { $0.hasOutput && !$0.isAggregate })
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

    private func startMediaKeys() {
        // 请求辅助功能权限（媒体键监听需要）
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(opts)
        if ProcessInfo.processInfo.environment["QIN_DEBUG"] == "1" {
            NSLog("[琴瑟] AX trusted=%d", trusted ? 1 : 0)
        }

        let mask = CGEventMask(1 << 14) // NX_SYSDEFINED
        // 系统会在超时/输入时停用 tap，回调里要自己重新打开
        activeMediaTap = nil
        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                if let t = activeMediaTap { CGEvent.tapEnable(tap: t, enable: true) }
                return Unmanaged.passUnretained(event)
            }
            if type.rawValue == 14,
               let ns = NSEvent(cgEvent: event), ns.subtype.rawValue == 8 {
                let data1 = ns.data1
                let key = (data1 >> 16) & 0xFF
                let isDown = (data1 & 0x0100) == 0
                // 音量/静音键自己处理，返回 nil 吃掉，系统 OSD 就不会再弹
                let handled = (key == 0 || key == 1 || key == 7)
                guard handled else { return Unmanaged.passUnretained(event) }
                if isDown, let app = NSApp.delegate as? AppDelegate {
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
                        NSLog("[琴瑟] media key=%d before=%.3f after=%.3f", key, before, m.topVolume)
                    }
                }
                // 音量键一律吃掉：不让系统 OSD 和其他 App 抢
                return nil
            }
            return Unmanaged.passUnretained(event)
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
        CGEvent.tapEnable(tap: tap, enable: true)
        // 定时检查，一旦被系统/其他 App 顶掉就重新打开
        mediaTapWatch?.invalidate()
        let watch = Timer(timeInterval: 3, repeats: true) { _ in
            if let t = activeMediaTap, !CGEvent.tapIsEnabled(tap: t) {
                CGEvent.tapEnable(tap: t, enable: true)
            }
        }
        RunLoop.main.add(watch, forMode: .common)
        mediaTapWatch = watch
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        hud.onOpenSettings = { [weak self] in self?.openSettings() }
        hud.model.$version
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.updateStatusIcon(volumeChanging: true) }
            .store(in: &cancellables)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "speaker.wave.2.fill", accessibilityDescription: "琴瑟")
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
        startMediaKeys()
        startFallbackHotKeys()
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            self?.hud.model.handleFrontmost(bundleID: app?.bundleIdentifier)
        }
        hud.model.handleFrontmost(bundleID: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
        NSApp.setActivationPolicy(.accessory)
        if ProcessInfo.processInfo.environment["QIN_SETTINGS"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.openSettings() }
        }
        if ProcessInfo.processInfo.environment["QIN_DONATE"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.openDonation() }
        }
        if ProcessInfo.processInfo.environment["QIN_UPDATE"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.checkForUpdates() }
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

    private var iconResetWork: DispatchWorkItem?

    /// 调音量时短暂显示档位（1/2/3 格），1.6s 后回到当前设备图标
    private func updateStatusIcon(volumeChanging: Bool = false) {
        let v = hud.model.topVolume
        let showLevel = volumeChanging
        let name: String
        if v < 0.001 {
            name = "speaker.slash.fill"
        } else if showLevel {
            if v < 0.34 { name = "speaker.wave.1.fill" }
            else if v < 0.67 { name = "speaker.wave.2.fill" }
            else { name = "speaker.wave.3.fill" }
        } else {
            name = hud.model.topVolumeSymbol
        }
        statusItem.button?.image = NSImage(systemSymbolName: name, accessibilityDescription: "琴瑟")
        if volumeChanging {
            iconResetWork?.cancel()
            let work = DispatchWorkItem { [weak self] in self?.updateStatusIcon() }
            iconResetWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6, execute: work)
        }
    }

    private func applySettingsAppearance() {
        guard let w = settingsWindow else { return }
        w.appearance = themeAppearance(hud.model.settingsTheme)
        w.contentView?.appearance = w.appearance
    }

    /// 窗口高度跟着设备数量走，不用滚动条
    private func fitSettingsWindow() {
        guard let w = settingsWindow, let cv = w.contentView else { return }
        let maxH = min(680, ((NSScreen.main?.visibleFrame.height ?? 900) * 0.82) - 20)
        let h = min(max(cv.fittingSize.height, 420), maxH)
        var frame = w.frame
        let top = frame.maxY
        frame.size = NSSize(width: 420, height: h)
        frame.origin.y = top - h
        w.setFrame(frame, display: true)
    }

    @objc func openSettings() {
        var needsShow = false
        if settingsWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 600),
                             styleMask: [.titled, .closable, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
            w.title = "琴瑟"
            w.titleVisibility = .hidden
            w.titlebarAppearsTransparent = true
            w.isOpaque = false
            w.backgroundColor = .clear
            w.hasShadow = false   // 外圈那圈“粗线”主要是投影，关掉只剩系统 1px 描边
            w.isMovableByWindowBackground = true
            w.isReleasedWhenClosed = false
            w.level = .floating
            w.minSize = NSSize(width: 360, height: 400)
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
            w.delegate = settingsDelegate
            settingsDelegate.onResign = { [weak self] in self?.settingsWindow?.orderOut(nil) }
            DispatchQueue.main.async { [weak self] in
                guard let self, let w = self.settingsWindow else { return }
                self.fitSettingsWindow()
                w.center()
                w.makeKeyAndOrderFront(nil)
            }
            needsShow = true
        }
        settingsDelegate.shownAt = CACurrentMediaTime()
        applySettingsAppearance()
        NSApp.activate(ignoringOtherApps: true)
        if !needsShow { settingsWindow?.makeKeyAndOrderFront(nil) }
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

// 调试入口：Qin --set 0.42 / --print / --devices
let cli = CommandLine.arguments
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

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
