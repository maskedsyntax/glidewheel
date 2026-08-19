import XCTest
@testable import GlidewheelCore

final class ScrollTransformerTests: XCTestCase {
    private let transformer = ScrollTransformer()

    func testVerticalDeltaReversesAcrossAllRepresentations() {
        let event = ScrollEventFixture.mouse(vertical: 3)
        transformer.transform(event, inputType: .mouse, settings: ScrollBehavior(reverseMouseVertical: true))

        XCTAssertEqual(event.lineAxis1, -3)
        XCTAssertEqual(event.pointAxis1, -30)
        XCTAssertEqual(event.fixedAxis1, -3, accuracy: 0.0001)
    }

    func testHorizontalDeltaReversesOnlyWhenEnabled() {
        let untouched = ScrollEventFixture.mouse(vertical: 0, horizontal: 2)
        transformer.transform(untouched, inputType: .mouse, settings: ScrollBehavior(reverseMouseVertical: true, reverseMouseHorizontal: false))
        XCTAssertEqual(untouched.lineAxis2, 2)

        let reversed = ScrollEventFixture.mouse(vertical: 0, horizontal: 2)
        transformer.transform(reversed, inputType: .mouse, settings: ScrollBehavior(reverseMouseVertical: false, reverseMouseHorizontal: true))
        XCTAssertEqual(reversed.lineAxis2, -2)
        XCTAssertEqual(reversed.pointAxis2, -20)
        XCTAssertEqual(reversed.fixedAxis2, -2, accuracy: 0.0001)
    }

    func testDisabledSettingsLeaveEventUnchanged() {
        let event = ScrollEventFixture.mouse(vertical: 3, horizontal: 2)
        transformer.transform(event, inputType: .mouse, settings: ScrollBehavior(reverseMouseVertical: false, reverseMouseHorizontal: false))

        XCTAssertEqual(event.lineAxis1, 3)
        XCTAssertEqual(event.lineAxis2, 2)
    }

    func testTrackpadEventIsNeverModified() {
        let event = ScrollEventFixture.trackpad()
        let before = event.lineAxis1
        transformer.transform(event, inputType: .trackpad, settings: ScrollBehavior(reverseMouseVertical: true, reverseMouseHorizontal: true))

        XCTAssertEqual(event.lineAxis1, before)
        XCTAssertEqual(event.pointAxis1, 12)
    }

    func testUnknownInputIsNeverModified() {
        let event = ScrollEventFixture.mouse(vertical: 3)
        transformer.transform(event, inputType: .unknown, settings: ScrollBehavior(reverseMouseVertical: true, reverseMouseHorizontal: true))

        XCTAssertEqual(event.lineAxis1, 3)
    }

    func testDoubleReversalRestoresOriginal() {
        let event = ScrollEventFixture.mouse(vertical: 3)
        let settings = ScrollBehavior(reverseMouseVertical: true)
        transformer.transform(event, inputType: .mouse, settings: settings)
        transformer.transform(event, inputType: .mouse, settings: settings)

        XCTAssertEqual(event.lineAxis1, 3)
        XCTAssertEqual(event.fixedAxis1, 3, accuracy: 0.0001)
    }
}
