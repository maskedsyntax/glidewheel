import CoreGraphics
import Foundation
import os

/// Owns the `CGEventTap`: creation, run loop plumbing, and recovery.
///
/// Knows nothing about settings or UI — it hands every scroll event to a handler
/// and puts whatever comes back on the wire.
public final class EventTapManager {
    public typealias ScrollHandler = (CGEvent) -> CGEvent?

    private let logger = Logger(subsystem: "com.maskedsyntax.Glidewheel", category: "eventtap")
    private let handler: ScrollHandler

    private var tap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    public private(set) var isRunning = false

    public init(handler: @escaping ScrollHandler) {
        self.handler = handler
    }

    deinit {
        teardown()
    }

    /// Creates and enables the tap. Returns false when macOS refuses, which in
    /// practice means the Accessibility permission is missing.
    @discardableResult
    public func start() -> Bool {
        guard !isRunning else { return true }

        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let manager = Unmanaged<EventTapManager>.fromOpaque(refcon).takeUnretainedValue()
            return manager.handle(type: type, event: event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            logger.error("Event tap could not be created (permission missing?)")
            return false
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        self.tap = tap
        self.runLoopSource = source
        self.isRunning = true
        logger.info("Event tap started")
        return true
    }

    public func stop() {
        guard isRunning else { return }
        teardown()
        logger.info("Event tap stopped")
    }

    /// True when the tap exists and macOS still considers it enabled.
    public var isTapEnabled: Bool {
        guard let tap else { return false }
        return CGEvent.tapIsEnabled(tap: tap)
    }

    /// Re-arms the tap after sleep/wake or a permission change. Recreates it from
    /// scratch when the port is gone entirely.
    @discardableResult
    public func restartIfNeeded() -> Bool {
        guard isRunning, let tap else { return start() }
        if CGEvent.tapIsEnabled(tap: tap) { return true }
        CGEvent.tapEnable(tap: tap, enable: true)
        let recovered = CGEvent.tapIsEnabled(tap: tap)
        if recovered {
            logger.info("Event tap recovered")
        } else {
            logger.error("Event tap could not be re-enabled; recreating")
            teardown()
            return start()
        }
        return recovered
    }

    // MARK: - Event path

    /// Hot path. Kept allocation-free: no logging, no dispatch, no bridging.
    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        switch type {
        case .scrollWheel:
            guard let result = handler(event) else { return nil }
            return Unmanaged.passUnretained(result)
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            // macOS disables taps that run long or when the user interrupts.
            // Re-enabling immediately is the documented recovery.
            if let tap {
                CGEvent.tapEnable(tap: tap, enable: true)
                logger.notice("Event tap disabled by system; re-enabled")
            }
            return Unmanaged.passUnretained(event)
        default:
            return Unmanaged.passUnretained(event)
        }
    }

    private func teardown() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        tap = nil
        runLoopSource = nil
        isRunning = false
    }
}
