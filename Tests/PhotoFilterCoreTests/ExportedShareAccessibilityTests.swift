import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportedShareAccessibilityTests: XCTestCase {
    func testExportedShareAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.exportedShareAccessibilityText, "내보낸 사진 공유")
    }
}
