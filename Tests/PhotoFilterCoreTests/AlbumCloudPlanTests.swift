import XCTest
@testable import PhotoFilterCore

final class AlbumCloudPlanTests: XCTestCase {
    func testPlanFlowAndStorage() throws {
        var plan = AlbumCloudPlan(albumTitle: " 바다 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, AlbumCloudPlan.suggestedTitles.count)
        XCTAssertEqual(plan.progressText, "0/\(AlbumCloudPlan.suggestedTitles.count)")
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        XCTAssertThrowsError(try plan.complete(id: first.id)) { XCTAssertEqual($0 as? AlbumCloudPlanError, .alreadyDone) }
        XCTAssertEqual(plan.remainingTitles.count, AlbumCloudPlan.suggestedTitles.count - 1)
        XCTAssertThrowsError(try plan.add(" ")) { XCTAssertEqual($0 as? AlbumCloudPlanError, .missingItem) }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { XCTAssertEqual($0 as? AlbumCloudPlanError, .missingItem) }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AlbumCloudPlanTests"))
        defaults.removePersistentDomain(forName: "AlbumCloudPlanTests")
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumCloudPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumCloudPlan.load(from: defaults, key: "missing"))
        XCTAssertEqual(try AlbumCloudPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumRejectsAdditions() {
        var plan = AlbumCloudPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("항목")) { XCTAssertEqual($0 as? AlbumCloudPlanError, .emptyAlbumTitle) }
        XCTAssertThrowsError(try plan.addSuggested()) { XCTAssertEqual($0 as? AlbumCloudPlanError, .emptyAlbumTitle) }
        XCTAssertFalse(plan.isComplete)
    }
}
