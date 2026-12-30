import XCTest
@testable import PhotoFilterCore

final class AlbumWorkPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumWorkPlan(albumTitle: " 작업 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumWorkPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumWorkPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumWorkPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumWorkPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumWorkPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumWorkPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumWorkPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumWorkPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumWorkPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumWorkPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumWorkPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumWorkPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumWorkPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumWorkPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
