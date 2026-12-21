import UIKit

final class UIKitDemoViewController: UIViewController {
    private var model: SharedDataModel? { traitCollection.appModel }

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    
    private let explanationLabel = UILabel()
    private let textLabel = UILabel()
    private let counterLabel = UILabel()
    private let incrementButton = UIButton(type: .system)
    private let resetButton = UIButton(type: .system)
    private let loadDataButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private let themeSegmentedControl = UISegmentedControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupViews()
        setupConstraints()
        setupActions()
    }

    private func setupViews() {
        view.backgroundColor = .systemBackground
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)
        
        explanationLabel.numberOfLines = 0
        explanationLabel.font = .preferredFont(forTextStyle: .body)
        explanationLabel.textColor = .secondaryLabel
        explanationLabel.text = """
        This UIKit view demonstrates two powerful iOS 18+ features:
        
        1. Automatic Observation Tracking:
        • UI updates automatically in updateProperties() (iOS 26+)
        • No manual KVO or NotificationCenter needed
        • Just read properties and UIKit tracks dependencies
        
        2. Custom Traits Pattern:
        • Observable objects passed through the trait collection
        • Access model via traitCollection.appModel
        • SwiftUI-like environment values for UIKit
        
        The model is shared with SwiftUI through the same trait system!
        """
        
        textLabel.font = .preferredFont(forTextStyle: .title2)
        textLabel.textAlignment = .center
        textLabel.numberOfLines = 0
        
        counterLabel.font = .monospacedDigitSystemFont(ofSize: 48, weight: .semibold)
        counterLabel.textAlignment = .center
        counterLabel.textColor = .systemBlue
        
        incrementButton.setTitle("Increment", for: .normal)
        incrementButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        incrementButton.configuration = .filled()
        
        resetButton.setTitle("Reset", for: .normal)
        resetButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        resetButton.configuration = .tinted()
        
        loadDataButton.setTitle("Load Data", for: .normal)
        loadDataButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        loadDataButton.configuration = .bordered()
        
        activityIndicator.hidesWhenStopped = true
        
        for (index, theme) in SharedDataModel.Theme.allCases.enumerated() {
            themeSegmentedControl.insertSegment(withTitle: theme.rawValue, at: index, animated: false)
        }
        
        let buttonStack = UIStackView(arrangedSubviews: [incrementButton, resetButton])
        buttonStack.axis = .horizontal
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 10
        
        let loadDataStack = UIStackView(arrangedSubviews: [loadDataButton, activityIndicator])
        loadDataStack.axis = .horizontal
        loadDataStack.spacing = 10
        loadDataStack.alignment = .center
        
        let divider = UIView()
        divider.backgroundColor = .separator
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        
        stackView.addArrangedSubview(explanationLabel)
        stackView.addArrangedSubview(divider)
        stackView.addArrangedSubview(textLabel)
        stackView.addArrangedSubview(counterLabel)
        stackView.addArrangedSubview(buttonStack)
        stackView.addArrangedSubview(loadDataStack)
        stackView.addArrangedSubview(themeSegmentedControl)
        
        stackView.layoutMargins = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        stackView.isLayoutMarginsRelativeArrangement = true
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
        ])
    }
    
    private func setupActions() {
        incrementButton.addTarget(self, action: #selector(incrementTapped), for: .touchUpInside)
        resetButton.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)
        loadDataButton.addTarget(self, action: #selector(loadDataTapped), for: .touchUpInside)
        themeSegmentedControl.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
    }

    @available(iOS 26.0, *)
    override func updateProperties() {
        super.updateProperties()
        updateFromModel()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        if #available(iOS 26.0, *) {
            return
        }
        updateFromModel()
    }

    private func updateFromModel() {
        textLabel.text = model?.text ?? "No data"
        counterLabel.text = "\(model?.counter ?? 0)"
        
        let loading = model?.isLoading == true
        loadDataButton.isEnabled = !loading
        if loading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        
        if let currentTheme = model?.theme,
           let themeIndex = SharedDataModel.Theme.allCases.firstIndex(of: currentTheme) {
            themeSegmentedControl.selectedSegmentIndex = themeIndex
        }
    }

    @objc private func incrementTapped() {
        model?.incrementCounter()
    }
    
    @objc private func resetTapped() {
        model?.resetCounter()
    }
    
    @objc private func loadDataTapped() {
        Task {
            await model?.loadData()
        }
    }
    
    @objc private func themeChanged() {
        let selectedIndex = themeSegmentedControl.selectedSegmentIndex
        guard SharedDataModel.Theme.allCases.indices.contains(selectedIndex) else { return }
        model?.theme = SharedDataModel.Theme.allCases[selectedIndex]
    }
}
