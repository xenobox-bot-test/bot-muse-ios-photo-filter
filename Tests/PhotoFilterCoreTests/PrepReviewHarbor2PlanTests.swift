import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor2PlanTests: XCTestCase {
    func testStraitProgress() throws {
        var plan = AlbumStraitPlan(albumTitle: "해협")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testChannelRemaining() throws {
        var plan = AlbumChannelPlan(albumTitle: "수로")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testCoastAlreadyDone() throws {
        var plan = AlbumCoastPlan(albumTitle: "해안")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
