import XCTest
@testable import PhotoFilterCore

final class AlbumArchitecturePlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumArchitecturePlan(albumTitle: " 건축 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumArchitecturePlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumArchitecturePlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumArchitecturePlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumArchitecturePlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumArchitecturePlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumArchitecturePlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumArchitecturePlanTests"))
        defaults.removePersistentDomain(forName: "AlbumArchitecturePlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumArchitecturePlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumArchitecturePlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumArchitecturePlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumArchitecturePlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumArchitecturePlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumArchitecturePlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
