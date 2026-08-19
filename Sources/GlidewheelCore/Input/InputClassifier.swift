import CoreGraphics
import Foundation

/// The kind of device a scroll event most likely came from.
public enum ScrollInputType: Sendable, Equatable {
    case mouse
    case trackpad
    case unknown
}

public protocol ScrollInputClassifying: Sendable {
    func classify(_ event: CGEvent) -> ScrollInputType
}

/// Event fields that are not exposed by the `CGEventField` Swift enum.
enum ScrollEventField {
    /// kCGScrollWheelEventScrollPhase
    static let scrollPhase = CGEventField(rawValue: 99)!
    /// kCGScrollWheelEventMomentumPhase
    static let momentumPhase = CGEventField(rawValue: 123)!
}

/// Classifies scroll events using the characteristics macOS attaches to them.
///
/// Traditional wheel mice emit discrete, non-continuous line deltas and carry no
/// gesture phase. Trackpads (and the Magic Mouse) emit continuous pixel deltas and
/// carry a scroll phase, a momentum phase, or both.
///
/// Anything that does not clearly match one of those shapes is reported as
/// `.unknown` so the caller can fail safe and pass the event through untouched.
public struct InputClassifier: ScrollInputClassifying {
    public init() {}

    public func classify(_ event: CGEvent) -> ScrollInputType {
        let isContinuous = event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0
        let scrollPhase = event.getIntegerValueField(ScrollEventField.scrollPhase)
        let momentumPhase = event.getIntegerValueField(ScrollEventField.momentumPhase)
        let hasGesturePhase = scrollPhase != 0 || momentumPhase != 0

        // A gesture phase is only ever produced by a precision device.
        if hasGesturePhase {
            return .trackpad
        }

        if !isContinuous {
            // Discrete line-based deltas with no phase: a classic scroll wheel.
            // Require an actual vertical or horizontal notch to avoid classifying
            // empty filler events.
            let axis1 = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
            let axis2 = event.getIntegerValueField(.scrollWheelEventDeltaAxis2)
            return (axis1 != 0 || axis2 != 0) ? .mouse : .unknown
        }

        // Continuous deltas with no phase information at all: could be a precision
        // device between gestures, or a high-resolution mouse. Fail safe.
        return .unknown
    }
}
