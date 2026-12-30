import XCTest
@testable import PhotoFilterCore

final class AlbumAtollPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumAtollPlan(albumTitle: "환초")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumAtollPlan.decoded(plan.encoded()), plan)
    }
}
