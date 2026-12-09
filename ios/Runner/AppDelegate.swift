import Flutter
import UIKit
import app_links

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 必须在 Firebase 初始化(Dart 侧 Firebase.initializeApp)之前。
    AnalyticsDebugMode.apply()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    engineBridge.pluginRegistry.registrar(forPlugin: "CoFitLaunchLinkForwarder")?
      .addSceneDelegate(LaunchLinkForwarder.shared)
  }
}

/// TestFlight 与开发构建自动打开 Analytics 调试模式,事件立刻出现在 Firebase console 的
/// DebugView;App Store 安装的包关掉(change add-launch-analytics T9)。
///
/// 调试模式本来靠启动参数 `-FIRAnalyticsDebugEnabled` 打开,TestFlight 安装的包带不了。
/// SDK 初始化时读 UserDefaults 的 `/google/measurement/debug_mode`,这里在初始化前直接写它。
/// 每次启动按安装来源重写:同一台设备从 TestFlight 版换成 App Store 版时会关回去。
/// 只影响上传节奏(调试模式不攒批、立刻上传)和 DebugView,收集的内容不变,事件照常进报表。
///
/// 真机上装好新版本后的第一次启动可能不算(SDK 可能先于这里读开关,firebase-ios-sdk#14182
/// 有人报告同样现象):完全关掉再开一次即可。SDK 只在它判断「不是 App Store 安装」时才读这个开关
/// (模拟器、收据名 `sandboxReceipt` 的 TestFlight 包都算),与下面的判断一致。
enum AnalyticsDebugMode {
  static let defaultsKey = "/google/measurement/debug_mode"

  static func apply() {
    UserDefaults.standard.set(isTestInstall, forKey: defaultsKey)
  }

  /// 判断不了时当作 App Store 包(关)。
  private static var isTestInstall: Bool {
    #if targetEnvironment(simulator)
    // 模拟器的收据文件名和 App Store 包一样是 `receipt`,不能用下面的判断。
    return true
    #else
    // Xcode 装到真机的开发构建带描述文件;TestFlight、App Store 的包都没有。
    if Bundle.main.path(forResource: "embedded", ofType: "mobileprovision") != nil {
      return true
    }
    // TestFlight 安装的包收据文件名是 `sandboxReceipt`,App Store 的是 `receipt`。
    return Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
    #endif
  }
}

/// 把「拉起 App 的那条链接」交给 app_links(change add-invite-landing T6)。
///
/// App 用 UIScene 生命周期:冷启动时的链接(网页邀请链接、旧的 `cofit://` 链接)只在
/// `scene(_:willConnectTo:options:)` 的 connectionOptions 里。app_links 6.4.1 只听
/// AppDelegate 的回调;Flutter 给没迁移到 UIScene 的插件的兜底会把它转成
/// `didFinishLaunchingWithOptions`,app_links 不处理这个,于是冷启动的邀请丢了。
/// App 运行中再点链接走 `continueUserActivity` / `openURLContexts`,Flutter 的兜底能转给
/// app_links,不用这里管。
///
/// 升级到支持 UIScene 的 app_links 7(要 Flutter 3.44)后删掉它。
final class LaunchLinkForwarder: NSObject, FlutterSceneLifeCycleDelegate {
  static let shared = LaunchLinkForwarder()

  /// 返回 false:不算「处理了」,其他插件照样拿得到连接参数。
  @objc(scene:willConnectToSession:options:)
  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    guard let options = connectionOptions else {
      return false
    }
    for activity in options.userActivities
    where activity.activityType == NSUserActivityTypeBrowsingWeb {
      if let url = activity.webpageURL {
        AppLinks.shared.handleLink(url: url)
      }
    }
    for context in options.urlContexts {
      AppLinks.shared.handleLink(url: context.url)
    }
    return false
  }
}
