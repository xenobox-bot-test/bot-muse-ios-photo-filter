import XCTest
@testable import PhotoFilterCore

final class AlbumDunePlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumDunePlan(albumTitle: "모래언덕")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumDunePlan.decoded(plan.encoded()), plan)
    }
}
