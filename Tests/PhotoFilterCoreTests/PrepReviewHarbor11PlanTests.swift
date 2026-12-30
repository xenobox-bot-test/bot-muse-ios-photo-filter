import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor11PlanTests: XCTestCase {
    func testDeltaMissing() {
        var plan = AlbumDeltaPlan(albumTitle: "삼각주")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testEstuaryMissing() {
        var plan = AlbumEstuaryPlan(albumTitle: "하구")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testPeninsulaMissing() {
        var plan = AlbumPeninsulaPlan(albumTitle: "반도")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
}
