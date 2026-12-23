import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaRatioAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAreaRatioAverageText() {
        XCTAssertEqual(makeModel().areaRatioAverageText, "넓이 비율 평균 21.14")
    }

    func testAreaRatioAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.areaRatioAverageText, "넓이 비율 평균 14.79")
    }

    func testAreaRatioAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.areaRatioAverageText, "넓이 비율 평균 21.14")
    }
}
