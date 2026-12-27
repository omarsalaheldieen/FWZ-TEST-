import Flutter
import UIKit
import WebKit

/// Landscape screen for a game page from `assets/`. Only passes messages
/// between the page and Dart; see `.claude/SHAKE_WELL_REFERENCE.md`.
final class GameViewController: UIViewController, WKNavigationDelegate {
  fileprivate static var channel: FlutterMethodChannel?

  /// The game on screen, or none.
  private(set) static weak var current: GameViewController?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "com.fwz/game", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      let text = call.arguments as? String ?? ""
      switch call.method {
      case "open":
        if current == nil {
          let game = GameViewController(folder: text)
          current = game
          registrar.viewController?.present(game, animated: true)
        }
      case "send": current?.tell(text)
      case "close": current?.leave()
      default: return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
    self.channel = channel
  }

  private let folder: String
  private var web: WKWebView!

  // Lies under the page until the page says that its intro is over
  private var cover: UIImageView?

  private init(folder: String) {
    self.folder = folder
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .fullScreen
  }

  required init?(coder: NSCoder) { nil }

  override var prefersStatusBarHidden: Bool { true }
  override var prefersHomeIndicatorAutoHidden: Bool { true }
  override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

  // The steering thumb must not pull in the notifications or the switcher
  override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }

  override func loadView() {
    let page = GamePage()
    let settings = WKWebViewConfiguration()
    settings.setURLSchemeHandler(page, forURLScheme: GamePage.scheme)
    settings.userContentController.add(page, name: "fwz")
    settings.mediaTypesRequiringUserActionForPlayback = []
    web = WKWebView(frame: .zero, configuration: settings)
    web.navigationDelegate = self
    web.isOpaque = false
    web.backgroundColor = .clear
    web.scrollView.isScrollEnabled = false
    web.scrollView.contentInsetAdjustmentBehavior = .never
    // The web engine starts slowly: meanwhile the first picture of the
    // page's intro, at the same place
    let picture = GamePage.file("/\(folder)/start.webp")
    let cover = UIImageView(image: picture.flatMap { UIImage(data: $0) })
    cover.contentMode = .scaleAspectFit
    self.cover = cover
    view = UIView()
    view.backgroundColor = UIColor(red: 0, green: 22 / 255, blue: 43 / 255, alpha: 1)
    for layer: UIView in [cover, web] {
      layer.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      view.addSubview(layer)
    }
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    web.load(URLRequest(url: URL(string: "\(GamePage.scheme)://app/\(folder)/index.html")!))
    NotificationCenter.default.addObserver(
      self, selector: #selector(pause),
      name: UIApplication.willResignActiveNotification, object: nil)
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    UIApplication.shared.isIdleTimerDisabled = true
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    UIApplication.shared.isIdleTimerDisabled = false
  }

  // Out of memory: the page cannot be used any more
  func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { leave() }

  @objc private func pause() { tell("{\"type\":\"pause\"}") }

  fileprivate func leave() {
    guard !isBeingDismissed else { return }
    presentingViewController?.dismiss(animated: true) {
      Self.current = nil
      Self.channel?.invokeMethod("closed", arguments: nil)
    }
  }

  private func tell(_ json: String) { web.evaluateJavaScript("fwz(\(json))") }

  fileprivate func uncover() {
    cover?.removeFromSuperview()
    cover = nil
  }
}

/// Serves the page from the app package and takes its messages. Apart from
/// the screen, because the web view keeps it alive.
private final class GamePage: NSObject, WKURLSchemeHandler, WKScriptMessageHandler {
  static let scheme = "fwz-game"

  private static let mimeTypes = [
    "html": "text/html", "js": "text/javascript", "webp": "image/webp",
    "png": "image/png", "woff2": "font/woff2", "ttf": "font/ttf",
  ]

  /// What `assets/` holds at this path, or nothing.
  static func file(_ path: String) -> Data? {
    let key = FlutterDartProject.lookupKey(forAsset: "assets" + path)
    let file = Bundle.main.path(forResource: key, ofType: nil)
    return file.flatMap { FileManager.default.contents(atPath: $0) }
  }

  func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
    guard let url = task.request.url else { return }
    let data = Self.file(url.path)
    let type = Self.mimeTypes[url.pathExtension] ?? "application/octet-stream"
    // Not a plain URLResponse: `fetch` needs a status
    task.didReceive(
      HTTPURLResponse(
        url: url, statusCode: data == nil ? 404 : 200, httpVersion: nil,
        headerFields: ["Content-Type": type])!)
    task.didReceive(data ?? Data())
    task.didFinish()
  }

  func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}

  func userContentController(
    _ controller: WKUserContentController, didReceive message: WKScriptMessage
  ) {
    guard let text = message.body as? String else { return }
    switch text {
    case "shown": GameViewController.current?.uncover()
    case "close": GameViewController.current?.leave()
    default: GameViewController.channel?.invokeMethod("message", arguments: text)
    }
  }
}
