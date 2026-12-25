import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class InsetCropSelectedTests: XCTestCase {
    func testInsetCropButtonMarksCurrentCrop() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 5)))
        XCTAssertEqual(model.insetCropButtonTitle, "여백 크롭 8×4")
        _ = model.cropInset(fraction: 0.1)
        XCTAssertEqual(model.insetCropButtonTitle, "✓ 여백 크롭 8×4")
    }
}
