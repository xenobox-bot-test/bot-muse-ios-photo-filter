import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeo2PlanTests: XCTestCase {
    func testVolcanoProgress() throws {
        var plan = AlbumVolcanoPlan(albumTitle: "화산")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testCaveRemaining() throws {
        var plan = AlbumCavePlan(albumTitle: "동굴")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testCliffAlreadyDone() throws {
        var plan = AlbumCliffPlan(albumTitle: "절벽")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
