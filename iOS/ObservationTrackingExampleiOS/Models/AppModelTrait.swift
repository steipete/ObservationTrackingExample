import UIKit

struct AppModelTrait: UITraitDefinition {
    static let defaultValue: SharedDataModel? = nil
    static let name = "AppModel"
    static let identifier = "com.example.AppModelTrait"
}

extension UITraitCollection {
    var appModel: SharedDataModel? { self[AppModelTrait.self] }
}

extension UIMutableTraits {
    var appModel: SharedDataModel? {
        get { self[AppModelTrait.self] }
        set { self[AppModelTrait.self] = newValue }
    }
}
