import XCTest
@testable import PhotoFilterCore

final class AlbumPeninsulaPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumPeninsulaPlan(albumTitle: "반도")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumPeninsulaPlan.decoded(plan.encoded()), plan)
    }
}
