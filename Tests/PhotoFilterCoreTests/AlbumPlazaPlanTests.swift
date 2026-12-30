import XCTest
@testable import PhotoFilterCore

final class AlbumPlazaPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumPlazaPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumPlazaPlan.decoded(plan.encoded()), plan)
    }
}
