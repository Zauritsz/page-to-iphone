import SwiftUI
import WebKit

@main
struct PageApp: App {
    var body: some Scene { WindowGroup { PageView().ignoresSafeArea() } }
}

/// Shows www/index.html from inside the app. The page can't open anything on the internet by itself:
/// a tapped link opens in Safari, everything else is refused.
struct PageView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> PageController { PageController() }
    func updateUIViewController(_ c: PageController, context: Context) {}
}

final class PageController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    private var web: WKWebView!
    private static let www = Bundle.module.url(forResource: "www", withExtension: nil)!
    private static let store = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("page.json")

    override func viewDidLoad() {
        super.viewDidLoad()
        let c = WKWebViewConfiguration(); c.userContentController.add(self, name: "app")
        // iOS may clear a web page's localStorage. The app keeps its own copy and puts it back at the start.
        let saved = (try? String(contentsOf: Self.store, encoding: .utf8)) ?? "{}"
        let script = """
        (() => { const saved = \(saved); for (const k in saved) if (localStorage.getItem(k) === null) localStorage.setItem(k, saved[k]);
          let last = ''; const keep = () => { const now = JSON.stringify({...localStorage}); if (now !== last) { last = now; webkit.messageHandlers.app.postMessage({save: now}); } };
          setInterval(keep, 1000); addEventListener('pagehide', keep); document.addEventListener('visibilitychange', keep);
          navigator.vibrate = () => { webkit.messageHandlers.app.postMessage({tap: 1}); return true; }; })();
        """
        c.userContentController.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web = WKWebView(frame: view.bounds, configuration: c); web.autoresizingMask = [.flexibleWidth, .flexibleHeight]; web.navigationDelegate = self
        web.isOpaque = false; web.backgroundColor = .systemBackground; web.scrollView.contentInsetAdjustmentBehavior = .always
        view.addSubview(web); load()
    }
    private func load() { web.loadFileURL(Self.www.appendingPathComponent("index.html"), allowingReadAccessTo: Self.www) }

    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        guard let u = a.request.url else { return decisionHandler(.cancel) }
        if u.isFileURL || u.absoluteString == "about:blank" { return decisionHandler(.allow) }
        if a.navigationType == .linkActivated, ["https", "mailto"].contains(u.scheme ?? "") { UIApplication.shared.open(u) }
        decisionHandler(.cancel)
    }
    func webViewWebContentProcessDidTerminate(_ w: WKWebView) { load() }   // iOS closed the page to save memory

    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        guard let b = m.body as? [String: Any] else { return }
        if b["tap"] != nil { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        if let s = b["save"] as? String, let d = s.data(using: .utf8), (try? JSONSerialization.jsonObject(with: d)) is [String: String] {
            try? FileManager.default.createDirectory(at: Self.store.deletingLastPathComponent(), withIntermediateDirectories: true); try? d.write(to: Self.store, options: .atomic)
        }
    }
}
