import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class OrientationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testLandscapeOrientationText() {
        XCTAssertEqual(makeModel().orientationText, "가로 사진")
    }

    func testPortraitOrientationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.orientationText, "세로 사진")
    }

    func testSquareOrientationTextAfterCenterCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.orientationText, "정사각 사진")
    }
}
