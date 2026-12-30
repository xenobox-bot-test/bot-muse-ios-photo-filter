import XCTest
@testable import PhotoFilterCore

final class AlbumCoastPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumCoastPlan(albumTitle: "해안")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumCoastPlan.decoded(plan.encoded()), plan)
    }
}
