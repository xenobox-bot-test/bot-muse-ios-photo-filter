import XCTest
@testable import PhotoFilterCore

final class AlbumOceanPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumOceanPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumOceanPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumOceanPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumOceanPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumOceanPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumOceanPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumOceanPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumOceanPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumOceanPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumOceanPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumOceanPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumOceanPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumOceanPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumOceanPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumOceanPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
