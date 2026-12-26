import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoColorLabelTests: XCTestCase {
    private func makeStore() -> PhotoColorLabelStore {
        PhotoColorLabelStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("photo-color-labels.json"))
    }

    func testSetChangeRemoveAndPersistence() {
        let store = makeStore()
        let model = PhotoColorLabelModel(store: store)
        let photoID = UUID()
        XCTAssertEqual(model.label(for: photoID), .none)
        XCTAssertTrue(model.setLabel(.red, for: photoID))
        XCTAssertFalse(model.setLabel(.red, for: photoID))
        XCTAssertTrue(model.setLabel(.blue, for: photoID))
        XCTAssertEqual(model.count(for: .blue), 1)
        XCTAssertEqual(model.count(for: .red), 0)
        let reloaded = PhotoColorLabelModel(store: store)
        XCTAssertEqual(reloaded.label(for: photoID), .blue)
        XCTAssertTrue(reloaded.setLabel(.none, for: photoID))
        XCTAssertEqual(reloaded.labeledCount, 0)
        XCTAssertFalse(reloaded.removeLabel(for: photoID))
    }

    func testFilterPhotosByLabelIncludingNone() {
        let model = PhotoColorLabelModel(store: makeStore())
        let first = PhotoItem(title: "제주 바다", album: "여행")
        let second = PhotoItem(title: "서울 야경", album: "도시")
        let third = PhotoItem(title: "바다 산책", album: "일상")
        let library = PhotoLibrary(photos: [first, second, third])
        XCTAssertTrue(model.setLabel(.green, for: first.id))
        XCTAssertTrue(model.setLabel(.green, for: third.id))
        XCTAssertEqual(model.photos(in: library, label: .green).map(\.title), ["제주 바다", "바다 산책"])
        XCTAssertEqual(model.photos(in: library, label: .none).map(\.title), ["서울 야경"])
        XCTAssertEqual(model.clearLabels(.green), 2)
        XCTAssertEqual(model.clearLabels(.green), 0)
    }

    func testLimitAndUnknownLabelMigration() throws {
        let model = PhotoColorLabelModel(store: makeStore(), maxAssignmentCount: 1)
        XCTAssertTrue(model.setLabel(.red, for: UUID()))
        XCTAssertFalse(model.setLabel(.blue, for: UUID()))
        XCTAssertNotNil(model.errorMessage)
        XCTAssertTrue(model.clearError())

        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let photoID = UUID()
        try Data("[{\"photoID\":\"\(photoID.uuidString)\",\"label\":\"pink\"}]".utf8).write(to: store.fileURL)
        let migrated = PhotoColorLabelModel(store: store)
        XCTAssertEqual(migrated.label(for: photoID), .none)
        XCTAssertEqual(migrated.labeledCount, 0)
        XCTAssertNil(migrated.errorMessage)
    }

    func testCorruptFileKeepsExistingLabels() throws {
        let store = makeStore()
        let model = PhotoColorLabelModel(store: store)
        let photoID = UUID()
        XCTAssertTrue(model.setLabel(.purple, for: photoID))
        try Data("깨진 파일".utf8).write(to: store.fileURL)
        XCTAssertFalse(model.reload())
        XCTAssertNotNil(model.errorMessage)
        XCTAssertEqual(model.label(for: photoID), .purple)
    }

    func testDuplicateAndNoneAssignmentsDroppedOnLoad() throws {
        let store = makeStore()
        let photoID = UUID()
        try store.save([
            PhotoLabelAssignment(photoID: photoID, label: .red),
            PhotoLabelAssignment(photoID: photoID, label: .blue),
            PhotoLabelAssignment(photoID: UUID(), label: .none)
        ])
        XCTAssertEqual(try store.load().map(\.label), [.red])
    }
}
