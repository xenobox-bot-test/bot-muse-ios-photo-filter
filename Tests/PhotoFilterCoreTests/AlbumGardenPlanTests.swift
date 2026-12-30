import XCTest
@testable import PhotoFilterCore

final class AlbumGardenPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumGardenPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumGardenPlan.decoded(plan.encoded()), plan)
    }
}
