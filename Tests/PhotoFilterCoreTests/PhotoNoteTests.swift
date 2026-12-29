import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoNoteTests: XCTestCase {
    private func makeStore() -> PhotoNoteStore {
        PhotoNoteStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photo-notes.json"))
    }

    func testAddSearchUpdatePinAndPersistence() throws {
        let photo = PhotoItem(title: "제주 바다", album: "여행")
        let other = PhotoItem(title: "서울 야경", album: "도시")
        let library = PhotoLibrary(photos: [photo, other])
        let store = makeStore()
        let model = PhotoNoteModel(store: store)
        XCTAssertFalse(model.add(photoID: photo.id, text: "  "))
        XCTAssertTrue(model.add(photoID: photo.id, text: "구독 상품 대표 이미지 후보", at: Date(timeIntervalSince1970: 10)))
        XCTAssertTrue(model.add(photoID: other.id, text: "밤 촬영 비교", at: Date(timeIntervalSince1970: 20)))
        XCTAssertEqual(model.search("구독", in: library).map(\.photo.title), ["제주 바다"])
        XCTAssertEqual(model.search("도시", in: library).count, 1)
        let note = try XCTUnwrap(model.notes(for: photo.id).first)
        XCTAssertTrue(model.update(note.id, text: "표지 후보로 확정", at: Date(timeIntervalSince1970: 30)))
        XCTAssertTrue(model.togglePinned(note.id))
        XCTAssertEqual(model.search("", in: library).first?.note.id, note.id)
        let reloaded = PhotoNoteModel(store: store)
        XCTAssertEqual(reloaded.notes.count, 2)
        XCTAssertEqual(reloaded.notes(for: photo.id).first?.text, "표지 후보로 확정")
        XCTAssertTrue(reloaded.delete(note.id))
        XCTAssertFalse(reloaded.delete(note.id))
    }

    func testLimitDeleteByPhotoAndOrphanPrune() {
        let photo = PhotoItem(title: "제주 바다", album: "여행")
        let missingID = UUID()
        let model = PhotoNoteModel(store: makeStore(), maxNoteCount: 2)
        XCTAssertTrue(model.add(photoID: photo.id, text: "첫 메모"))
        XCTAssertTrue(model.add(photoID: missingID, text: "사진 없는 메모"))
        XCTAssertFalse(model.add(photoID: photo.id, text: "넘치는 메모"))
        let library = PhotoLibrary(photos: [photo])
        XCTAssertEqual(model.orphanedNoteCount(in: library), 1)
        XCTAssertEqual(model.search("", in: library).count, 1)
        XCTAssertTrue(model.pruneOrphanedNotes(in: library))
        XCTAssertFalse(model.pruneOrphanedNotes(in: library))
        XCTAssertTrue(model.deleteNotes(for: photo.id))
        XCTAssertFalse(model.deleteNotes(for: photo.id))
        XCTAssertTrue(model.notes.isEmpty)
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = PhotoNoteModel(store: store)
        XCTAssertTrue(model.notes.isEmpty)
        XCTAssertNotNil(model.errorMessage)
        let photoID = UUID()
        let json = ##"[{"photoID":"\##(photoID.uuidString)","text":"옛 메모"}]"##
        let notes = try JSONDecoder().decode([PhotoNote].self, from: Data(json.utf8))
        XCTAssertEqual(notes.first?.photoID, photoID)
        XCTAssertEqual(notes.first?.isPinned, false)
        XCTAssertEqual(notes.first?.createdAt, Date(timeIntervalSince1970: 0))
        XCTAssertEqual(notes.first?.updatedAt, Date(timeIntervalSince1970: 0))
    }
}
