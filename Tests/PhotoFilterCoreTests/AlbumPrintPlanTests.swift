import XCTest
@testable import PhotoFilterCore

@MainActor
final class AlbumPrintPlanTests: XCTestCase {
    func testPlanCountsOnlySelectedAlbumAndPersists() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("plans.json")
        let model = AlbumPrintPlanModel(store: AlbumPrintPlanStore(fileURL: url))
        XCTAssertTrue(model.add(name: "가족 앨범", album: "가족", paperSize: .fiveBySeven, copiesPerPhoto: 2, unitPriceWon: 500))
        XCTAssertFalse(model.add(name: "가족 앨범", album: "여행", paperSize: .a4, copiesPerPhoto: 1, unitPriceWon: 0))
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "하나", album: "가족"),
            PhotoItem(title: "둘", album: "가족"),
            PhotoItem(title: "셋", album: "여행"),
            PhotoItem(title: "보관", album: "가족", isArchived: true)
        ])
        XCTAssertEqual(model.plans[0].printCount(in: library), 4)
        XCTAssertEqual(model.plans[0].estimatedCostWon(in: library), 2000)
        let reloaded = AlbumPrintPlanModel(store: AlbumPrintPlanStore(fileURL: url))
        XCTAssertEqual(reloaded.plans.first?.paperSize, .fiveBySeven)
        XCTAssertTrue(reloaded.delete(reloaded.plans[0].id))
        XCTAssertTrue(reloaded.plans.isEmpty)
    }

    func testInvalidPlanReportsError() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("plans.json")
        let model = AlbumPrintPlanModel(store: AlbumPrintPlanStore(fileURL: url))
        XCTAssertFalse(model.add(name: " ", album: "", paperSize: .a4, copiesPerPhoto: 99, unitPriceWon: -1))
        XCTAssertNotNil(model.errorMessage)
    }
}
