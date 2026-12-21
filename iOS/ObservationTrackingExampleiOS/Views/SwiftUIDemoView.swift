import SwiftUI

struct SwiftUIDemoView: View {
    @Environment(\.appModel) private var model
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("""
                This SwiftUI view demonstrates @Observable with automatic tracking.
                
                Key features:
                • Automatic view updates via @Observable
                • No need for @Published or ObservableObject
                • Model accessed through custom environment value
                • Efficient rendering with fine-grained updates
                
                The model is shared with UIKit through the same trait system!
                """)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
                .padding(.horizontal)
                
                Divider()
                
                Text(model?.text ?? "No data")
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Text("\(model?.counter ?? 0)")
                    .font(.system(size: 48, weight: .semibold, design: .monospaced))
                    .foregroundColor(.green)
                    .padding()
                
                HStack(spacing: 10) {
                    Button(action: {
                        model?.incrementCounter()
                    }) {
                        Text("Increment")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button(action: {
                        model?.resetCounter()
                    }) {
                        Text("Reset")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)
                
                HStack {
                    Button(action: {
                        Task {
                            await model?.loadData()
                        }
                    }) {
                        HStack {
                            Text("Load Data")
                                .font(.headline)
                            if model?.isLoading == true {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(0.8)
                            }
                        }
                    }
                    .buttonStyle(.bordered)
                    .disabled(model?.isLoading == true)
                }
                
                if let model {
                    @Bindable var model = model
                    Picker("Theme", selection: $model.theme) {
                        ForEach(SharedDataModel.Theme.allCases, id: \.self) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                }

                Spacer(minLength: 20)
            }
            .padding(.vertical)
        }
        .background(Color(UIColor.systemBackground))
        .preferredColorScheme(model.flatMap { colorScheme(for: $0.theme) })
    }
    
    private func colorScheme(for theme: SharedDataModel.Theme) -> ColorScheme? {
        switch theme {
        case .light:
            return .light
        case .dark:
            return .dark
        case .auto:
            return nil
        }
    }
}
