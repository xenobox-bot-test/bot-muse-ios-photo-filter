import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumContestEntryTests: XCTestCase {
    func testContestFlowAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("contest.json")
        let model = AlbumContestEntryModel(store: AlbumContestEntryStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행", rating: 5),
            PhotoItem(title: "둘", album: "여행", rating: 4, isPinned: true),
            PhotoItem(title: "셋", album: "여행", rating: 4),
            PhotoItem(title: "넷", album: "여행", rating: 2),
            PhotoItem(title: "다섯", album: "여행", rating: 5, isArchived: true)
        ])
        XCTAssertFalse(model.add(album: "여행", contestName: " ", maximumEntries: 2, minimumRating: 4, deadline: Date(), in: library))
        XCTAssertTrue(model.add(album: "여행", contestName: "동네 사진전", maximumEntries: 2, minimumRating: 4, deadline: Date().addingTimeInterval(86400), in: library))
        XCTAssertEqual(model.entries[0].selectedPhotos(in: library).map(\.title), ["둘", "하나"])
        XCTAssertTrue(model.entries[0].isDeadlineSoon())
        XCTAssertTrue(model.submit(model.entries[0].id, in: library))
        XCTAssertFalse(model.submit(model.entries[0].id, in: library))
        XCTAssertTrue(model.add(album: "여행", contestName: "지난 공모전", maximumEntries: 1, minimumRating: 4, deadline: Date().addingTimeInterval(-86400), in: library))
        XCTAssertTrue(model.entries[1].isOverdue())
        XCTAssertFalse(model.submit(model.entries[1].id, in: library))
        XCTAssertTrue(model.close(model.entries[1].id))
        let reloaded = AlbumContestEntryModel(store: AlbumContestEntryStore(fileURL: url))
        XCTAssertEqual(reloaded.entries[0].status, .submitted)
        XCTAssertNotNil(reloaded.entries[0].submittedAt)
        XCTAssertEqual(reloaded.entries[1].status, .closed)
    }
}
