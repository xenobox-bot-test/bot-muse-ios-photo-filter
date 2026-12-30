import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor3PlanTests: XCTestCase {
    func testDeltaProgress() throws {
        var plan = AlbumDeltaPlan(albumTitle: "삼각주")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
    }
    func testEstuaryRemaining() throws {
        var plan = AlbumEstuaryPlan(albumTitle: "하구")
        try plan.addSuggested()
        try plan.complete(id: plan.items[1].id)
        XCTAssertEqual(plan.remainingTitles.count, 2)
    }
    func testPeninsulaAlreadyDone() throws {
        var plan = AlbumPeninsulaPlan(albumTitle: "반도")
        try plan.addSuggested()
        try plan.complete(id: plan.items[2].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[2].id))
    }
}
