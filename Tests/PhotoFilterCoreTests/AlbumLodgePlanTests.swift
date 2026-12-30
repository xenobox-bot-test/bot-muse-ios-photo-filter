import XCTest
@testable import PhotoFilterCore

final class AlbumLodgePlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumLodgePlan(albumTitle: "숙소")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumLodgePlan.decoded(plan.encoded()), plan)
    }
}
