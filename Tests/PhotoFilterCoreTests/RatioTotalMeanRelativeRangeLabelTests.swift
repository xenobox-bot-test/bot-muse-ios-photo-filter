import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanRelativeRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanRelativeRangeText() {
        XCTAssertEqual(makeModel().ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 54.1%")
    }

    func testRatioTotalMeanRelativeRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 53.2%")
    }

    func testRatioTotalMeanRelativeRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 54.1%")
    }
}
