import SwiftUI

@main
struct VYBEFeature1App: App {
    @StateObject private var store = AccountStore()
    var body: some Scene {
        WindowGroup { AccountRootView().environmentObject(store) }
    }
}
