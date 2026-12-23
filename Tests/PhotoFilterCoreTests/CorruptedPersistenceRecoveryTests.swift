import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CorruptedPersistenceRecoveryTests: XCTestCase {
    private func corruptedFileURL() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("store.json")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not-json".utf8).write(to: url)
        return url
    }

    func testPresetStoreLoadThrowsForCorruptedJSON() throws {
        let store = PresetStore(fileURL: try corruptedFileURL())
        XCTAssertThrowsError(try store.load())
    }

    func testPhotoLibraryStoreLoadThrowsForCorruptedJSON() throws {
        let store = PhotoLibraryStore(fileURL: try corruptedFileURL())
        XCTAssertThrowsError(try store.load())
    }

    func testPhotoLibraryModelRecoversFromCorruptedJSONWithErrorMessage() throws {
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: try corruptedFileURL()))
        XCTAssertTrue(model.library.photos.isEmpty)
        XCTAssertEqual(model.errorMessage, "사진 목록을 읽을 수 없어요")
    }
}
