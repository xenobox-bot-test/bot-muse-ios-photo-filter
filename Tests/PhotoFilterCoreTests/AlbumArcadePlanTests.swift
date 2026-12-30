import XCTest
@testable import PhotoFilterCore

final class AlbumArcadePlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumArcadePlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumArcadePlan.decoded(plan.encoded()), plan)
    }
}
