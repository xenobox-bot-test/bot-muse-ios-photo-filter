import XCTest
@testable import PhotoFilterCore

final class AlbumMeadowPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumMeadowPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumMeadowPlan.decoded(plan.encoded()), plan)
    }
}
