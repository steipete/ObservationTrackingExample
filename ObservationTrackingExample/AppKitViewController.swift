import Cocoa

@MainActor
final class AppKitViewController: NSViewController {
    private let dataModel: SharedDataModel
    private let colors: [(name: String, color: NSColor)] = [
        ("Blue", .systemBlue), ("Red", .systemRed), ("Green", .systemGreen), ("Yellow", .systemYellow)
    ]
    
    private let messageTextField = NSTextField()
    private let counterLabel = NSTextField()
    private let decrementButton = NSButton()
    private let incrementButton = NSButton()
    private let enabledCheckbox = NSButton(checkboxWithTitle: "Feature Enabled", target: nil, action: nil)
    private let colorPopupButton = NSPopUpButton()
    private let sliderValueLabel = NSTextField()
    private let slider = NSSlider()
    private let resetButton = NSButton()
    private let updateIndicator = NSTextField()
    
    init(dataModel: SharedDataModel) {
        self.dataModel = dataModel
        super.init(nibName: nil, bundle: nil)
    }
        
    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        messageTextField.target = self
        messageTextField.action = #selector(messageChanged(_:))
        messageTextField.delegate = self
        
        enabledCheckbox.target = self
        enabledCheckbox.action = #selector(enabledChanged(_:))
        
        decrementButton.target = self
        decrementButton.action = #selector(decrementCounter)
        
        incrementButton.target = self
        incrementButton.action = #selector(incrementCounter)
        
        resetButton.target = self
        resetButton.action = #selector(resetAll)
        
        colorPopupButton.target = self
        colorPopupButton.action = #selector(colorChanged(_:))
        
        slider.target = self
        slider.action = #selector(sliderChanged(_:))
        slider.isContinuous = true
    }
    
    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 550, height: 750))
        view.wantsLayer = true
        
        let mainStack = NSStackView()
        mainStack.orientation = .vertical
        mainStack.spacing = 0
        
        let headerView = createHeaderSection()
        mainStack.addArrangedSubview(headerView)
        
        let explanationView = createExplanationSection()
        mainStack.addArrangedSubview(explanationView)
        
        let controlsContainer = NSView()
        controlsContainer.wantsLayer = true
        
        let controlsView = createControlsSection()
        controlsContainer.addSubview(controlsView)
        controlsView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            controlsView.topAnchor.constraint(equalTo: controlsContainer.topAnchor, constant: 20),
            controlsView.leadingAnchor.constraint(equalTo: controlsContainer.leadingAnchor, constant: 20),
            controlsView.trailingAnchor.constraint(equalTo: controlsContainer.trailingAnchor, constant: -20),
            controlsView.bottomAnchor.constraint(lessThanOrEqualTo: controlsContainer.bottomAnchor, constant: -20)
        ])
        
        mainStack.addArrangedSubview(controlsContainer)
        
        let footerView = createFooterSection()
        mainStack.addArrangedSubview(footerView)
        
        view.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.topAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        headerView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        explanationView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        controlsContainer.setContentHuggingPriority(.defaultLow, for: .vertical)
        footerView.setContentHuggingPriority(.defaultHigh, for: .vertical)
    }
    
    private func createHeaderSection() -> NSView {
        let container = NSView()
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.spacing = 8
        stack.alignment = .centerX
        
        let titleIcon = NSImageView()
        titleIcon.image = NSImage(systemSymbolName: "macwindow", accessibilityDescription: nil)
        titleIcon.contentTintColor = .systemOrange
        titleIcon.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 30, weight: .regular)
        stack.addArrangedSubview(titleIcon)
        
        let titleLabel = NSTextField(labelWithString: "AppKit Window")
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.alignment = .center
        stack.addArrangedSubview(titleLabel)
        
        let subtitleLabel = NSTextField(labelWithString: "This window uses traditional AppKit with automatic observation")
        subtitleLabel.font = .systemFont(ofSize: 13)
        subtitleLabel.textColor = .secondaryLabelColor
        subtitleLabel.alignment = .center
        stack.addArrangedSubview(subtitleLabel)
        
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
        ])
        
        return container
    }
    
    private func createExplanationSection() -> NSView {
        let container = NSView()
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.systemBlue.withAlphaComponent(0.05).cgColor
        
        let explanationText = """
        🔍 How AppKit Observation Works:
        
        1. In viewWillLayout(), we read properties from our @Observable model
        2. AppKit automatically tracks these property accesses
        3. When any tracked property changes, viewWillLayout() is called again
        4. The UI updates without manual KVO or notifications!
        
        ⚡️ Try it: Change values in either window and watch them sync instantly!
        """
        
        let textField = NSTextField(wrappingLabelWithString: explanationText)
        textField.isEditable = false
        textField.isSelectable = false
        textField.isBordered = false
        textField.drawsBackground = false
        textField.backgroundColor = .clear
        textField.font = .systemFont(ofSize: 12)
        textField.textColor = .labelColor
        textField.alignment = .left
        
        textField.usesSingleLineMode = false
        textField.cell?.wraps = true
        textField.cell?.isScrollable = false
        textField.lineBreakMode = .byWordWrapping
        
        container.addSubview(textField)
        textField.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            textField.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            textField.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            textField.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            textField.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20),
            container.heightAnchor.constraint(greaterThanOrEqualToConstant: 160)
        ])
        
        container.layer?.cornerRadius = 8
        container.layer?.masksToBounds = true
        
        return container
    }
    
    private func createControlsSection() -> NSView {
        let gridView = NSGridView()
        gridView.rowSpacing = 24
        gridView.columnSpacing = 20
        
        let messageLabel = createLabel("📝 Message")
        setupMessageTextField()
        gridView.addRow(with: [messageLabel, messageTextField])
        
        let counterLabelTitle = createLabel("🔢 Counter")
        let counterStack = createCounterStack()
        gridView.addRow(with: [counterLabelTitle, counterStack])
        
        let toggleLabel = createLabel("🎛️ Toggle")
        enabledCheckbox.font = .systemFont(ofSize: 13)
        gridView.addRow(with: [toggleLabel, enabledCheckbox])
        
        let colorLabel = createLabel("🎨 Theme Color")
        setupColorPopup()
        gridView.addRow(with: [colorLabel, colorPopupButton])
        
        let sliderLabel = createLabel("📊 Value")
        let sliderStack = createSliderStack()
        gridView.addRow(with: [sliderLabel, sliderStack])
        
        gridView.column(at: 0).xPlacement = .trailing
        gridView.column(at: 1).xPlacement = .leading
        
        let containerStack = NSStackView()
        containerStack.orientation = .vertical
        containerStack.spacing = 40
        containerStack.addArrangedSubview(gridView)
        
        setupResetButton()
        containerStack.addArrangedSubview(resetButton)
        
        return containerStack
    }
    
    private func createLabel(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.alignment = .right
        return label
    }
    
    private func createCounterStack() -> NSView {
        setupCounterControls()
        
        let stack = NSStackView(views: [decrementButton, counterLabel, incrementButton])
        stack.orientation = .horizontal
        stack.spacing = 16
        stack.alignment = .centerY
        
        return stack
    }
    
    private func createSliderStack() -> NSView {
        setupSliderControls()
        
        let stack = NSStackView(views: [slider, sliderValueLabel])
        stack.orientation = .horizontal
        stack.spacing = 12
        stack.alignment = .centerY
        
        return stack
    }
    
    private func createFooterSection() -> NSView {
        let container = NSView()
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.controlBackgroundColor.withAlphaComponent(0.5).cgColor
        
        let stack = NSStackView()
        stack.orientation = .horizontal
        stack.spacing = 8
        stack.alignment = .centerY
        
        let syncIcon = NSImageView()
        syncIcon.image = NSImage(systemSymbolName: "arrow.left.arrow.right.circle.fill", accessibilityDescription: nil)
        syncIcon.contentTintColor = .systemOrange
        
        let syncLabel = NSTextField(labelWithString: "Changes sync automatically with SwiftUI window")
        syncLabel.font = .systemFont(ofSize: 11)
        syncLabel.textColor = .secondaryLabelColor
        
        setupUpdateIndicator()
        
        stack.addArrangedSubview(syncIcon)
        stack.addArrangedSubview(syncLabel)
        stack.addArrangedSubview(updateIndicator)
        
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            container.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        return container
    }
    
    private func setupMessageTextField() {
        messageTextField.placeholderString = "Type here and watch it appear in SwiftUI window..."
        messageTextField.bezelStyle = .roundedBezel
        messageTextField.font = .systemFont(ofSize: 13)
        messageTextField.widthAnchor.constraint(greaterThanOrEqualToConstant: 300).isActive = true
    }
    
    private func setupCounterControls() {
        counterLabel.stringValue = "0"
        counterLabel.isEditable = false
        counterLabel.isBordered = false
        counterLabel.isSelectable = false
        counterLabel.alignment = .center
        counterLabel.font = .systemFont(ofSize: 36, weight: .bold)
        counterLabel.textColor = .labelColor
        counterLabel.backgroundColor = .clear
        counterLabel.drawsBackground = false
        counterLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
        
        decrementButton.image = NSImage(systemSymbolName: "minus.circle.fill", accessibilityDescription: "Decrement")
        decrementButton.bezelStyle = .regularSquare
        decrementButton.isBordered = false
        decrementButton.contentTintColor = .systemRed
        decrementButton.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 24, weight: .regular)
        
        incrementButton.image = NSImage(systemSymbolName: "plus.circle.fill", accessibilityDescription: "Increment")
        incrementButton.bezelStyle = .regularSquare
        incrementButton.isBordered = false
        incrementButton.contentTintColor = .systemGreen
        incrementButton.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 24, weight: .regular)
    }
    
    private func setupColorPopup() {
        colorPopupButton.removeAllItems()
        for (name, color) in colors {
            colorPopupButton.addItem(withTitle: name)
            if let item = colorPopupButton.lastItem {
                let colorWell = NSView(frame: NSRect(x: 0, y: 0, width: 12, height: 12))
                colorWell.wantsLayer = true
                colorWell.layer?.backgroundColor = color.cgColor
                colorWell.layer?.cornerRadius = 6
                item.image = colorWell.snapshot()
            }
        }
        colorPopupButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 150).isActive = true
    }
    
    private func setupSliderControls() {
        sliderValueLabel.stringValue = "50%"
        sliderValueLabel.isEditable = false
        sliderValueLabel.isBordered = false
        sliderValueLabel.isSelectable = false
        sliderValueLabel.font = .monospacedDigitSystemFont(ofSize: 13, weight: .regular)
        sliderValueLabel.alignment = .right
        sliderValueLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 45).isActive = true
        
        slider.sliderType = .linear
        slider.minValue = 0
        slider.maxValue = 100
        slider.doubleValue = 50
        slider.widthAnchor.constraint(greaterThanOrEqualToConstant: 200).isActive = true
    }
    
    private func setupResetButton() {
        resetButton.title = "Reset All Values"
        resetButton.image = NSImage(systemSymbolName: "arrow.counterclockwise.circle.fill", accessibilityDescription: nil)
        resetButton.bezelStyle = .rounded
        resetButton.controlSize = .large
        resetButton.keyEquivalent = "r"
        resetButton.keyEquivalentModifierMask = .command
        resetButton.imagePosition = .imageLeading
    }
    
    private func setupUpdateIndicator() {
        updateIndicator.stringValue = "Last update: Just now"
        updateIndicator.font = .systemFont(ofSize: 11)
        updateIndicator.textColor = .tertiaryLabelColor
        updateIndicator.isEditable = false
        updateIndicator.isBordered = false
        updateIndicator.alignment = .center
    }
    
    override func viewWillLayout() {
        super.viewWillLayout()
        
        messageTextField.stringValue = dataModel.message
        counterLabel.stringValue = "\(dataModel.counter)"
        enabledCheckbox.state = dataModel.isEnabled ? .on : .off
        
        colorPopupButton.selectItem(withTitle: dataModel.selectedColor)
        sliderValueLabel.stringValue = "\(Int(dataModel.sliderValue))%"
        slider.doubleValue = dataModel.sliderValue
        
        let selectedColor = colors.first { $0.name == dataModel.selectedColor }?.color
        let backgroundColor = selectedColor?.withAlphaComponent(0.05) ?? .controlBackgroundColor
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.3
            view.animator().layer?.backgroundColor = backgroundColor.cgColor
        }
        
        updateIndicator.alphaValue = 1.0
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.5
            updateIndicator.animator().alphaValue = 0.5
        })
    }
    
    @objc private func decrementCounter() {
        dataModel.decrementCounter()
    }
    
    @objc private func incrementCounter() {
        dataModel.incrementCounter()
    }
    
    @objc private func colorChanged(_ sender: NSPopUpButton) {
        if let selectedTitle = sender.selectedItem?.title {
            dataModel.selectedColor = selectedTitle
        }
    }
    
    @objc private func sliderChanged(_ sender: NSSlider) {
        dataModel.sliderValue = sender.doubleValue
    }
    
    @objc private func resetAll() {
        dataModel.reset()
    }
    
    @objc private func messageChanged(_ sender: NSTextField) {
        dataModel.message = sender.stringValue
    }
    
    @objc private func enabledChanged(_ sender: NSButton) {
        dataModel.isEnabled = sender.state == .on
    }
}

extension AppKitViewController: NSTextFieldDelegate {
    func controlTextDidChange(_ notification: Notification) {
        dataModel.message = messageTextField.stringValue
    }
}

private extension NSView {
    func snapshot() -> NSImage? {
        guard let bitmapRep = bitmapImageRepForCachingDisplay(in: bounds) else { return nil }
        cacheDisplay(in: bounds, to: bitmapRep)
        let image = NSImage(size: bounds.size)
        image.addRepresentation(bitmapRep)
        return image
    }
}

@MainActor
final class AppKitWindowController: NSWindowController {
    convenience init(dataModel: SharedDataModel) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 550, height: 750),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "AppKit Observer Example"
        window.minSize = NSSize(width: 500, height: 700)
        window.center()
        
        // Position the window to the right of the main window
        if let mainWindow = NSApp.mainWindow {
            var frame = window.frame
            frame.origin.x = mainWindow.frame.maxX + 20
            frame.origin.y = mainWindow.frame.origin.y
            window.setFrame(frame, display: true, animate: false)
        }
        
        self.init(window: window)
        
        window.contentViewController = AppKitViewController(dataModel: dataModel)
        
        window.layoutIfNeeded()
    }
}
