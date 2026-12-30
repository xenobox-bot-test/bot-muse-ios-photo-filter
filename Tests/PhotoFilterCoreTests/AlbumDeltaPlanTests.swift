import XCTest
@testable import PhotoFilterCore

final class AlbumDeltaPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumDeltaPlan(albumTitle: "삼각주")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumDeltaPlan.decoded(plan.encoded()), plan)
    }
}
