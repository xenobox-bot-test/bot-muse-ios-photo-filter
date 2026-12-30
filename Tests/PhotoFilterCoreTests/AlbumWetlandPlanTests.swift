import XCTest
@testable import PhotoFilterCore

final class AlbumWetlandPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumWetlandPlan(albumTitle: "습지")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumWetlandPlan.decoded(plan.encoded()), plan)
    }
}
