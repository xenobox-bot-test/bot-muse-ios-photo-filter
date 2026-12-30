import XCTest
@testable import PhotoFilterCore

final class AlbumTentPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumTentPlan(albumTitle: "텐트")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumTentPlan.decoded(plan.encoded()), plan)
    }
}
