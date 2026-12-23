import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaRatioSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAreaRatioSumText() {
        XCTAssertEqual(makeModel().areaRatioSumText, "넓이 비율 합 84.56")
    }

    func testAreaRatioSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.areaRatioSumText, "넓이 비율 합 59.14")
    }

    func testAreaRatioSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.areaRatioSumText, "넓이 비율 합 84.56")
    }
}
