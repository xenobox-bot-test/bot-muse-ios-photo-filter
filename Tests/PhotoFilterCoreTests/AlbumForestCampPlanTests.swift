import XCTest
@testable import PhotoFilterCore

final class AlbumForestCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumForestCampPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumForestCampPlan.decoded(plan.encoded()), plan)
    }
}
