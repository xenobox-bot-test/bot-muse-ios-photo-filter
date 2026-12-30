import XCTest
@testable import PhotoFilterCore

final class AlbumCliffPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumCliffPlan(albumTitle: "절벽")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumCliffPlan.decoded(plan.encoded()), plan)
    }
}
