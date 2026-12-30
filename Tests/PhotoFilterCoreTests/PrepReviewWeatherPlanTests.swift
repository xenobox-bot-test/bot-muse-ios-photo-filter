import XCTest
@testable import PhotoFilterCore

final class PrepReviewWeatherPlanTests: XCTestCase {
    func testRainPlanCompleteTwiceThrows() throws {
        var plan = AlbumRainPlan(albumTitle: "비")
        try plan.add("빗방울")
        let item = try XCTUnwrap(plan.items.first)
        try plan.complete(id: item.id)
        XCTAssertThrowsError(try plan.complete(id: item.id)) { XCTAssertEqual($0 as? AlbumRainPlanError, .alreadyDone) }
    }
    func testSnowPlanTrimmedTitles() throws {
        var plan = AlbumSnowPlan(albumTitle: " 눈 ")
        try plan.add(" 눈길 ")
        XCTAssertEqual(plan.albumTitle, "눈")
        XCTAssertEqual(plan.items.first?.title, "눈길")
    }
    func testWindPlanProgressAfterRemoval() throws {
        var plan = AlbumWindPlan(albumTitle: "바람")
        try plan.addSuggested()
        let first = try XCTUnwrap(plan.items.first)
        try plan.complete(id: first.id)
        try plan.remove(id: first.id)
        XCTAssertEqual(plan.progressText, "0/2")
        XCTAssertFalse(plan.isComplete)
    }
}
