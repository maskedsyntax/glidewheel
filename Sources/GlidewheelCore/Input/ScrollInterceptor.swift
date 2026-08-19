import CoreGraphics
import Foundation
import os

/// Coordinates the pieces: classify, look up settings, transform, return.
public final class ScrollInterceptor {
    private let logger = Logger(subsystem: "com.maskedsyntax.Glidewheel", category: "interceptor")

    private let classifier: any ScrollInputClassifying
    private let transformer: ScrollTransformer
    private let behaviorBox: ScrollBehaviorBox
    private var tapManager: EventTapManager?

    public init(
        behaviorBox: ScrollBehaviorBox,
        classifier: any ScrollInputClassifying = InputClassifier(),
        transformer: ScrollTransformer = ScrollTransformer()
    ) {
        self.behaviorBox = behaviorBox
        self.classifier = classifier
        self.transformer = transformer
    }

    public var isActive: Bool { tapManager?.isRunning ?? false }

    /// True when the tap is installed and macOS has not disabled it.
    public var isHealthy: Bool { tapManager?.isTapEnabled ?? false }

    @discardableResult
    public func start() -> Bool {
        if let tapManager, tapManager.isRunning { return true }
        let manager = EventTapManager { [weak self] event in
            self?.process(event) ?? event
        }
        guard manager.start() else { return false }
        tapManager = manager
        return true
    }

    public func stop() {
        tapManager?.stop()
        tapManager = nil
    }

    /// Called on wake, permission changes, and periodic health checks.
    @discardableResult
    public func recoverIfNeeded() -> Bool {
        guard let tapManager else { return false }
        return tapManager.restartIfNeeded()
    }

    /// The whole hot path. Everything expensive lives outside it.
    private func process(_ event: CGEvent) -> CGEvent {
        let behavior = behaviorBox.value
        guard !behavior.isPassthrough else { return event }

        let inputType = classifier.classify(event)
        // Trackpad and unknown input is returned untouched; only mouse events are
        // rewritten, and always in place so no synthetic event is ever generated.
        return transformer.transform(event, inputType: inputType, settings: behavior)
    }
}
