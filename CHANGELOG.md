# Changelog

## Unreleased

- Ignore overlapping iOS loads and preserve the shared text and counter when a load is cancelled.
- Enable Swift 6 concurrency checks in the macOS app and its tests, matching iOS.
- Keep both iOS pane headings visible when the hosted content is taller than its pane.
- Keep the iOS divider between the UIKit and SwiftUI panes when the safe area or size class changes. Thanks @SebTardif.
- Move CI to the Apple silicon `xcode-27` runner and select an installed iPhone simulator while preserving the macOS 15.5 and iOS 18 deployment targets.
