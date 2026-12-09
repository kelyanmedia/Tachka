import Flutter
import GoogleMaps
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let screenshotChannelName = "uz.carpro.app/screenshot_blocker"
  private var blurView: UIVisualEffectView?
  private var screenshotBlocked = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("AIzaSyANRFttHGREd1jztqRbrADvUE6O1Re7QJs")

    let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)

    // Required for FCM on iOS (FlutterAppDelegate is UNUserNotificationCenterDelegate).
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    // Register after Flutter/plugins init so APNs token can be forwarded to FCM.
    application.registerForRemoteNotifications()

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(appWillResignActive),
      name: UIApplication.willResignActiveNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(appDidBecomeActive),
      name: UIApplication.didBecomeActiveNotification,
      object: nil
    )

    return result
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    NativeGlassViews.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: screenshotChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "enable":
        self?.setScreenshotBlocked(true)
        result(nil)
      case "disable":
        self?.setScreenshotBlocked(false)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func setScreenshotBlocked(_ enabled: Bool) {
    screenshotBlocked = enabled
    DispatchQueue.main.async {
      if enabled {
        self.enableSecureOverlay()
      } else {
        self.disableSecureOverlay()
        self.hideAppSwitcherBlur()
      }
    }
  }

  private func keyWindow() -> UIWindow? {
    if let window = self.window {
      return window
    }
    return UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
  }



  /// Do not reparent `window.layer` into a secure `UITextField`.
  /// That trick blanks screenshots, but it crashes Flutter as soon as
  /// checkout opens (platform views / Impeller). iOS only hides the
  /// screen in the app switcher instead.
  private func enableSecureOverlay() {
    screenshotBlocked = true
  }

  private func disableSecureOverlay() {
    screenshotBlocked = false
    hideAppSwitcherBlur()
  }

  @objc private func appWillResignActive() {
    guard screenshotBlocked else { return }
    showAppSwitcherBlur()
  }

  @objc private func appDidBecomeActive() {
    hideAppSwitcherBlur()
  }

  private func showAppSwitcherBlur() {
    guard blurView == nil, let window = keyWindow() else { return }
    let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterialDark))
    blur.frame = window.bounds
    blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(blur)
    blurView = blur
  }

  private func hideAppSwitcherBlur() {
    blurView?.removeFromSuperview()
    blurView = nil
  }
}
