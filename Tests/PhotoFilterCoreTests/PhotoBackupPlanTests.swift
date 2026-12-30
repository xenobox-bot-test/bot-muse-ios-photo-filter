import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoBackupPlanTests: XCTestCase {
    func testDueDateCountsAndCompletionPersist() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("backup.json")
        let model = PhotoBackupPlanModel(store: PhotoBackupPlanStore(fileURL: url))
        XCTAssertFalse(model.add(album: " ", destination: .cloud, frequency: .weekly, includeArchived: false))
        XCTAssertTrue(model.add(album: "여행", destination: .cloud, frequency: .weekly, includeArchived: true))
        XCTAssertFalse(model.add(album: "여행", destination: .cloud, frequency: .monthly, includeArchived: false))
        XCTAssertTrue(model.add(album: "여행", destination: .externalDrive, frequency: .monthly, includeArchived: false))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "여행"),
            PhotoItem(title: "보관", album: "여행", isArchived: true),
            PhotoItem(title: "다른 앨범", album: "가족")
        ])
        XCTAssertEqual(model.plans[0].photoCount(in: library), 2)
        XCTAssertEqual(model.plans[1].photoCount(in: library), 1)
        let created = model.plans[0].createdAt
        XCTAssertFalse(model.plans[0].isDue(at: created.addingTimeInterval(604799)))
        XCTAssertTrue(model.plans[0].isDue(at: created.addingTimeInterval(604800)))
        let backedUpAt = created.addingTimeInterval(700000)
        XCTAssertTrue(model.markBackedUp(model.plans[0].id, at: backedUpAt))
        XCTAssertFalse(model.plans[0].isDue(at: backedUpAt))
        let reloaded = PhotoBackupPlanModel(store: PhotoBackupPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans.count, 2)
        XCTAssertEqual(reloaded.plans[0].lastBackupAt, backedUpAt)
    }
}
