import XCTest
@testable import PhotoFilterCore

final class AlbumOrchardPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumOrchardPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumOrchardPlan.decoded(plan.encoded()), plan)
    }
}
