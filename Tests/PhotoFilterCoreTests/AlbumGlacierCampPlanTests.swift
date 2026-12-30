import XCTest
@testable import PhotoFilterCore

final class AlbumGlacierCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumGlacierCampPlan(albumTitle: "빙하야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumGlacierCampPlan.decoded(plan.encoded()), plan)
    }
}
