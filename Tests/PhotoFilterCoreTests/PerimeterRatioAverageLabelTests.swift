import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultPerimeterRatioAverageText() {
        XCTAssertEqual(makeModel().perimeterRatioAverageText, "둘레 비율 평균 3.89")
    }

    func testPerimeterRatioAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.perimeterRatioAverageText, "둘레 비율 평균 3.61")
    }

    func testPerimeterRatioAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.perimeterRatioAverageText, "둘레 비율 평균 3.89")
    }
}
