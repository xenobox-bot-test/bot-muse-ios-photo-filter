import XCTest
@testable import PhotoFilterCore

final class AlbumMountainPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumMountainPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumMountainPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumMountainPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumMountainPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumMountainPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumMountainPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumMountainPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumMountainPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumMountainPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumMountainPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumMountainPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumMountainPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumMountainPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumMountainPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumMountainPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
