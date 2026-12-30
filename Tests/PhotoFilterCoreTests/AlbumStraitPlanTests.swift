import XCTest
@testable import PhotoFilterCore

final class AlbumStraitPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumStraitPlan(albumTitle: "해협")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumStraitPlan.decoded(plan.encoded()), plan)
    }
}
