# ObservationTrackingExample

Edit the same observable model from SwiftUI and AppKit on macOS or from SwiftUI and UIKit on iOS. Try incrementing the counter on one side and resetting it on the other.

## Build and test

Use Xcode 26 or later with the iOS 26 SDK for `updateProperties()`. The deployment targets are macOS 15.5 and iOS 18. Both examples use Swift 6 language mode, live in one workspace and use only Apple frameworks. Select your own signing team for local development.

```sh
xcodebuild -workspace ObservationTrackingExample.xcworkspace \
  -scheme ObservationTrackingExample -destination 'platform=macOS' build test

xcrun simctl list devices available
xcodebuild -workspace ObservationTrackingExample.xcworkspace \
  -scheme ObservationTrackingExampleiOS \
  -destination 'platform=iOS Simulator,id=<simulator-UDID>' build test
```

Replace `<simulator-UDID>` with an installed iPhone simulator identifier. On pull requests and pushes to `main`, GitHub Actions runs the macOS unit and UI tests and the iOS unit tests on `xcode-27`.

## How observation works

Both targets use an `@Observable` model isolated to the main actor. SwiftUI tracks properties read in `body`. The other frameworks track reads in specific lifecycle callbacks. The examples set the following Boolean keys to true in their respective Info.plist files.

| Target | Key | Where the model is read |
| --- | --- | --- |
| macOS | `NSObservationTrackingEnabled` | `AppKitViewController.viewWillLayout()` |
| iOS | `UIObservationTrackingEnabled` | `updateProperties()` on iOS 26 and later, `viewWillLayoutSubviews()` on earlier versions |

On macOS, `AppState` passes one `SharedDataModel` to both windows. SwiftUI uses `@Bindable` for edits. AppKit writes through control actions and a text field delegate. Reading the same properties during layout keeps the controls, slider and background color in sync.

On iOS, `RootViewController` lays out equal panes side by side when both size classes are regular and stacks them otherwise. The divider follows the stack inside the safe area. Each heading stays visible while the content beneath it scrolls. The root supplies the same object to the UIKit child through a custom trait and to the SwiftUI view through its environment.

```swift
traitOverrides.appModel = model
let swiftUI = SwiftUIDemoView().environment(\.appModel, model)
```

The UIKit child reads `traitCollection.appModel` and the SwiftUI view reads `@Environment(\.appModel)`. Change the theme or tap **Load Data** to see both panes respond to a single change. The model accepts one simulated load at a time. Cancelling a load leaves the text and counter unchanged.

## License

MIT
