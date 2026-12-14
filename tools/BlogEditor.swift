// Blog Editor — native macOS app wrapping the local Keystatic editor.
// Starts the Astro dev server, shows the editor in a WKWebView, and saves with
// a native ⌘S menu item (no browser, no "Save page" dialog). Stops the server
// on quit. Build via tools/build-editor-app.sh.
import Cocoa
import WebKit

let kRepoPath = "/Users/zinu/Zinu/Project/Profile/zinukim"
let kEditorURL = "http://localhost:4321/keystatic"
let kPort = 4321

@discardableResult
func shell(_ cmd: String) -> String {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/bin/bash")
    p.arguments = ["-lc", cmd]
    var env = ProcessInfo.processInfo.environment
    env["PATH"] = "/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    p.environment = env
    let out = Pipe()
    p.standardOutput = out
    p.standardError = Pipe()
    do { try p.run() } catch { return "" }
    p.waitUntilExit()
    let data = out.fileHandleForReading.readDataToEndOfFile()
    return String(data: data, encoding: .utf8) ?? ""
}

func portUp() -> Bool {
    return !shell("lsof -ti:\(kPort)").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func editorReady() -> Bool {
    return shell("curl -s -o /dev/null -w '%{http_code}' \(kEditorURL)").contains("200")
}

class AppDelegate: NSObject, NSApplicationDelegate, WKNavigationDelegate {
    var window: NSWindow!
    var webView: WKWebView!
    var startedServer = false

    func applicationDidFinishLaunching(_ note: Notification) {
        buildMenu()
        buildWindow()
        DispatchQueue.global(qos: .userInitiated).async { self.ensureServerThenLoad() }
    }

    func buildWindow() {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1120, height: 840),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false)
        window.center()
        window.title = "Blog Editor"
        window.setFrameAutosaveName("BlogEditorWindow")
        window.minSize = NSSize(width: 720, height: 560)

        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default() // persistent localStorage/indexedDB -> draft recovery
        webView = WKWebView(frame: .zero, configuration: cfg)
        webView.navigationDelegate = self
        window.contentView = webView
        window.makeKeyAndOrderFront(nil)

        webView.loadHTMLString(
            "<html><body style=\"font-family:-apple-system,system-ui;display:flex;height:100vh;margin:0;align-items:center;justify-content:center;color:#6c6f73;background:#f5f5f2;font-size:15px\">Starting the blog editor\u{2026}</body></html>",
            baseURL: nil)
    }

    func ensureServerThenLoad() {
        if !portUp() {
            startedServer = true
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/bin/bash")
            p.arguments = ["-lc", "cd '\(kRepoPath)' && exec /usr/local/bin/npm run dev"]
            var env = ProcessInfo.processInfo.environment
            env["PATH"] = "/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
            p.environment = env
            p.standardOutput = FileHandle.nullDevice
            p.standardError = FileHandle.nullDevice
            try? p.run()
        }
        for _ in 0..<90 {
            if editorReady() { break }
            Thread.sleep(forTimeInterval: 0.5)
        }
        DispatchQueue.main.async {
            if let url = URL(string: kEditorURL) { self.webView.load(URLRequest(url: url)) }
        }
    }

    @objc func saveEntry() {
        let js = "(function(){var b=Array.prototype.find.call(document.querySelectorAll('button'),function(x){return /^(save|create)$/i.test((x.textContent||'').trim())&&!x.disabled;});if(b){b.click();}})()"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    @objc func reloadEditor() { webView.reload() }

    func buildMenu() {
        let main = NSMenu()

        let appItem = NSMenuItem(); main.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(NSMenuItem(title: "Hide Blog Editor", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h"))
        appMenu.addItem(.separator())
        appMenu.addItem(NSMenuItem(title: "Quit Blog Editor", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        appItem.submenu = appMenu

        let fileItem = NSMenuItem(); main.addItem(fileItem)
        let fileMenu = NSMenu(title: "File")
        let save = NSMenuItem(title: "Save", action: #selector(saveEntry), keyEquivalent: "s"); save.target = self
        fileMenu.addItem(save)
        let reload = NSMenuItem(title: "Reload", action: #selector(reloadEditor), keyEquivalent: "r"); reload.target = self
        fileMenu.addItem(reload)
        fileItem.submenu = fileMenu

        let editItem = NSMenuItem(); main.addItem(editItem)
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(NSMenuItem(title: "Undo", action: Selector(("undo:")), keyEquivalent: "z"))
        let redo = NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(redo)
        editMenu.addItem(.separator())
        editMenu.addItem(NSMenuItem(title: "Cut", action: Selector(("cut:")), keyEquivalent: "x"))
        editMenu.addItem(NSMenuItem(title: "Copy", action: Selector(("copy:")), keyEquivalent: "c"))
        editMenu.addItem(NSMenuItem(title: "Paste", action: Selector(("paste:")), keyEquivalent: "v"))
        editMenu.addItem(NSMenuItem(title: "Select All", action: Selector(("selectAll:")), keyEquivalent: "a"))
        editItem.submenu = editMenu

        NSApp.mainMenu = main
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { return true }

    func applicationWillTerminate(_ note: Notification) {
        if startedServer { shell("lsof -ti:\(kPort) | xargs kill 2>/dev/null; true") }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = AppDelegate()
app.delegate = delegate
app.activate(ignoringOtherApps: true)
app.run()
