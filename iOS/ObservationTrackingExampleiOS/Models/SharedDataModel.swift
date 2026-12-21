import Observation
import UIKit

@Observable
@MainActor
final class SharedDataModel {
    var text = "Hello from iOS!"
    var counter = 0
    var isLoading = false
    var theme: Theme = .light

    enum Theme: String, CaseIterable {
        case light = "Light"
        case dark = "Dark"
        case auto = "Auto"
        
        var userInterfaceStyle: UIUserInterfaceStyle {
            switch self {
            case .light: return .light
            case .dark: return .dark
            case .auto: return .unspecified
            }
        }
    }
    
    func incrementCounter() {
        counter += 1
    }

    func resetCounter() {
        counter = 0
    }

    func loadData() async {
        isLoading = true
        defer { isLoading = false }

        // Simulate a network request.
        try? await Task.sleep(for: .seconds(2))
        text = "Data loaded at \(Date().formatted())"
        incrementCounter()
    }
}
