import XCTest
@testable import PhotoFilterCore

final class PrepReviewSummit5PlanTests: XCTestCase {
    func testSummitRoundtrip() throws {
        var plan = AlbumSummitPlan(albumTitle: "정상")
        try plan.addSuggested()
        let restored = try AlbumSummitPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "정상")
        XCTAssertEqual(restored.items.count, plan.items.count)
    }
    func testSlopeRoundtrip() throws {
        var plan = AlbumSlopePlan(albumTitle: "비탈")
        try plan.addSuggested()
        let restored = try AlbumSlopePlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "비탈")
    }
    func testCabinRoundtrip() throws {
        var plan = AlbumCabinPlan(albumTitle: "산장")
        try plan.addSuggested()
        let restored = try AlbumCabinPlan.decoded(plan.encoded())
        XCTAssertEqual(restored.albumTitle, "산장")
    }
}
