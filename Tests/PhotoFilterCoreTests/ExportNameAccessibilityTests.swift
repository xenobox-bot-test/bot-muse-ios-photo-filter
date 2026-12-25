import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportNameAccessibilityTests: XCTestCase {
    func testExportBaseNameAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.exportBaseNameAccessibilityText, "내보낼 파일 이름, photo-filter")
    }
}
