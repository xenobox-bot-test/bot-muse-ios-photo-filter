import XCTest
@testable import PhotoFilterCore

final class AlbumRooftopPlanTests: XCTestCase {
    func testFlowAndPersistence() throws {
        var plan = AlbumRooftopPlan(albumTitle: " 옥상 ")
        XCTAssertEqual(plan.albumTitle, "옥상")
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
            XCTAssertEqual(error as? AlbumRooftopPlanError, .alreadyDone)
        }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { error in
            XCTAssertEqual(error as? AlbumRooftopPlanError, .missingItem)
        }
        XCTAssertEqual(try AlbumRooftopPlan.decoded(plan.encoded()), plan)
        let suite = "AlbumRooftopPlanTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumRooftopPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumRooftopPlan.load(from: defaults, key: "missing"))
    }
    func testEmptyAlbumTitleAndItem() throws {
        var plan = AlbumRooftopPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("장면")) { error in
            XCTAssertEqual(error as? AlbumRooftopPlanError, .emptyAlbumTitle)
        }
        XCTAssertThrowsError(try plan.addSuggested()) { error in
            XCTAssertEqual(error as? AlbumRooftopPlanError, .emptyAlbumTitle)
        }
        var titled = AlbumRooftopPlan(albumTitle: "옥상")
        XCTAssertThrowsError(try titled.add("  ")) { error in
            XCTAssertEqual(error as? AlbumRooftopPlanError, .missingItem)
        }
    }
}
