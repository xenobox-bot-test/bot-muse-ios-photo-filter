import XCTest
@testable import PhotoFilterCore

final class AlbumRidgePlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumRidgePlan(albumTitle: "능선")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumRidgePlan.decoded(plan.encoded()), plan)
    }
}
