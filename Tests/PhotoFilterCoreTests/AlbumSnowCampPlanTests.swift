import XCTest
@testable import PhotoFilterCore

final class AlbumSnowCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumSnowCampPlan(albumTitle: "눈야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumSnowCampPlan.decoded(plan.encoded()), plan)
    }
}
