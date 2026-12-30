import XCTest
@testable import PhotoFilterCore

final class PrepReviewPlanBoundaryTests: XCTestCase {
    func testEmptyAlbumCannotAdd() {
        var plan = AlbumSchoolPlan(albumTitle: " ")
        XCTAssertThrowsError(try plan.add("첫째"))
    }
    func testCompleteMissingItem() {
        var plan = PhotoPetPlan(albumTitle: "반려동물")
        XCTAssertThrowsError(try plan.complete(id: UUID()))
    }
    func testEmptyPlanIsNotComplete() {
        XCTAssertFalse(AlbumWeddingPlan(albumTitle: "결혼").isComplete)
    }
}
