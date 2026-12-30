import XCTest
@testable import PhotoFilterCore

final class AlbumEstuaryPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumEstuaryPlan(albumTitle: "하구")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumEstuaryPlan.decoded(plan.encoded()), plan)
    }
}
