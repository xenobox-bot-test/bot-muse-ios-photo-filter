import XCTest
@testable import PhotoFilterCore

final class AlbumLakeCampPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumLakeCampPlan(albumTitle: "호수야영")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumLakeCampPlan.decoded(plan.encoded()), plan)
    }
}
