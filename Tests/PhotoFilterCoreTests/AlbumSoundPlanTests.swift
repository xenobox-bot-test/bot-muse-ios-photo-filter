import XCTest
@testable import PhotoFilterCore

final class AlbumSoundPlanTests: XCTestCase {
    func testFlow() throws {
        var plan = AlbumSoundPlan(albumTitle: "해협만")
        try plan.addSuggested()
        try plan.complete(id: plan.items[0].id)
        XCTAssertEqual(plan.progressText, "1/3")
        XCTAssertEqual(try AlbumSoundPlan.decoded(plan.encoded()), plan)
    }
}
