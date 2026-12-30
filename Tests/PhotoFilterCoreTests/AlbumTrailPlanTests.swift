import XCTest
@testable import PhotoFilterCore

final class AlbumTrailPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumTrailPlan(albumTitle: "산길")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumTrailPlan.decoded(plan.encoded()), plan)
    }
}
