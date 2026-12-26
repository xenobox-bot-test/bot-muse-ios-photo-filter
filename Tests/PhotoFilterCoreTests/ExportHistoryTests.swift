import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportHistoryTests: XCTestCase {
    private func makeStore() -> ExportHistoryStore {
        ExportHistoryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("export-history.json"))
    }

    func testRecordSearchRetryAndPersistence() throws {
        let store = makeStore()
        let model = ExportHistoryModel(store: store)
        XCTAssertFalse(model.record(photoTitle: " ", presetName: "바다", formatName: "jpg", outcome: .succeeded))
        XCTAssertNotNil(model.errorMessage)
        XCTAssertTrue(model.record(photoTitle: "제주 바다", presetName: "여름", formatName: "jpg", outcome: .succeeded))
        XCTAssertTrue(model.record(photoTitle: "서울 야경", presetName: "밤", formatName: "png", outcome: .failed, failureReason: "저장 공간 부족"))
        XCTAssertEqual(model.entries.first?.photoTitle, "서울 야경")
        XCTAssertEqual(model.entries.first?.formatName, "PNG")
        XCTAssertEqual(model.successCount, 1)
        XCTAssertEqual(model.failureCount, 1)
        XCTAssertEqual(model.successRateText, "성공률 50%")
        XCTAssertEqual(model.search("여름").map(\.photoTitle), ["제주 바다"])
        XCTAssertEqual(model.search("jpg").map(\.photoTitle), ["제주 바다"])
        let failed = try XCTUnwrap(model.failedEntries.first)
        XCTAssertTrue(model.markRetried(failed.id))
        XCTAssertEqual(model.failureCount, 0)
        XCTAssertNil(model.entries.first?.failureReason)
        XCTAssertFalse(model.markRetried(failed.id))
        let reloaded = ExportHistoryModel(store: store)
        XCTAssertEqual(reloaded.entryCount, 2)
        XCTAssertEqual(reloaded.successCount, 2)
    }

    func testCapDropsOldestAndClearFailed() {
        let model = ExportHistoryModel(store: makeStore(), maxEntryCount: 2)
        XCTAssertTrue(model.record(photoTitle: "첫 사진", presetName: "", formatName: "JPG", outcome: .failed, failureReason: "오류"))
        XCTAssertTrue(model.record(photoTitle: "둘째 사진", presetName: "", formatName: "JPG", outcome: .failed))
        XCTAssertTrue(model.record(photoTitle: "셋째 사진", presetName: "", formatName: "HEIC", outcome: .succeeded))
        XCTAssertEqual(model.entries.map(\.photoTitle), ["셋째 사진", "둘째 사진"])
        XCTAssertEqual(model.clearFailed(), 1)
        XCTAssertEqual(model.clearFailed(), 0)
        XCTAssertEqual(model.entries.map(\.photoTitle), ["셋째 사진"])
    }

    func testOldJSONAndUnknownOutcomeMigration() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("[{\"photoTitle\":\"옛 사진\",\"formatName\":\"jpg\",\"outcome\":\"unknown\"}]".utf8).write(to: store.fileURL)
        let model = ExportHistoryModel(store: store)
        XCTAssertEqual(model.entryCount, 1)
        XCTAssertEqual(model.entries.first?.outcome, .failed)
        XCTAssertEqual(model.entries.first?.presetName, "")
        XCTAssertNil(model.errorMessage)
    }

    func testCorruptFileKeepsExistingEntries() throws {
        let store = makeStore()
        let model = ExportHistoryModel(store: store)
        XCTAssertTrue(model.record(photoTitle: "제주 바다", presetName: "여름", formatName: "JPG", outcome: .succeeded))
        try Data("깨진 파일".utf8).write(to: store.fileURL)
        XCTAssertFalse(model.reload())
        XCTAssertNotNil(model.errorMessage)
        XCTAssertEqual(model.entryCount, 1)
        XCTAssertTrue(model.clearError())
    }

    func testInvalidAndDuplicateEntriesDroppedOnLoad() throws {
        let store = makeStore()
        let entry = ExportHistoryEntry(photoTitle: "제주 바다", presetName: "여름", formatName: "JPG", outcome: .succeeded)
        try store.save([
            entry,
            entry,
            ExportHistoryEntry(photoTitle: " ", presetName: "", formatName: "JPG", outcome: .succeeded),
            ExportHistoryEntry(photoTitle: "형식 없음", presetName: "", formatName: " ", outcome: .succeeded)
        ])
        XCTAssertEqual(try store.load().map(\.photoTitle), ["제주 바다"])
    }
}
