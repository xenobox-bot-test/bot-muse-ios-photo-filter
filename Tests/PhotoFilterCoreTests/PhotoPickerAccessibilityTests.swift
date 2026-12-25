import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoPickerAccessibilityTests: XCTestCase {
    func testPhotoPickerAccessibilityText() {
        let selection = PhotoSelectionModel()
        XCTAssertEqual(selection.pickerAccessibilityText, "사진 선택, 아직 사진이 없어요")
    }
}
