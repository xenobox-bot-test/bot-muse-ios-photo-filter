import XCTest
@testable import PhotoFilterCore

final class AlbumLobbyPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumLobbyPlan(albumTitle: "숲야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumLobbyPlan.decoded(plan.encoded()), plan)
    }
}
