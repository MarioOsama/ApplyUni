import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  // Screen privacy for the document preview (spec 007, research R10).
  // Everything is only live between `enable` and `disable`; the Dart side
  // counts nested calls, so each call here is final.
  private var privacyChannel: FlutterMethodChannel?
  private var privacyEnabled = false
  private var privacyObservers: [NSObjectProtocol] = []
  private var coverView: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    registerScreenPrivacyChannel()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func registerScreenPrivacyChannel() {
    guard let registrar = self.registrar(forPlugin: "ScreenPrivacy") else { return }
    let channel = FlutterMethodChannel(
      name: "apply_uni/screen_privacy",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "enable":
        self?.enableScreenPrivacy()
        result(nil)
      case "disable":
        self?.disableScreenPrivacy()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    privacyChannel = channel
  }

  private func enableScreenPrivacy() {
    if !privacyEnabled {
      privacyEnabled = true
      let center = NotificationCenter.default
      privacyObservers = [
        // The app switcher takes its snapshot as the app resigns active.
        center.addObserver(
          forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.showCover() },
        center.addObserver(
          forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.hideCover() },
        center.addObserver(
          forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.sendCaptured() },
      ]
    }
    // Dart learns the current state at once, not only on the next change.
    sendCaptured()
  }

  private func disableScreenPrivacy() {
    privacyEnabled = false
    privacyObservers.forEach { NotificationCenter.default.removeObserver($0) }
    privacyObservers = []
    hideCover()
  }

  private func sendCaptured() {
    let screen = window?.screen ?? UIScreen.main
    privacyChannel?.invokeMethod("captureChanged", arguments: screen.isCaptured)
  }

  private func showCover() {
    guard privacyEnabled, coverView == nil, let window = window else { return }
    let cover = UIView(frame: window.bounds)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    // The app background, AppColors.ghost (0xFFF9F8FF) in
    // lib/core/theme/app_colors.dart; native code can't read Dart tokens, so
    // change both together.
    cover.backgroundColor = UIColor(
      red: 0xF9 / 255.0, green: 0xF8 / 255.0, blue: 0xFF / 255.0, alpha: 1)
    window.addSubview(cover)
    coverView = cover
  }

  private func hideCover() {
    coverView?.removeFromSuperview()
    coverView = nil
  }
}
