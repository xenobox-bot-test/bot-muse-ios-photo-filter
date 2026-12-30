import XCTest
@testable import PhotoFilterCore

final class AlbumFoodPlanTests: XCTestCase {
    func testProgressAndErrors() throws {
        var plan = AlbumFoodPlan(albumTitle: " 음식 ")
        try plan.add(" 첫째 ")
        try plan.add("둘째")
        XCTAssertEqual(plan.progressText, "0/2")
        let id = try XCTUnwrap(plan.items.first?.id)
        try plan.complete(id: id)
        XCTAssertThrowsError(try plan.complete(id: id))
        XCTAssertThrowsError(try plan.add(" "))
        XCTAssertEqual(try AlbumFoodPlan.decoded(plan.encoded()), plan)
    }
}
