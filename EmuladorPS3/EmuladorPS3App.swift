import SwiftUI

@main
struct EmuladorPS3App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .tint(.ps3Accent)
        }
    }
}
