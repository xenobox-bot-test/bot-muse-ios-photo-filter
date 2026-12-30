import XCTest
@testable import PhotoFilterCore

final class AlbumLagoonPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumLagoonPlan(albumTitle: "석호")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumLagoonPlan.decoded(plan.encoded()), plan)
    }
}
