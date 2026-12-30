import XCTest
@testable import PhotoFilterCore

final class PrepReviewHarbor8PlanTests: XCTestCase {
    func testCapeRoundtrip() throws {
        var plan = AlbumCapePlan(albumTitle: "곶")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumCapePlan.decoded(plan.encoded()), plan)
    }
    func testSoundRoundtrip() throws {
        var plan = AlbumSoundPlan(albumTitle: "해협만")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumSoundPlan.decoded(plan.encoded()), plan)
    }
    func testAtollRoundtrip() throws {
        var plan = AlbumAtollPlan(albumTitle: "환초")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumAtollPlan.decoded(plan.encoded()), plan)
    }
}
