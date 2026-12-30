import XCTest
@testable import PhotoFilterCore

final class AlbumPierPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumPierPlan(albumTitle: "부두")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumPierPlan.decoded(plan.encoded()), plan)
    }
}
