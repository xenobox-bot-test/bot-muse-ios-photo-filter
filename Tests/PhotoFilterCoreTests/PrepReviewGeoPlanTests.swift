import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeoPlanTests: XCTestCase {
    func testWaterfallRemaining() throws {
        var plan = AlbumWaterfallPlan(albumTitle: "폭포")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testCanyonAlreadyDone() throws {
        var plan = AlbumCanyonPlan(albumTitle: "협곡")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[1].id))
    }
    func testGlacierProgress() throws {
        var plan = AlbumGlacierPlan(albumTitle: "빙하")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
}
