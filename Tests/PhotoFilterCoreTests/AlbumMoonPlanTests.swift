import XCTest
@testable import PhotoFilterCore

final class AlbumMoonPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumMoonPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumMoonPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumMoonPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumMoonPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumMoonPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumMoonPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumMoonPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumMoonPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumMoonPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumMoonPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumMoonPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumMoonPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumMoonPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumMoonPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumMoonPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
