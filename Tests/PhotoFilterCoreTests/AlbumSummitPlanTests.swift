import XCTest
@testable import PhotoFilterCore

final class AlbumSummitPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumSummitPlan(albumTitle: "정상")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumSummitPlan.decoded(plan.encoded()), plan)
    }
}
