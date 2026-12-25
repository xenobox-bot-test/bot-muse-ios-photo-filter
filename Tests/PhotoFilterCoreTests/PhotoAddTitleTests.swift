import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoAddTitleTests: XCTestCase {
    func testAddButtonShowsPhotoTitle() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("photo-add-title.json")
        let model = PhotoLibraryModel(store: PhotoLibraryStore(fileURL: url))
        XCTAssertEqual(model.addButtonTitle(title: "  "), "사진 정보 추가")
        XCTAssertEqual(model.addButtonTitle(title: " 바다 "), "사진 정보 추가 바다")
    }
}
