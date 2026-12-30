import XCTest
@testable import PhotoFilterCore

final class AlbumForestPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumForestPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumForestPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumForestPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumForestPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumForestPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumForestPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumForestPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumForestPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumForestPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumForestPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumForestPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumForestPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumForestPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumForestPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumForestPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
