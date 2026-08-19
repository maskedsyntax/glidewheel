# Architecture

Glidewheel is two targets: `GlidewheelCore` (the event path and settings, unit
tested) and `Glidewheel` (the AppKit/SwiftUI shell).

## Event path

```
macOS scroll event
      |
      v
EventTapManager       session-level CGEventTap, .scrollWheel only
      |               re-enables itself on tapDisabledByTimeout/UserInput
      v
ScrollInterceptor     reads a lock-protected settings snapshot
      |               returns early when nothing is enabled
      v
InputClassifier       gesture/momentum phase -> trackpad
      |               discrete non-continuous deltas -> mouse
      |               anything else -> unknown
      v
ScrollTransformer     mouse only: negates line, point, and fixed-point deltas
      |
      v
event returned to macOS (never a new synthetic event)
```

## Why all three delta fields

macOS exposes the same scroll in three representations and different apps read
different ones. They must stay consistent, or scrolling feels wrong in some apps.

There is a subtlety: on line-unit events, writing the line delta makes macOS
recompute the point and fixed-point deltas. So `ScrollTransformer` reads all three
values *before* writing any of them — otherwise the second write would negate an
already-negated value and cancel the reversal out. `ScrollTransformerTests` pins
this down.

## Why classification fails safe

There is no universally correct heuristic for "was this a mouse?". Magic Mice,
high-resolution wheels, and virtual input devices all blur the line. Glidewheel
treats anything it cannot confidently identify as `.unknown` and passes it through
untouched: a mouse that is not reversed is a minor annoyance, a trackpad that is
reversed is a broken machine.

## Keeping the hot path cheap

The callback does no allocation, no logging, and no dispatch. Settings reach it
through `ScrollBehaviorBox`, a value snapshot behind an uncontended
`os_unfair_lock` — written rarely on the main thread, read on every scroll.

## Recovery

macOS disables event taps on timeouts, sleep, and session changes.
`EventTapManager` re-enables the tap from inside the callback when it is told the
tap was disabled, and `AppDelegate` additionally re-checks on wake/session
notifications plus a 30-second low-priority safety timer. Permission loss stops
interception; permission grant starts it again without a relaunch.
