import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropRatioButtonTests: XCTestCase {
    func testCropRatios() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 160, height: 90)))
        let fourThree = editor.cropToAspectRatio(width: 4, height: 3)
        XCTAssertEqual(fourThree.width / fourThree.height, 4.0 / 3.0, accuracy: 0.001)
        let wide = editor.cropToAspectRatio(width: 16, height: 9)
        XCTAssertEqual(wide.width, 160, accuracy: 0.001)
        XCTAssertEqual(wide.height, 90, accuracy: 0.001)
    }
}
