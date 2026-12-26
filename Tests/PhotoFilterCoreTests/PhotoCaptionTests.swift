import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoCaptionTests: XCTestCase {
    private func makeStore() -> PhotoCaptionStore {
        PhotoCaptionStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photo-captions.json"))
    }

    func testSetUpdateRemoveAndPersistence() {
        let store = makeStore()
        let model = PhotoCaptionModel(store: store)
        let photoID = UUID()
        XCTAssertTrue(model.setCaption("  제주 바다 #여름 #바다 #여름  ", for: photoID))
        XCTAssertEqual(model.text(for: photoID), "제주 바다 #여름 #바다 #여름")
        XCTAssertEqual(model.caption(for: photoID)?.hashtags, ["여름", "바다"])
        XCTAssertFalse(model.setCaption("제주 바다 #여름 #바다 #여름", for: photoID))
        XCTAssertTrue(model.setCaption("서울 야경 #밤", for: photoID))
        XCTAssertEqual(model.captionCount, 1)
        let reloaded = PhotoCaptionModel(store: store)
        XCTAssertEqual(reloaded.text(for: photoID), "서울 야경 #밤")
        XCTAssertEqual(reloaded.allHashtags, ["밤"])
        XCTAssertTrue(reloaded.setCaption("   ", for: photoID))
        XCTAssertNil(reloaded.caption(for: photoID))
        XCTAssertFalse(reloaded.removeCaption(for: photoID))
    }

    func testSearchByTextAndHashtag() {
        let model = PhotoCaptionModel(store: makeStore())
        let first = UUID()
        let second = UUID()
        XCTAssertTrue(model.setCaption("제주 바다 #여름", for: first))
        XCTAssertTrue(model.setCaption("서울 야경 #밤", for: second))
        XCTAssertEqual(model.search("바다").map(\.photoID), [first])
        XCTAssertEqual(model.search("#밤").map(\.photoID), [second])
        XCTAssertEqual(model.search("").count, 2)
        XCTAssertTrue(model.search("없는말").isEmpty)
    }

    func testLimitAndTruncation() {
        let model = PhotoCaptionModel(store: makeStore(), maxCaptionCount: 1)
        XCTAssertTrue(model.setCaption(String(repeating: "가", count: 400), for: UUID()))
        XCTAssertEqual(model.captions.first?.text.count, 280)
        XCTAssertFalse(model.setCaption("두 번째", for: UUID()))
        XCTAssertNotNil(model.errorMessage)
        XCTAssertTrue(model.clearError())
        XCTAssertNil(model.errorMessage)
    }

    func testOldJSONWithoutUpdatedAtAndCorruptFile() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let photoID = UUID()
        try Data("[{\"photoID\":\"\(photoID.uuidString)\",\"text\":\"옛 설명\"}]".utf8).write(to: store.fileURL)
        let model = PhotoCaptionModel(store: store)
        XCTAssertEqual(model.text(for: photoID), "옛 설명")
        XCTAssertNil(model.errorMessage)
        try Data("깨진 파일".utf8).write(to: store.fileURL)
        XCTAssertFalse(model.reload())
        XCTAssertNotNil(model.errorMessage)
        XCTAssertEqual(model.text(for: photoID), "옛 설명")
    }

    func testDuplicateAndEmptyCaptionsDroppedOnLoad() throws {
        let store = makeStore()
        let photoID = UUID()
        try store.save([
            PhotoCaption(photoID: photoID, text: "첫 설명"),
            PhotoCaption(photoID: photoID, text: "중복 설명"),
            PhotoCaption(photoID: UUID(), text: "  ")
        ])
        XCTAssertEqual(try store.load().map(\.text), ["첫 설명"])
    }
}
