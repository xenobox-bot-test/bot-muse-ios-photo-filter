import XCTest
@testable import PhotoFilterCore

final class AlbumFashionPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumFashionPlan(albumTitle: " 패션 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumFashionPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumFashionPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumFashionPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumFashionPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumFashionPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumFashionPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumFashionPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumFashionPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumFashionPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumFashionPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumFashionPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumFashionPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumFashionPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumFashionPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
