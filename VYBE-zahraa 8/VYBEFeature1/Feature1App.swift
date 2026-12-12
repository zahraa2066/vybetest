import SwiftUI
import FirebaseCore

// Sets up Firebase when the app launches.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct VYBEFeature1App: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var store = AccountStore()

    var body: some Scene {
        WindowGroup { AccountRootView().environmentObject(store) }
    }
}
