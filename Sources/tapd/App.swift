import SwiftUI

@main
struct TapdApp: App {
    @StateObject private var manager = MultitouchManager.shared

    var body: some Scene {
        WindowGroup {
            TouchVisualizationView(manager: manager)
                .frame(minWidth: 500, minHeight: 380)
                .background(Color(nsColor: .windowBackgroundColor))
                .onAppear {
                    manager.start()
                }
                .onDisappear {
                    manager.stop()
                }
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 600, height: 440)
    }
}
