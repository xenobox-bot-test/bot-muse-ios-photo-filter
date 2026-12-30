import XCTest
@testable import PhotoFilterCore

@MainActor
final class PrepReviewAlbumGoalTests: XCTestCase {
    func testCompletingTwiceReportsError() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("goals.json")
        let model = AlbumGoalModel(store: AlbumGoalStore(fileURL: url))
        XCTAssertTrue(model.add(album: "여행", targetPhotoCount: 1, minimumAverageRating: 0, dueAt: Date()))
        let library = PhotoLibrary(photos: [PhotoItem(title: "하나", album: "여행", rating: 5)])
        XCTAssertTrue(model.complete(model.goals[0].id, in: library))
        XCTAssertFalse(model.complete(model.goals[0].id, in: library))
        XCTAssertEqual(model.errorMessage, "이미 완료한 앨범 목표예요")
        XCTAssertTrue(model.goals[0].isCompleted)
    }

    func testMutatedTargetCountStaysBounded() {
        var goal = AlbumGoal(album: "여행", targetPhotoCount: 2, dueAt: Date())
        goal.targetPhotoCount = -5
        let library = PhotoLibrary(photos: [PhotoItem(title: "하나", album: "여행")])
        XCTAssertEqual(goal.progress(in: library).fraction, 1)
        XCTAssertTrue(goal.isReadyToComplete(in: library))
        goal.targetPhotoCount = 0
        XCTAssertEqual(goal.progress(in: library).fraction, 1)
    }
}
