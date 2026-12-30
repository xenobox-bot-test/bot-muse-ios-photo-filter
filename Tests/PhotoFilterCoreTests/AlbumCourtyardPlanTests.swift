import XCTest
@testable import PhotoFilterCore

final class AlbumCourtyardPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumCourtyardPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumCourtyardPlan.decoded(plan.encoded()), plan)
    }
}
