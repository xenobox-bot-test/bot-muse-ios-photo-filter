import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearPhotoAccessibilityTests: XCTestCase {
    func testClearAccessibilityWarnsAboutEdits() throws {
        let selection = PhotoSelectionModel()
        let data = try XCTUnwrap(Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII="))
        XCTAssertTrue(selection.load(data: data))
        selection.editor?.applyPreset(.vivid)
        XCTAssertTrue(selection.clearAccessibilityText.contains("편집 내용이 함께 사라집니다"))
    }
}
