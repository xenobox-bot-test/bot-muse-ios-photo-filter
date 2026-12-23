import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultPerimeterRatioSumText() {
        XCTAssertEqual(makeModel().perimeterRatioSumText, "둘레 비율 합 11.68")
    }

    func testPerimeterRatioSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.perimeterRatioSumText, "둘레 비율 합 10.83")
    }

    func testPerimeterRatioSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.perimeterRatioSumText, "둘레 비율 합 11.68")
    }
}
