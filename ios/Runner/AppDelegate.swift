import Flutter
import UIKit
import app_links

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    engineBridge.pluginRegistry.registrar(forPlugin: "CoFitLaunchLinkForwarder")?
      .addSceneDelegate(LaunchLinkForwarder.shared)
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
