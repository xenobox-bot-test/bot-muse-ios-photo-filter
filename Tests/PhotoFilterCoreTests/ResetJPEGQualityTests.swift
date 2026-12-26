import CoreImage
import XCTest
@testable import PhotoFilterCore
@MainActor final class ResetJPEGQualityTests: XCTestCase {
    func testReset() {
        let model = PhotoEditorModel(original: CIImage(color: .black).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 10)))
        _ = model.setJPEGQuality(0.5)
        XCTAssertEqual(model.setJPEGQuality(0.9), 0.9, accuracy: 0.001)
    }
}
