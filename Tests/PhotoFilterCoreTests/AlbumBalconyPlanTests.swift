import XCTest
@testable import PhotoFilterCore

final class AlbumBalconyPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumBalconyPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumBalconyPlan.decoded(plan.encoded()), plan)
    }
}
