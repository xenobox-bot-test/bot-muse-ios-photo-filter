import XCTest
@testable import PhotoFilterCore

final class AlbumCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumCampPlan(albumTitle: "야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumCampPlan.decoded(plan.encoded()), plan)
    }
}
