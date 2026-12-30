import XCTest
@testable import PhotoFilterCore

final class AlbumSunrisePlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumSunrisePlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumSunrisePlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumSunrisePlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumSunrisePlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumSunrisePlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumSunrisePlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumSunrisePlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumSunrisePlanTests"))
        defaults.removePersistentDomain(forName: "AlbumSunrisePlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumSunrisePlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumSunrisePlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumSunrisePlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumSunrisePlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumSunrisePlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumSunrisePlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
