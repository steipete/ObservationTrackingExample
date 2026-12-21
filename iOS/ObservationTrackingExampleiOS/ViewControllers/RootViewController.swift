import SwiftUI
import UIKit

final class RootViewController: UIViewController {
    private let model = SharedDataModel()
    private let containerStackView = UIStackView()
    private let separator = UIView()
    private var separatorConstraints: [NSLayoutConstraint] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Observation Tracking Demo"
        traitOverrides.appModel = model

        containerStackView.distribution = .fillEqually
        containerStackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerStackView)
        separator.backgroundColor = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(separator)

        NSLayoutConstraint.activate([
            containerStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            containerStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])

        addPane(UIKitDemoViewController(), title: "UIKit View", color: .systemBlue)
        let swiftUI = SwiftUIDemoView().environment(\.appModel, model)
        addPane(UIHostingController(rootView: swiftUI), title: "SwiftUI View", color: .systemGreen)
        updatePaneLayout()
    }

    private func addPane(_ child: UIViewController, title: String, color: UIColor) {
        let pane = UIView()
        pane.backgroundColor = .systemBackground
        containerStackView.addArrangedSubview(pane)

        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = color
        label.textAlignment = .center
        // Give the scroll view all extra space, even after resizing a hosted SwiftUI view.
        label.setContentHuggingPriority(.required, for: .vertical)
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.translatesAutoresizingMaskIntoConstraints = false
        pane.addSubview(label)

        addChild(child)
        child.view.translatesAutoresizingMaskIntoConstraints = false
        pane.addSubview(child.view)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: pane.topAnchor, constant: 16),
            label.leadingAnchor.constraint(equalTo: pane.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: pane.trailingAnchor, constant: -16),
            child.view.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 8),
            child.view.leadingAnchor.constraint(equalTo: pane.leadingAnchor),
            child.view.trailingAnchor.constraint(equalTo: pane.trailingAnchor),
            child.view.bottomAnchor.constraint(equalTo: pane.bottomAnchor),
        ])
        child.didMove(toParent: self)
    }

    private func updatePaneLayout() {
        let sideBySide = traitCollection.horizontalSizeClass == .regular && traitCollection.verticalSizeClass == .regular
        let axis: NSLayoutConstraint.Axis = sideBySide ? .horizontal : .vertical
        guard separatorConstraints.isEmpty || containerStackView.axis != axis else { return }

        // The root view owns the pins between the separator and the stack.
        NSLayoutConstraint.deactivate(separatorConstraints)
        containerStackView.axis = axis
        if sideBySide {
            separatorConstraints = [
                separator.widthAnchor.constraint(equalToConstant: 1),
                separator.topAnchor.constraint(equalTo: containerStackView.topAnchor),
                separator.bottomAnchor.constraint(equalTo: containerStackView.bottomAnchor),
                separator.centerXAnchor.constraint(equalTo: containerStackView.centerXAnchor),
            ]
        } else {
            separatorConstraints = [
                separator.heightAnchor.constraint(equalToConstant: 1),
                separator.leadingAnchor.constraint(equalTo: containerStackView.leadingAnchor),
                separator.trailingAnchor.constraint(equalTo: containerStackView.trailingAnchor),
                separator.centerYAnchor.constraint(equalTo: containerStackView.centerYAnchor),
            ]
        }
        NSLayoutConstraint.activate(separatorConstraints)
    }

    @available(iOS 26.0, *)
    override func updateProperties() {
        super.updateProperties()
        applyTheme()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updatePaneLayout()
        if #available(iOS 26.0, *) {
            return
        }
        applyTheme()
    }

    private func applyTheme() {
        view.window?.overrideUserInterfaceStyle = model.theme.userInterfaceStyle
    }
}
