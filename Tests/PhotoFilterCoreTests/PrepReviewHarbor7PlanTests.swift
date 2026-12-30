import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor7PlanTests: XCTestCase {
    func testDeltaRoundtrip() throws {
        var plan = AlbumDeltaPlan(albumTitle: "삼각주")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumDeltaPlan.decoded(plan.encoded()), plan)
    }
    func testEstuaryRoundtrip() throws {
        var plan = AlbumEstuaryPlan(albumTitle: "하구")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumEstuaryPlan.decoded(plan.encoded()), plan)
    }
    func testPeninsulaRoundtrip() throws {
        var plan = AlbumPeninsulaPlan(albumTitle: "반도")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumPeninsulaPlan.decoded(plan.encoded()), plan)
    }
}
