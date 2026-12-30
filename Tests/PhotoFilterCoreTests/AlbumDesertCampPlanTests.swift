import XCTest
@testable import PhotoFilterCore

final class AlbumDesertCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumDesertCampPlan(albumTitle: "사막야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumDesertCampPlan.decoded(plan.encoded()), plan)
    }
}
