import XCTest
@testable import PhotoFilterCore
@MainActor final class PrepBoundary2Tests: XCTestCase {
 func testAlbumTrimmed(){let m=PhotoLibraryModel(store:PhotoLibraryStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("o.json")));XCTAssertEqual(m.addButtonTitle(title:"바다",album:" 여행 "),"사진 정보 추가 바다 여행")}
}
