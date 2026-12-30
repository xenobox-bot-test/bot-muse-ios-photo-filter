import XCTest
@testable import PhotoFilterCore

final class AlbumRainPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumRainPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumRainPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumRainPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumRainPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumRainPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumRainPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumRainPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumRainPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumRainPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumRainPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumRainPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumRainPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumRainPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumRainPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumRainPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
