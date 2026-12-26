import XCTest
@testable import PhotoFilterCore

final class PhotoRatingTests: XCTestCase {
    func testRatingClampsToZeroThroughFive() {
        XCTAssertEqual(PhotoItem(title: "a", album: "b", rating: 9).rating, 5)
        XCTAssertEqual(PhotoItem(title: "a", album: "b", rating: -2).rating, 0)
        var photo = PhotoItem(title: "a", album: "b")
        photo.rating = 7
        XCTAssertEqual(photo.rating, 5)
    }

    func testLegacyJSONWithoutRatingDecodesAsUnrated() throws {
        let json = #"{"title":"바다","album":"여행","tags":["sea"]}"#
        let photo = try JSONDecoder().decode(PhotoItem.self, from: Data(json.utf8))
        XCTAssertEqual(photo.rating, 0)
        XCTAssertEqual(photo.ratingText, "별점 없음")
    }

    func testRatingRoundTripsThroughJSON() throws {
        let photo = PhotoItem(title: "바다", album: "여행", rating: 4)
        let decoded = try JSONDecoder().decode(PhotoItem.self, from: JSONEncoder().encode(photo))
        XCTAssertEqual(decoded.rating, 4)
        XCTAssertEqual(decoded.starText, "★★★★☆")
    }

    func testTopRatedSortsByRatingThenTitleAndAverageIgnoresUnrated() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "둘", album: "a", rating: 3),
            PhotoItem(title: "하나", album: "a", rating: 5),
            PhotoItem(title: "셋", album: "a"),
            PhotoItem(title: "가", album: "a", rating: 5)
        ])
        XCTAssertEqual(library.topRatedPhotos.map(\.title), ["가", "하나", "둘"])
        XCTAssertEqual(library.averageRating, 13.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(library.ratingSummaryText, "별점 매긴 사진 3개, 평균 4.3점")
    }

    @MainActor
    func testModelSetRatingPersistsAndTappingSameStarClears() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("photo-rating-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertTrue(model.add(title: "바다", album: "여행", tagsText: ""))
        let photo = try XCTUnwrap(model.library.photos.first)
        XCTAssertTrue(model.setRating(photo, rating: 4))
        XCTAssertEqual(model.library.photos.first?.rating, 4)
        let reloaded = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertEqual(reloaded.library.photos.first?.rating, 4)
        XCTAssertTrue(model.setRating(photo, rating: 4))
        XCTAssertEqual(model.library.photos.first?.rating, 0)
        XCTAssertFalse(model.setRating(PhotoItem(title: "없음", album: "여행"), rating: 3))
    }
}
