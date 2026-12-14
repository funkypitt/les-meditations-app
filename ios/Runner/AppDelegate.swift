import UIKit
import Flutter
import flutter_downloader
import TSBackgroundFetch
import ObjectiveC

// UIScene life cycle (required by the iOS 27 SDK): the Flutter engine is created
// with the scene, so the plugins register in didInitializeImplicitFlutterEngine,
// after didFinishLaunching has returned.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // iOS only accepts background task handlers before the launch finishes, and the
    // background_fetch plugin now hears about the launch too late to do it itself.
    TSBackgroundFetch.sharedInstance().didFinishLaunching()
    AppDelegate.silenceBackgroundFetchLaunch()
    FlutterDownloaderPlugin.setPluginRegistrantCallback(registerPlugins)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  /// With scenes, Flutter tells the plugins about the launch once the scene connects.
  /// background_fetch would then register its task a second time, and iOS answers a
  /// second registration with an exception that closes the app. The registration is
  /// done above, so the plugin's own launch handler is replaced by one that does nothing.
  private static func silenceBackgroundFetchLaunch() {
    guard let plugin: AnyClass = NSClassFromString("BackgroundFetchPlugin") else { return }
    let selector = #selector(UIApplicationDelegate.application(_:didFinishLaunchingWithOptions:))
    guard let method = class_getInstanceMethod(plugin, selector) else { return }
    let quiet: @convention(block) (AnyObject, UIApplication, NSDictionary?) -> Bool = { _, _, _ in true }
    method_setImplementation(method, imp_implementationWithBlock(unsafeBitCast(quiet, to: AnyObject.self)))
  }
}

private func registerPlugins(registry: FlutterPluginRegistry) {
    if (!registry.hasPlugin("FlutterDownloaderPlugin")) {
       FlutterDownloaderPlugin.register(with: registry.registrar(forPlugin: "FlutterDownloaderPlugin")!)
    }
}
