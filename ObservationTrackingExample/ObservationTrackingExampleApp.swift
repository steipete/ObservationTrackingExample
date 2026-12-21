import SwiftUI

@main
struct ObservationTrackingExampleApp: App {
    @State private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView(appState: appState)
                .onAppear(perform: appState.openAppKitWindow)
        }
    }
}

@MainActor
final class AppState: Sendable {
    let dataModel = SharedDataModel()
    private var appKitWindowController: AppKitWindowController?
    
    func openAppKitWindow() {
        if appKitWindowController == nil {
            appKitWindowController = AppKitWindowController(dataModel: dataModel)
        }
        appKitWindowController?.showWindow(nil)
        appKitWindowController?.window?.makeKeyAndOrderFront(nil)
    }
}
