import XCTest
@testable import PhotoFilterCore

final class AlbumValleyPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumValleyPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumValleyPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumValleyPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumValleyPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumValleyPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumValleyPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumValleyPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumValleyPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumValleyPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumValleyPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumValleyPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumValleyPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumValleyPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumValleyPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumValleyPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
