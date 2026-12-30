import XCTest
@testable import PhotoFilterCore

final class AlbumChannelPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumChannelPlan(albumTitle: "수로")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumChannelPlan.decoded(plan.encoded()), plan)
    }
}
