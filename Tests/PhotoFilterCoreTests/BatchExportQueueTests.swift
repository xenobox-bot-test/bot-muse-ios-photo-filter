import XCTest
@testable import PhotoFilterCore

@MainActor
final class BatchExportQueueTests: XCTestCase {
    private func makeStore() -> BatchExportStore {
        BatchExportStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("batch-export.json"))
    }

    func testEnqueueNormalizesAndRejectsDuplicates() {
        let model = BatchExportQueueModel(store: makeStore())
        XCTAssertTrue(model.enqueue(photoTitle: "  바다  ", album: " 여행 ", presetName: " ", format: .jpeg, quality: 2))
        XCTAssertEqual(model.jobs.first?.photoTitle, "바다")
        XCTAssertEqual(model.jobs.first?.album, "여행")
        XCTAssertEqual(model.jobs.first?.presetName, "원본")
        XCTAssertEqual(model.jobs.first?.quality, 1)
        XCTAssertEqual(model.jobs.first?.outputFileName, "바다.jpg")
        XCTAssertFalse(model.enqueue(photoTitle: "바다", album: "여행", presetName: "원본", format: .jpeg))
        XCTAssertNotNil(model.errorMessage)
        XCTAssertEqual(model.jobs.count, 1)
    }

    func testEnqueueRejectsEmptyAndEnforcesLimit() {
        let model = BatchExportQueueModel(store: makeStore(), maxJobCount: 1)
        XCTAssertFalse(model.enqueue(photoTitle: " ", album: "여행"))
        XCTAssertTrue(model.enqueue(photoTitle: "산", album: "여행", format: .png, quality: 0.2))
        XCTAssertEqual(model.jobs.first?.quality, 1)
        XCTAssertFalse(model.enqueue(photoTitle: "강", album: "여행"))
        XCTAssertEqual(model.jobs.count, 1)
    }

    func testStateTransitionsRetryAndClear() throws {
        let store = makeStore()
        let model = BatchExportQueueModel(store: store)
        XCTAssertTrue(model.enqueue(photoTitle: "바다", album: "여행"))
        XCTAssertTrue(model.enqueue(photoTitle: "산", album: "여행"))
        let first = try XCTUnwrap(model.jobs.first)
        let second = try XCTUnwrap(model.jobs.last)
        XCTAssertTrue(model.markRunning(first.id))
        XCTAssertTrue(model.markFailed(first.id, message: " 저장 공간이 부족해요 "))
        XCTAssertEqual(model.jobs.first?.failureMessage, "저장 공간이 부족해요")
        XCTAssertFalse(model.markCompleted(first.id))
        XCTAssertEqual(model.retryAllFailed(), 1)
        XCTAssertEqual(model.jobs.first?.state, .pending)
        XCTAssertNil(model.jobs.first?.failureMessage)
        XCTAssertTrue(model.markRunning(first.id))
        XCTAssertTrue(model.markCompleted(first.id))
        XCTAssertEqual(model.progressFraction, 0.5, accuracy: 0.001)
        XCTAssertEqual(model.clearCompleted(), 1)
        XCTAssertEqual(model.jobs.map(\.id), [second.id])
        let reloaded = BatchExportQueueModel(store: store)
        XCTAssertEqual(reloaded.jobs.map(\.id), [second.id])
        XCTAssertNil(reloaded.errorMessage)
    }

    func testMissingJobAndCorruptStoreSetError() throws {
        let store = makeStore()
        let model = BatchExportQueueModel(store: store)
        XCTAssertFalse(model.remove(UUID()))
        XCTAssertNotNil(model.errorMessage)
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: store.fileURL)
        let corrupt = BatchExportQueueModel(store: store)
        XCTAssertTrue(corrupt.jobs.isEmpty)
        XCTAssertNotNil(corrupt.errorMessage)
        XCTAssertFalse(corrupt.reload())
    }

    func testLegacyJobDecodingUsesDefaults() throws {
        let json = #"[{"photoTitle":"바다","album":"여행"}]"#
        let jobs = try JSONDecoder().decode([BatchExportJob].self, from: Data(json.utf8))
        XCTAssertEqual(jobs.first?.presetName, "원본")
        XCTAssertEqual(jobs.first?.format, .jpeg)
        XCTAssertEqual(jobs.first?.state, .pending)
        XCTAssertEqual(jobs.first?.quality, 0.9)
    }
}
