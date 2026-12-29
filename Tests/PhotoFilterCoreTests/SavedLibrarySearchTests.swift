import XCTest
@testable import PhotoFilterCore

@MainActor
final class SavedLibrarySearchTests: XCTestCase {
    private func makeStore() -> SavedLibrarySearchStore {
        SavedLibrarySearchStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("saved-searches.json"))
    }

    private var library: PhotoLibrary {
        PhotoLibrary(photos: [
            PhotoItem(title: "제주 바다", album: "여행", tags: ["바다"], rating: 5),
            PhotoItem(title: "제주 산책", album: "여행", tags: ["산책"], rating: 2),
            PhotoItem(title: "서울 바다 그림", album: "도시", tags: ["바다"], rating: 4, isArchived: true)
        ])
    }

    func testMatchingCombinesQueryAlbumRatingAndArchive() {
        let search = SavedLibrarySearch(name: "제주 베스트", query: "제주", album: "여행", minimumRating: 4)
        XCTAssertEqual(search.photos(in: library).map(\.title), ["제주 바다"])
        let withArchived = SavedLibrarySearch(name: "바다 전체", query: "바다", minimumRating: 4, includesArchived: true)
        XCTAssertEqual(Set(withArchived.photos(in: library).map(\.title)), ["제주 바다", "서울 바다 그림"])
        let ratingOnly = SavedLibrarySearch(name: "고별점", query: "", minimumRating: 9)
        XCTAssertEqual(ratingOnly.minimumRating, 5)
        XCTAssertEqual(ratingOnly.photos(in: library).map(\.title), ["제주 바다"])
    }

    func testAddValidationDuplicateAndLimit() {
        let model = SavedLibrarySearchModel(store: makeStore(), maxSearchCount: 1)
        XCTAssertFalse(model.add(name: " ", query: "바다"))
        XCTAssertFalse(model.add(name: "조건 없음", query: " "))
        XCTAssertTrue(model.add(name: " 바다 ", query: " 바다 "))
        XCTAssertEqual(model.searches.first?.name, "바다")
        XCTAssertFalse(model.add(name: "다른 검색", query: "밤"))
        XCTAssertEqual(model.searches.count, 1)
        let roomy = SavedLibrarySearchModel(store: makeStore())
        XCTAssertTrue(roomy.add(name: "바다", query: "바다"))
        XCTAssertFalse(roomy.add(name: "바다", query: "밤"))
        XCTAssertNotNil(roomy.errorMessage)
    }

    func testPinMarkUsedSortDeleteAndPersistence() throws {
        let store = makeStore()
        let model = SavedLibrarySearchModel(store: store)
        XCTAssertTrue(model.add(name: "먼저", query: "제주"))
        XCTAssertTrue(model.add(name: "나중", query: "바다"))
        let first = try XCTUnwrap(model.searches.first)
        let second = try XCTUnwrap(model.searches.last)
        XCTAssertTrue(model.markUsed(first.id, at: Date(timeIntervalSince1970: 100)))
        XCTAssertEqual(model.sortedSearches.first?.id, first.id)
        XCTAssertTrue(model.togglePinned(second.id))
        XCTAssertEqual(model.sortedSearches.first?.id, second.id)
        let reloaded = SavedLibrarySearchModel(store: store)
        XCTAssertEqual(reloaded.searches.count, 2)
        XCTAssertTrue(reloaded.delete(second.id))
        XCTAssertFalse(reloaded.delete(second.id))
        XCTAssertFalse(reloaded.markUsed(second.id))
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = SavedLibrarySearchModel(store: store)
        XCTAssertTrue(model.searches.isEmpty)
        XCTAssertNotNil(model.errorMessage)
        let json = ##"[{"name":"바다","query":"바다"}]"##
        let searches = try JSONDecoder().decode([SavedLibrarySearch].self, from: Data(json.utf8))
        XCTAssertEqual(searches.first?.minimumRating, 0)
        XCTAssertEqual(searches.first?.includesArchived, false)
        XCTAssertNil(searches.first?.lastUsedAt)
    }
}
