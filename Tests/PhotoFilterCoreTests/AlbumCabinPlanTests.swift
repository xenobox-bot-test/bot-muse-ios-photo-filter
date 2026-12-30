import XCTest
@testable import PhotoFilterCore

final class AlbumCabinPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumCabinPlan(albumTitle: "산장")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumCabinPlan.decoded(plan.encoded()), plan)
    }
}
