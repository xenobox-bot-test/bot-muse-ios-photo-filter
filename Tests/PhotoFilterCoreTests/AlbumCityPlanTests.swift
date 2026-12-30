import XCTest
@testable import PhotoFilterCore

final class AlbumCityPlanTests: XCTestCase {
    func testProgressAndErrors() throws {
        var plan = AlbumCityPlan(albumTitle: " 도시 ")
        try plan.add(" 첫째 ")
        try plan.add("둘째")
        XCTAssertEqual(plan.progressText, "0/2")
        let id = try XCTUnwrap(plan.items.first?.id)
        try plan.complete(id: id)
        XCTAssertThrowsError(try plan.complete(id: id))
        XCTAssertThrowsError(try plan.add(" "))
        XCTAssertEqual(try AlbumCityPlan.decoded(plan.encoded()), plan)
    }
}
