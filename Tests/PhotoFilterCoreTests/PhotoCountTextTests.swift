import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoCountTextTests: XCTestCase {
 func testPhotoCountText() { let m=PhotoLibraryModel(store: PhotoLibraryStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent("c.json"))); XCTAssertEqual(m.photoCountText,"사진 \(m.photoCount)개") }
}
