import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AspectRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAspectRatioText() {
        XCTAssertEqual(makeModel().aspectRatioText, "비율 2.00:1")
    }

    func testAspectRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.aspectRatioText, "비율 0.50:1")
    }

    func testAspectRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.aspectRatioText, "비율 1.00:1")
    }
}
