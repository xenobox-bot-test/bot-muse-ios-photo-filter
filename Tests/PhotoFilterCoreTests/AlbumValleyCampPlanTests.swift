import XCTest
@testable import PhotoFilterCore

final class AlbumValleyCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumValleyCampPlan(albumTitle: "계곡야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumValleyCampPlan.decoded(plan.encoded()), plan)
    }
}
