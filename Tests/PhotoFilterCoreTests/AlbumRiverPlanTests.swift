import XCTest
@testable import PhotoFilterCore

final class AlbumRiverPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumRiverPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumRiverPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumRiverPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumRiverPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumRiverPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumRiverPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumRiverPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumRiverPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumRiverPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumRiverPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumRiverPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumRiverPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumRiverPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumRiverPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumRiverPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
