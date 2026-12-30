import XCTest
@testable import PhotoFilterCore

final class PrepReviewGeo7PlanTests: XCTestCase {
    func testMeadowRoundtrip() throws {
        var plan = AlbumMeadowPlan(albumTitle: "초원")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumMeadowPlan.decoded(plan.encoded()), plan)
    }
    func testWetlandRoundtrip() throws {
        var plan = AlbumWetlandPlan(albumTitle: "습지")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumWetlandPlan.decoded(plan.encoded()), plan)
    }
    func testDuneRoundtrip() throws {
        var plan = AlbumDunePlan(albumTitle: "모래언덕")
        try plan.addSuggested()
        XCTAssertEqual(try AlbumDunePlan.decoded(plan.encoded()), plan)
    }
}
