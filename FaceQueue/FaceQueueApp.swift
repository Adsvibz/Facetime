import SwiftUI

@main
struct FaceQueueApp: App {
    @StateObject private var queue = CallQueue()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(queue)
                .preferredColorScheme(.dark)
        }
    }
}
