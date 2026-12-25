import XCTest
@testable import PhotoFilterCore
@MainActor final class PhotoLimitTextTests: XCTestCase { func testText(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("f.json")));XCTAssertEqual(m.photoLimitText,"최대 사진 \(m.maxPhotoCount)개")} }
