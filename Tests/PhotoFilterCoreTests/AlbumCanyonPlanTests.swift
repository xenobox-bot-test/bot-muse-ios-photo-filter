import XCTest
@testable import PhotoFilterCore

final class AlbumCanyonPlanTests: XCTestCase {
    func testSuggestedProgressAndRoundtrip() throws {
        var plan = AlbumCanyonPlan(albumTitle: " 협곡 ")
        try plan.addSuggested()
        try plan.addSuggested()
        XCTAssertEqual(plan.items.count, 3)
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumCanyonPlan.decoded(plan.encoded()), plan)
    }
    func testEmptyAlbumThrows() {
        var plan = AlbumCanyonPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.addSuggested())
    }
    func testAlreadyDoneThrows() throws {
        var plan = AlbumCanyonPlan(albumTitle: "협곡")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertThrowsError(try plan.complete(id: plan.items[0].id))
    }
}
