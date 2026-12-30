import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumSlideshowPlanTests: XCTestCase {
    func testPlaylistOrderDurationAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("slideshow.json")
        let model = AlbumSlideshowPlanModel(store: AlbumSlideshowPlanStore(fileURL: url))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "바다", album: "여행", rating: 3),
            PhotoItem(title: "산", album: "여행", rating: 5),
            PhotoItem(title: "노을", album: "여행", rating: 5, isPinned: true),
            PhotoItem(title: "보관", album: "여행", rating: 5, isArchived: true)
        ])
        XCTAssertFalse(model.add(name: "", album: "여행", secondsPerPhoto: 4, transition: .fade, order: .rating, minimumRating: 0, in: library))
        XCTAssertFalse(model.add(name: "빈 쇼", album: "없는 앨범", secondsPerPhoto: 4, transition: .fade, order: .rating, minimumRating: 0, in: library))
        XCTAssertTrue(model.add(name: "여행 쇼", album: "여행", secondsPerPhoto: 4, transition: .slide, order: .rating, minimumRating: 4, in: library))
        XCTAssertFalse(model.add(name: "여행 쇼", album: "여행", secondsPerPhoto: 2, transition: .fade, order: .title, minimumRating: 0, in: library))
        XCTAssertEqual(model.plans[0].playlist(in: library).map(\.title), ["노을", "산"])
        XCTAssertEqual(model.plans[0].totalSeconds(in: library), 8)
        XCTAssertTrue(model.updateSeconds(model.plans[0].id, secondsPerPhoto: 99))
        XCTAssertEqual(model.plans[0].secondsPerPhoto, 30)
        let reloaded = AlbumSlideshowPlanModel(store: AlbumSlideshowPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans[0].transition, .slide)
        XCTAssertEqual(reloaded.plans[0].secondsPerPhoto, 30)
    }
}
