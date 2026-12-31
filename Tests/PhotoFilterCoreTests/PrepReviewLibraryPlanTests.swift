import XCTest
@testable import PhotoFilterCore

final class PrepReviewLibraryPlanTests: XCTestCase {
    func testFlowAndPersistence() throws {
        var plan = AlbumLibraryPlan(albumTitle: " 정사각 광장 ")
        XCTAssertEqual(plan.albumTitle, "정사각 광장")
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
            XCTAssertEqual(error as? AlbumLibraryPlanError, .alreadyDone)
        }
        XCTAssertThrowsError(try plan.remove(id: UUID())) { error in
            XCTAssertEqual(error as? AlbumLibraryPlanError, .missingItem)
        }
        XCTAssertEqual(try AlbumLibraryPlan.decoded(plan.encoded()), plan)
        let suite = "PrepReviewLibraryPlanTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        try plan.save(to: defaults, key: "plan")
        XCTAssertEqual(try AlbumLibraryPlan.load(from: defaults, key: "plan"), plan)
        XCTAssertNil(try AlbumLibraryPlan.load(from: defaults, key: "missing"))
    }
    func testEmptyAlbumTitleAndItem() throws {
        var plan = AlbumLibraryPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("장면")) { error in
            XCTAssertEqual(error as? AlbumLibraryPlanError, .emptyAlbumTitle)
        }
        XCTAssertThrowsError(try plan.addSuggested()) { error in
            XCTAssertEqual(error as? AlbumLibraryPlanError, .emptyAlbumTitle)
        }
        var titled = AlbumLibraryPlan(albumTitle: "정사각 광장")
        XCTAssertThrowsError(try titled.add("  ")) { error in
            XCTAssertEqual(error as? AlbumLibraryPlanError, .missingItem)
        }
    }
}
