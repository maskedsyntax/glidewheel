import CoreGraphics
import XCTest
@testable import GlidewheelCore

enum ScrollEventFixture {
    /// A classic wheel event: discrete line deltas, no phase, not continuous.
    static func mouse(vertical: Int64 = 3, horizontal: Int64 = 0) -> CGEvent {
        let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .line,
            wheelCount: 2,
            wheel1: Int32(vertical),
            wheel2: Int32(horizontal),
            wheel3: 0
        )!
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 0)
        event.setIntegerValueField(ScrollEventField.scrollPhase, value: 0)
        event.setIntegerValueField(ScrollEventField.momentumPhase, value: 0)
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: vertical * 10)
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: horizontal * 10)
        event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: Double(vertical))
        event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2, value: Double(horizontal))
        return event
    }

    /// A trackpad gesture in progress: continuous pixels plus a scroll phase.
    static func trackpad(phase: Int64 = 2, momentum: Int64 = 0) -> CGEvent {
        let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .pixel,
            wheelCount: 2,
            wheel1: 12,
            wheel2: 0,
            wheel3: 0
        )!
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        event.setIntegerValueField(ScrollEventField.scrollPhase, value: phase)
        event.setIntegerValueField(ScrollEventField.momentumPhase, value: momentum)
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: 12)
        event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: 12)
        return event
    }

    /// Continuous deltas with no phase at all — not confidently either device.
    static func ambiguous() -> CGEvent {
        let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .pixel,
            wheelCount: 1,
            wheel1: 5,
            wheel2: 0,
            wheel3: 0
        )!
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        event.setIntegerValueField(ScrollEventField.scrollPhase, value: 0)
        event.setIntegerValueField(ScrollEventField.momentumPhase, value: 0)
        return event
    }
}

extension CGEvent {
    var lineAxis1: Int64 { getIntegerValueField(.scrollWheelEventDeltaAxis1) }
    var lineAxis2: Int64 { getIntegerValueField(.scrollWheelEventDeltaAxis2) }
    var pointAxis1: Int64 { getIntegerValueField(.scrollWheelEventPointDeltaAxis1) }
    var pointAxis2: Int64 { getIntegerValueField(.scrollWheelEventPointDeltaAxis2) }
    var fixedAxis1: Double { getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1) }
    var fixedAxis2: Double { getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2) }
}
