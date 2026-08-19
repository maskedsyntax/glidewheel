import XCTest
@testable import GlidewheelCore

final class InputClassifierTests: XCTestCase {
    private let classifier = InputClassifier()

    func testMouseLikeEventIsClassifiedAsMouse() {
        XCTAssertEqual(classifier.classify(ScrollEventFixture.mouse()), .mouse)
    }

    func testHorizontalOnlyMouseEventIsClassifiedAsMouse() {
        XCTAssertEqual(classifier.classify(ScrollEventFixture.mouse(vertical: 0, horizontal: 2)), .mouse)
    }

    func testTrackpadPhaseEventIsClassifiedAsTrackpad() {
        XCTAssertEqual(classifier.classify(ScrollEventFixture.trackpad(phase: 2)), .trackpad)
    }

    func testMomentumEventIsClassifiedAsTrackpad() {
        XCTAssertEqual(classifier.classify(ScrollEventFixture.trackpad(phase: 0, momentum: 1)), .trackpad)
    }

    func testAmbiguousEventIsUnknown() {
        XCTAssertEqual(classifier.classify(ScrollEventFixture.ambiguous()), .unknown)
    }

    func testEmptyDiscreteEventIsUnknown() {
        XCTAssertEqual(classifier.classify(ScrollEventFixture.mouse(vertical: 0, horizontal: 0)), .unknown)
    }
}
