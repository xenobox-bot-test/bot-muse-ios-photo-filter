import XCTest
@testable import PhotoFilterCore

final class AlbumIslandPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumIslandPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumIslandPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumIslandPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumIslandPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumIslandPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumIslandPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumIslandPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumIslandPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumIslandPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumIslandPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumIslandPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumIslandPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumIslandPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumIslandPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumIslandPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
