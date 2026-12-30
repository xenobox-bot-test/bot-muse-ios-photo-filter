import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeo3PlanTests: XCTestCase {
    func testMeadowProgress() throws {
        var plan = AlbumMeadowPlan(albumTitle: "초원")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testWetlandRemaining() throws {
        var plan = AlbumWetlandPlan(albumTitle: "습지")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testDuneAlreadyDone() throws {
        var plan = AlbumDunePlan(albumTitle: "모래언덕")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
