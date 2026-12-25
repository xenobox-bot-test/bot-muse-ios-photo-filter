import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportShareAccessibilityTests: XCTestCase {
    func testExportedShareAccessibilityIncludesFormat() throws {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.exportToFile(format: .png, directory: FileManager.default.temporaryDirectory))
        XCTAssertTrue(editor.exportedShareAccessibilityText.contains("내보낸 사진 공유"))
        XCTAssertTrue(editor.exportedShareAccessibilityText.contains("PNG"))
    }
}
