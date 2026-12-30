import XCTest
@testable import PhotoFilterCore

final class AlbumLakePlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumLakePlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumLakePlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumLakePlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumLakePlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumLakePlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumLakePlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumLakePlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumLakePlanTests"))
        defaults.removePersistentDomain(forName: "AlbumLakePlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumLakePlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumLakePlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumLakePlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumLakePlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumLakePlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumLakePlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
