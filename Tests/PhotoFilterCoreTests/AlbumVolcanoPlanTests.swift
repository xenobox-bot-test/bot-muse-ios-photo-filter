import XCTest
@testable import PhotoFilterCore

final class AlbumVolcanoPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumVolcanoPlan(albumTitle: "화산")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumVolcanoPlan.decoded(plan.encoded()), plan)
    }
}
