import XCTest
@testable import PhotoFilterCore
@MainActor final class RemainingPhotoTextTests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("d.json")));XCTAssertEqual(m.remainingPhotoText,"남은 사진 \(m.remainingPhotoCount)개")} }
