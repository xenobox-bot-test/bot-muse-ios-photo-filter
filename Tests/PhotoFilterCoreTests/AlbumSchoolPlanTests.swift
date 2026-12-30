import XCTest
@testable import PhotoFilterCore

final class AlbumSchoolPlanTests: XCTestCase {
    func testProgressAndErrors() throws {
        var plan = AlbumSchoolPlan(albumTitle: " 학교 ")
        try plan.add(" 첫째 ")
        try plan.add("둘째")
        XCTAssertEqual(plan.progressText, "0/2")
        let id = try XCTUnwrap(plan.items.first?.id)
        try plan.complete(id: id)
        XCTAssertThrowsError(try plan.complete(id: id))
        XCTAssertThrowsError(try plan.add(" "))
        XCTAssertEqual(try AlbumSchoolPlan.decoded(plan.encoded()), plan)
    }
}
