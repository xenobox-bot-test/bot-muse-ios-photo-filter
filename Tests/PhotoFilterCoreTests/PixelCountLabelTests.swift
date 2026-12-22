import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PixelCountLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultPixelCountText() {
        XCTAssertEqual(makeModel().pixelCountText, "800 픽셀")
    }

    func testPixelCountTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.pixelCountText, "400 픽셀")
    }

    func testPixelCountTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.pixelCountText, "800 픽셀")
    }
}
