import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeo4PlanTests: XCTestCase {
    func testReefProgress() throws {
        var plan = AlbumReefPlan(albumTitle: "산호초")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testLagoonRemaining() throws {
        var plan = AlbumLagoonPlan(albumTitle: "석호")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testFjordAlreadyDone() throws {
        var plan = AlbumFjordPlan(albumTitle: "피오르")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
