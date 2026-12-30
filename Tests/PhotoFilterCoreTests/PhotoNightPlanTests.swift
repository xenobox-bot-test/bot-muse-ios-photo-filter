import XCTest
@testable import PhotoFilterCore

final class PhotoNightPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = PhotoNightPlan(albumTitle: " 밤 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, PhotoNightPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(PhotoNightPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? PhotoNightPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, PhotoNightPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? PhotoNightPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? PhotoNightPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "PhotoNightPlanTests"))
        defaults.removePersistentDomain(forName: "PhotoNightPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try PhotoNightPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try PhotoNightPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try PhotoNightPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = PhotoNightPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? PhotoNightPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? PhotoNightPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
