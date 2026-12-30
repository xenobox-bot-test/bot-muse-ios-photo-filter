import XCTest
@testable import PhotoFilterCore

final class AlbumHarborPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumHarborPlan(albumTitle: "항구")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumHarborPlan.decoded(plan.encoded()), plan)
    }
}
