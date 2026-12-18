import SwiftUI
import AppKit

// MARK: - 数据

enum Status: Equatable {
    case pending, working
    case ok(String)
    case failed(String)
    case blocked            // 有管理员权限仍被系统拦截（App 管理权限）

    var isOK: Bool { if case .ok = self { return true } else { return false } }
}

struct Item: Identifiable {
    let id = UUID()
    let url: URL
    var status: Status = .pending
}

@MainActor
final class Model: ObservableObject {
    static let shared = Model()
    @Published var items: [Item] = []
    @Published var busy = false

    func add(_ urls: [URL]) {
        for u in urls where !items.contains(where: { $0.url.standardizedFileURL == u.standardizedFileURL }) {
            items.append(Item(url: u))
        }
    }

    func remove(_ item: Item) { items.removeAll { $0.id == item.id } }

    func choose() {
        let p = NSOpenPanel()
        p.allowsMultipleSelection = true
        p.canChooseDirectories = true
        p.treatsFilePackagesAsDirectories = false
        p.prompt = L("Add")
        if p.runModal() == .OK { add(p.urls) }
    }

    func repairAll() {
        guard !busy else { return }
        busy = true
        Task {
            for i in items.indices where !items[i].status.isOK {
                items[i].status = .working
                items[i].status = await Repairer.repair(items[i].url.path)
            }
            busy = false
        }
    }
}

// MARK: - 修复（调用 repair.sh，权限不足时用管理员身份重跑）

enum Repairer {
    static func repair(_ path: String) async -> Status {
        await Task.detached { work(path) }.value
    }

    nonisolated static func work(_ path: String) -> Status {
        guard let script = Bundle.main.path(forResource: "repair", ofType: "sh") else {
            return .failed(L("repair.sh is missing from the app"))
        }
        var (_, out) = run("/bin/bash", [script, path])
        if out.contains("STATUS:perm") {
            let (code, adminOut) = run("/usr/bin/osascript", [
                "-e", "on run argv",
                "-e", "do shell script \"/bin/bash \" & quoted form of (item 1 of argv) & \" \" & quoted form of (item 2 of argv) with administrator privileges",
                "-e", "end run", script, path,
            ])
            if code != 0 {
                return adminOut.contains("-128") ? .failed(L("Password entry was cancelled")) : .failed(L("Administrator run failed: ") + adminOut.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            out = adminOut.replacingOccurrences(of: "\r", with: "\n")
            if out.contains("STATUS:perm") { return .blocked }
        }
        let lines = out.split(separator: "\n").map(String.init)
        let done = lines.filter { $0.hasPrefix("DONE:") }.map { doneText(String($0.dropFirst(5))) }
        let errs = lines.filter { $0.hasPrefix("ERR:") }.map { errText(String($0.dropFirst(4))) }
        if out.contains("STATUS:ok") {
            // 通知系统重新登记这个 App，Finder 才会显示正确图示
            if path.hasSuffix(".app") {
                _ = run("/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister", ["-f", path])
            }
            return .ok(done.isEmpty ? L("No problems found, ready to open") : done.joined(separator: " · "))
        }
        return .failed(errs.isEmpty ? L("Unknown error") : errs.joined(separator: L("; ")))
    }

    nonisolated static func doneText(_ code: String) -> String {
        switch code {
        case "quarantine": return L("Quarantine flag removed")
        case "exec": return L("Execute permission restored")
        case "sign": return L("Re-signed")
        case "icon": return L("Icon restored")
        default: return code
        }
    }

    nonisolated static func errText(_ code: String) -> String {
        switch code {
        case "notfound": return L("File not found")
        case "quarantine": return L("Could not remove quarantine flag")
        case "exec": return L("Could not set execute permission")
        default:
            if code.hasPrefix("sign:") { return L("Signing failed: ") + code.dropFirst(5) }
            return code
        }
    }

    nonisolated static func run(_ exe: String, _ args: [String]) -> (Int32, String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: exe)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        do { try p.run() } catch { return (-1, error.localizedDescription) }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(decoding: data, as: UTF8.self))
    }
}

/// 按系统语言取翻译（key 是英文，找不到翻译就显示英文）
func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }

let appName = (Bundle.main.localizedInfoDictionary?["CFBundleDisplayName"] as? String) ?? "Mac App Repair"

func openSettings(_ anchor: String) {
    if let u = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
        NSWorkspace.shared.open(u)
    }
}

// MARK: - 界面

struct ContentView: View {
    @EnvironmentObject var model: Model
    @State private var hover = false

    var body: some View {
        VStack(spacing: 14) {
            dropZone
            if !model.items.isEmpty {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(model.items) { ItemRow(item: $0) }
                    }
                }
                .frame(minHeight: 120, maxHeight: 300)
            }
            HStack {
                Menu(L("Privacy Settings")) {
                    Button(L("App Management (if repair is blocked)")) { openSettings("Privacy_AppBundles") }
                    Button(L("Accessibility")) { openSettings("Privacy_Accessibility") }
                    Button(L("Screen Recording")) { openSettings("Privacy_ScreenCapture") }
                    Button(L("Full Disk Access")) { openSettings("Privacy_AllFiles") }
                    Button(L("Microphone")) { openSettings("Privacy_Microphone") }
                    Button(L("Camera")) { openSettings("Privacy_Camera") }
                    Divider()
                    Button(L("Privacy & Security")) { openSettings("General") }
                }
                .fixedSize()
                if !model.items.isEmpty {
                    Button(L("Clear")) { model.items.removeAll() }.disabled(model.busy)
                }
                Spacer()
                Button {
                    model.repairAll()
                } label: {
                    Text(model.busy ? L("Repairing…") : L("Repair")).frame(minWidth: 80)
                }
                .keyboardShortcut(.defaultAction)
                .controlSize(.large)
                .disabled(model.busy || !model.items.contains { !$0.status.isOK })
            }
        }
        .padding(20)
        .frame(width: 520)
    }

    var dropZone: some View {
        VStack(spacing: 8) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(hover ? Color.accentColor : .secondary)
            Text(L("Drop downloaded apps here")).font(.headline)
            Text(L("Supports .app, .dmg, .pkg and command-line tools · or click to choose"))
                .font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: model.items.isEmpty ? 220 : 130)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                .foregroundStyle(hover ? Color.accentColor : Color.secondary.opacity(0.4))
                .background(RoundedRectangle(cornerRadius: 14).fill(hover ? Color.accentColor.opacity(0.07) : .clear))
        )
        .contentShape(Rectangle())
        .onTapGesture { model.choose() }
        .dropDestination(for: URL.self) { urls, _ in
            model.add(urls.filter(\.isFileURL))
            return true
        } isTargeted: { hover = $0 }
        .animation(.easeOut(duration: 0.15), value: hover)
        .animation(.easeOut(duration: 0.2), value: model.items.isEmpty)
    }
}

struct ItemRow: View {
    @EnvironmentObject var model: Model
    let item: Item

    var body: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: item.url.path))
                .resizable().frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.url.lastPathComponent).font(.body.weight(.medium)).lineLimit(1)
                statusText.font(.caption).lineLimit(2)
            }
            Spacer(minLength: 8)
            switch item.status {
            case .working: ProgressView().controlSize(.small)
            case .ok: Button(L("Open")) { NSWorkspace.shared.open(item.url) }
            case .blocked: Button(L("Settings")) { openSettings("Privacy_AppBundles") }
            default: EmptyView()
            }
            Button { model.remove(item) } label: { Image(systemName: "xmark.circle.fill") }
                .buttonStyle(.plain).foregroundStyle(.tertiary)
                .disabled(model.busy)
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.08)))
    }

    @ViewBuilder var statusText: some View {
        switch item.status {
        case .pending: Text(L("Waiting")).foregroundStyle(.secondary)
        case .working: Text(L("Repairing…")).foregroundStyle(.secondary)
        case .ok(let s): Text(verbatim: "✓ \(s)").foregroundStyle(.green)
        case .failed(let s): Text(verbatim: "✗ \(s)").foregroundStyle(.red)
        case .blocked: Text(verbatim: "✗ " + L("Blocked by macOS: allow this app in \"App Management\", then try again")).foregroundStyle(.orange)
        }
    }
}

// MARK: - 入口

final class AppDelegate: NSObject, NSApplicationDelegate {
    // 支持把文件直接拖到程序坞图标上
    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in Model.shared.add(urls) }
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

@main
struct AppRepairApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        Window(appName, id: "main") {
            ContentView().environmentObject(Model.shared)
        }
        .windowResizability(.contentSize)
    }
}
