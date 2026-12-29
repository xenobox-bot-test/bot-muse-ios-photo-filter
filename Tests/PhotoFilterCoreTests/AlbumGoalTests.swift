import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumGoalTests: XCTestCase {
    func testGoalProgressAndCompletionPersist() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("goals.json")
        let model = AlbumGoalModel(store: AlbumGoalStore(fileURL: url))
        XCTAssertTrue(model.add(album: "여행", targetPhotoCount: 2, minimumAverageRating: 4, dueAt: Date()))
        XCTAssertFalse(model.add(album: "여행", targetPhotoCount: 3, minimumAverageRating: 0, dueAt: Date()))
        let library = PhotoLibrary(photos: [PhotoItem(title: "하나", album: "여행", rating: 5), PhotoItem(title: "둘", album: "여행", rating: 3)])
        XCTAssertEqual(model.goals[0].progress(in: library).fraction, 1)
        XCTAssertTrue(model.complete(model.goals[0].id, in: library))
        let reloaded = AlbumGoalModel(store: AlbumGoalStore(fileURL: url))
        XCTAssertTrue(reloaded.goals[0].isCompleted)
    }
}
