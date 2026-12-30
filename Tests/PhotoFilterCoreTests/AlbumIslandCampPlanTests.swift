import XCTest
@testable import PhotoFilterCore

final class AlbumIslandCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumIslandCampPlan(albumTitle: "섬야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumIslandCampPlan.decoded(plan.encoded()), plan)
    }
}
