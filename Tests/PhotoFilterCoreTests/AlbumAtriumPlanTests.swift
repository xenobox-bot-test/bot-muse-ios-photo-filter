import XCTest
@testable import PhotoFilterCore

final class AlbumAtriumPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumAtriumPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumAtriumPlan.decoded(plan.encoded()), plan)
    }
}
