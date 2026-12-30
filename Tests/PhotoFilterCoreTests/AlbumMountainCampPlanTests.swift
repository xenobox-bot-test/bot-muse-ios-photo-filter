import XCTest
@testable import PhotoFilterCore

final class AlbumMountainCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumMountainCampPlan(albumTitle: "산야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumMountainCampPlan.decoded(plan.encoded()), plan)
    }
}
