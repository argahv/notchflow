import XCTest
@testable import NotchCore

final class NoteSearchTests: XCTestCase {
    func testFilteringAndClearing() {
        let notes = ["First", "second", "SECOND draft"]
        XCTAssertEqual(notes.filter { NoteSearch.matches($0, query: "second") }.count, 2)
        XCTAssertEqual(notes.filter { NoteSearch.matches($0, query: "missing") }.count, 0)
        XCTAssertEqual(notes.filter { NoteSearch.matches($0, query: "") }.count, 3)
    }

    func testQueryClearsWhenSearchIsUnavailable() {
        XCTAssertEqual(NoteSearch.query("draft", count: 4), "draft")
        XCTAssertEqual(NoteSearch.query("draft", count: 3), "")
        XCTAssertEqual(NoteSearch.query("draft", count: 0), "")
    }
}
