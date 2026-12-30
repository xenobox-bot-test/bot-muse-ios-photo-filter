import XCTest
@testable import PhotoFilterCore

final class AlbumPassPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumPassPlan(albumTitle: "고개")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumPassPlan.decoded(plan.encoded()), plan)
    }
}
