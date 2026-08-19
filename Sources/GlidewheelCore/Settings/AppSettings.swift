import Foundation
import os.lock

/// The subset of settings the event callback needs. Kept as a small value type so
/// it can be snapshotted and read without touching the observable object.
public struct ScrollBehavior: Sendable, Equatable {
    public var reverseMouseVertical: Bool
    public var reverseMouseHorizontal: Bool

    public init(reverseMouseVertical: Bool = true, reverseMouseHorizontal: Bool = false) {
        self.reverseMouseVertical = reverseMouseVertical
        self.reverseMouseHorizontal = reverseMouseHorizontal
    }

    /// True when nothing would be modified, so interception can be skipped entirely.
    public var isPassthrough: Bool {
        !reverseMouseVertical && !reverseMouseHorizontal
    }
}

/// Thread-safe holder for the behaviour the event callback reads on every scroll.
///
/// Settings changes are rare and happen on the main thread; reads happen on the
/// event tap thread at scroll frequency, so an uncontended unfair lock is used
/// rather than any form of allocation or dispatch.
public final class ScrollBehaviorBox: @unchecked Sendable {
    private var storage: ScrollBehavior
    private var lock = os_unfair_lock_s()

    public init(_ behavior: ScrollBehavior = ScrollBehavior()) {
        self.storage = behavior
    }

    public var value: ScrollBehavior {
        get {
            os_unfair_lock_lock(&lock)
            defer { os_unfair_lock_unlock(&lock) }
            return storage
        }
        set {
            os_unfair_lock_lock(&lock)
            storage = newValue
            os_unfair_lock_unlock(&lock)
        }
    }
}
