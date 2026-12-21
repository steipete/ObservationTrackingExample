import Observation
import Synchronization
import Testing
@testable import ObservationTrackingExample

@MainActor
struct SharedDataModelTests {
    let model = SharedDataModel()

    @Test func resetRestoresDefaults() {
        checkDefaults()
        model.message = "Modified"
        model.counter = 42
        model.isEnabled = false
        model.selectedColor = "Red"
        model.sliderValue = 75

        let changed = Mutex(false)
        withObservationTracking {
            _ = model.message
            _ = model.counter
        } onChange: {
            changed.withLock { $0 = true }
        }
        model.reset()
        #expect(changed.withLock { $0 })
        checkDefaults()
    }

    private func checkDefaults() {
        #expect(model.message == "Try typing here!")
        #expect(model.counter == 0)
        #expect(model.isEnabled)
        #expect(model.selectedColor == "Blue")
        #expect(model.sliderValue == 50)
    }

    @Test func counterCanCrossZero() {
        model.decrementCounter()
        #expect(model.counter == -1)
        model.incrementCounter()
        model.incrementCounter()
        #expect(model.counter == 1)
    }

    @Test func onlyReadPropertiesTriggerObservation() {
        let counterChanged = Mutex(false)
        let messageChanged = Mutex(false)
        withObservationTracking {
            _ = model.counter
        } onChange: {
            counterChanged.withLock { $0 = true }
        }
        withObservationTracking {
            _ = model.message
        } onChange: {
            messageChanged.withLock { $0 = true }
        }

        model.incrementCounter()
        #expect(counterChanged.withLock { $0 })
        #expect(!messageChanged.withLock { $0 })
        model.message = ""
        #expect(messageChanged.withLock { $0 })
    }

    @Test func concurrentModifications() async {
        await withTaskGroup(of: Void.self) { group in
            for i in 0..<100 {
                group.addTask { @MainActor in
                    if i.isMultiple(of: 2) {
                        model.incrementCounter()
                    } else {
                        model.decrementCounter()
                    }
                }
            }
        }
        #expect(model.counter == 0)
    }

    @Test func concurrentReads() async {
        await withTaskGroup(of: String.self) { group in
            for _ in 0..<10 {
                group.addTask { @MainActor in model.message }
            }
            for await message in group {
                #expect(message == "Try typing here!")
            }
        }
    }
}
