import XCTest
@testable import PhotoFilterCore

final class AlbumVolcanoCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumVolcanoCampPlan(albumTitle: "화산야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumVolcanoCampPlan.decoded(plan.encoded()), plan)
    }
}
