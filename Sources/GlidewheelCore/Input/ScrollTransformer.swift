import CoreGraphics

/// Pure, deterministic scroll transformation.
///
/// The transformer never allocates and never creates synthetic events; it only
/// negates delta fields on the event it was handed, which keeps it safe to call
/// from inside a `CGEventTap` callback.
public struct ScrollTransformer: Sendable {
    public init() {}

    /// Applies the configured reversals to `event` when it came from a mouse.
    ///
    /// Trackpad and unknown input is always passed through unchanged.
    @discardableResult
    public func transform(_ event: CGEvent, inputType: ScrollInputType, settings: ScrollBehavior) -> CGEvent {
        guard inputType == .mouse else { return event }

        if settings.reverseMouseVertical {
            negateAxis(
                in: event,
                line: .scrollWheelEventDeltaAxis1,
                point: .scrollWheelEventPointDeltaAxis1,
                fixed: .scrollWheelEventFixedPtDeltaAxis1
            )
        }

        if settings.reverseMouseHorizontal {
            negateAxis(
                in: event,
                line: .scrollWheelEventDeltaAxis2,
                point: .scrollWheelEventPointDeltaAxis2,
                fixed: .scrollWheelEventFixedPtDeltaAxis2
            )
        }

        return event
    }

    /// Reverses every representation macOS exposes for a single axis. Applications
    /// read different fields, so all three have to stay consistent.
    ///
    /// All three values are read before any is written: on line-unit events macOS
    /// recomputes the point and fixed-point deltas as a side effect of writing the
    /// line delta, so negating them afterwards from a re-read value would cancel
    /// the reversal out.
    private func negateAxis(in event: CGEvent, line: CGEventField, point: CGEventField, fixed: CGEventField) {
        let lineDelta = event.getIntegerValueField(line)
        let pointDelta = event.getIntegerValueField(point)
        let fixedDelta = event.getDoubleValueField(fixed)

        if lineDelta != 0 {
            event.setIntegerValueField(line, value: -lineDelta)
        }
        if pointDelta != 0 {
            event.setIntegerValueField(point, value: -pointDelta)
        }
        if fixedDelta != 0 {
            event.setDoubleValueField(fixed, value: -fixedDelta)
        }
    }
}
