import XCTest
@testable import PhotoFilterCore

final class PrepReviewPlanRoundtripTests: XCTestCase {
    func testBabyPlanRoundtrip() throws {
        var plan = AlbumBabyPlan(albumTitle: "아기")
        try plan.add("백일")
        XCTAssertEqual(try AlbumBabyPlan.decoded(plan.encoded()), plan)
    }
    func testGardenPlanProgress() throws {
        var plan = PhotoGardenPlan(albumTitle: "정원")
        try plan.add("봄")
        try plan.complete(id: try XCTUnwrap(plan.items.first?.id))
        XCTAssertTrue(plan.isComplete)
    }
}
