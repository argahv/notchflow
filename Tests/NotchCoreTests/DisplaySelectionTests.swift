import XCTest
@testable import NotchCore

final class DisplaySelectionTests: XCTestCase {
    func testKnownLegacyIDMigratesToUUID() {
        XCTAssertEqual(DisplaySelection.migrate("42", uuidsByID: [42: "UUID"]), "UUID")
    }

    func testUnknownOrUnavailableLegacyIDIsPreserved() {
        XCTAssertEqual(DisplaySelection.migrate("43", uuidsByID: [42: "UUID"]), "43")
        XCTAssertEqual(DisplaySelection.migrate("42", uuidsByID: [42: ""]), "42")
    }

    func testUUIDAndAutomaticSelectionArePreserved() {
        XCTAssertEqual(DisplaySelection.migrate("ABC-DEF", uuidsByID: [42: "UUID"]), "ABC-DEF")
        XCTAssertEqual(DisplaySelection.migrate("", uuidsByID: [42: "UUID"]), "")
    }
}
