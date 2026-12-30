import XCTest
@testable import PhotoFilterCore

final class AlbumVineyardPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumVineyardPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumVineyardPlan.decoded(plan.encoded()), plan)
    }
}
