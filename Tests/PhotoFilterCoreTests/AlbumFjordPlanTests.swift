import XCTest
@testable import PhotoFilterCore

final class AlbumFjordPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumFjordPlan(albumTitle: "피오르")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumFjordPlan.decoded(plan.encoded()), plan)
    }
}
