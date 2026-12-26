import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoRenameCaseTests: XCTestCase {
    func testCaseDuplicate() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("prcase-\(UUID().uuidString).json")
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertTrue(model.add(title: "Oak", album: "Trees", tagsText: ""))
        XCTAssertTrue(model.add(title: "Pine", album: "Trees", tagsText: ""))
        let pine = try XCTUnwrap(model.library.photos.first { $0.title == "Pine" })
        XCTAssertFalse(model.rename(pine, to: "oak"))
    }
}
