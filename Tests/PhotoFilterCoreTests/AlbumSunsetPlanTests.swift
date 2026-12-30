import XCTest
@testable import PhotoFilterCore

final class AlbumSunsetPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumSunsetPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumSunsetPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumSunsetPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumSunsetPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumSunsetPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumSunsetPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumSunsetPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumSunsetPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumSunsetPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumSunsetPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumSunsetPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumSunsetPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumSunsetPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumSunsetPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumSunsetPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
