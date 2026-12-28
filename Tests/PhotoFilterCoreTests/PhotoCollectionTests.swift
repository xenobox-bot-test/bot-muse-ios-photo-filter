import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoCollectionTests: XCTestCase {
    private func makeStore() -> PhotoCollectionStore {
        PhotoCollectionStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("collections.json"))
    }

    func testNormalizationDedupeAndPhotoOrder() {
        let first = PhotoItem(title: "제주 바다", album: "여행")
        let second = PhotoItem(title: "서울 야경", album: "도시")
        let collection = PhotoCollection(name: "  여름 모음  ", note: "  공유용  ", photoIDs: [second.id, first.id, second.id])
        XCTAssertEqual(collection.name, "여름 모음")
        XCTAssertEqual(collection.note, "공유용")
        XCTAssertEqual(collection.photoIDs, [second.id, first.id])
        XCTAssertEqual(collection.photos(in: PhotoLibrary(photos: [first, second])).map(\.title), ["서울 야경", "제주 바다"])
        XCTAssertEqual(collection.missingPhotoCount(in: PhotoLibrary(photos: [first])), 1)
    }

    func testAddValidationDuplicateAndLimit() {
        let model = PhotoCollectionModel(store: makeStore(), maxCollectionCount: 1)
        XCTAssertFalse(model.add(name: " "))
        XCTAssertNotNil(model.errorMessage)
        XCTAssertTrue(model.add(name: "바다"))
        XCTAssertFalse(model.add(name: "다른 모음"))
        XCTAssertEqual(model.collections.count, 1)

        let roomy = PhotoCollectionModel(store: makeStore())
        XCTAssertTrue(roomy.add(name: "바다"))
        XCTAssertFalse(roomy.add(name: "바다"))
        XCTAssertEqual(roomy.collections.count, 1)
    }

    func testPhotoMembershipMovePruneAndPersistence() throws {
        let store = makeStore()
        let model = PhotoCollectionModel(store: store)
        let first = PhotoItem(title: "첫 사진", album: "일상")
        let second = PhotoItem(title: "둘째 사진", album: "일상")
        let missing = UUID()
        XCTAssertTrue(model.add(name: "작업 중", photoIDs: [first.id, missing]))
        let collection = try XCTUnwrap(model.collections.first)
        XCTAssertTrue(model.addPhoto(second.id, to: collection.id))
        XCTAssertFalse(model.addPhoto(second.id, to: collection.id))
        XCTAssertTrue(model.movePhoto(second.id, in: collection.id, toOffset: 0))
        XCTAssertEqual(model.collections.first?.photoIDs.first, second.id)
        XCTAssertEqual(model.pruneMissingPhotos(from: PhotoLibrary(photos: [first, second])), 1)
        XCTAssertEqual(model.collections.first?.photoCount, 2)
        XCTAssertTrue(model.removePhoto(first.id, from: collection.id))
        XCTAssertFalse(model.removePhoto(first.id, from: collection.id))

        let reloaded = PhotoCollectionModel(store: store)
        XCTAssertEqual(reloaded.collections.first?.photoIDs, [second.id])
        XCTAssertTrue(reloaded.togglePinned(collection.id))
        XCTAssertEqual(reloaded.pinnedCount, 1)
        XCTAssertTrue(reloaded.update(collection.id, name: "완성본", note: "고객 공유"))
        XCTAssertEqual(reloaded.collections.first?.name, "완성본")
        XCTAssertTrue(reloaded.delete(collection.id))
        XCTAssertFalse(reloaded.delete(collection.id))
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = PhotoCollectionModel(store: store)
        XCTAssertTrue(model.collections.isEmpty)
        XCTAssertNotNil(model.errorMessage)

        let json = ##"[{"name":"옛 모음"}]"##
        let collections = try JSONDecoder().decode([PhotoCollection].self, from: Data(json.utf8))
        XCTAssertEqual(collections.first?.photoIDs, [])
        XCTAssertEqual(collections.first?.isPinned, false)
        XCTAssertEqual(collections.first?.note, "")
    }
}
