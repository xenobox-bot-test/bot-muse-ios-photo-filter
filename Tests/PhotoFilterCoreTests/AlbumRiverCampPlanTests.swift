import XCTest
@testable import PhotoFilterCore

final class AlbumRiverCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumRiverCampPlan(albumTitle: "강가야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumRiverCampPlan.decoded(plan.encoded()), plan)
    }
}
