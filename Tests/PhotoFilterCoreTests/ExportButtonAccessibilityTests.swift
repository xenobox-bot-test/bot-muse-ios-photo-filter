import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportButtonAccessibilityTests: XCTestCase {
    func testExportAccessibilityInputs() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertFalse(model.exportBaseName.isEmpty)
        XCTAssertTrue(model.jpegQualityAccessibilityText.contains("JPEG"))
    }
}
