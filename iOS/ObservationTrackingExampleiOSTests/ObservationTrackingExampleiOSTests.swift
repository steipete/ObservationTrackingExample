//
//  ObservationTrackingExampleiOSTests.swift
//  ObservationTrackingExampleiOSTests
//
//  Created by Peter Steinberger on 2025-12-28.
//

import UIKit
import Testing
@testable import ObservationTrackingExampleiOS

@Suite("SharedDataModel (iOS)")
@MainActor
struct SharedDataModeliOSTests {
    @Test
    func cancelledLoadPreservesEdits() async throws {
        let model = SharedDataModel()
        model.text = "Edited"
        model.incrementCounter()
        let load = Task { await model.loadData() }
        let deadline = ContinuousClock.now + .seconds(1)
        while !model.isLoading, ContinuousClock.now < deadline {
            await Task.yield()
        }
        try #require(model.isLoading)
        load.cancel()
        await load.value

        #expect(model.text == "Edited")
        #expect(model.counter == 1)
        #expect(!model.isLoading)
    }

    @Test
    func simultaneousLoadsUpdateOnce() async {
        let model = SharedDataModel()
        async let first: Void = model.loadData()
        async let second: Void = model.loadData()
        _ = await (first, second)

        #expect(model.counter == 1)
        #expect(model.text.hasPrefix("Data loaded at "))
        #expect(!model.isLoading)
    }

    @Test
    func defaults() {
        let model = SharedDataModel()
        #expect(model.text == "Hello from iOS!")
        #expect(model.counter == 0)
        #expect(model.isLoading == false)
    }
}

@MainActor
@Test func dividerFollowsTheStackAcrossSizeClasses() throws {
    let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    let window = try #require(scene.keyWindow)
    let navigation = try #require(window.rootViewController as? UINavigationController)
    let root = try #require(navigation.topViewController as? RootViewController)
    let traits = root.traitOverrides
    let insets = root.additionalSafeAreaInsets
    defer {
        root.traitOverrides = traits
        root.additionalSafeAreaInsets = insets
        window.layoutIfNeeded()
    }
    root.traitOverrides.horizontalSizeClass = .regular
    root.traitOverrides.verticalSizeClass = .regular
    root.additionalSafeAreaInsets.top = 80
    window.layoutIfNeeded()

    let stack = try #require(root.view.subviews.compactMap { $0 as? UIStackView }.first)
    let child = try #require(root.children.first { $0 is UIKitDemoViewController })
    let model = try #require(root.traitCollection.appModel)
    #expect(child.traitCollection.appModel === model)
    let titles = stack.arrangedSubviews.flatMap { $0.subviews.compactMap { $0 as? UILabel } }
    #expect(titles.compactMap(\.text) == ["UIKit View", "SwiftUI View"])
    let divider = try #require(root.view.subviews.first { $0.backgroundColor == .separator })
    for width in [UIUserInterfaceSizeClass.regular, .compact, .regular] {
        root.traitOverrides.horizontalSizeClass = width
        root.view.setNeedsLayout()
        root.view.layoutIfNeeded()

        try #require(stack.frame.minY >= 80)
        for title in titles {
            #expect(abs(title.frame.height - title.intrinsicContentSize.height) < 1)
        }
        let sideBySide = width == .regular
        #expect(stack.axis == (sideBySide ? .horizontal : .vertical))
        #expect(divider.frame.width == (sideBySide ? 1 : stack.frame.width))
        #expect(divider.frame.height == (sideBySide ? stack.frame.height : 1))
        #expect(abs(divider.frame.midX - stack.frame.midX) < 1)
        #expect(abs(divider.frame.midY - stack.frame.midY) < 1)
        let pins = (root.view.constraints + divider.constraints).filter { $0.firstItem === divider && $0.isActive }
        #expect(pins.count == 4)
    }
}
