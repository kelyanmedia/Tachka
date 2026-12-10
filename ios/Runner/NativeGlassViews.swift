import Flutter
import UIKit

/// Native iOS 26 Liquid Glass views embedded into Flutter as platform views.
///
/// - `carpro/glass_tabbar`: system `UITabBar` for the bottom navigation
///   (floating glass capsule with the draggable selection lens on iOS 26).
/// - `carpro/glass_segmented`: system `UISegmentedControl` (Liquid Glass
///   styling on iOS 26, the same control Telegram uses).
enum NativeGlassViews {
  static func register(with registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "CarproNativeGlass") else {
      return
    }
    let messenger = registrar.messenger()
    registrar.register(
      GlassTabBarFactory(messenger: messenger),
      withId: "carpro/glass_tabbar"
    )
    registrar.register(
      GlassSegmentedFactory(messenger: messenger),
      withId: "carpro/glass_segmented"
    )
  }
}

private func color(fromArgb value: Any?) -> UIColor? {
  guard let number = value as? NSNumber else { return nil }
  let argb = number.uint32Value
  return UIColor(
    red: CGFloat((argb >> 16) & 0xFF) / 255,
    green: CGFloat((argb >> 8) & 0xFF) / 255,
    blue: CGFloat(argb & 0xFF) / 255,
    alpha: CGFloat((argb >> 24) & 0xFF) / 255
  )
}

// MARK: - Bottom navigation (system UITabBar, Liquid Glass on iOS 26)

private final class GlassTabBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    GlassTabBarPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any] ?? [:],
      messenger: messenger
    )
  }
}

private final class LayoutReportingTabBar: UITabBar {
  var onLayout: (() -> Void)?

  override func layoutSubviews() {
    super.layoutSubviews()
    onLayout?()
  }
}

private final class GlassTabBarPlatformView: NSObject, FlutterPlatformView, UITabBarDelegate,
  UIGestureRecognizerDelegate
{
  private let container: UIView
  private let tabBar = LayoutReportingTabBar()
  /// Dark capsule under the glass platter: keeps the glass dark (and the
  /// labels readable) when white product cards scroll underneath.
  private let backdrop = UIView()
  private var isDark = true
  private let channel: FlutterMethodChannel
  /// A press-and-hold opened a menu: the tap the bar reports on release
  /// must not switch tabs.
  private var suppressSelect = false
  /// Only this tab opens a menu on press-and-hold (-1: none).
  private var longPressIndex = -1
  private var selectedBeforeLongPress: UITabBarItem?

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any],
    messenger: FlutterBinaryMessenger
  ) {
    container = UIView(frame: frame)
    container.backgroundColor = .clear
    channel = FlutterMethodChannel(
      name: "carpro/glass_tabbar_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    backdrop.isUserInteractionEnabled = false
    backdrop.layer.cornerCurve = .continuous
    container.addSubview(backdrop)

    tabBar.frame = container.bounds
    tabBar.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    tabBar.delegate = self
    tabBar.onLayout = { [weak self] in self?.layoutBackdrop() }
    container.addSubview(tabBar)

    let items = (args["items"] as? [[String: Any]] ?? []).enumerated().map { index, item in
      let original = item["original"] as? Bool ?? false
      let icon = Self.image(from: item["icon"], original: original)
      let tabItem = UITabBarItem(title: item["title"] as? String, image: icon, tag: index)
      tabItem.selectedImage = icon
      return tabItem
    }
    tabBar.setItems(items, animated: false)
    apply(args)

    let longPress = UILongPressGestureRecognizer(
      target: self, action: #selector(handleLongPress(_:)))
    longPress.minimumPressDuration = 0.45
    longPress.cancelsTouchesInView = true
    longPress.delegate = self
    tabBar.addGestureRecognizer(longPress)

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      if call.method == "update", let args = call.arguments as? [String: Any] {
        self.apply(args)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func image(from value: Any?, original: Bool = false) -> UIImage? {
    guard let data = value as? FlutterStandardTypedData,
      let image = UIImage(data: data.data, scale: 3)
    else { return nil }
    return image.withRenderingMode(original ? .alwaysOriginal : .alwaysTemplate)
  }

  /// The glass capsule is the widest subview that is clearly shorter than
  /// the bar area (the rest of the bar's height is the home indicator zone).
  private func platterFrame() -> CGRect? {
    var best: CGRect?
    func visit(_ view: UIView, depth: Int) {
      for sub in view.subviews {
        let frame = sub.convert(sub.bounds, to: container)
        if frame.height >= 44, frame.height <= 90,
          frame.width >= container.bounds.width * 0.5,
          frame.width < container.bounds.width - 1 || frame.height < tabBar.bounds.height - 1
        {
          if best == nil || frame.width * frame.height > best!.width * best!.height {
            best = frame
          }
        }
        if depth < 2 { visit(sub, depth: depth + 1) }
      }
    }
    visit(tabBar, depth: 0)
    return best
  }

  private func layoutBackdrop() {
    guard let frame = platterFrame() else {
      backdrop.isHidden = true
      return
    }
    backdrop.isHidden = false
    backdrop.frame = frame.insetBy(dx: 1, dy: 1)
    backdrop.layer.cornerRadius = backdrop.frame.height / 2
  }

  private func apply(_ args: [String: Any]) {
    isDark = args["isDark"] as? Bool ?? true
    if let index = args["longPressIndex"] as? Int { longPressIndex = index }
    container.overrideUserInterfaceStyle = isDark ? .dark : .light
    backdrop.backgroundColor = color(fromArgb: args["backdropColor"])
      ?? (isDark ? UIColor(white: 0.08, alpha: 0.72) : UIColor(white: 1, alpha: 0.7))
    if let tint = color(fromArgb: args["selectedColor"]) {
      tabBar.tintColor = tint
    }
    if let unselected = color(fromArgb: args["unselectedColor"]) {
      tabBar.unselectedItemTintColor = unselected
    }
    let items = tabBar.items ?? []
    if let titles = args["titles"] as? [String] {
      for (index, title) in titles.enumerated() where index < items.count {
        items[index].title = title
      }
    }
    if let badges = args["badges"] as? [String] {
      let badgeColor = color(fromArgb: args["badgeColor"])
      for (index, badge) in badges.enumerated() where index < items.count {
        items[index].badgeValue = badge.isEmpty ? nil : badge
        items[index].badgeColor = badgeColor
      }
    }
    if let icons = args["icons"] as? [Any] {
      let originals = args["originalIcons"] as? [Bool] ?? []
      for (index, payload) in icons.enumerated() where index < items.count {
        let original = index < originals.count && originals[index]
        let icon = Self.image(from: payload, original: original)
        items[index].image = icon
        items[index].selectedImage = icon
      }
    }
    if let index = args["selectedIndex"] as? Int, index >= 0, index < items.count {
      if tabBar.selectedItem !== items[index] {
        tabBar.selectedItem = items[index]
      }
    }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    if suppressSelect {
      suppressSelect = false
      if let previous = selectedBeforeLongPress { tabBar.selectedItem = previous }
      return
    }
    channel.invokeMethod("select", arguments: item.tag)
  }

  func gestureRecognizer(
    _ gestureRecognizer: UIGestureRecognizer,
    shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
  ) -> Bool { true }

  /// Tabs are laid out evenly across the glass capsule.
  private func itemIndex(at point: CGPoint) -> Int? {
    let count = tabBar.items?.count ?? 0
    guard count > 0 else { return nil }
    let frame = platterFrame() ?? tabBar.frame
    guard frame.width > 0 else { return nil }
    let raw = Int(((point.x - frame.minX) / frame.width) * CGFloat(count))
    return min(max(raw, 0), count - 1)
  }

  @objc private func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
    switch recognizer.state {
    case .began:
      guard let index = itemIndex(at: recognizer.location(in: container)),
        index == longPressIndex
      else { return }
      selectedBeforeLongPress = tabBar.selectedItem
      suppressSelect = true
      UIImpactFeedbackGenerator(style: .medium).impactOccurred()
      channel.invokeMethod("longPress", arguments: index)
    case .ended, .cancelled, .failed:
      guard suppressSelect else { return }
      // The bar reports its tap right after release; drop the guard later
      // so the next real tap still works if no tap was reported.
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
        guard let self else { return }
        self.suppressSelect = false
        if let previous = self.selectedBeforeLongPress, self.tabBar.selectedItem !== previous {
          self.tabBar.selectedItem = previous
        }
        self.selectedBeforeLongPress = nil
      }
    default:
      break
    }
  }

  func view() -> UIView { container }
}

// MARK: - Segmented control

private final class GlassSegmentedFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    GlassSegmentedPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any] ?? [:],
      messenger: messenger
    )
  }
}

private final class GlassSegmentedPlatformView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let control: UISegmentedControl
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any],
    messenger: FlutterBinaryMessenger
  ) {
    container = UIView(frame: frame)
    container.backgroundColor = .clear
    let labels = args["labels"] as? [String] ?? []
    control = UISegmentedControl(items: labels)
    channel = FlutterMethodChannel(
      name: "carpro/glass_segmented_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    control.frame = container.bounds
    control.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    control.selectedSegmentIndex = args["selectedIndex"] as? Int ?? 0
    control.addTarget(self, action: #selector(valueChanged), for: .valueChanged)
    container.addSubview(control)
    applyStyle(args)

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      guard call.method == "update", let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      if let labels = args["labels"] as? [String] {
        for (index, label) in labels.enumerated() where index < self.control.numberOfSegments {
          self.control.setTitle(label, forSegmentAt: index)
        }
      }
      if let index = args["selectedIndex"] as? Int, index != self.control.selectedSegmentIndex {
        self.control.selectedSegmentIndex = index
      }
      self.applyStyle(args)
      result(nil)
    }
  }

  private func applyStyle(_ args: [String: Any]) {
    let isDark = args["isDark"] as? Bool ?? true
    container.overrideUserInterfaceStyle = isDark ? .dark : .light
    let fontSize = CGFloat(args["fontSize"] as? Double ?? 15)
    let normal = color(fromArgb: args["textColor"]) ?? .label
    let selected = color(fromArgb: args["selectedTextColor"]) ?? normal
    control.setTitleTextAttributes(
      [
        .font: UIFont.systemFont(ofSize: fontSize, weight: .medium),
        .foregroundColor: normal.withAlphaComponent(0.72),
      ],
      for: .normal
    )
    control.setTitleTextAttributes(
      [
        .font: UIFont.systemFont(ofSize: fontSize, weight: .semibold),
        .foregroundColor: selected,
      ],
      for: .selected
    )
    if let tint = color(fromArgb: args["selectedTint"]) {
      control.selectedSegmentTintColor = tint
    }
  }

  @objc private func valueChanged() {
    UISelectionFeedbackGenerator().selectionChanged()
    channel.invokeMethod("valueChanged", arguments: control.selectedSegmentIndex)
  }

  func view() -> UIView { container }
}
