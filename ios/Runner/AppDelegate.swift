import UIKit
import Flutter
import flutter_downloader
import TSBackgroundFetch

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
    FlutterDownloaderPlugin.setPluginRegistrantCallback(registerPlugins)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

private func registerPlugins(registry: FlutterPluginRegistry) {
    if (!registry.hasPlugin("FlutterDownloaderPlugin")) {
       FlutterDownloaderPlugin.register(with: registry.registrar(forPlugin: "FlutterDownloaderPlugin")!)
    }
}
