import XCTest
@testable import PhotoFilterCore

final class AlbumSlopePlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumSlopePlan(albumTitle: "비탈")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumSlopePlan.decoded(plan.encoded()), plan)
    }
}
