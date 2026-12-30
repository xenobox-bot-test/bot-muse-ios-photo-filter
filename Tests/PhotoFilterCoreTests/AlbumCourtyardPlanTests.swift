import XCTest
@testable import PhotoFilterCore

final class AlbumCourtyardPlanTests: XCTestCase {
    func testFlowAndPersistence() throws {
        var plan = AlbumCourtyardPlan(albumTitle: " 안뜰 ")
        XCTAssertEqual(plan.albumTitle, "안뜰")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, 3)
        try plan.add(" 직접 찍을 장면 ")
        XCTAssertEqual(plan.items.last?.title, "직접 찍을 장면")
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/4")
        XCTAssertEqual(plan.remainingTitles.count, 3)
        XCTAssertFalse(plan.isComplete)
        XCTAssertThrowsError(try plan.complete(id: plan.items[0].id)) { error in
            XCTAssertEqual(error as? AlbumCourtyardPlanError, .alreadyDone)
        }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { error in
            XCTAssertEqual(error as? AlbumCourtyardPlanError, .missingItem)
        }
        XCTAssertEqual(try AlbumCourtyardPlan.decoded(plan.encoded()), plan)
        let suite = "AlbumCourtyardPlanTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumCourtyardPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumCourtyardPlan.load(from: defaults, key: "missing"))
    }
    func testEmptyAlbumTitleAndItem() throws {
        var plan = AlbumCourtyardPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("장면")) { error in
            XCTAssertEqual(error as? AlbumCourtyardPlanError, .emptyAlbumTitle)
        }
        XCTAssertThrowsError(try plan.addSuggested()) { error in
            XCTAssertEqual(error as? AlbumCourtyardPlanError, .emptyAlbumTitle)
        }
        var titled = AlbumCourtyardPlan(albumTitle: "안뜰")
        XCTAssertThrowsError(try titled.add("  ")) { error in
            XCTAssertEqual(error as? AlbumCourtyardPlanError, .missingItem)
        }
    }
}
